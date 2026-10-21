package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.PaymentMonitorService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/payment-monitor")
@RequiredArgsConstructor
public class PaymentMonitorController {
    private final PaymentMonitorService paymentMonitorService;

    @PostMapping("/enroll")
    public ApiResponse<Map<String, Object>> enroll(@RequestBody Map<String, Object> body) {
        Integer userId = Integer.valueOf(SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString());
        return ApiResponse.ok(paymentMonitorService.enroll(userId,
                String.valueOf(body.getOrDefault("deviceId", "")),
                String.valueOf(body.getOrDefault("deviceName", ""))));
    }

    @PostMapping("/report")
    public ApiResponse<Map<String, Object>> report(@RequestBody Map<String, Object> body) {
        return ApiResponse.ok(paymentMonitorService.report(body));
    }
}
