package com.xiaohua.classapp.entity;

import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 背诵进度记录（四学科共用）。字段与 *_recite_records 表列一一对应。
 */
@Data
public class ReciteRecord {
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
