package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class AntiCheatEventRequest {
    @NotBlank(message = "事件ID不能为空")
    private String eventId;

    @NotBlank(message = "事件类型不能为空")
    private String eventType;

    private String clientOccurredAt;
}
