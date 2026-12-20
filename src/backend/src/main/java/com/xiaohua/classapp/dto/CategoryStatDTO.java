package com.xiaohua.classapp.dto;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class CategoryStatDTO {
    private String category;
    private String name;
    private Integer questionCount;
    private Integer totalScore;
    private Integer avgScore;
}
