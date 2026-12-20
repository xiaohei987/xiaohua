package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class ProtectedReciteCompletionRequest {
    @NotBlank(message = "监考会话不能为空")
    private String sessionId;

    @NotNull(message = "知识点不能为空")
    private Long pointId;

    private List<String> fillAnswers = new ArrayList<>();
    private String speechResultId;
    private List<String> dictationAnswers = new ArrayList<>();
}
