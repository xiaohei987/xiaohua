package com.xiaohua.classapp.config;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.entity.TaskDefinition;
import com.xiaohua.classapp.mapper.TaskDefinitionMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 启动时自动初始化任务定义表。
 * 如果 task_definitions 表为空，则插入默认任务类型。
 * 所有环境均生效，且幂等（重复启动不会重复插入）。
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class TaskDefinitionInitializer implements CommandLineRunner {

    private final TaskDefinitionMapper taskDefinitionMapper;

    @Override
    public void run(String... args) {
        try {
            List<TaskDefinition> defs = List.of(
                    build("challenge", "闯关解锁", "解锁一个{subject}课文闯关", "school", 1, 1),
                    build("practice", "针对练习", "完成一次古诗默写或数学计算练习", "fact_check", 1, 2),
                    build("poem_dictation", "古诗默写", "解锁一首古诗默写", "menu_book", 1, 3),
                    build("math_calc", "数学计算", "完成一次数学计算练习", "calculate", 1, 4),
                    build("duration", "累计学习", "累计学习达到{target}分钟", "timer", 1, 5),
                    build("accuracy", "正确率达标", "学习闯关或针对练习正确率达到{target}%", "emoji_events", 1, 6),
                    build("random_module", "随机模块", "完成学习闯关、针对练习或AI老师中的任意一个模块", "shuffle", 1, 7),
                    build("correct_count", "累计答题", "当天累计答对{target}道题目", "check_circle", 1, 8),
                    build("ai_chat", "AI老师提问", "向AI老师提问1次", "smart_toy", 1, 9),
                    build("poem_recite", "古诗背诵", "解锁一首古诗背诵", "record_voice_over", 1, 10),
                    build("poem_random_recite", "随机古诗背诵", "使用随机古诗背诵功能", "casino", 1, 11),
                    build("poem_random_dictation", "随机古诗默写", "使用随机古诗默写功能", "casino", 1, 12),
                    build("knowledge_recite", "知识点背诵", "解锁一个{subject}知识点背诵", "psychology", 1, 13),
                    build("knowledge_dictation", "知识点默写", "解锁一个{subject}知识点默写", "edit_note", 1, 14),
                    build("knowledge_random_recite", "随机知识点背诵", "使用{subject}随机知识点背诵", "casino", 1, 15),
                    build("knowledge_random_dictation", "随机知识点默写", "使用{subject}随机知识点默写", "casino", 1, 16),
                    build("weekly_exam", "每周试炼", "完成一次{subject}考试试炼", "assignment", 2, 1)
            );

            // 查询已存在的 task_type，只插入缺失的
            List<TaskDefinition> existing = taskDefinitionMapper.selectList(null);
            Set<String> existingTypes = existing.stream()
                    .map(TaskDefinition::getTaskType)
                    .collect(Collectors.toSet());

            int inserted = 0;
            for (TaskDefinition def : defs) {
                if (!existingTypes.contains(def.getTaskType())) {
                    taskDefinitionMapper.insert(def);
                    inserted++;
                }
            }

            if (inserted > 0) {
                log.info("已补充初始化 {} 条任务定义（原有 {} 条）", inserted, existing.size());
            } else {
                log.info("task_definitions 表已完整，共 {} 条记录，无需补充", existing.size());
            }
        } catch (Exception e) {
            log.warn("任务定义表初始化失败（可能表尚未创建）：{}", e.getMessage());
        }
    }

    private static TaskDefinition build(String taskType, String taskName, String description,
                                        String icon, int category, int sortOrder) {
        TaskDefinition def = new TaskDefinition();
        def.setTaskType(taskType);
        def.setTaskName(taskName);
        def.setDescription(description);
        def.setIcon(icon);
        def.setCategory(category);
        def.setSortOrder(sortOrder);
        def.setIsActive(1);
        return def;
    }
}
