package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 管理员管理用户企业微信绑定 API
 */
@RestController
@RequestMapping("/api/admin/users/wecom")
@RequiredArgsConstructor
public class AdminWeComController {

    private final UserMapper userMapper;

    /** 查看所有用户的 wecom_userid 绑定状态 */
    @GetMapping
    public ApiResponse<List<Map<String, Object>>> listWeComBindings() {
        checkAdmin();
        List<User> users = userMapper.selectList(null);
        List<Map<String, Object>> result = users.stream().map(u -> {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("userId", u.getId());
            item.put("username", u.getUsername());
            item.put("realName", u.getRealName());
            item.put("role", u.getRole());
            item.put("wecomUserid", u.getWecomUserid());
            return item;
        }).collect(Collectors.toList());
        return ApiResponse.ok(result);
    }

    /** 设置/修改用户的 wecom_userid */
    @PutMapping("/{userId}")
    public ApiResponse<Void> setWeComUserid(@PathVariable Long userId, @RequestBody Map<String, String> body) {
        checkAdmin();
        String wecomUserid = body.get("wecomUserid");
        if (wecomUserid == null || wecomUserid.isBlank()) {
            throw new BusinessException(400, "wecomUserid 不能为空");
        }
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        user.setWecomUserid(wecomUserid);
        userMapper.updateById(user);
        log.info("管理员设置了用户 {} 的 wecom_userid = {}", userId, wecomUserid);
        return ApiResponse.ok(null);
    }

    /** 解绑用户的 wecom_userid */
    @DeleteMapping("/{userId}")
    public ApiResponse<Void> removeWeComUserid(@PathVariable Long userId) {
        checkAdmin();
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        user.setWecomUserid(null);
        userMapper.updateById(user);
        log.info("管理员解绑了用户 {} 的 wecom_userid", userId);
        return ApiResponse.ok(null);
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

    private static final org.slf4j.Logger log = org.slf4j.LoggerFactory.getLogger(AdminWeComController.class);
}
