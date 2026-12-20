package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("exam_user_answers")
public class ExamUserAnswer {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String resultId;
    private String questionId;
    private String userAnswer;
    private Integer isCorrect;
    private Integer score;
    private Integer answerTime;
    private String aiComment;
    private Integer isAiGraded;
    private LocalDateTime createdAt;
}
