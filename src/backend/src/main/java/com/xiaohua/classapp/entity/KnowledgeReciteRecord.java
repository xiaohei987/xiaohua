package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("knowledge_recite_records")
public class KnowledgeReciteRecord {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer userId;
    private String pointId;
    private String mode;
    private Double accuracy;
    private Integer matchedKeywords;
    private Integer totalKeywords;
    private Integer earnedCoins;
    private String userSpeech;
    private LocalDateTime createdAt;
}
