package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/store-settings")
@RequiredArgsConstructor
public class AdminStoreSettingController {

    private final AppSettingService appSettingService;
    private final UserService userService;

    private static final String KEY_PRICE = "store_double_coins_price";
    private static final String KEY_DURATION = "store_double_coins_duration_minutes";
    private static final String KEY_HINT_PRICE = "store_hint_pack_price";
    private static final String KEY_HINT_QUANTITY = "store_hint_pack_quantity";

    @GetMapping
    public ApiResponse<Map<String, String>> getSettings() {
        checkAdmin();
        Map<String, String> result = new LinkedHashMap<>();
        result.put(KEY_PRICE, appSettingService.getString(KEY_PRICE, "50"));
        result.put(KEY_DURATION, appSettingService.getString(KEY_DURATION, "60"));
        result.put(KEY_HINT_PRICE, appSettingService.getString(KEY_HINT_PRICE, "20"));
        result.put(KEY_HINT_QUANTITY, appSettingService.getString(KEY_HINT_QUANTITY, "5"));
        return ApiResponse.ok(result);
    }

    @PostMapping
    public ApiResponse<Void> updateSettings(@RequestBody Map<String, String> settings) {
        checkAdmin();
        if (settings.containsKey(KEY_PRICE)) {
            int price = Integer.parseInt(settings.get(KEY_PRICE));
            if (price < 0) throw new BusinessException(400, "价格不能为负数");
        }
        if (settings.containsKey(KEY_DURATION)) {
            int duration = Integer.parseInt(settings.get(KEY_DURATION));
            if (duration <= 0) throw new BusinessException(400, "时长必须大于0");
        }
        if (settings.containsKey(KEY_HINT_PRICE)) {
            int price = Integer.parseInt(settings.get(KEY_HINT_PRICE));
            if (price < 0) throw new BusinessException(400, "提示卡价格不能为负数");
        }
        if (settings.containsKey(KEY_HINT_QUANTITY)) {
            int qty = Integer.parseInt(settings.get(KEY_HINT_QUANTITY));
            if (qty <= 0) throw new BusinessException(400, "提示卡数量必须大于0");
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
