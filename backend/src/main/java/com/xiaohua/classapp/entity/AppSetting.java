package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("app_settings")
public class AppSetting {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String settingKey;

    private String settingValue;

    private String description;

    private LocalDateTime updatedAt;
}
