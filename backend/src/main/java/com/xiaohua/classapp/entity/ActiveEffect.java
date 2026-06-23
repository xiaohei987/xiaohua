package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("user_active_effects")
public class ActiveEffect {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    private String effectType;

    private LocalDateTime startedAt;

    private LocalDateTime expiresAt;

    private Integer isActive;

    private LocalDateTime createdAt;
}
