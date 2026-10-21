package com.xiaohua.classapp.dto;

import lombok.Data;

@Data
public class MathVideoVO {
    private String videoId;
    private String title;
    private Integer chapterNo;
    private Integer orderNo;
    private Integer durationSec;
    private String videoUrl;
    private Boolean watched;
}
