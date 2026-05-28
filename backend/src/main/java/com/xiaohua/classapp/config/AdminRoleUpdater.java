package com.xiaohua.classapp.config;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

/**
 * 启动时检查并确保指定用户拥有管理员权限。
 *
 * <p>用户名 1006652742 自动被提升为 admin 角色，
 * 无需手动改库。每次启动仅打印一次日志。</p>
 */
@Slf4j
@Component
public class AdminRoleUpdater implements CommandLineRunner {

    private final UserMapper userMapper;

    public AdminRoleUpdater(UserMapper userMapper) {
        this.userMapper = userMapper;
    }

    @Override
    public void run(String... args) {
        final String targetUsername = "1006652742";

        User user = userMapper.selectOne(
                new LambdaQueryWrapper<User>()
                        .eq(User::getUsername, targetUsername)
        );

        if (user == null) {
            log.info("用户 {} 不存在，跳过管理员权限更新", targetUsername);
            return;
        }

        if ("admin".equals(user.getRole())) {
            log.info("用户 {} 已是管理员，无需更新", targetUsername);
            return;
        }

        userMapper.update(
                new LambdaUpdateWrapper<User>()
                        .eq(User::getUsername, targetUsername)
                        .set(User::getRole, "admin")
        );
        log.info("用户 {} 已自动提升为管理员", targetUsername);
    }
}
