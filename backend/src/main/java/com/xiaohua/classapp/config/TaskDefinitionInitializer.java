package com.xiaohua.classapp.config;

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
 * 启动时同步每日任务三槽位定义。
 * 旧任务定义保留用于历史记录，但统一停用，不再参与新任务生成。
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
                    buildWeekly("weekly_exam", "\u6bcf\u5468\u8bd5\u70bc", "\u5b8c\u6210\u4e00\u6b21{subject}\u79d1\u76ee\u8bd5\u9a8c", "emoji_events", 1),
                    build("lesson_learning", "今日课程", "完成一次{subject}学习闯关", "auto_stories", "mainline", 1),
                    build("special_practice", "今日专项", "完成一次指定专项练习", "auto_awesome", "practice", 1),
                    build("mistake_replay", "错题回炉", "完成一次错题训练", "restart_alt", "review", 1),
                    build("focus_session", "专注时段", "累计专注学习达到15分钟", "timer", "review", 2)
            );

            // 查询已存在的定义，按 task_type 幂等同步
            List<TaskDefinition> existing = taskDefinitionMapper.selectList(null);

            int inserted = 0;
            for (TaskDefinition def : defs) {
                TaskDefinition current = existing.stream()
                        .filter(item -> item.getTaskType().equals(def.getTaskType()))
                        .findFirst()
                        .orElse(null);
                if (current == null) {
                    taskDefinitionMapper.insert(def);
                    inserted++;
                } else {
                    current.setTaskName(def.getTaskName());
                    current.setDescription(def.getDescription());
                    current.setIcon(def.getIcon());
                    current.setCategory(def.getCategory());
                    current.setTaskSlot(def.getTaskSlot());
                    current.setSortOrder(def.getSortOrder());
                    current.setIsActive(1);
                    taskDefinitionMapper.updateById(current);
                }
            }

            Set<String> activeTypes = defs.stream()
                    .map(TaskDefinition::getTaskType)
                    .collect(Collectors.toSet());
            for (TaskDefinition current : existing) {
                if (!activeTypes.contains(current.getTaskType()) && current.getIsActive() != null && current.getIsActive() != 0) {
                    current.setIsActive(0);
                    current.setTaskSlot(null);
                    taskDefinitionMapper.updateById(current);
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
                                        String icon, String taskSlot, int sortOrder) {
        TaskDefinition def = new TaskDefinition();
        def.setTaskType(taskType);
        def.setTaskName(taskName);
        def.setDescription(description);
        def.setIcon(icon);
        def.setCategory(1);
        def.setTaskSlot(taskSlot);
        def.setSortOrder(sortOrder);
        def.setIsActive(1);
        return def;
    }

    private static TaskDefinition buildWeekly(String taskType, String taskName, String description,
                                               String icon, int sortOrder) {
        TaskDefinition def = build(taskType, taskName, description, icon, null, sortOrder);
        def.setCategory(2);
        return def;
    }
}
