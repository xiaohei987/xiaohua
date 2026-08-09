package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("politics_recite_points")
public class PoliticsRecitePoint {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Integer seq;
    private String chapter;
    private String title;
    private String content;
    private Integer isTable;
    private LocalDateTime createdAt;
}
