package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class SubmitAnswerRequest {
    @NotBlank(message = "作答记录ID不能为空")
    private String resultId;

    @NotBlank(message = "题目ID不能为空")
    private String questionId;

    private String userAnswer;
    private Integer answerTime;
}
