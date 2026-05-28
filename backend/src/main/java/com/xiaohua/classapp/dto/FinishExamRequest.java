package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class FinishExamRequest {
    @NotBlank(message = "作答记录ID不能为空")
    private String resultId;
}
