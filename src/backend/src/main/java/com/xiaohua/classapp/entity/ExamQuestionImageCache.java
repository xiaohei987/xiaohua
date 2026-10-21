package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("exam_question_image_cache")
public class ExamQuestionImageCache {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String cacheKey;
    private String questionId;
    private String questionHash;
    private String promptHash;
    private String model;
    private String imagePath;
    private String mimeType;
    private LocalDateTime expiresAt;
    private LocalDateTime createdAt;
}
