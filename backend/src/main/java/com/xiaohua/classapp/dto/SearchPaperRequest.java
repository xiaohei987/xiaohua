package com.xiaohua.classapp.dto;

import lombok.Data;

@Data
public class SearchPaperRequest {
    private String keyword;
    private String subjectId;
    private String gradeId;
    private String semester;
    private String region;
    private String year;
}
