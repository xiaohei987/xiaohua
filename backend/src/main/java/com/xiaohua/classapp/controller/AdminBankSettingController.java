package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/bank-settings")
@RequiredArgsConstructor
public class AdminBankSettingController {

    private final AppSettingService appSettingService;
    private final UserService userService;

    @GetMapping
    public ApiResponse<Map<String, String>> getSettings() {
        checkAdmin();
        return ApiResponse.ok(appSettingService.getAllSettings());
    }

    @PostMapping
    public ApiResponse<Void> updateSettings(@RequestBody Map<String, String> settings) {
        checkAdmin();
        // 校验利率格式
        for (Map.Entry<String, String> entry : settings.entrySet()) {
            if (entry.getKey().startsWith("bank_")) {
                try {
                    BigDecimal rate = new BigDecimal(entry.getValue());
                    if (rate.compareTo(BigDecimal.ZERO) < 0) {
                        throw new BusinessException(400, entry.getKey() + " 不能为负数");
                    }
                } catch (NumberFormatException e) {
                    throw new BusinessException(400, entry.getKey() + " 格式错误，请输入有效数字");
                }
            }
        }
        appSettingService.updateSettings(settings);
        return ApiResponse.ok(null);
    }

    private void checkAdmin() {
        Integer userId = Integer.valueOf(
            SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString()
        );
        User user = userService.getById(userId.longValue());
        if (user == null || !"admin".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
    }
}
