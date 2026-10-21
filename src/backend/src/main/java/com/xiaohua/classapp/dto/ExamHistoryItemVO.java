package com.xiaohua.classapp.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 考试历史列表项 VO
 * 在 ExamUserResult 基础上补充试卷的学科和标题信息
 */
@Data
public class ExamHistoryItemVO {

    private String resultId;
    private Integer userId;
    private String paperId;
    private String subjectId;
    private String paperTitle;
    private Integer score;
    private Integer totalScore;
    private Integer correctCount;
    private Integer totalQuestions;
    private BigDecimal accuracy;
    private Integer timeSpent;
    private Integer status;
    private LocalDateTime startedAt;
    private LocalDateTime completedAt;
}
