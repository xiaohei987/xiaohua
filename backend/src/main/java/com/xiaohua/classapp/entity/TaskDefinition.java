package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 任务定义表 — 系统级，描述有哪些任务类型
 */
@Data
@TableName("task_definitions")
public class TaskDefinition {

    @TableId(type = IdType.AUTO)
    private Integer id;

    /** 任务类型: challenge/practice/duration/accuracy/random_module/correct_count/ai_chat/weekly_exam */
    private String taskType;

    private String taskName;

    /** 描述模板，含 {target} 占位符 */
    private String description;

    private String icon;

    /** 1-每日任务 2-每周任务 3-限时任务 */
    private Integer category;

    private Integer sortOrder;

    /** 0-禁用 1-启用 */
    private Integer isActive;

    private LocalDateTime createdAt;
}
