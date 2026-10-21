package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 任务进度事件表 — 记录用户学习行为事件
 */
@Data
@TableName("task_events")
public class TaskEvent {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    /** 事件类型: challenge_complete/practice_complete/learning_session/exam_complete/ai_chat/study_time/question_answer */
    private String eventType;

    private LocalDate eventDate;

    /** 事件数值（秒/题数/次数） */
    private Integer value;

    /** 关联类型: lesson_id/exam_result_id/practice_type */
    private String refType;

    /** 关联ID */
    private String refId;

    /** 0-错误 1-正确（答题类） */
    private Integer isCorrect;

    /** 正确率（百分比） */
    private BigDecimal accuracy;

    private LocalDateTime createdAt;
}
