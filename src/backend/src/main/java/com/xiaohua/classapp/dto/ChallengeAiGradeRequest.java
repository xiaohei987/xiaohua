package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class ChallengeAiGradeRequest {
    @NotBlank(message = "题目内容不能为空")
    private String questionContent;

    @NotBlank(message = "参考答案不能为空")
    private String correctAnswer;

    @NotBlank(message = "学生答案不能为空")
    private String userAnswer;

    private String questionType;
}
