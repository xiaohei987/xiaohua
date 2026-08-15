package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("wrong_training_answers")
public class WrongTrainingAnswer {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String sessionId;
    private Integer questionOrder;
    private String questionContent;
    private Integer questionType;
    private String optionsJson;
    private String correctAnswer;
    private String userAnswer;
    private Integer isCorrect;
    private Integer score;
    private String aiComment;
    private String imageUrl;
    private LocalDateTime createdAt;
}
