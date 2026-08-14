package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("ai_settings")
public class AiSetting {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String settingKey;

    private String settingValue;

    private LocalDateTime updatedAt;
}
