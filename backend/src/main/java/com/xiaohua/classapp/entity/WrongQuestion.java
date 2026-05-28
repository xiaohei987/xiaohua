package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("wrong_questions")
public class WrongQuestion {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Integer userId;
    private String subjectId;
    private String sourceType;
    private String sourceId;
    private String questionContent;
    private String correctAnswer;
    private String userAnswer;
    private String knowledgePoint;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
