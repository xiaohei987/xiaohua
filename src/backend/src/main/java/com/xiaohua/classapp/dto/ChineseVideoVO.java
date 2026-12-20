package com.xiaohua.classapp.dto;

import lombok.Data;

@Data
public class ChineseVideoVO {
    private String videoId;
    private String title;
    private String chapter;
    private Integer chapterNo;
    private Integer orderNo;
    private Integer durationSec;
    private String videoUrl;
    private Boolean watched;
}
