package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.LoginRequest;
import com.xiaohua.classapp.dto.LoginResponse;
import com.xiaohua.classapp.dto.RegisterRequest;
import com.xiaohua.classapp.dto.ResetPasswordRequest;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.service.UserService;
import jakarta.validation.Valid;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserService userService;

    public AuthController(UserService userService) {
        this.userService = userService;
    }

    /** 登录 */
    @PostMapping("/login")
    public ApiResponse<LoginResponse> login(@RequestBody @Valid LoginRequest req) {
        return ApiResponse.ok("登录成功", userService.login(req));
    }

    /** 注册 */
    @PostMapping("/register")
    public ApiResponse<Map<String, Object>> register(@RequestBody @Valid RegisterRequest req) {
        Long id = userService.register(req);
        return ApiResponse.ok("注册成功", Map.of("userId", id));
    }

    /** 忘记密码（通过账号+名字验证身份后重置密码） */
    @PostMapping("/reset-password")
    public ApiResponse<Void> resetPassword(@RequestBody @Valid ResetPasswordRequest req) {
        userService.resetPassword(req);
        return ApiResponse.ok("密码重置成功", null);
    }

    /** 获取当前登录用户信息（需带 Bearer token） */
    @GetMapping("/profile")
    public ApiResponse<User> profile() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getPrincipal() == null) {
            throw new BusinessException(401, "未授权");
        }
        Long userId;
        try {
            userId = Long.valueOf(auth.getPrincipal().toString());
        } catch (NumberFormatException e) {
            throw new BusinessException(401, "无效的身份认证");
        }
        return ApiResponse.ok(userService.getById(userId));
    }

    @PutMapping("/avatar")
    public ApiResponse<User> updateAvatar(@RequestBody Map<String, String> body) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getPrincipal() == null) {
            throw new BusinessException(401, "未授权");
        }
        Long userId;
        try {
            userId = Long.valueOf(auth.getPrincipal().toString());
        } catch (NumberFormatException e) {
            throw new BusinessException(401, "无效的身份认证");
        }
        String avatar = body.getOrDefault("avatar", "");
        userService.updateAvatar(userId, avatar);
        return ApiResponse.ok(userService.getById(userId));
    }

    @PutMapping("/profile")
    public ApiResponse<User> updateProfile(@RequestBody Map<String, String> body) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getPrincipal() == null) {
            throw new BusinessException(401, "未授权");
        }
        Long userId;
        try {
            userId = Long.valueOf(auth.getPrincipal().toString());
        } catch (NumberFormatException e) {
            throw new BusinessException(401, "无效的身份认证");
        }
        String realName = body.getOrDefault("realName", "");
        userService.updateProfile(userId, realName);
        return ApiResponse.ok(userService.getById(userId));
    }

    @PutMapping("/username")
    public ApiResponse<User> updateUsername(@RequestBody Map<String, String> body) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getPrincipal() == null) {
            throw new BusinessException(401, "未授权");
        }
        Long userId;
        try {
            userId = Long.valueOf(auth.getPrincipal().toString());
        } catch (NumberFormatException e) {
            throw new BusinessException(401, "无效的身份认证");
        }
        String username = body.getOrDefault("username", "");
        userService.updateUsername(userId, username);
        return ApiResponse.ok(userService.getById(userId));
    }
}
