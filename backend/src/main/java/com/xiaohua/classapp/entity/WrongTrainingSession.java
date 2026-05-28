package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("wrong_training_sessions")
public class WrongTrainingSession {
    @TableId
    private String sessionId;
    private Integer userId;
    private String subjectId;
    private String wrongIdsJson;
    private Integer status;
    private Integer correctCount;
    private Integer totalCount;
    private java.math.BigDecimal accuracy;
    private Integer earnedCoins;
    private LocalDateTime createdAt;
    private LocalDateTime completedAt;
}
