package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.LoginRequest;
import com.xiaohua.classapp.dto.LoginResponse;
import com.xiaohua.classapp.dto.RegisterRequest;
import com.xiaohua.classapp.dto.ResetPasswordRequest;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.security.JwtUtil;
import com.xiaohua.classapp.service.UserService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class UserServiceImpl implements UserService {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    public UserServiceImpl(UserMapper userMapper, PasswordEncoder passwordEncoder, JwtUtil jwtUtil) {
        this.userMapper = userMapper;
        this.passwordEncoder = passwordEncoder;
        this.jwtUtil = jwtUtil;
    }

    @Override
    public LoginResponse login(LoginRequest req) {
        User user = userMapper.selectOne(
                new LambdaQueryWrapper<User>().eq(User::getUsername, req.getUsername()));
        if (user == null) {
            throw new BusinessException(401, "账号或密码错误");
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            throw new BusinessException(401, "账号已被禁用");
        }
        if (!passwordEncoder.matches(req.getPassword(), user.getPassword())) {
            throw new BusinessException(401, "账号或密码错误");
        }
        String token = jwtUtil.generate(user.getId(), user.getUsername(), user.getRole());
        // 不返回密码（实体已 @JsonIgnore，这里冗余清空一次也无妨）
        user.setPassword(null);
        return new LoginResponse(token, user);
    }

    @Override
    public Long register(RegisterRequest req) {
        boolean usernameTaken = userMapper.exists(
                new LambdaQueryWrapper<User>().eq(User::getUsername, req.getUsername()));
        if (usernameTaken) {
            throw new BusinessException(400, "账号已存在");
        }
        boolean phoneTaken = userMapper.exists(
                new LambdaQueryWrapper<User>().eq(User::getPhone, req.getPhone()));
        if (phoneTaken) {
            throw new BusinessException(400, "该手机号已注册");
        }
        User u = new User();
        u.setUsername(req.getUsername());
        u.setPassword(passwordEncoder.encode(req.getPassword()));
        u.setPhone(req.getPhone());
        u.setRealName(req.getRealName());
        u.setRole("student");
        u.setStatus(1);
        userMapper.insert(u);
        return u.getId();
    }

    @Override
    public User getById(Long id) {
        User u = userMapper.selectById(id);
        if (u == null) {
            throw new BusinessException(404, "用户不存在");
        }
        u.setPassword(null);
        return u;
    }

    @Override
    public User getByUsername(String username) {
        User u = userMapper.selectOne(
                new LambdaQueryWrapper<User>().eq(User::getUsername, username));
        if (u != null) {
            u.setPassword(null);
        }
        return u;
    }

    @Override
    public java.util.List<User> listAll() {
        return userMapper.selectList(new LambdaQueryWrapper<User>().orderByAsc(User::getId));
    }

    @Override
    public void updateAvatar(Long userId, String avatar) {
        int rows = userMapper.update(
                null,
                new LambdaUpdateWrapper<User>()
                        .eq(User::getId, userId)
                        .set(User::getAvatar, avatar));
        if (rows == 0) {
            throw new BusinessException(404, "用户不存在");
        }
    }

    @Override
    public void updateProfile(Long userId, String realName) {
        if (realName == null || realName.isBlank()) {
            throw new BusinessException(400, "名字不能为空");
        }
        int rows = userMapper.update(
                null,
                new LambdaUpdateWrapper<User>()
                        .eq(User::getId, userId)
                        .set(User::getRealName, realName.trim()));
        if (rows == 0) {
            throw new BusinessException(404, "用户不存在");
        }
    }

    @Override
    public void updateUsername(Long userId, String username) {
        if (username == null || username.isBlank()) {
            throw new BusinessException(400, "用户名不能为空");
        }
        String trimmed = username.trim();
        if (trimmed.length() < 2 || trimmed.length() > 20) {
            throw new BusinessException(400, "用户名长度需在 2-20 个字符之间");
        }
        User current = userMapper.selectById(userId);
        if (current == null) {
            throw new BusinessException(404, "用户不存在");
        }
        if (!trimmed.equals(current.getUsername())) {
            boolean taken = userMapper.exists(
                    new LambdaQueryWrapper<User>().eq(User::getUsername, trimmed));
            if (taken) {
                throw new BusinessException(400, "该用户名已被占用");
            }
            int rows = userMapper.update(
                    null,
                    new LambdaUpdateWrapper<User>()
                            .eq(User::getId, userId)
                            .set(User::getUsername, trimmed));
            if (rows == 0) {
                throw new BusinessException(404, "用户不存在");
            }
        }
    }

    @Override
    public void resetPassword(ResetPasswordRequest req) {
        User user = userMapper.selectOne(
                new LambdaQueryWrapper<User>().eq(User::getUsername, req.getUsername()));
        if (user == null) {
            throw new BusinessException(400, "账号不存在");
        }
        // real_name 可能为 NULL（历史数据），必须空安全比较，否则 500
        String expected = user.getRealName();
        String provided = req.getRealName() == null ? "" : req.getRealName().trim();
        if (expected == null || !expected.equals(provided)) {
            throw new BusinessException(400, "名字与账号不匹配");
        }
        // 名字在同学间众所周知，仅凭用户名+名字即可接管任意账号；
        // 注册手机号是额外验证因子，必须完全匹配才能重置密码。
        String registeredPhone = user.getPhone();
        if (registeredPhone == null || registeredPhone.isBlank()
                || req.getPhone() == null || !registeredPhone.equals(req.getPhone().trim())) {
            throw new BusinessException(400, "手机号与账号不匹配");
        }
        userMapper.update(
                null,
                new LambdaUpdateWrapper<User>()
                        .eq(User::getId, user.getId())
                        .set(User::getPassword, passwordEncoder.encode(req.getNewPassword())));
    }
}
