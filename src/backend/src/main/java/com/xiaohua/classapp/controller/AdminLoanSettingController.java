package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.service.AppSettingService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 管理员贷款参数配置（利率/期限/额度/罚息/惩罚期）。
 */
@RestController
@RequestMapping("/api/admin/loan-settings")
@RequiredArgsConstructor
public class AdminLoanSettingController {

    private final AppSettingService appSettingService;
    private final UserMapper userMapper;

    @GetMapping
    public ApiResponse<Map<String, String>> getSettings() {
        checkAdmin();
        Map<String, String> all = appSettingService.getAllSettings();
        Map<String, String> result = new LinkedHashMap<>();
        result.put("loan_weekly_rate", all.getOrDefault("loan_weekly_rate", "0.02"));
        result.put("loan_terms", all.getOrDefault("loan_terms", "7,14,30"));
        result.put("loan_initial_credit_limit", all.getOrDefault("loan_initial_credit_limit", "100"));
        result.put("loan_credit_increase_rate", all.getOrDefault("loan_credit_increase_rate", "0.2"));
        result.put("loan_overdue_credit_penalty", all.getOrDefault("loan_overdue_credit_penalty", "30"));
        result.put("loan_penalty_daily_rate", all.getOrDefault("loan_penalty_daily_rate", "0.005"));
        result.put("loan_disburse_timeout_hours", all.getOrDefault("loan_disburse_timeout_hours", "24"));
        result.put("loan_max_credit_limit", all.getOrDefault("loan_max_credit_limit", "500"));
        result.put("loan_withdraw_ban_enabled", all.getOrDefault("loan_withdraw_ban_enabled", "1"));
        return ApiResponse.ok(result);
    }

    @PostMapping
    public ApiResponse<Void> updateSettings(@RequestBody Map<String, String> settings) {
        checkAdmin();
        for (Map.Entry<String, String> entry : settings.entrySet()) {
            if (!entry.getKey().startsWith("loan_")) {
                throw new BusinessException(400, "无效的配置项: " + entry.getKey());
            }
            // 数值项校验非负（loan_terms 为逗号分隔整数列表、loan_withdraw_ban_enabled 为 0/1，单独放行）
            if (!"loan_terms".equals(entry.getKey()) && !"loan_withdraw_ban_enabled".equals(entry.getKey())) {
                try {
                    BigDecimal v = new BigDecimal(entry.getValue());
                    if (v.compareTo(BigDecimal.ZERO) < 0) {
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
            SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString());
        User user = userMapper.selectById(userId);
        if (user == null || !"admin".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
    }
}
