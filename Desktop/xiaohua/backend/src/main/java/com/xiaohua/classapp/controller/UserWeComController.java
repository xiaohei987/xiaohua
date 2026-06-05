package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 学生端企业微信绑定 API — 学生可查看/绑定自己的 wecom_userid
 */
@RestController
@RequestMapping("/api/user/wecom")
@RequiredArgsConstructor
public class UserWeComController {

    private final UserMapper userMapper;

    /** 查看自己的 wecom_userid */
    @GetMapping
    public ApiResponse<Map<String, Object>> getMyWeCom() {
        Integer userId = getCurrentUserId();
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        Map<String, Object> result = new java.util.LinkedHashMap<>();
        result.put("userId", user.getId());
        result.put("username", user.getUsername());
        result.put("realName", user.getRealName());
        result.put("wecomUserid", user.getWecomUserid());
        return ApiResponse.ok(result);
    }

    /** 查看自己的通知人信息 */
    @GetMapping("/notifier")
    public ApiResponse<Map<String, Object>> getMyNotifier() {
        Integer userId = getCurrentUserId();
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        String wecomNotifier = user.getWecomNotifier();
        int notifierCount = 0;
        java.util.List<String> notifierList = new java.util.ArrayList<>();
        if (wecomNotifier != null && !wecomNotifier.isBlank()) {
            String[] parts = wecomNotifier.split("\\|");
            notifierCount = parts.length;
            for (String part : parts) {
                notifierList.add(part.trim());
            }
        }
        Map<String, Object> result = new java.util.LinkedHashMap<>();
        result.put("wecomNotifier", wecomNotifier);
        result.put("notifierCount", notifierCount);
        result.put("notifierList", notifierList);
        return ApiResponse.ok(result);
    }

    /** 绑定自己的 wecom_userid */
    @PutMapping
    public ApiResponse<Void> bindMyWeCom(@RequestBody Map<String, String> body) {
        Integer userId = getCurrentUserId();
        String wecomUserid = body.get("wecomUserid");
        if (wecomUserid == null || wecomUserid.isBlank()) {
            throw new BusinessException(400, "wecomUserid 不能为空");
        }
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        // 学生只能绑定自己的
        user.setWecomUserid(wecomUserid);
        userMapper.updateById(user);
        return ApiResponse.ok(null);
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
