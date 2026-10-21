package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class GenerateMathQuizRequest {
    @NotBlank(message = "videoId 不能为空")
    private String videoId;
}
