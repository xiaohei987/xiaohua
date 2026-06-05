package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 企业微信配置 — key-value 存储，替代 wecom_config.json 和 wecom_accounts.json
 */
@Data
@TableName("wecom_settings")
public class WeComSetting {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String settingKey;
    private String settingValue;
    private LocalDateTime updatedAt;
}
