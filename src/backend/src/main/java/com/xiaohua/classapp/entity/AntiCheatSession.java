package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("anti_cheat_sessions")
public class AntiCheatSession {
    @TableId(type = IdType.INPUT)
    private String sessionId;
    private Long userId;
    private String subject;
    private Long pointId;
    private Integer maxViolations;
    private Integer violationCount;
    private String status;
    private LocalDateTime startedAt;
    private LocalDateTime completedAt;
    private LocalDateTime expiresAt;
}
