package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("app_versions")
public class AppVersion {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer versionCode;

    private String versionName;

    private String downloadUrl;

    private String changelog;

    private Boolean forceUpdate;

    private LocalDateTime createdAt;
}
