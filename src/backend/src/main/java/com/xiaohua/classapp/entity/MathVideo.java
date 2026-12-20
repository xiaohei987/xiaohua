package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("math_videos")
public class MathVideo {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String videoId;
    private String title;
    private Integer chapterNo;
    private Integer orderNo;
    private Integer grade;
    private String videoUrl;
    private String transcript;
    private String subtitleJson;
    private Integer durationSec;
    private Integer status;
    private LocalDateTime createdAt;
}
