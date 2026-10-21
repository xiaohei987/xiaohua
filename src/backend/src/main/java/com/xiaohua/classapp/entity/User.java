package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("users")
public class User {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String username;

    /** 不向前端返回 */
    @JsonIgnore
    private String password;

    private String phone;

    private String realName;

    /** student / teacher / admin */
    private String role;

    /** 企业微信 UserID（用于私信提醒） */
    private String wecomUserid;

    /** 通知人企业微信 UserID（NULL 则使用全局 touser） */
    private String wecomNotifier;

    private String avatar;

    private String grade;

    /** 0-禁用 1-正常 */
    private Integer status;

    /** 金币余额 */
    private Integer coins;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
