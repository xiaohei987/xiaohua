package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 任务通知记录表 — 记录已发送的通知，防止重复发送
 */
@Data
@TableName("task_notifications")
public class TaskNotification {

    @TableId(type = IdType.AUTO)
    private Integer id;

    /** 用户 ID */
    private Integer userId;

    /** 通知类型: completion / daily_report / task_refresh */
    private String notificationType;

    /** 相关日期 */
    private LocalDate notificationDate;

    /** 通知内容摘要 */
    private String message;

    private LocalDateTime createdAt;
}
