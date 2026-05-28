package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class TrainingSubmitRequest {
    @NotBlank
    private String sessionId;
    private int questionOrder;
    private String userAnswer;
}
