package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("math_video_image_cache")
public class MathVideoImageCache {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String cacheKey;
    private String videoId;
    private String questionHash;
    private String promptHash;
    private String model;
    private String imagePath;
    private String mimeType;
    private LocalDateTime expiresAt;
    private LocalDateTime createdAt;
}
