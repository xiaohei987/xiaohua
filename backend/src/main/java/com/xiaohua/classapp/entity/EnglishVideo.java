package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("english_videos")
public class EnglishVideo {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String videoId;
    private String title;
    private String section;
    private Integer sectionNo;
    private Integer orderNo;
    private Integer quizRequired;
    private String videoUrl;
    private String transcript;
    private Integer durationSec;
    private Integer status;
    private LocalDateTime createdAt;
}
