package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("poem_progress")
public class PoemProgress {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer userId;
    private String poemId;
    private String type;
    private Double accuracy;
    private LocalDateTime createdAt;
}
