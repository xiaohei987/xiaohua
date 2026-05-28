package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("exam_user_results")
public class ExamUserResult {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String resultId;
    private Integer userId;
    private String paperId;
    private Integer score;
    private Integer totalScore;
    private Integer correctCount;
    private Integer totalQuestions;
    private BigDecimal accuracy;
    private Integer timeSpent;
    private Integer status;
    private LocalDateTime startedAt;
    private LocalDateTime completedAt;

    @TableField(exist = false)
    private Integer coinReward;
}
