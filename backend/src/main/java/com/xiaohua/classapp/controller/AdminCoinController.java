package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.ReciteSchedule;
import com.xiaohua.classapp.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/coin-settings")
@RequiredArgsConstructor
public class AdminCoinController {

    private final CoinSettingService coinSettingService;
    private final UserService userService;
    private final CoinService coinService;

    @GetMapping
    public ApiResponse<Map<String, Integer>> getSettings() {
        checkAdmin();
        return ApiResponse.ok(coinSettingService.getAllSettings());
    }

    /** 管理员获取所有用户列表（用于下拉选择） */
    @GetMapping("/users")
    public ApiResponse<List<Map<String, Object>>> getAllUsers() {
        checkAdmin();
        List<User> users = userService.listAll();
        List<Map<String, Object>> result = users.stream()
                .map(u -> {
                    Map<String, Object> map = new java.util.LinkedHashMap<>();
                    map.put("id", u.getId());
                    map.put("username", u.getUsername());
                    map.put("realName", u.getRealName());
                    map.put("role", u.getRole());
                    map.put("coins", u.getCoins());
                    return map;
                })
                .toList();
        return ApiResponse.ok(result);
    }

    @PostMapping
    public ApiResponse<Void> updateSettings(@RequestBody Map<String, Integer> settings) {
        checkAdmin();
        validateReciteIntervals(settings);
        coinSettingService.updateSettings(settings);
        return ApiResponse.ok(null);
    }

    /** 复习阶梯相关键（轮数/各轮间隔）保存前校验：轮数 1~12、各轮间隔 ≥1；未随请求提供的键按现值/默认参与校验 */
    private void validateReciteIntervals(Map<String, Integer> settings) {
        boolean touchesIntervals = settings.containsKey(ReciteSchedule.ROUNDS_KEY)
                || settings.keySet().stream().anyMatch(k -> k.startsWith(ReciteSchedule.INTERVAL_KEY_PREFIX));
        if (!touchesIntervals) {
            return;
        }
        int rounds = settings.getOrDefault(ReciteSchedule.ROUNDS_KEY,
                coinSettingService.getValue(ReciteSchedule.ROUNDS_KEY, ReciteSchedule.INTERVALS.length));
        if (rounds < 1 || rounds > ReciteSchedule.MAX_ROUNDS) {
            throw new BusinessException(400, "复习轮数必须在 1~" + ReciteSchedule.MAX_ROUNDS + " 之间");
        }
        int[] intervals = new int[rounds];
        for (int i = 1; i <= rounds; i++) {
            String key = ReciteSchedule.intervalKey(i);
            intervals[i - 1] = settings.getOrDefault(key,
                    coinSettingService.getValue(key, ReciteSchedule.defaultInterval(i)));
        }
        String error = ReciteSchedule.validateIntervals(intervals);
        if (error != null) {
            throw new BusinessException(400, error);
        }
    }

    /** 管理员给用户增加或直接设置金币余额 */
    @PostMapping("/user-coins")
    public ApiResponse<Integer> setUserCoins(@RequestBody Map<String, Object> body) {
        checkAdmin();
        String username = (String) body.get("username");
        Integer coins = (Integer) body.get("coins");
        String action = (String) body.getOrDefault("action", "set");
        if (username == null || username.isBlank()) {
            throw new BusinessException(400, "账号不能为空");
        }
        if (coins == null || coins < 0) {
            throw new BusinessException(400, "金币不能为负数");
        }
        User target = userService.getByUsername(username);
        if (target == null) {
            throw new BusinessException(404, "用户不存在");
        }
        int newBalance;
        String msg;
        if ("add".equals(action)) {
            newBalance = coinService.addCoins(target.getId().intValue(), coins,
                    "admin_add", target.getId().toString(),
                    "管理员给予 " + coins + " 金币");
            msg = "给予成功";
        } else {
            newBalance = coinService.setCoins(target.getId().intValue(), coins,
                    "管理员修改金币为 " + coins);
            msg = "修改成功";
        }
        return ApiResponse.ok(msg, newBalance);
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
