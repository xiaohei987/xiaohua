package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.LoginRequest;
import com.xiaohua.classapp.dto.LoginResponse;
import com.xiaohua.classapp.dto.RegisterRequest;
import com.xiaohua.classapp.dto.ResetPasswordRequest;
import com.xiaohua.classapp.entity.User;

public interface UserService {

    LoginResponse login(LoginRequest req);

    Long register(RegisterRequest req);

    User getById(Long id);

    User getByUsername(String username);

    java.util.List<User> listAll();

    void updateAvatar(Long userId, String avatar);

    void updateProfile(Long userId, String realName);

    void updateUsername(Long userId, String username);

    void resetPassword(ResetPasswordRequest req);
}
