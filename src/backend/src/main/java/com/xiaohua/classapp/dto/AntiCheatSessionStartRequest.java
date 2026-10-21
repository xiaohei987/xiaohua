package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AntiCheatSessionStartRequest {
    @NotBlank(message = "科目不能为空")
    private String subject;

    @NotNull(message = "知识点不能为空")
    private Long pointId;
}
