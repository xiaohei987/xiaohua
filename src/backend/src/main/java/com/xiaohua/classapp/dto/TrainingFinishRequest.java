package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class TrainingFinishRequest {
    @NotBlank
    private String sessionId;
}
