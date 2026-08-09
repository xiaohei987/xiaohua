package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("geography_recite_points")
public class GeographyRecitePoint {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Integer seq;
    private String chapter;
    private String title;
    private String content;
    private Integer isTable;
    private LocalDateTime createdAt;
}
