package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 用户任务实例表 — 每个用户每天/每周的具体任务
 */
@Data
@TableName("user_tasks")
public class UserTask {

    @TableId(type = IdType.AUTO)
    private Integer id;

    /** 任务实例UUID: ut-{uuid} */
    private String taskId;

    private Integer userId;

    private String taskType;

    /** 任务名称快照（生成时记录） */
    private String taskName;

    /** 任务描述快照（生成时记录） */
    private String description;

    /** 1-每日 2-历史每周记录 */
    private Integer category;

    /** 每日任务槽位快照: mainline / practice / review */
    private String taskSlot;

    /** 任务参数JSON: {targetValue, targetModule, subjectId, ...} */
    private String paramsJson;

    /** 当前进度值 */
    private Integer currentValue;

    /** 目标值 */
    private Integer targetValue;

    /** 0-未开始 1-进行中 2-已完成 */
    private Integer status;

    /** 任务所属日期（每日任务） */
    private LocalDate taskDate;

    /** 历史每周任务记录的所属周开始日期 */
    private LocalDate taskWeekStart;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    private LocalDateTime completedAt;
}
