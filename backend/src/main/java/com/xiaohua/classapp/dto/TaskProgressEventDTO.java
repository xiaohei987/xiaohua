package com.xiaohua.classapp.dto;

import lombok.Data;

import java.math.BigDecimal;

/**
 * 任务进度事件上报 DTO
 */
@Data
public class TaskProgressEventDTO {

    /** 事件类型: challenge_complete/practice_complete/learning_session/exam_complete/ai_chat/study_time/question_answer */
    private String eventType;

    /** 事件数值（秒/题数/次数） */
    private Integer value;

    /** 关联类型 */
    private String refType;

    /** 关联ID */
    private String refId;

    /** 考试科目标识（如 chinese/math，用于 weekly_exam 任务校验科目） */
    private String subjectId;

    /** 0-错误 1-正确 */
    private Integer isCorrect;

    /** 正确率（百分比，如 85.0） */
    private BigDecimal accuracy;
}
