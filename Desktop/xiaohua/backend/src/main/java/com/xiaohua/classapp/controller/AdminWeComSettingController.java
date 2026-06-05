package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.service.WeComSettingService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 管理员管理企业微信全局配置（替代 wecom_config.json / wecom_accounts.json）
 */
@RestController
@RequestMapping("/api/admin/wecom/settings")
@RequiredArgsConstructor
public class AdminWeComSettingController {

    private final WeComSettingService weComSettingService;
    private final UserMapper userMapper;

    /** 获取当前 WeCom 配置（secret 脱敏） */
    @GetMapping
    public ApiResponse<Map<String, String>> getSettings() {
        checkAdmin();
        Map<String, String> settings = weComSettingService.getAllSettings();
        // secret 脱敏：只显示前3后3
        String secret = settings.get("secret");
        if (secret != null && secret.length() > 6) {
            settings.put("secret", secret.substring(0, 3) + "****" + secret.substring(secret.length() - 3));
        }
        return ApiResponse.ok(settings);
    }

    /** 更新 WeCom 配置 */
    @PutMapping
    public ApiResponse<Void> updateSettings(@RequestBody Map<String, String> body) {
        checkAdmin();
        // 只允许更新已知的 key
        for (String key : body.keySet()) {
            if (!isValidKey(key)) {
                throw new BusinessException(400, "无效的配置项: " + key);
            }
        }
        // 如果 secret 是脱敏值（含 ****），跳过更新
        String secret = body.get("secret");
        if (secret != null && secret.contains("****")) {
            body.remove("secret");
        }
        weComSettingService.updateSettings(body);
        return ApiResponse.ok(null);
    }

    private boolean isValidKey(String key) {
        return "corp_id".equals(key)
            || "agent_id".equals(key)
            || "secret".equals(key)
            || "touser".equals(key)
            || "admin_notifiers".equals(key);
    }

    private void checkAdmin() {
        Integer userId = Integer.valueOf(
            SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString()
        );
        User user = userMapper.selectById(userId);
        if (user == null || !"admin".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
    }
}
