package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.dto.TaskProgressEventDTO;
import com.xiaohua.classapp.entity.TaskDefinition;
import com.xiaohua.classapp.entity.TaskEvent;
import com.xiaohua.classapp.entity.UserTask;
import com.xiaohua.classapp.mapper.ExamUserResultMapper;
import com.xiaohua.classapp.mapper.KnowledgePointMapper;
import com.xiaohua.classapp.mapper.KnowledgeReciteRecordMapper;
import com.xiaohua.classapp.mapper.LessonMapper;
import com.xiaohua.classapp.mapper.PoemMapper;
import com.xiaohua.classapp.mapper.TaskDefinitionMapper;
import com.xiaohua.classapp.mapper.TaskEventMapper;
import com.xiaohua.classapp.mapper.UserLessonCompletionMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserTaskMapper;
import com.xiaohua.classapp.mapper.WrongQuestionMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.TaskService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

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

    @Override
    @Transactional
    public Map<String, Object> getTodayTasks(Integer userId) {
        LocalDate today = LocalDate.now();
        LocalDate weekStart = today.with(DayOfWeek.MONDAY);
        log.info("getTodayTasks userId={}, today={}", userId, today);

        try {
            // 1. 确保每日任务已生成
            ensureDailyTasks(userId, today);
            // 2. 确保每周任务已生成
            ensureWeeklyTask(userId, weekStart);
        } catch (Exception e) {
            log.error("任务生成失败", e);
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

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("daily", dailyTasks);
        result.put("weekly", weeklyTasks);
        result.put("limited", limitedTasks);
        result.put("dailyProgress", Map.of("completed", dailyCompleted, "total", dailyTasks.size()));
        result.put("weeklyProgress", Map.of("completed", weeklyCompleted, "total", weeklyTasks.size()));
        result.put("lastRefresh", LocalDateTime.now().toString());

        return result;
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

        // 使用日期+用户ID作为种子，保证同用户同一天任务固定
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
            case "knowledge_dictation":
            case "knowledge_random_recite":
            case "knowledge_random_dictation":
                List<String> knowledgeSubjects = Arrays.asList("历史", "地理", "生物", "政治");
                String kSubject = knowledgeSubjects.get(random.nextInt(knowledgeSubjects.size()));
                task.setTargetValue(1);
                task.setDescription(def.getDescription().replace("{subject}", kSubject));
                break;
            default:
                task.setTargetValue(1);
                task.setDescription(def.getDescription());
        }

        return task;
    }

    // ============================================================
    // 每周任务生成
    // ============================================================

    private void ensureWeeklyTask(Integer userId, LocalDate weekStart) {
        int count = userTaskMapper.countByUserAndWeek(userId, weekStart, 2);
        if (count > 0) return;

        String subjectId = null;

        // 查询用户已解锁的考试科目（完成过考试的科目）
        List<String> unlockedSubjects = examUserResultMapper.selectSubjectsByUserId(userId);
        log.info("ensureWeeklyTask userId={}, unlockedSubjects={}", userId, unlockedSubjects);
        if (unlockedSubjects != null && !unlockedSubjects.isEmpty()) {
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
                    int accValue = event.getAccuracy().intValue();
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
                    task.setCurrentValue(task.getCurrentValue() + 1);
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
                    task.setCurrentValue(1);
                    progressed = true;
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
                if ("knowledge_random".equals(eventType) && "recite".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
            case "knowledge_random_dictation":
                if ("knowledge_random".equals(eventType) && "dictation".equals(event.getRefId()) && isPassing(task.getTaskType(), event)) {
                    task.setCurrentValue(1);
                    progressed = true;
                }
                break;
        }

        if (progressed) {
            if (task.getCurrentValue() >= task.getTargetValue()) {
                task.setStatus(2); // 已完成
                task.setCompletedAt(LocalDateTime.now());
                // 发放任务奖励金币
                int rewardAmount = task.getCategory() == 2
                        ? coinSettingService.getValue("task_weekly_reward", 10)
                        : coinSettingService.getValue("task_daily_reward", 4);
                String taskCategoryName = task.getCategory() == 2 ? "每周任务" : "每日任务";
                coinService.addCoins(task.getUserId(), rewardAmount,
                        task.getCategory() == 2 ? "task_weekly" : "task_daily",
                        task.getTaskId(),
                        taskCategoryName + "「" + task.getTaskName() + "」完成奖励");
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
            case "poem_random_recite" -> hasPoemPractice(userId, "poem_recite");
            case "poem_random_dictation" -> hasPoemPractice(userId, "poem_dictation");
            case "knowledge_random_recite", "knowledge_random_dictation" -> hasKnowledgePractice(userId);
            default -> true; // random_module 始终可用
        };
    }

    private boolean hasPoemPractice(Integer userId, String refId) {
        try {
            Long count = taskEventMapper.selectCount(
                new LambdaQueryWrapper<TaskEvent>()
                    .eq(TaskEvent::getUserId, userId)
                    .eq(TaskEvent::getEventType, "practice_complete")
                    .eq(TaskEvent::getRefId, refId)
            );
            return count != null && count > 0;
        } catch (Exception e) {
            log.warn("检查古诗练习记录失败: {}", e.getMessage());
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
}
