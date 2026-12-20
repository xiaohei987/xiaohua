package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("anti_cheat_events")
public class AntiCheatEvent {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String eventId;
    private String sessionId;
    private Long userId;
    private String eventType;
    private LocalDateTime clientOccurredAt;
    private LocalDateTime receivedAt;
    private Integer violationNumber;
    private String actionTaken;
    private String proctorSnapshot;
    private String notificationStatus;
}
