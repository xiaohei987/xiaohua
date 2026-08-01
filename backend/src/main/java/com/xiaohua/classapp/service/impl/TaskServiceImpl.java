package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.dto.TaskProgressEventDTO;
import com.xiaohua.classapp.entity.DailyCheckin;
import com.xiaohua.classapp.entity.TaskDefinition;
import com.xiaohua.classapp.entity.TaskEvent;
import com.xiaohua.classapp.entity.TaskNotification;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserTask;
import com.xiaohua.classapp.mapper.DailyCheckinMapper;
import com.xiaohua.classapp.mapper.ExamUserResultMapper;
import com.xiaohua.classapp.mapper.KnowledgePointMapper;
import com.xiaohua.classapp.mapper.KnowledgeReciteRecordMapper;
import com.xiaohua.classapp.mapper.LessonMapper;
import com.xiaohua.classapp.mapper.PoemMapper;
import com.xiaohua.classapp.mapper.PoemProgressMapper;
import com.xiaohua.classapp.mapper.TaskDefinitionMapper;
import com.xiaohua.classapp.mapper.TaskEventMapper;
import com.xiaohua.classapp.mapper.TaskNotificationMapper;
import com.xiaohua.classapp.mapper.UserLessonCompletionMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserTaskMapper;
import com.xiaohua.classapp.mapper.WrongQuestionMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.TaskService;
import com.xiaohua.classapp.service.WeComAppService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Slf4j
@Service
@RequiredArgsConstructor
public class TaskServiceImpl implements TaskService {

    private final TaskDefinitionMapper taskDefinitionMapper;
    private final UserTaskMapper userTaskMapper;
    private final TaskEventMapper taskEventMapper;
    private final ExamUserResultMapper examUserResultMapper;
    private final WrongQuestionMapper wrongQuestionMapper;
    private final UserLessonCompletionMapper userLessonCompletionMapper;
    private final LessonMapper lessonMapper;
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
    private final ObjectMapper objectMapper;

    /** 每用户任务生成锁，避免并发请求重复生成任务（单实例方案；多实例需改 Redis 锁） */
    private static final ConcurrentHashMap<Integer, Object> USER_LOCKS = new ConcurrentHashMap<>();

    private Object userLock(Integer userId) {
        return USER_LOCKS.computeIfAbsent(userId, k -> new Object());
    }

    /** 可配置的截图打卡类型 */
    private static final java.util.Set<String> CHECKIN_TYPES = java.util.Set.of("duolingo", "beiwords");

    /** 知识点背诵/默写任务做科目均衡的科目集 */
    private static final List<String> KNOWLEDGE_SUBJECTS = List.of("history", "geography", "biology", "politics");

    @Override
    @Transactional
    public Map<String, Object> getTodayTasks(Integer userId) {
        LocalDate today = LocalDate.now();
        LocalDate weekStart = today.with(DayOfWeek.MONDAY);
        log.info("getTodayTasks userId={}, today={}", userId, today);

        try {
            // 任务生成加 per-userId 锁，避免并发请求重复生成任务
            synchronized (userLock(userId)) {
                // 1. 确保每日任务已生成
                ensureDailyTasks(userId, today);
                // 2. 确保每周任务已生成
                ensureWeeklyTask(userId, weekStart);
            }
        } catch (Exception e) {
            log.error("任务生成失败", e);
        } finally {
            // 清理锁对象，防止 USER_LOCKS 内存泄漏
            USER_LOCKS.remove(userId);
        }

        // 3. 查询任务
        List<UserTask> dailyTasks = userTaskMapper.selectByUserAndDate(userId, today, 1);
        List<UserTask> weeklyTasks = userTaskMapper.selectByUserAndWeek(userId, weekStart, 2);
        log.info("getTodayTasks result: daily={}, weekly={}", dailyTasks.size(), weeklyTasks.size());

        // 4. 构建限时任务占位
        List<Map<String, Object>> limitedTasks = new ArrayList<>();
        limitedTasks.add(Map.of(
            "taskId", "limited-1",
            "taskType", "limited",
            "taskName", "限时挑战",
            "description", "即将开放，敬请期待~",
            "category", 3,
            "currentValue", 0,
            "targetValue", 1,
            "status", 0
        ));

        // 5. 计算完成进度
        int dailyCompleted = (int) dailyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();
        int weeklyCompleted = (int) weeklyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();

        int dailyReward = coinSettingService.getValue("task_daily_reward", 4);
        int weeklyReward = coinSettingService.getValue("task_weekly_reward", 10);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("daily", dailyTasks.stream().map(t -> taskToMap(t, dailyReward)).toList());
        result.put("weekly", weeklyTasks.stream().map(t -> taskToMap(t, weeklyReward)).toList());
        result.put("limited", limitedTasks);
        result.put("dailyProgress", Map.of("completed", dailyCompleted, "total", dailyTasks.size()));
        result.put("weeklyProgress", Map.of("completed", weeklyCompleted, "total", weeklyTasks.size()));
        result.put("lastRefresh", LocalDateTime.now().toString());

        return result;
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
        m.put("paramsJson", t.getParamsJson());
        m.put("currentValue", t.getCurrentValue());
        m.put("targetValue", t.getTargetValue());
        m.put("status", t.getStatus());
        m.put("taskDate", t.getTaskDate());
        m.put("taskWeekStart", t.getTaskWeekStart());
        m.put("completedAt", t.getCompletedAt());
        m.put("rewardCoins", rewardCoins);
        return m;
    }

    /**
     * 根据任务类型设置 targetValue、description 和 paramsJson。
     * 与 createDailyTask 逻辑一致，供 swapTask 等场景复用。
     */
    private void applyTaskDefaults(UserTask task, TaskDefinition def, Integer userId, LocalDate date) {
        Random random = new Random(date.toEpochDay() + userId + def.getTaskType().hashCode());

        switch (def.getTaskType()) {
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
        if (paramsJson == null || paramsJson.isBlank()) return null;
        try {
            Map<String, Object> params = objectMapper.readValue(paramsJson, new TypeReference<Map<String, Object>>() {});
            Object v = params.get("subjectId");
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

    @Override
    @Transactional
    public void handleProgressEvent(Integer userId, TaskProgressEventDTO event) {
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

        // 2. 更新相关任务进度（同时查询日任务和周任务）
        LocalDate weekStart = today.with(DayOfWeek.MONDAY);
        List<UserTask> activeTasks = userTaskMapper.selectActiveTasks(userId, today, weekStart);
        for (UserTask task : activeTasks) {
            boolean progressed = updateTaskProgress(task, event);
            if (progressed) {
                userTaskMapper.updateById(task);
            }
        }

        // 3. 检查是否全部完成，是则推送通知
        checkAndNotifyCompletion(userId, today, weekStart);
    }

    /**
     * 检查用户当天是否全部完成任务（只检查实际拥有的任务类型），
     * 全部完成则推送 🎉 通知到配置账号。
     */
    private void checkAndNotifyCompletion(Integer userId, LocalDate today, LocalDate weekStart) {
        try {
            // 查询当天所有每日任务
            List<UserTask> dailyTasks = userTaskMapper.selectByUserAndDate(userId, today, 1);
            // 查询当周所有每周任务
            List<UserTask> weeklyTasks = userTaskMapper.selectByUserAndWeek(userId, weekStart, 2);

            // 检查每日任务是否全部完成（有每日任务时必须全部完成）
            boolean dailyDone = dailyTasks.isEmpty() || dailyTasks.stream().allMatch(t -> t.getStatus() != null && t.getStatus() == 2);
            if (!dailyDone) return;

            // 检查每周任务是否全部完成（有每周任务时必须全部完成）
            boolean weeklyDone = weeklyTasks.isEmpty() || weeklyTasks.stream().allMatch(t -> t.getStatus() != null && t.getStatus() == 2);
            if (!weeklyDone) return;

            // 检查截图打卡：用户用过的打卡类型必须完成，没用过的不强制
            for (String type : CHECKIN_TYPES) {
                // 先查今天是否已打卡
                long todayCount = dailyCheckinMapper.selectCount(
                    new LambdaQueryWrapper<DailyCheckin>()
                        .eq(DailyCheckin::getUserId, userId)
                        .eq(DailyCheckin::getCheckinDate, today)
                        .eq(DailyCheckin::getCheckinType, type)
                );
                if (todayCount > 0) continue; // 已完成
                // 查用户历史上是否用过此打卡类型
                long totalCount = dailyCheckinMapper.selectCount(
                    new LambdaQueryWrapper<DailyCheckin>()
                        .eq(DailyCheckin::getUserId, userId)
                        .eq(DailyCheckin::getCheckinType, type)
                );
                if (totalCount > 0) return; // 用过的类型今天还没打 → 不通知
                // totalCount == 0: 从未用过此类型 → 跳过不要求
            }

            // 防止重复发送
            if (taskNotificationMapper.exists(userId, "completion", today)) {
                log.debug("用户 {} 今日已完成通知已发送过，跳过", userId);
                return;
            }

            // 获取用户名
            User user = userMapper.selectById(userId);
            String userName = (user != null && user.getRealName() != null) ? user.getRealName() : ("用户" + userId);

            // 组装通知文案（动态：只显示实际存在的分类）
            StringBuilder sb = new StringBuilder();
            sb.append("🎉 ").append(userName).append(" 同学已完成了今天的全部任务！\n");
            sb.append("📅 日期：").append(today).append("\n");
            if (!dailyTasks.isEmpty()) {
                long done = dailyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();
                sb.append("✅ 每日任务：").append(done).append("/").append(dailyTasks.size()).append("\n");
            }
            if (!weeklyTasks.isEmpty()) {
                long done = weeklyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();
                sb.append("✅ 每周任务：").append(done).append("/").append(weeklyTasks.size()).append("\n");
            }
            if (!CHECKIN_TYPES.isEmpty()) {
                sb.append("✅ 截图打卡：全部完成\n");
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

    // ============================================================
    // 每日任务生成
    // ============================================================

    private void ensureDailyTasks(Integer userId, LocalDate date) {
        int count = userTaskMapper.countByUserAndDate(userId, date, 1);
        log.info("ensureDailyTasks userId={}, date={}, existingCount={}", userId, date, count);
        if (count > 0) return;

        List<TaskDefinition> pool = taskDefinitionMapper.selectByCategory(1);
        log.info("ensureDailyTasks taskDefinition pool size={}", pool.size());
        if (pool.isEmpty()) return;

        // 查询昨天的任务类型，尽量不与昨天重复
        List<String> yesterdayTypes = userTaskMapper.selectByUserAndDate(userId, date.minusDays(1), 1)
                .stream().map(UserTask::getTaskType).toList();
        log.info("ensureDailyTasks yesterdayTypes={}", yesterdayTypes);

        // 使用日期+用户ID作为种子，保证同用户同一天任务固定确定（不同天才变化）
        Random random = new Random(date.toEpochDay() + userId);
        Collections.shuffle(pool, random);

        Set<String> selectedTypes = new HashSet<>();
        List<TaskDefinition> selected = new ArrayList<>();

        // 第一轮：优先选昨天没做过的
        for (TaskDefinition def : pool) {
            if (selected.size() >= 3) break;
            if (selectedTypes.contains(def.getTaskType())) continue;
            if (yesterdayTypes.contains(def.getTaskType())) continue;
            if ("wrong_question".equals(def.getTaskType())) {
                int wrongCount = wrongQuestionMapper.countByUserId(userId);
                if (wrongCount == 0) continue;
            }
            if ("challenge".equals(def.getTaskType()) && isAllChallengesUnlocked(userId)) continue;
            if (isUnlockTask(def.getTaskType())) {
                if ("knowledge_recite".equals(def.getTaskType()) || "knowledge_dictation".equals(def.getTaskType())) {
                    if (isAllKnowledgeUnlocked(userId)) continue;
                } else {
                    if (isAllPoemsUnlocked(userId, def.getTaskType())) continue;
                }
            }
            if (isRandomTask(def.getTaskType()) && !canUseRandomFeature(userId, def.getTaskType())) continue;
            selected.add(def);
            selectedTypes.add(def.getTaskType());
        }

        // 第二轮：如果不够3个，从剩下的补
        for (TaskDefinition def : pool) {
            if (selected.size() >= 3) break;
            if (selectedTypes.contains(def.getTaskType())) continue;
            if ("wrong_question".equals(def.getTaskType())) {
                int wrongCount = wrongQuestionMapper.countByUserId(userId);
                if (wrongCount == 0) continue;
            }
            if ("challenge".equals(def.getTaskType()) && isAllChallengesUnlocked(userId)) continue;
            if (isUnlockTask(def.getTaskType())) {
                if ("knowledge_recite".equals(def.getTaskType()) || "knowledge_dictation".equals(def.getTaskType())) {
                    if (isAllKnowledgeUnlocked(userId)) continue;
                } else {
                    if (isAllPoemsUnlocked(userId, def.getTaskType())) continue;
                }
            }
            if (isRandomTask(def.getTaskType()) && !canUseRandomFeature(userId, def.getTaskType())) continue;
            selected.add(def);
            selectedTypes.add(def.getTaskType());
        }

        log.info("ensureDailyTasks selected types={}", selectedTypes);

        for (TaskDefinition def : selected) {
            UserTask task = createDailyTask(userId, def, date);
            userTaskMapper.insert(task);
        }
    }

    private UserTask createDailyTask(Integer userId, TaskDefinition def, LocalDate date) {
        UserTask task = new UserTask();
        task.setTaskId("ut-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        task.setUserId(userId);
        task.setTaskType(def.getTaskType());
        task.setTaskName(def.getTaskName());
        task.setCategory(1);
        task.setTaskDate(date);
        task.setStatus(0);
        task.setCurrentValue(0);

        Random random = new Random(date.toEpochDay() + userId + def.getTaskType().hashCode());

        switch (def.getTaskType()) {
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
            case "knowledge_recite":
            case "knowledge_dictation": {
                // 按各科目解锁进度软性均衡选科；四科全解锁满则回退均匀随机
                String subjectId = pickBalancedKnowledgeSubject(userId, random);
                if (subjectId == null) {
                    subjectId = KNOWLEDGE_SUBJECTS.get(random.nextInt(KNOWLEDGE_SUBJECTS.size()));
                }
                task.setTargetValue(1);
                task.setDescription(def.getDescription().replace("{subject}", getSubjectName(subjectId)));
                task.setParamsJson("{\"subjectId\":\"" + subjectId + "\"}");
                break;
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
                    List<String> knowledgeSubjects = Arrays.asList("历史", "地理", "生物", "政治");
                    task.setDescription(def.getDescription().replace("{subject}", knowledgeSubjects.get(random.nextInt(knowledgeSubjects.size()))));
                }
                break;
            }
            case "poem_random_recite":
            case "poem_random_dictation": {
                List<String> poemSubjects = Arrays.asList("语文", "历史", "地理");
                task.setTargetValue(1);
                task.setDescription(def.getDescription().replace("{subject}", poemSubjects.get(random.nextInt(poemSubjects.size()))));
                break;
            }
            default:
                task.setTargetValue(1);
                task.setDescription(def.getDescription());
        }

        return task;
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

    // ============================================================
    // 每周任务生成
    // ============================================================

    private void ensureWeeklyTask(Integer userId, LocalDate weekStart) {
        int count = userTaskMapper.countByUserAndWeek(userId, weekStart, 2);
        if (count > 0) return;

        String subjectId = null;

        // 周任务解锁口径（满足任一即可）：① 通关某科目某年级某学期的所有闯关关卡；② 完成过该科目考试试炼。
        // 历史背景：原仅认 ②，但用户主要靠闯关学习、极少做考试试炼，导致大量活跃闯关用户拿不到周任务，故新增 ①。
        List<String> unlockedSubjects = new ArrayList<>();
        List<String> completedSubjects = userLessonCompletionMapper.selectCompletedSubjectsByUserId(userId);
        if (completedSubjects != null) unlockedSubjects.addAll(completedSubjects);
        List<String> examSubjects = examUserResultMapper.selectSubjectsByUserId(userId);
        if (examSubjects != null) unlockedSubjects.addAll(examSubjects);
        unlockedSubjects = new ArrayList<>(new LinkedHashSet<>(unlockedSubjects));
        log.info("ensureWeeklyTask userId={}, unlockedSubjects={}", userId, unlockedSubjects);
        if (!unlockedSubjects.isEmpty()) {
            Random random = new Random(weekStart.toEpochDay() + userId);
            Collections.shuffle(unlockedSubjects, random);
            subjectId = unlockedSubjects.get(0);
        } else {
            // 管理员默认解锁全部，给一个默认科目
            var user = userMapper.selectById(userId);
            if (user != null && "admin".equals(user.getRole())) {
                subjectId = "chinese";
                log.info("ensureWeeklyTask userId={} 管理员，使用默认科目语文", userId);
            }
        }

        if (subjectId == null) {
            log.info("ensureWeeklyTask userId={} 未解锁任何考试科目，跳过生成", userId);
            return;
        }

        UserTask task = new UserTask();
        task.setTaskId("ut-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        task.setUserId(userId);
        task.setTaskType("weekly_exam");
        task.setTaskName("每周试炼");
        task.setCategory(2);
        task.setTaskWeekStart(weekStart);
        task.setTaskDate(weekStart);
        task.setStatus(0);
        task.setCurrentValue(0);
        task.setTargetValue(1);
        task.setDescription("完成一次" + getSubjectName(subjectId) + "考试试炼");
        task.setParamsJson("{\"subjectId\":\"" + subjectId + "\"}");

        userTaskMapper.insert(task);
    }

    private String getSubjectName(String subjectId) {
        return switch (subjectId) {
            case "chinese" -> "语文";
            case "math" -> "数学";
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
            case "challenge":
                if ("challenge_complete".equals(eventType) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(task.getCurrentValue() + 1);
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
                if ("question_answer".equals(eventType)
                        && event.getIsCorrect() != null
                        && event.getIsCorrect() == 1) {
                    // value 为本次答对题数（前端 question_answer 事件携带），累加而非固定 +1
                    int delta = event.getValue() != null ? event.getValue() : 1;
                    task.setCurrentValue(task.getCurrentValue() + delta);
                    progressed = true;
                }
                break;
            case "ai_chat":
                if ("ai_chat".equals(eventType)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "wrong_question":
                if ("wrong_question_training_complete".equals(eventType)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "weekly_exam":
                if ("exam_complete".equals(eventType)) {
                    // 任务指定了科目时，必须与本次考试科目一致才算完成
                    String taskSubject = extractSubjectId(task.getParamsJson());
                    if (taskSubject == null || taskSubject.equals(event.getSubjectId())) {
                        task.setCurrentValue(1);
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
                    int rewardAmount = task.getCategory() == 2
                            ? coinSettingService.getValue("task_weekly_reward", 10)
                            : coinSettingService.getValue("task_daily_reward", 4);
                    String taskCategoryName = task.getCategory() == 2 ? "每周任务" : "每日任务";
                    coinService.addCoins(task.getUserId(), rewardAmount,
                            task.getCategory() == 2 ? "task_weekly" : "task_daily",
                            task.getTaskId(),
                            taskCategoryName + "「" + task.getTaskName() + "」完成奖励");
                }
            } else if (task.getStatus() != null && task.getStatus() == 0) {
                task.setStatus(1); // 进行中
            }
        }

        return progressed;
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
        LocalDate today = LocalDate.now();
        LocalDate weekStart = today.with(DayOfWeek.MONDAY);
        log.info("管理员刷新用户 {} 的今日任务", userId);

        // 删除当天所有每日任务
        userTaskMapper.delete(new LambdaQueryWrapper<UserTask>()
            .eq(UserTask::getUserId, userId)
            .eq(UserTask::getTaskDate, today)
            .eq(UserTask::getCategory, 1));

        // 删除当周所有每周任务
        userTaskMapper.delete(new LambdaQueryWrapper<UserTask>()
            .eq(UserTask::getUserId, userId)
            .eq(UserTask::getTaskWeekStart, weekStart)
            .eq(UserTask::getCategory, 2));

        // 删除当天截图打卡记录（方便重新测试打卡流程）
        dailyCheckinMapper.delete(new LambdaQueryWrapper<DailyCheckin>()
            .eq(DailyCheckin::getUserId, userId)
            .eq(DailyCheckin::getCheckinDate, today));

        // 删除当天任务通知记录（防止重复发送限制干扰测试）
        taskNotificationMapper.delete(new LambdaQueryWrapper<TaskNotification>()
            .eq(TaskNotification::getUserId, userId)
            .eq(TaskNotification::getNotificationDate, today));

        // 重新生成并返回
        return getTodayTasks(userId);
    }

    @Override
    @Transactional
    public Map<String, Object> swapTask(Integer userId, String taskId) {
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

        // 从任务池中选一个不同类型的新任务（先找替代再删旧任务，避免无替代时数据丢失）
        List<TaskDefinition> pool = taskDefinitionMapper.selectByCategory(oldTask.getCategory());

        // 获取用户现有的任务类型，排除旧类型
        final List<String> existingTypes;
        if (oldTask.getCategory() == 2) {
            existingTypes = userTaskMapper.selectByUserAndWeek(userId, today.with(DayOfWeek.MONDAY), 2)
                .stream().map(UserTask::getTaskType).toList();
        } else {
            existingTypes = userTaskMapper.selectByUserAndDate(userId, today, 1)
                .stream().map(UserTask::getTaskType).toList();
        }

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

        // 创建新任务（使用共享的 applyTaskDefaults 确保 targetValue/paramsJson 正确）
        UserTask newTask = new UserTask();
        newTask.setTaskId("ut-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        newTask.setUserId(userId);
        newTask.setTaskType(newDef.getTaskType());
        newTask.setTaskName(newDef.getTaskName());
        newTask.setCategory(oldTask.getCategory());
        newTask.setTaskDate(oldTask.getCategory() == 1 ? today : today.with(DayOfWeek.MONDAY));
        newTask.setTaskWeekStart(oldTask.getCategory() == 2 ? today.with(DayOfWeek.MONDAY) : null);
        newTask.setStatus(0);
        newTask.setCurrentValue(0);
        newTask.setCreatedAt(LocalDateTime.now());

        applyTaskDefaults(newTask, newDef, userId, today);

        userTaskMapper.insert(newTask);
        log.info("任务更换成功: {} -> {}", oldType, newDef.getTaskType());

        return getTodayTasks(userId);
    }
}
