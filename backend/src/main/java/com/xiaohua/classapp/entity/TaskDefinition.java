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

    /** 任务类型: challenge/poem_dictation/poem_recite/math_calc/wrong_question/duration/accuracy/correct_count */
    private String taskType;

    private String taskName;

    /** 描述模板，含 {target} 占位符 */
    private String description;

    private String icon;

    /** 1-每日任务 2-已废弃的每周任务 3-已废弃的限时任务 */
    private Integer category;

    /** 每日任务槽位: mainline / practice / review */
    private String taskSlot;

    private Integer sortOrder;

    /** 0-禁用 1-启用 */
    private Integer isActive;

    private LocalDateTime createdAt;
}
