package com.xiaohua.classapp.dto;

import lombok.Data;

@Data
public class EnglishVideoVO {
    private String videoId;
    private String title;
    private String section;
    private Integer sectionNo;
    private Integer orderNo;
    private Boolean quizRequired;
    private Integer durationSec;
    private String videoUrl;
    private Boolean watched;
}
