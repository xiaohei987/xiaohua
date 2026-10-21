package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("chinese_videos")
public class ChineseVideo {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String videoId;
    private String title;
    private String chapter;
    private Integer chapterNo;
    private Integer orderNo;
    private String videoUrl;
    private String transcript;
    private String subtitleJson;
    private String pdfMaterial;
    private Integer durationSec;
    private Integer status;
    private LocalDateTime createdAt;
}
