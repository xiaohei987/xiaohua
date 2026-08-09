package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@TableName("geography_recite_records")
public class GeographyReciteRecord {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private Long pointId;
    private String status;
    private Integer stage;
    private LocalDate firstLearnDate;
    private LocalDate lastReviewDate;
    private LocalDate dueDate;
    private Integer reviewCount;
    private Double lastAccuracy;
    private LocalDate lastCoinDate;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
