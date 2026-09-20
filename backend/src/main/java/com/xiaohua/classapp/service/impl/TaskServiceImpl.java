package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.dto.TaskProgressEventDTO;
import com.xiaohua.classapp.entity.DailyCheckin;
import com.xiaohua.classapp.entity.ExamPaper;
import com.xiaohua.classapp.entity.ExamRandomPaper;
import com.xiaohua.classapp.entity.ExamUserResult;
import com.xiaohua.classapp.entity.Lesson;
import com.xiaohua.classapp.entity.TaskDefinition;
import com.xiaohua.classapp.entity.TaskEvent;
import com.xiaohua.classapp.entity.TaskNotification;
import com.xiaohua.classapp.entity.Textbook;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserTask;
import com.xiaohua.classapp.mapper.DailyCheckinMapper;
import com.xiaohua.classapp.mapper.ExamPaperMapper;
import com.xiaohua.classapp.mapper.ExamRandomPaperMapper;
import com.xiaohua.classapp.mapper.ExamUserResultMapper;
import com.xiaohua.classapp.mapper.KnowledgePointMapper;
import com.xiaohua.classapp.mapper.KnowledgeReciteRecordMapper;
import com.xiaohua.classapp.mapper.LessonMapper;
import com.xiaohua.classapp.mapper.PoemMapper;
import com.xiaohua.classapp.mapper.PoemProgressMapper;
import com.xiaohua.classapp.mapper.TaskDefinitionMapper;
import com.xiaohua.classapp.mapper.TaskEventMapper;
import com.xiaohua.classapp.mapper.TaskNotificationMapper;
import com.xiaohua.classapp.mapper.TextbookMapper;
import com.xiaohua.classapp.mapper.UserLessonCompletionMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserTaskMapper;
import com.xiaohua.classapp.mapper.WrongQuestionMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.BiologyReciteService;
import com.xiaohua.classapp.service.GeographyReciteService;
import com.xiaohua.classapp.service.HistoryReciteService;
import com.xiaohua.classapp.service.PoliticsReciteService;
import com.xiaohua.classapp.service.TaskService;
import com.xiaohua.classapp.service.WeComAppService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

@Slf4j
@Service
@RequiredArgsConstructor
public class TaskServiceImpl implements TaskService {

    private final TaskDefinitionMapper taskDefinitionMapper;
    private final UserTaskMapper userTaskMapper;
    private final TaskEventMapper taskEventMapper;
    private final WrongQuestionMapper wrongQuestionMapper;
    private final UserLessonCompletionMapper userLessonCompletionMapper;
    private final LessonMapper lessonMapper;
    private final TextbookMapper textbookMapper;
    private final KnowledgePointMapper knowledgePointMapper;
    private final KnowledgeReciteRecordMapper knowledgeReciteRecordMapper;
    private final CoinService coinService;
    private final CoinSettingService coinSettingService;
    private final UserMapper userMapper;
    private final PoemMapper poemMapper;
    private final PoemProgressMapper poemProgressMapper;
    private final WeComAppService weComAppService;
    private final TaskNotificationMapper taskNotificationMapper;
    private final DailyCheckinMapper dailyCheckinMapper;
    private final ExamPaperMapper examPaperMapper;
    private final ExamRandomPaperMapper examRandomPaperMapper;
    private final ExamUserResultMapper examUserResultMapper;
    private final ObjectMapper objectMapper;
    private final HistoryReciteService historyReciteService;
    private final GeographyReciteService geographyReciteService;
    private final BiologyReciteService biologyReciteService;
    private final PoliticsReciteService politicsReciteService;

    /** 每用户任务生成锁，避免并发请求重复生成任务（单实例方案；多实例需改 Redis 锁） */
    private static final ConcurrentHashMap<Integer, Object> USER_LOCKS = new ConcurrentHashMap<>();

    /** 管理员刷新代数：每次刷新 +1 并参与随机种子，保证同一天内重复刷新也能换一批任务 */
    private final ConcurrentHashMap<Integer, AtomicInteger> REFRESH_EPOCHS = new ConcurrentHashMap<>();

    private Object userLock(Integer userId) {
        return USER_LOCKS.computeIfAbsent(userId, k -> new Object());
    }

    /** 截图打卡类型 → 消息中的展示名称（LinkedHashMap 保证顺序稳定） */
    private static final java.util.LinkedHashMap<String, String> CHECKIN_LABELS = new java.util.LinkedHashMap<>() {{
        put("duolingo", "多邻国打卡");
        put("beiwords", "背单词打卡");
    }};

    /** 知识点背诵/默写任务做科目均衡的科目集 */
    private static final List<String> KNOWLEDGE_SUBJECTS = List.of("history", "geography", "biology", "politics");

    private static final List<String> DAILY_SLOTS = List.of("mainline", "practice", "review");
    private static final Map<String, String> DAILY_SLOT_NAMES = Map.of(
        "mainline", "主线学习",
        "practice", "练习巩固",
        "review", "复盘成长"
    );
    private static final Set<String> CURRENT_DAILY_TASK_TYPES = Set.of(
        "daily_unavailable",
        "lesson_learning",
        "special_practice",
        "mistake_replay",
        "focus_session"
    );

    /** 艾宾浩斯任务独立于每日任务，不再从每日任务池中抽取知识点背诵任务。 */
    private static final Set<String> EBBINGHAUS_TASK_TYPES = Set.of(
        "knowledge_recite",
        "knowledge_dictation",
        "knowledge_random_recite",
        "knowledge_random_dictation"
    );

    @Override
    @Transactional
    public Map<String, Object> getTodayTasks(Integer userId) {
        userTaskMapper.lockUserTasks(userId);
        LocalDate today = LocalDate.now();
        log.info("getTodayTasks userId={}, today={}", userId, today);

        try {
            // 任务生成加 per-userId 锁，避免并发请求重复生成任务
                synchronized (userLock(userId)) {
                // 每日任务和艾宾浩斯任务是两个独立模块；这里只生成每日任务。
                ensureDailyTasks(userId, today);
                ensureWeeklyTask(userId, weekStart(today));
            }
        } catch (Exception e) {
            log.error("任务生成失败", e);
        } finally {
            // 清理锁对象，防止 USER_LOCKS 内存泄漏
            USER_LOCKS.remove(userId);
        }

        // 查询每日任务和当前周试炼；限时任务继续保持空数组兼容旧客户端。
        List<UserTask> dailyTasks = userTaskMapper.selectCurrentDailyTasks(userId, today);
        reconcileFocusProgress(userId, today, dailyTasks);
        LocalDate currentWeekStart = weekStart(today);
        List<UserTask> weeklyTasks = userTaskMapper.selectByUserAndWeek(userId, currentWeekStart, 2);
        log.info("getTodayTasks result: daily={}, weekly={}", dailyTasks.size(), weeklyTasks.size());

        // 每日任务进度；艾宾浩斯任务使用四科复习服务的独立进度。
        int dailyAvailable = (int) dailyTasks.stream().filter(this::isAvailableDailyTask).count();
        int dailyCompleted = (int) dailyTasks.stream()
            .filter(this::isAvailableDailyTask)
            .filter(t -> t.getStatus() != null && t.getStatus() == 2)
            .count();
        int dailyUnavailable = dailyTasks.size() - dailyAvailable;

        int dailyReward = coinSettingService.getValue("task_daily_reward", 2);
        List<Map<String, Object>> ebbinghausTasks = buildEbbinghausTasks(userId.longValue());
        int completedSubjects = (int) ebbinghausTasks.stream()
            .filter(task -> Boolean.TRUE.equals(task.get("completed")))
            .count();

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("daily", dailyTasks.stream().map(t -> taskToMap(t, dailyReward)).toList());
        // limited 保留空数组兼容旧客户端；weekly 返回当前独立周试炼。
        result.put("weekly", weeklyTasks.isEmpty()
            ? List.of(lockedWeeklyTask(currentWeekStart))
            : weeklyTasks.stream().map(this::weeklyTaskToMap).toList());
        result.put("limited", List.of());
        result.put("dailyProgress", Map.of(
            "completed", dailyCompleted,
            "total", dailyAvailable,
            "slots", DAILY_SLOTS.size(),
            "unavailable", dailyUnavailable
        ));
        boolean weeklyLocked = weeklyTasks.isEmpty();
        int weeklyCompleted = (int) weeklyTasks.stream()
            .filter(task -> task.getStatus() != null && task.getStatus() == 2)
            .count();
        result.put("weeklyProgress", Map.of(
            "completedCount", weeklyCompleted,
            "availableCount", weeklyLocked ? 0 : 1,
            "totalCount", 1,
            "isLocked", weeklyLocked
        ));
        result.put("ebbinghaus", ebbinghausTasks);
        result.put("ebbinghausProgress", Map.of("completedSubjects", completedSubjects, "totalSubjects", ebbinghausTasks.size()));
        result.put("lastRefresh", LocalDateTime.now().toString());

        return result;
    }

    private List<Map<String, Object>> buildEbbinghausTasks(Long userId) {
        List<Map<String, Object>> tasks = new ArrayList<>();
        tasks.add(toEbbinghausTask("history", "历史", historyReciteService.getToday(userId)));
        tasks.add(toEbbinghausTask("geography", "地理", geographyReciteService.getToday(userId)));
        tasks.add(toEbbinghausTask("biology", "生物", biologyReciteService.getToday(userId)));
        tasks.add(toEbbinghausTask("politics", "政治", politicsReciteService.getToday(userId)));
        return tasks;
    }

    private Map<String, Object> toEbbinghausTask(String subjectId, String subjectName,
                                                  Map<String, Object> today) {
        int newCount = collectionSize(today.get("newPoints"));
        int reviewCount = collectionSize(today.get("reviewPoints"));
        Map<String, Object> stats = today.get("stats") instanceof Map<?, ?>
            ? (Map<String, Object>) today.get("stats")
            : Map.of();
        int doneCount = numberValue(stats.get("learnedToday")) + numberValue(stats.get("reviewedToday"));
        int remainingCount = newCount + reviewCount;
        int total = numberValue(stats.get("total"));
        int graduated = numberValue(stats.get("graduated"));

        Map<String, Object> task = new LinkedHashMap<>();
        task.put("subjectId", subjectId);
        task.put("subjectName", subjectName);
        task.put("newCount", newCount);
        task.put("reviewCount", reviewCount);
        task.put("doneCount", doneCount);
        task.put("remainingCount", remainingCount);
        task.put("totalToday", doneCount + remainingCount);
        task.put("completed", remainingCount == 0);
        task.put("graduated", graduated);
        task.put("knowledgeTotal", total);
        task.put("rewardCoins", coinSettingService.getValue("task_ebbinghaus_reward", 2));
        return task;
    }

    private int collectionSize(Object value) {
        return value instanceof Collection<?> collection ? collection.size() : 0;
    }

    private int numberValue(Object value) {
        return value instanceof Number number ? number.intValue() : 0;
    }

    private LocalDate weekStart(LocalDate date) {
        return date.minusDays(date.getDayOfWeek().getValue() - 1L);
    }

    private void ensureWeeklyTask(Integer userId, LocalDate weekStart) {
        List<UserTask> currentWeekly = userTaskMapper.selectByUserAndWeek(userId, weekStart, 2);
        if (!currentWeekly.isEmpty()) {
            // 语文暂不参与周试炼：未完成的语文周试炼删除后按学科池重新生成；已完成的保留
            List<UserTask> pendingChineseWeekly = currentWeekly.stream()
                .filter(task -> "chinese".equals(extractSubjectId(task.getParamsJson())))
                .filter(task -> task.getStatus() == null || task.getStatus() != 2)
                .toList();
            if (pendingChineseWeekly.isEmpty()) return;
            pendingChineseWeekly.forEach(task -> userTaskMapper.deleteById(task.getId()));
        }

        List<String> unlockedSubjects = new ArrayList<>();
        Optional.ofNullable(userLessonCompletionMapper.selectCompletedSubjectsByUserId(userId))
            .ifPresent(unlockedSubjects::addAll);
        Optional.ofNullable(examUserResultMapper.selectSubjectsByUserId(userId))
            .ifPresent(unlockedSubjects::addAll);
        List<String> subjects = unlockedSubjects.stream()
            .filter(Objects::nonNull)
            .filter(subject -> !subject.isBlank())
            // 语文暂不参与周试炼，周试炼学科池排除语文
            .filter(subject -> !"chinese".equals(subject))
            .distinct()
            .sorted()
            .toList();
        // 管理员默认全部解锁：周试炼学科池不依赖闯关/考试记录，直接使用全部试炼科目
        User user = userMapper.selectById(userId);
        if (user != null && "admin".equals(user.getRole())) {
            subjects = List.of("biology", "geography", "history", "math", "politics");
        } else if (subjects.isEmpty()) {
            return;
        }

        String previousSubject = userTaskMapper.selectByUserAndWeek(userId, weekStart.minusDays(7), 2)
            .stream()
            .findFirst()
            .map(task -> extractSubjectId(task.getParamsJson()))
            .orElse(null);
        List<String> selectable = subjects.size() > 1
            ? subjects.stream().filter(subject -> !subject.equals(previousSubject)).toList()
            : subjects;
        String subjectId = selectable.get(Math.floorMod(
            Objects.hash(userId, weekStart.toEpochDay(), "weekly_exam"), selectable.size()));

        TaskDefinition definition = taskDefinitionMapper.selectByCategory(2).stream()
            .filter(def -> "weekly_exam".equals(def.getTaskType()))
            .filter(def -> def.getIsActive() != null && def.getIsActive() == 1)
            .findFirst()
            .orElse(null);
        if (definition == null) {
            log.warn("weekly_exam task definition is unavailable for userId={}", userId);
            return;
        }

        UserTask task = new UserTask();
        task.setTaskId("ut-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        task.setUserId(userId);
        task.setTaskType("weekly_exam");
        task.setTaskName(definition.getTaskName());
        task.setDescription(definition.getDescription().replace("{subject}", getSubjectName(subjectId)));
        task.setCategory(2);
        task.setTaskSlot(null);
        task.setParamsJson("{\"subjectId\":\"" + subjectId + "\"}");
        task.setCurrentValue(0);
        task.setTargetValue(1);
        task.setStatus(0);
        task.setTaskDate(weekStart);
        task.setTaskWeekStart(weekStart);
        userTaskMapper.insert(task);
    }

    private Map<String, Object> weeklyTaskToMap(UserTask task) {
        LocalDate start = task.getTaskWeekStart();
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("id", task.getId());
        map.put("taskId", task.getTaskId());
        map.put("taskType", task.getTaskType());
        map.put("taskName", task.getTaskName());
        map.put("description", task.getDescription());
        map.put("category", 2);
        map.put("slot", null);
        map.put("slotName", "每周试炼");
        map.put("subjectId", extractSubjectId(task.getParamsJson()));
        map.put("subjectName", getSubjectName(extractSubjectId(task.getParamsJson())));
        map.put("isAvailable", true);
        map.put("isLocked", false);
        map.put("isFallback", false);
        map.put("currentValue", task.getCurrentValue());
        map.put("targetValue", task.getTargetValue());
        map.put("status", task.getStatus());
        map.put("isCompleted", task.getStatus() != null && task.getStatus() == 2);
        map.put("taskDate", task.getTaskDate());
        map.put("taskWeekStart", start);
        map.put("weekStart", start);
        map.put("weekEnd", start == null ? null : start.plusDays(6));
        map.put("completedAt", task.getCompletedAt());
        map.put("rewardCoins", coinSettingService.getValue("task_weekly_reward", 10));
        return map;
    }

    private Map<String, Object> lockedWeeklyTask(LocalDate weekStart) {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("taskId", "weekly-locked-" + weekStart);
        map.put("taskType", "weekly_exam");
        map.put("taskName", "每周试炼");
        map.put("description", "完成任意科目闯关后解锁");
        map.put("category", 2);
        map.put("slot", null);
        map.put("slotName", "每周试炼");
        map.put("subjectId", null);
        map.put("subjectName", null);
        map.put("isAvailable", false);
        map.put("isLocked", true);
        map.put("isFallback", false);
        map.put("currentValue", 0);
        map.put("targetValue", 1);
        map.put("status", 0);
        map.put("isCompleted", false);
        map.put("weekStart", weekStart);
        map.put("weekEnd", weekStart.plusDays(6));
        map.put("rewardCoins", 0);
        return map;
    }

    /** 把 UserTask 转为前端友好的 Map，并附带可配置的金币奖励数 */
    private Map<String, Object> taskToMap(UserTask t, int rewardCoins) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", t.getId());
        m.put("taskId", t.getTaskId());
        m.put("taskType", t.getTaskType());
        m.put("taskName", t.getTaskName());
        m.put("description", t.getDescription());
        m.put("category", t.getCategory());
        m.put("slot", t.getTaskSlot());
        m.put("slotName", DAILY_SLOT_NAMES.getOrDefault(t.getTaskSlot(), "每日任务"));
        m.put("isAvailable", isAvailableDailyTask(t));
        m.put("isFallback", isFallbackTask(t));
        m.put("paramsJson", t.getParamsJson());
        m.put("currentValue", t.getCurrentValue());
        m.put("targetValue", t.getTargetValue());
        m.put("status", t.getStatus());
        m.put("taskDate", t.getTaskDate());
        m.put("taskWeekStart", t.getTaskWeekStart());
        m.put("completedAt", t.getCompletedAt());
        m.put("rewardCoins", isAvailableDailyTask(t) ? rewardCoins : 0);
        return m;
    }

    private boolean isAvailableDailyTask(UserTask task) {
        return task != null
            && task.getCategory() != null
            && task.getCategory() == 1
            && task.getTaskSlot() != null
            && task.getTargetValue() != null
            && task.getTargetValue() > 0;
    }

    private boolean isFallbackTask(UserTask task) {
        if (task == null || task.getParamsJson() == null) return false;
        try {
            Map<String, Object> params = objectMapper.readValue(
                task.getParamsJson(), new TypeReference<Map<String, Object>>() {});
            return Boolean.TRUE.equals(params.get("isFallback"));
        } catch (Exception ignored) {
            return false;
        }
    }

    /**
     * 根据任务类型设置 targetValue、description 和 paramsJson。
     * 与 createDailyTask 逻辑一致，供 swapTask 等场景复用。
     */
    private void applyTaskDefaults(UserTask task, TaskDefinition def, Integer userId, LocalDate date) {
        Random random = new Random(date.toEpochDay() + userId + def.getTaskType().hashCode());

        switch (def.getTaskType()) {
            case "lesson_learning": {
                // 与 createDailyTask 一致：按任务日期固定循环语文、数学、英语。
                String lessonSubject = pickDailyLessonSubject(date);
                task.setTargetValue(1);
                task.setParamsJson("{\"subjectId\":\"" + lessonSubject + "\"}");
                task.setDescription(def.getDescription().replace("{subject}", getSubjectName(lessonSubject)));
                return;
            }
            case "special_practice":
                applySpecialPracticeDefaults(task, date, false);
                return;
            case "question_sprint":
                task.setTargetValue(5);
                task.setDescription(def.getDescription());
                return;
            case "practice_variety":
                task.setTargetValue(2);
                task.setDescription(def.getDescription());
                return;
            case "mistake_replay":
                task.setTargetValue(1);
                task.setDescription(def.getDescription());
                return;
            case "focus_session":
                task.setTargetValue(15 * 60);
                task.setDescription(def.getDescription());
                return;
            case "duration":
                int minutes = 5 + random.nextInt(6);
                task.setTargetValue(minutes * 60);
                task.setDescription(def.getDescription().replace("{target}", String.valueOf(minutes)));
                return;
            case "accuracy":
                int[] accuracyTargets = {60, 70, 80};
                int accuracy = accuracyTargets[random.nextInt(accuracyTargets.length)];
                task.setTargetValue(accuracy);
                task.setDescription(def.getDescription().replace("{target}", String.valueOf(accuracy)));
                return;
            case "correct_count":
                int[] counts = {3, 5, 8};
                int count = counts[random.nextInt(counts.length)];
                task.setTargetValue(count);
                task.setDescription(def.getDescription().replace("{target}", String.valueOf(count)));
                return;
            case "challenge":
                List<String> subjects = Arrays.asList("语文", "数学", "历史", "地理", "政治", "生物");
                String subject = subjects.get(random.nextInt(subjects.size()));
                task.setTargetValue(1);
                task.setDescription(def.getDescription().replace("{subject}", subject));
                return;
            case "knowledge_recite":
            case "knowledge_dictation": {
                String subjectId = pickBalancedKnowledgeSubject(userId, random);
                if (subjectId == null) {
                    subjectId = KNOWLEDGE_SUBJECTS.get(random.nextInt(KNOWLEDGE_SUBJECTS.size()));
                }
                task.setTargetValue(1);
                task.setDescription(def.getDescription().replace("{subject}", getSubjectName(subjectId)));
                task.setParamsJson("{\"subjectId\":\"" + subjectId + "\"}");
                return;
            }
            case "knowledge_random_recite":
            case "knowledge_random_dictation": {
                // 科目绑定：从用户已通过科目池随机选一科写入 paramsJson，前端抽题按该科目过滤——
                // 描述写哪个科就进哪个科；无已通过科目（如管理员提前派发）则退回跨科目随机，不绑定
                String subjectId = pickRandomPassedKnowledgeSubject(userId, random);
                task.setTargetValue(1);
                if (subjectId != null) {
                    task.setDescription(def.getDescription().replace("{subject}", getSubjectName(subjectId)));
                    task.setParamsJson("{\"subjectId\":\"" + subjectId + "\"}");
                } else {
                    List<String> kSubjects = Arrays.asList("历史", "地理", "生物", "政治");
                    task.setDescription(def.getDescription().replace("{subject}", kSubjects.get(random.nextInt(kSubjects.size()))));
                }
                return;
            }
            case "poem_random_recite":
            case "poem_random_dictation": {
                // 随机古诗任务的 {subject} 占位改为随机科目名称
                List<String> poemSubjects = Arrays.asList("语文", "历史", "地理");
                String pSubject = poemSubjects.get(random.nextInt(poemSubjects.size()));
                task.setTargetValue(1);
                task.setDescription(def.getDescription().replace("{subject}", pSubject));
                return;
            }
            default:
                task.setTargetValue(1);
                task.setDescription(def.getDescription());
        }
    }

    /** 从任务 paramsJson 中解析 subjectId，解析失败或无值返回 null */
    private String extractSubjectId(String paramsJson) {
        return extractTaskParam(paramsJson, "subjectId");
    }

    private String extractTaskParam(String paramsJson, String key) {
        if (paramsJson == null || paramsJson.isBlank()) return null;
        try {
            Map<String, Object> params = objectMapper.readValue(paramsJson, new TypeReference<Map<String, Object>>() {});
            Object v = params.get(key);
            return v != null ? v.toString() : null;
        } catch (Exception e) {
            log.warn("解析任务 paramsJson 失败: {}", e.getMessage());
            return null;
        }
    }

    /** 任务 paramsJson 中绑定的科目与事件科目是否一致；任务未绑定科目（旧数据/兜底派发）时不约束 */
    private boolean matchesTaskSubject(UserTask task, TaskProgressEventDTO event) {
        String taskSubject = extractSubjectId(task.getParamsJson());
        if (taskSubject == null) return true;
        return taskSubject.equals(event.getSubjectId());
    }

    /** 今日课程科目绑定：优先使用客户端显式学科；旧客户端事件再通过课文数据反查。 */
    private boolean matchesLessonSubject(UserTask task, TaskProgressEventDTO event) {
        String taskSubject = extractSubjectId(task.getParamsJson());
        String explicitSubject = event.getSubjectId();
        String resolvedSubject = (explicitSubject == null || explicitSubject.isBlank())
                ? resolveLessonSubject(event.getRefId()) : null;
        return lessonSubjectMatches(taskSubject, explicitSubject, resolvedSubject);
    }

    static boolean lessonSubjectMatches(String taskSubject, String explicitSubject, String resolvedSubject) {
        if (taskSubject == null) return true;
        String actualSubject = explicitSubject == null || explicitSubject.isBlank()
                ? resolvedSubject : explicitSubject;
        return actualSubject != null && taskSubject.equals(actualSubject);
    }

    /** 通过课文ID反查所属科目：lesson → book → textbook.subjectId */
    private String resolveLessonSubject(String lessonId) {
        if (lessonId == null || lessonId.isBlank()) return null;
        Lesson lesson = lessonMapper.selectOne(
            new LambdaQueryWrapper<Lesson>().eq(Lesson::getLessonId, lessonId));
        if (lesson == null || lesson.getBookId() == null) return null;
        Textbook textbook = textbookMapper.selectOne(
            new LambdaQueryWrapper<Textbook>().eq(Textbook::getBookId, lesson.getBookId()));
        return textbook == null ? null : textbook.getSubjectId();
    }

    @Override
    @Transactional
    public void handleProgressEvent(Integer userId, TaskProgressEventDTO event) {
        if ("study_time".equals(event.getEventType())
                && (event.getValue() == null || event.getValue() <= 0)) return;
        userTaskMapper.lockUserTasks(userId);
        LocalDate today = LocalDate.now();

        // 1. 记录事件
        TaskEvent taskEvent = new TaskEvent();
        taskEvent.setUserId(userId);
        taskEvent.setEventType(event.getEventType());
        taskEvent.setEventDate(today);
        taskEvent.setValue(event.getValue() != null ? event.getValue() : 1);
        taskEvent.setRefType(event.getRefType());
        taskEvent.setRefId(event.getRefId());
        taskEvent.setIsCorrect(event.getIsCorrect());
        taskEvent.setAccuracy(event.getAccuracy() != null ? event.getAccuracy() : null);
        taskEventMapper.insert(taskEvent);

        // 2. 只更新当前版本的每日任务；艾宾浩斯任务由四科复习服务独立维护。
        // 用户可能从首页直接开始学习而未进入任务页，此时当天每日任务尚未生成，
        // 进度事件将无法推进任何任务，先确保当日任务已存在再更新。
        if (userTaskMapper.countCurrentDailyTasks(userId, today) < DAILY_SLOTS.size()) {
            try {
                synchronized (userLock(userId)) {
                    ensureDailyTasks(userId, today);
                }
            } finally {
                USER_LOCKS.remove(userId);
            }
        }
        List<UserTask> activeTasks = new ArrayList<>(userTaskMapper.selectActiveTasks(userId, today));
        activeTasks.addAll(userTaskMapper.selectActiveWeeklyTasks(userId, weekStart(today)));
        for (UserTask task : activeTasks) {
            boolean progressed = updateTaskProgress(task, event);
            if (progressed) {
                userTaskMapper.updateById(task);
            }
        }

        // 3. 检查是否全部完成，是则推送通知
        checkAndNotifyCompletion(userId, today);
    }

    @Override
    public void checkAndNotifyCompletion(Integer userId) {
        checkAndNotifyCompletion(userId, LocalDate.now());
    }

    private void reconcileFocusProgress(Integer userId, LocalDate date, List<UserTask> tasks) {
        TaskProgressEventDTO studyEvent = new TaskProgressEventDTO();
        studyEvent.setEventType("study_time");
        // 仅触发对账；累计值取自当日事件，不再叠加这个值。
        studyEvent.setValue(1);
        boolean changed = false;
        for (UserTask task : tasks) {
            if ("focus_session".equals(task.getTaskType()) && task.getStatus() < 2
                    && updateTaskProgress(task, studyEvent)) {
                userTaskMapper.updateById(task);
                changed = true;
            }
        }
        if (changed) checkAndNotifyCompletion(userId, date);
    }

    /**
     * 检查用户当天是否全部完成任务（只检查实际拥有的任务类型），
     * 全部完成则推送 🎉 通知到配置账号，并逐项列出当天完成的任务明细。
     */
    private void checkAndNotifyCompletion(Integer userId, LocalDate today) {
        try {
            List<UserTask> dailyTasks = userTaskMapper.selectCurrentDailyTasks(userId, today);
            List<UserTask> availableTasks = dailyTasks.stream()
                .filter(this::isAvailableDailyTask)
                .toList();

            boolean dailyDone = availableTasks.isEmpty()
                || availableTasks.stream().allMatch(t -> t.getStatus() != null && t.getStatus() == 2);
            if (!dailyDone) return;

            // 检查截图打卡：用户用过的打卡类型必须完成，没用过的不强制；同时收集当天已完成的打卡项
            List<String> completedCheckins = new ArrayList<>();
            for (String type : CHECKIN_LABELS.keySet()) {
                // 先查今天是否已打卡
                long todayCount = dailyCheckinMapper.selectCount(
                    new LambdaQueryWrapper<DailyCheckin>()
                        .eq(DailyCheckin::getUserId, userId)
                        .eq(DailyCheckin::getCheckinDate, today)
                        .eq(DailyCheckin::getCheckinType, type)
                );
                if (todayCount > 0) {
                    completedCheckins.add(CHECKIN_LABELS.get(type)); // 已完成
                    continue;
                }
                // 查用户历史上是否用过此打卡类型
                long totalCount = dailyCheckinMapper.selectCount(
                    new LambdaQueryWrapper<DailyCheckin>()
                        .eq(DailyCheckin::getUserId, userId)
                        .eq(DailyCheckin::getCheckinType, type)
                );
                if (totalCount > 0) return; // 用过的类型今天还没打 → 不通知
                // totalCount == 0: 从未用过此类型 → 跳过不要求
            }

            // 艾宾浩斯四个学科的今日新学/复习内容也必须全部完成
            List<Map<String, Object>> ebbinghausTasks = buildEbbinghausTasks(userId.longValue());
            if (ebbinghausTasks.stream().anyMatch(t -> !Boolean.TRUE.equals(t.get("completed")))) return;

            // 防止重复发送
            if (taskNotificationMapper.exists(userId, "completion", today)) {
                log.debug("用户 {} 今日已完成通知已发送过，跳过", userId);
                return;
            }

            // 获取用户名
            User user = userMapper.selectById(userId);
            String userName = (user != null && user.getRealName() != null) ? user.getRealName() : ("用户" + userId);

            // 组装通知文案：逐项列出当天完成的任务明细（只显示实际存在的分类）
            StringBuilder sb = new StringBuilder();
            sb.append("🎉 ").append(userName).append(" 同学已完成了今天的全部任务！\n");
            sb.append("📅 日期：").append(today).append("\n");
            sb.append("📋 今日完成明细：\n");
            for (UserTask task : availableTasks) {
                sb.append("  ✔ ").append(taskLabel(task)).append("\n");
            }
            for (String checkin : completedCheckins) {
                sb.append("  ✔ ").append(checkin).append("\n");
            }
            for (Map<String, Object> task : ebbinghausTasks) {
                int doneCount = numberValue(task.get("doneCount"));
                if (doneCount > 0) {
                    sb.append("  ✔ ").append(task.get("subjectName")).append("复习（")
                      .append(doneCount).append("项）\n");
                }
            }
            sb.append("💪 继续加油！");

            // 发送到用户的个人通知人
            String notifier = user.getWecomNotifier();
            if (notifier != null && !notifier.isBlank()) {
                weComAppService.sendTextToUser(sb.toString(), notifier);
            } else {
                log.info("用户 {} 未设置通知人，跳过完成通知", userId);
            }

            // 记录已发送
            TaskNotification tn = new TaskNotification();
            tn.setUserId(userId);
            tn.setNotificationType("completion");
            tn.setNotificationDate(today);
            tn.setMessage(sb.toString());
            tn.setCreatedAt(LocalDateTime.now());
            taskNotificationMapper.insert(tn);

            log.info("用户 {} 今日任务全部完成，已发送通知", userId);
        } catch (Exception e) {
            log.warn("检查任务完成状态失败: {}", e.getMessage());
        }
    }

    /** 任务在通知文案中的展示名称：优先任务名，缺失时退回任务类型 */
    private String taskLabel(UserTask task) {
        return task.getTaskName() != null && !task.getTaskName().isBlank()
            ? task.getTaskName() : task.getTaskType();
    }

    // ============================================================
    // 每日任务生成
    // ============================================================

    private void ensureDailyTasks(Integer userId, LocalDate date) {
        List<UserTask> currentTasks = userTaskMapper.selectCurrentDailyTasks(userId, date);
        boolean hasLegacyCurrentTask = currentTasks.stream()
            .anyMatch(task -> task.getCategory() != null
                && task.getCategory() == 1
                && task.getTaskSlot() != null
                && !CURRENT_DAILY_TASK_TYPES.contains(task.getTaskType()));
        if (hasLegacyCurrentTask) {
            // 只重建发布切换当天的旧任务，历史日期的任务记录完整保留。
            userTaskMapper.delete(new LambdaQueryWrapper<UserTask>()
                .eq(UserTask::getUserId, userId)
                .eq(UserTask::getTaskDate, date)
                .eq(UserTask::getCategory, 1)
                .isNotNull(UserTask::getTaskSlot)
                .notIn(UserTask::getTaskType, CURRENT_DAILY_TASK_TYPES));
            currentTasks = userTaskMapper.selectCurrentDailyTasks(userId, date);
        }

        int count = currentTasks.size();
        log.info("ensureDailyTasks userId={}, date={}, currentVersionCount={}", userId, date, count);
        if (count >= DAILY_SLOTS.size()) return;

        List<TaskDefinition> pool = taskDefinitionMapper.selectByCategory(1).stream()
            .filter(def -> def.getIsActive() != null && def.getIsActive() == 1)
            .filter(def -> DAILY_SLOTS.contains(def.getTaskSlot()))
            .toList();

        List<UserTask> yesterday = userTaskMapper.selectCurrentDailyTasks(userId, date.minusDays(1));
        for (String slot : DAILY_SLOTS) {
            if (currentTasks.stream()
                    .anyMatch(task -> slot.equals(task.getTaskSlot()))) {
                continue;
            }

            List<TaskDefinition> candidates = pool.stream()
                .filter(def -> slot.equals(def.getTaskSlot()))
                .filter(def -> isDailyDefinitionAvailable(userId, def))
                .sorted(Comparator.comparingInt(def -> stableTaskSeed(date, userId, slot, def.getTaskType())))
                .toList();

            List<String> yesterdayTypes = yesterday.stream()
                .filter(task -> slot.equals(task.getTaskSlot()))
                .map(UserTask::getTaskType)
                .toList();
            TaskDefinition selected = candidates.stream()
                .filter(def -> !yesterdayTypes.contains(def.getTaskType()))
                .findFirst()
                .orElse(candidates.isEmpty() ? null : candidates.get(0));

            // 复盘槽位优先使用错题回炉；用户没有错题时，候选池只会剩下专注时段。
            // 如果昨天已经使用过错题回炉且专注时段可用，则仍允许轮换，避免任务长期完全不变。
            if ("review".equals(slot)) {
                TaskDefinition mistakeReplay = candidates.stream()
                    .filter(def -> "mistake_replay".equals(def.getTaskType()))
                    .findFirst()
                    .orElse(null);
                TaskDefinition focusSession = candidates.stream()
                    .filter(def -> "focus_session".equals(def.getTaskType()))
                    .findFirst()
                    .orElse(null);
                if (mistakeReplay != null && !yesterdayTypes.contains("mistake_replay")) {
                    selected = mistakeReplay;
                } else if (focusSession != null && !yesterdayTypes.contains("focus_session")) {
                    selected = focusSession;
                } else if (mistakeReplay != null) {
                    selected = mistakeReplay;
                } else if (focusSession != null) {
                    selected = focusSession;
                }
            }

            if (selected == null) {
                userTaskMapper.insert(createUnavailableTask(userId, date, slot));
            } else {
                boolean fallback = !yesterdayTypes.isEmpty() && yesterdayTypes.contains(selected.getTaskType());
                UserTask created = createDailyTask(userId, selected, date, fallback);
                userTaskMapper.insert(created);
                currentTasks.add(created);
            }
        }
    }

    private boolean isDailyDefinitionAvailable(Integer userId, TaskDefinition def) {
        if ("mistake_replay".equals(def.getTaskType())) {
            return wrongQuestionMapper.countByUserId(userId) > 0;
        }
        return !("lesson_learning".equals(def.getTaskType()) && isAllChallengesUnlocked(userId));
    }

    private int stableTaskSeed(LocalDate date, Integer userId, String slot, String taskType) {
        // 混入管理员刷新代数：普通生成时代数不变，任务在同一天内保持稳定；刷新后代数变化，生成不同组合
        AtomicInteger epoch = REFRESH_EPOCHS.get(userId);
        return Objects.hash(date.toEpochDay(), userId, slot, taskType, epoch == null ? 0 : epoch.get());
    }

    private UserTask createUnavailableTask(Integer userId, LocalDate date, String slot) {
        UserTask task = new UserTask();
        task.setTaskId("ut-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        task.setUserId(userId);
        task.setTaskType("daily_unavailable");
        task.setTaskName(DAILY_SLOT_NAMES.get(slot));
        task.setDescription("今日无需完成");
        task.setCategory(1);
        task.setTaskSlot(slot);
        task.setTaskDate(date);
        task.setStatus(0);
        task.setCurrentValue(0);
        task.setTargetValue(0);
        task.setParamsJson("{\"slot\":\"" + slot + "\",\"isFallback\":false}");
        return task;
    }

    private UserTask createDailyTask(Integer userId, TaskDefinition def, LocalDate date, boolean fallback) {
        UserTask task = new UserTask();
        task.setTaskId("ut-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        task.setUserId(userId);
        task.setTaskType(def.getTaskType());
        task.setTaskName(def.getTaskName());
        task.setCategory(1);
        task.setTaskSlot(def.getTaskSlot());
        task.setTaskDate(date);
        task.setStatus(0);
        task.setCurrentValue(0);

        Random random = new Random(stableTaskSeed(date, userId, def.getTaskSlot(), def.getTaskType()));
        task.setParamsJson("{\"slot\":\"" + def.getTaskSlot() + "\",\"isFallback\":" + fallback + "}");

        switch (def.getTaskType()) {
            case "lesson_learning": {
                // 今日课程按日期固定轮换：语文 → 数学 → 英语
                String lessonSubject = pickDailyLessonSubject(date);
                task.setTargetValue(1);
                task.setParamsJson("{\"slot\":\"" + def.getTaskSlot()
                    + "\",\"subjectId\":\"" + lessonSubject + "\",\"isFallback\":" + fallback + "}");
                task.setDescription(def.getDescription().replace("{subject}", getSubjectName(lessonSubject)));
                break;
            }
            case "special_practice":
                applySpecialPracticeDefaults(task, date, fallback);
                break;
            case "question_sprint":
                task.setTargetValue(5);
                task.setDescription(def.getDescription());
                break;
            case "practice_variety":
                task.setTargetValue(2);
                task.setDescription(def.getDescription());
                break;
            case "mistake_replay":
                task.setTargetValue(1);
                task.setDescription(def.getDescription());
                break;
            case "focus_session":
                task.setTargetValue(15 * 60);
                task.setDescription(def.getDescription());
                break;
            case "duration":
                int minutes = 5 + random.nextInt(6); // 5-10分钟
                task.setTargetValue(minutes * 60);
                task.setDescription(def.getDescription().replace("{target}", String.valueOf(minutes)));
                break;
            case "accuracy":
                int[] accuracyTargets = {60, 70, 80};
                int accuracy = accuracyTargets[random.nextInt(accuracyTargets.length)];
                task.setTargetValue(accuracy);
                task.setDescription(def.getDescription().replace("{target}", String.valueOf(accuracy)));
                break;
            case "correct_count":
                int[] counts = {3, 5, 8};
                int count = counts[random.nextInt(counts.length)];
                task.setTargetValue(count);
                task.setDescription(def.getDescription().replace("{target}", String.valueOf(count)));
                break;
            case "challenge":
                List<String> subjects = Arrays.asList("语文", "数学", "历史", "地理", "政治", "生物");
                String subject = subjects.get(random.nextInt(subjects.size()));
                task.setTargetValue(1);
                task.setDescription(def.getDescription().replace("{subject}", subject));
                break;
            default:
                task.setTargetValue(1);
                task.setDescription(def.getDescription());
        }

        return task;
    }

    private void applySpecialPracticeDefaults(UserTask task, LocalDate date, boolean fallback) {
        // 练习巩固槽位只在古诗巩固与数学计算之间按天轮换，不排知识点复习类内容
        String practiceType = date.toEpochDay() % 2 == 0 ? "poem" : "math";
        task.setTargetValue(1);
        task.setParamsJson("{\"slot\":\"practice\",\"practiceType\":\"" + practiceType + "\",\"isFallback\":" + fallback + "}");
        task.setDescription("poem".equals(practiceType)
            ? "今日专项：完成一次古诗巩固"
            : "今日专项：完成一次数学计算");
    }

    /**
     * 知识点背诵/默写任务：按各科目已解锁知识点数软性加权随机选一个 subjectId。
     * 权重 = 1/(已解锁+1)，解锁越少越容易被选中，长期趋向各科目解锁数 1:1:1:1。
     * 某科目已全部解锁满则退出候选（权重 0）；四科全解锁满返回 null（调用方回退均匀随机）。
     */
    private String pickBalancedKnowledgeSubject(Integer userId, Random random) {
        Map<String, Integer> total = new HashMap<>();
        for (Map<String, Object> row : knowledgePointMapper.countBySubject()) {
            total.put((String) row.get("subjectId"), ((Number) row.get("total")).intValue());
        }
        double[] weights = new double[KNOWLEDGE_SUBJECTS.size()];
        double sum = 0;
        for (int i = 0; i < KNOWLEDGE_SUBJECTS.size(); i++) {
            String s = KNOWLEDGE_SUBJECTS.get(i);
            int unlocked = knowledgeReciteRecordMapper.countDistinctByUserAndSubject(userId, s);
            int t = total.getOrDefault(s, 0);
            double w = (t > 0 && unlocked >= t) ? 0 : 1.0 / (unlocked + 1);
            weights[i] = w;
            sum += w;
        }
        if (sum <= 0) return null; // 四科全解锁满
        double r = random.nextDouble() * sum, acc = 0;
        for (int i = 0; i < weights.length; i++) {
            acc += weights[i];
            if (r <= acc) return KNOWLEDGE_SUBJECTS.get(i);
        }
        return KNOWLEDGE_SUBJECTS.get(weights.length - 1);
    }

    /**
     * 随机知识点任务：从该用户已通过（accuracy>=0.5）知识点所在科目中随机选一科。
     * 保证前端按该科目抽题一定抽得到；用户无已通过科目时返回 null（调用方退回跨科目随机）。
     */
    private String pickRandomPassedKnowledgeSubject(Integer userId, Random random) {
        List<String> passed = knowledgeReciteRecordMapper.selectPassedSubjects(userId);
        if (passed.isEmpty()) return null;
        return passed.get(random.nextInt(passed.size()));
    }

    /** 今日课程科目按任务日期固定循环：语文 → 数学 → 英语。 */
    static String pickDailyLessonSubject(LocalDate date) {
        List<String> subjects = List.of("chinese", "math", "english");
        return subjects.get((int) Math.floorMod(date.toEpochDay(), subjects.size()));
    }

    private String getSubjectName(String subjectId) {
        return switch (subjectId) {
            case "chinese" -> "语文";
            case "math" -> "数学";
            case "english" -> "英语";
            case "history" -> "历史";
            case "geography" -> "地理";
            case "politics" -> "政治";
            case "biology" -> "生物";
            default -> "未知";
        };
    }

    // ============================================================
    // 任务进度更新
    // ============================================================

    private boolean updateTaskProgress(UserTask task, TaskProgressEventDTO event) {
        if (task.getStatus() != null && task.getStatus() == 2) {
            return false; // 已完成，不再更新
        }

        String eventType = event.getEventType();
        boolean progressed = false;

        switch (task.getTaskType()) {
            case "lesson_learning":
                // 科目绑定：任务指定了科目时，闯关课文所属科目须一致才计数
                if ("challenge_complete".equals(eventType) && matchesLessonSubject(task, event) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "challenge":
                if ("challenge_complete".equals(eventType) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "weekly_exam":
                if ("exam_complete".equals(eventType) && weeklyExamPassed(task, event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "practice":
                if ("practice_complete".equals(eventType) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "poem_dictation":
                if ("practice_complete".equals(eventType) && "poem_dictation".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "math_calc":
                if ("practice_complete".equals(eventType) && "math_calc".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "duration":
                if ("study_time".equals(eventType) && event.getValue() != null) {
                    task.setCurrentValue(task.getCurrentValue() + event.getValue());
                    progressed = true;
                }
                break;
            case "accuracy":
                if (event.getAccuracy() != null
                        && ("challenge_complete".equals(eventType)
                            || "practice_complete".equals(eventType)
                            || "poem_random".equals(eventType)
                            || "knowledge_random".equals(eventType))) {
                    int accValue = event.getAccuracy().setScale(0, RoundingMode.HALF_UP).intValue();
                    if (accValue > task.getCurrentValue()) {
                        task.setCurrentValue(accValue);
                        progressed = true;
                    }
                }
                break;
            case "random_module":
                if ("ai_chat".equals(eventType)
                        || "challenge_complete".equals(eventType)
                        || "practice_complete".equals(eventType)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "correct_count":
            case "question_sprint":
                if ("question_answer".equals(eventType)
                        && event.getIsCorrect() != null
                        && event.getIsCorrect() == 1) {
                    // value 为本次答对题数（前端 question_answer 事件携带），累加而非固定 +1
                    int delta = event.getValue() != null ? event.getValue() : 1;
                    task.setCurrentValue(task.getCurrentValue() + delta);
                    progressed = true;
                }
                break;
            case "special_practice": {
                String practiceType = extractTaskParam(task.getParamsJson(), "practiceType");
                boolean poemCompleted = "poem".equals(practiceType)
                    && ("poem_recite".equals(event.getRefId()) || "poem_dictation".equals(event.getRefId()));
                boolean mathCompleted = "math".equals(practiceType)
                    && "math_calc".equals(event.getRefId());
                if ("practice_complete".equals(eventType)
                        && (poemCompleted || mathCompleted)
                        && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            }
            case "practice_variety":
                if ("learning_session".equals(eventType)
                        && event.getRefId() != null
                        && !event.getRefId().isBlank()) {
                    LocalDate taskDate = task.getTaskDate() != null ? task.getTaskDate() : LocalDate.now();
                    int moduleCount = taskEventMapper.countDistinctLearningModules(task.getUserId(), taskDate);
                    if (moduleCount > task.getCurrentValue()) {
                        task.setCurrentValue(moduleCount);
                        progressed = true;
                    }
                }
                break;
            case "ai_chat":
                if ("ai_chat".equals(eventType)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "mistake_replay":
            case "wrong_question":
                if ("wrong_question_training_complete".equals(eventType)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "focus_session":
                if ("study_time".equals(eventType) && event.getValue() != null && event.getValue() > 0) {
                    int seconds = taskEventMapper.sumStudySeconds(task.getUserId(), task.getTaskDate());
                    if (seconds > task.getCurrentValue()) {
                        task.setCurrentValue(seconds);
                        progressed = true;
                    }
                }
                break;
            case "poem_recite":
                if ("practice_complete".equals(eventType) && "poem_recite".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "poem_random_recite":
                if ("poem_random".equals(eventType) && "recite".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "poem_random_dictation":
                if ("poem_random".equals(eventType) && "dictation".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "knowledge_recite":
                if ("practice_complete".equals(eventType) && "knowledge_recite".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "knowledge_dictation":
                if ("practice_complete".equals(eventType) && "knowledge_dictation".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
                    progressed = true;
                }
                break;
            case "knowledge_random_recite":
                // 科目绑定：随机模式(knowledge_random)或普通模式(practice_complete)完成，
                // 事件科目与任务绑定科目一致才算通过
                if (("knowledge_random".equals(eventType) && "recite".equals(event.getRefId())
                        || ("practice_complete".equals(eventType) && "knowledge_recite".equals(event.getRefId())))
                        && matchesTaskSubject(task, event) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "knowledge_random_dictation":
                if (("knowledge_random".equals(eventType) && "dictation".equals(event.getRefId())
                        || ("practice_complete".equals(eventType) && "knowledge_dictation".equals(event.getRefId())))
                        && matchesTaskSubject(task, event) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
        }

        if (progressed) {
            if (task.getCurrentValue() >= task.getTargetValue()) {
                // 条件抢占完成标记：仅当本次成功把 status 从非2置为2时才发奖，防止并发重复发奖
                int affected = userTaskMapper.markCompleted(task.getId());
                task.setStatus(2); // 已完成
                task.setCompletedAt(LocalDateTime.now());
                if (affected == 1) {
                    // 发放任务奖励金币
                    boolean weekly = task.getCategory() != null && task.getCategory() == 2;
                    int rewardAmount = coinSettingService.getValue(
                        weekly ? "task_weekly_reward" : "task_daily_reward",
                        weekly ? 10 : 2);
                    coinService.addCoins(task.getUserId(), rewardAmount,
                            weekly ? "task_weekly" : "task_daily",
                            task.getTaskId(),
                            "每日任务「" + task.getTaskName() + "」完成奖励");
                }
            } else if (task.getStatus() != null && task.getStatus() == 0) {
                task.setStatus(1); // 进行中
            }
        }

        return progressed;
    }

    private boolean weeklyExamPassed(UserTask task, TaskProgressEventDTO event) {
        if (event.getRefId() == null || event.getRefId().isBlank()) return false;

        ExamUserResult result = examUserResultMapper.selectOne(
            new LambdaQueryWrapper<ExamUserResult>()
                .eq(ExamUserResult::getUserId, task.getUserId())
                .eq(ExamUserResult::getResultId, event.getRefId())
        );
        if (result == null || result.getCompletedAt() == null || result.getAccuracy() == null) {
            return false;
        }

        String expectedSubject = extractSubjectId(task.getParamsJson());
        String actualSubject = resolveExamSubject(result.getPaperId());
        int threshold = coinSettingService.getValue("exam_accuracy_threshold", 60);
        return expectedSubject != null
            && expectedSubject.equals(actualSubject)
            && result.getAccuracy().compareTo(BigDecimal.valueOf(threshold)) >= 0;
    }

    private String resolveExamSubject(String paperId) {
        ExamPaper paper = examPaperMapper.selectOne(
            new LambdaQueryWrapper<ExamPaper>().eq(ExamPaper::getPaperId, paperId));
        if (paper != null) return paper.getSubjectId();
        ExamRandomPaper randomPaper = examRandomPaperMapper.selectByRandomPaperId(paperId);
        return randomPaper == null ? null : randomPaper.getSubjectId();
    }

    /**
     * 根据任务类型，从管理员配置中读取对应的正确率阈值，判断事件是否达标
     */
    private boolean isPassing(String taskType, TaskProgressEventDTO event) {
        if (event.getAccuracy() == null) return false;
        int threshold = getAccuracyThreshold(taskType);
        return event.getAccuracy().compareTo(java.math.BigDecimal.valueOf(threshold)) >= 0;
    }

    private int getAccuracyThreshold(String taskType) {
        return switch (taskType) {
            case "lesson_learning", "challenge" -> coinSettingService.getValue("challenge_accuracy_threshold", 70);
            case "poem_recite", "poem_random_recite" -> coinSettingService.getValue("poem_recite_accuracy_threshold", 60);
            case "poem_dictation", "poem_random_dictation" -> coinSettingService.getValue("poem_dictation_accuracy_threshold", 60);
            case "knowledge_recite", "knowledge_dictation", "knowledge_random_recite", "knowledge_random_dictation" -> coinSettingService.getValue("recite_accuracy_threshold", 80);
            case "math_calc" -> coinSettingService.getValue("math_calc_accuracy_threshold", 60);
            default -> coinSettingService.getValue("practice_accuracy_threshold", 60);
        };
    }

    private boolean isUnlockTask(String taskType) {
        return "knowledge_recite".equals(taskType)
            || "knowledge_dictation".equals(taskType)
            || "poem_recite".equals(taskType)
            || "poem_dictation".equals(taskType);
    }

    private boolean isRandomTask(String taskType) {
        return "random_module".equals(taskType)
            || "poem_random_recite".equals(taskType)
            || "poem_random_dictation".equals(taskType)
            || "knowledge_random_recite".equals(taskType)
            || "knowledge_random_dictation".equals(taskType);
    }

    private boolean canUseRandomFeature(Integer userId, String taskType) {
        // 管理员始终可用
        var user = userMapper.selectById(userId);
        if (user != null && "admin".equals(user.getRole())) return true;

        return switch (taskType) {
            case "poem_random_recite" -> poemProgressMapper.countPassedByUserAndType(userId, "recite") >= 10;
            case "poem_random_dictation" -> poemProgressMapper.countPassedByUserAndType(userId, "dictation") >= 10;
            case "knowledge_random_recite", "knowledge_random_dictation" -> knowledgeReciteRecordMapper.countPassedByUser(userId) >= 10;
            default -> hasAnyLearningActivity(userId); // random_module 需有学习行为
        };
    }

    /** 用户是否有过任意学习行为（闯关/练习/AI对话），用于 random_module 解锁门槛 */
    private boolean hasAnyLearningActivity(Integer userId) {
        try {
            return taskEventMapper.countLearningActivities(userId) > 0;
        } catch (Exception e) {
            log.warn("检查用户学习行为失败: {}", e.getMessage());
            return false;
        }
    }

    private boolean hasKnowledgePractice(Integer userId) {
        try {
            int count = knowledgeReciteRecordMapper.countDistinctByUser(userId);
            return count > 0;
        } catch (Exception e) {
            log.warn("检查知识点练习记录失败: {}", e.getMessage());
            return false;
        }
    }

    private boolean isAllPoemsUnlocked(Integer userId, String taskType) {
        try {
            Long totalPoems = poemMapper.selectCount(null);
            if (totalPoems == null || totalPoems == 0) return false;
            // 后端暂无用户古诗进度表，无法精确判断是否全部解锁，暂不跳过
            return false;
        } catch (Exception e) {
            log.warn("检查古诗解锁状态失败: {}", e.getMessage());
            return false;
        }
    }

    private boolean isAllChallengesUnlocked(Integer userId) {
        try {
            Long totalLessons = lessonMapper.selectCount(null);
            if (totalLessons == null || totalLessons == 0) return false;
            int completed = userLessonCompletionMapper.countDistinctByUser(userId);
            return completed >= totalLessons;
        } catch (Exception e) {
            log.warn("检查闯关解锁状态失败: {}", e.getMessage());
            return false;
        }
    }

    private boolean isAllKnowledgeUnlocked(Integer userId) {
        try {
            Long totalPoints = knowledgePointMapper.selectCount(null);
            if (totalPoints == null || totalPoints == 0) return false;
            int completed = knowledgeReciteRecordMapper.countDistinctByUser(userId);
            return completed >= totalPoints;
        } catch (Exception e) {
            log.warn("检查知识点解锁状态失败: {}", e.getMessage());
            return false;
        }
    }

    // ============================================================
    // 管理员测试工具
    // ============================================================

    @Override
    @Transactional
    public Map<String, Object> refreshTodayTasks(Integer userId) {
        userTaskMapper.lockUserTasks(userId);
        LocalDate today = LocalDate.now();
        log.info("管理员刷新用户 {} 的今日任务", userId);

        // 删除当天所有每日任务
        userTaskMapper.delete(new LambdaQueryWrapper<UserTask>()
            .eq(UserTask::getUserId, userId)
            .eq(UserTask::getTaskDate, today)
            .eq(UserTask::getCategory, 1));

        // 删除当天截图打卡记录（方便重新测试打卡流程）
        dailyCheckinMapper.delete(new LambdaQueryWrapper<DailyCheckin>()
            .eq(DailyCheckin::getUserId, userId)
            .eq(DailyCheckin::getCheckinDate, today));

        // 删除当天任务通知记录（防止重复发送限制干扰测试）
        taskNotificationMapper.delete(new LambdaQueryWrapper<TaskNotification>()
            .eq(TaskNotification::getUserId, userId)
            .eq(TaskNotification::getNotificationDate, today));

        // 递增刷新代数：改变随机种子，避免删除后按同一天稳定种子重新生成一模一样的任务
        REFRESH_EPOCHS.computeIfAbsent(userId, k -> new AtomicInteger()).incrementAndGet();

        // 重新生成并返回
        return getTodayTasks(userId);
    }

    @Override
    @Transactional
    public Map<String, Object> swapTask(Integer userId, String taskId) {
        userTaskMapper.lockUserTasks(userId);
        LocalDate today = LocalDate.now();
        log.info("管理员更换用户 {} 的任务 {}", userId, taskId);

        // 查找旧任务
        UserTask oldTask = userTaskMapper.selectOne(
            new LambdaQueryWrapper<UserTask>()
                .eq(UserTask::getTaskId, taskId)
                .eq(UserTask::getUserId, userId)
        );
        if (oldTask == null) {
            log.warn("任务 {} 不存在，跳过更换", taskId);
            return getTodayTasks(userId);
        }

        String oldType = oldTask.getTaskType();

        if (oldTask.getCategory() != 1 || oldTask.getTaskSlot() == null) {
            return getTodayTasks(userId);
        }

        List<String> existingTypes = userTaskMapper.selectCurrentDailyTasks(userId, today)
            .stream()
            .filter(task -> oldTask.getTaskSlot().equals(task.getTaskSlot()))
            .map(UserTask::getTaskType)
            .toList();
        List<TaskDefinition> pool = taskDefinitionMapper.selectByCategory(1).stream()
            .filter(def -> def.getIsActive() != null && def.getIsActive() == 1)
            .filter(def -> oldTask.getTaskSlot().equals(def.getTaskSlot()))
            .filter(def -> isDailyDefinitionAvailable(userId, def))
            .toList();

        // 找不同类型的新任务
        TaskDefinition newDef = pool.stream()
            .filter(d -> !d.getTaskType().equals(oldType))
            .filter(d -> !existingTypes.contains(d.getTaskType()))
            .filter(d -> d.getIsActive() != null && d.getIsActive() == 1)
            .findFirst()
            .orElse(null);

        if (newDef == null) {
            log.warn("没有可用的替代任务类型，跳过更换");
            return getTodayTasks(userId);
        }

        // 确认有替代品后才删除旧任务
        userTaskMapper.deleteById(oldTask.getId());

        UserTask newTask = createDailyTask(userId, newDef, today, true);

        userTaskMapper.insert(newTask);
        log.info("任务更换成功: {} -> {}", oldType, newDef.getTaskType());

        return getTodayTasks(userId);
    }
}
