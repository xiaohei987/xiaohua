package com.xiaohua.classapp.entity;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 背诵知识点（四学科共用）。字段与 *_recite_points 表列一一对应
 * （is_table → isTable 由 MyBatis 驼峰映射）。
 */
@Data
public class RecitePoint {
    private Long id;
    private Integer seq;
    private String chapter;
    private String title;
    private String content;
    private Integer isTable;
    private LocalDateTime createdAt;
}
