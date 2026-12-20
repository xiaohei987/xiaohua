package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.WithdrawService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;

/**
 * 管理员提现管理：兑换比例/超时/Vmq 配置、提现记录、手动补单。
 */
@RestController
@RequestMapping("/api/admin/withdraw")
@RequiredArgsConstructor
public class AdminWithdrawController {

    /** 允许管理员修改的配置项白名单 */
    private static final Set<String> ALLOWED_KEYS = Set.of(
            "withdraw_coin_rate", "withdraw_timeout_hours",
            "vmq_server_url", "vmq_auth_key", "app_public_base_url");

    private final WithdrawService withdrawService;
    private final AppSettingService appSettingService;
    private final UserMapper userMapper;

    /** 获取提现配置（密钥脱敏） */
    @GetMapping("/settings")
    public ApiResponse<Map<String, String>> getSettings() {
        checkAdmin();
        Map<String, String> all = appSettingService.getAllSettings();
        Map<String, String> result = new LinkedHashMap<>();
        result.put("withdraw_coin_rate", all.getOrDefault("withdraw_coin_rate", "10"));
        result.put("withdraw_timeout_hours", all.getOrDefault("withdraw_timeout_hours", "12"));
        result.put("vmq_server_url", all.getOrDefault("vmq_server_url", ""));
        result.put("app_public_base_url", all.getOrDefault("app_public_base_url", ""));
        result.put("vmq_auth_key", maskKey(all.getOrDefault("vmq_auth_key", "")));
        return ApiResponse.ok(result);
    }

    /** 更新提现配置 */
    @PutMapping("/settings")
    public ApiResponse<Void> updateSettings(@RequestBody Map<String, String> body) {
        checkAdmin();
        for (String key : body.keySet()) {
            if (!ALLOWED_KEYS.contains(key)) {
                throw new BusinessException(400, "无效的配置项: " + key);
            }
        }
        // vmq_auth_key 若是脱敏值（含 ****）则跳过，避免把脱敏串写回覆盖真实密钥
        Map<String, String> toUpdate = new LinkedHashMap<>(body);
        String authKey = toUpdate.get("vmq_auth_key");
        if (authKey != null && authKey.contains("****")) {
            toUpdate.remove("vmq_auth_key");
        }
        if (!toUpdate.isEmpty()) {
            appSettingService.updateSettings(toUpdate);
        }
        return ApiResponse.ok(null);
    }

    /** 提现记录列表（可按状态过滤） */
    @GetMapping("/requests")
    public ApiResponse<Map<String, Object>> listRequests(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String status) {
        checkAdmin();
        return ApiResponse.ok(withdrawService.adminListRequests(page, size, status));
    }

    /** 手动标记提现成功（监控端失效时补单） */
    @PostMapping("/requests/{id}/mark-paid")
    public ApiResponse<Void> markPaid(@PathVariable Integer id) {
        checkAdmin();
        boolean ok = withdrawService.adminMarkPaid(id);
        if (!ok) {
            // 与超时扫描并发竞争未生效，提示刷新而非误报成功
            throw new BusinessException(409, "该提现单已被并发处理，请刷新列表确认状态");
        }
        return ApiResponse.ok("已标记为成功", null);
    }

    private String maskKey(String key) {
        if (key == null || key.isEmpty()) {
            return "";
        }
        if (key.length() <= 6) {
            return "****";
        }
        return key.substring(0, 3) + "****" + key.substring(key.length() - 3);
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
