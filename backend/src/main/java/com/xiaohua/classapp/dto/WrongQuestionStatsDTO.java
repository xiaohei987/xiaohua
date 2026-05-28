package com.xiaohua.classapp.dto;

import lombok.Data;

@Data
public class WrongQuestionStatsDTO {
    private String subjectId;
    private String subjectName;
    private int count;
}
