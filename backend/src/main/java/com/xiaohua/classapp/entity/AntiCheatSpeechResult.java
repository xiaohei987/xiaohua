package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("anti_cheat_speech_results")
public class AntiCheatSpeechResult {
    @TableId(type = IdType.INPUT)
    private String speechResultId;
    private String sessionId;
    private Long userId;
    private String transcript;
    private LocalDateTime createdAt;
}
