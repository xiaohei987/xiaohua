package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class StartExamRequest {
    @NotBlank(message = "试卷ID不能为空")
    private String paperId;
}
