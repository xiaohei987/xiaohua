package com.xiaohua.classapp.config;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.util.Arrays;
import java.util.List;

/**
 * 启动时检查并确保指定用户拥有管理员权限。
 *
 * <p>管理员用户名通过配置项 {@code app.admin-usernames}（环境变量 APP_ADMIN_USERNAMES，
 * 逗号分隔）指定，默认值为项目所有者账号。仅提升"已存在"的账号：
 * 注册接口是开放的，若账号尚不存在，谁先抢注该用户名谁就会在下次重启时变成管理员，
 * 因此配置里之外的账号、以及尚不存在的账号一律不处理。</p>
 *
 * <p>如需彻底关闭自动提升，将 APP_ADMIN_USERNAMES 设为空字符串即可。</p>
 */
@Slf4j
@Component
public class AdminRoleUpdater implements CommandLineRunner {

    private final UserMapper userMapper;
    private final List<String> adminUsernames;

    public AdminRoleUpdater(
            UserMapper userMapper,
            @Value("${app.admin-usernames:1006652742}") String adminUsernames) {
        this.userMapper = userMapper;
        this.adminUsernames = StringUtils.hasText(adminUsernames)
                ? Arrays.stream(adminUsernames.split(","))
                        .map(String::trim)
                        .filter(s -> !s.isEmpty())
                        .toList()
                : List.of();
    }

    @Override
    public void run(String... args) {
        if (adminUsernames.isEmpty()) {
            log.info("未配置 app.admin-usernames，跳过管理员权限检查");
            return;
        }
        for (String targetUsername : adminUsernames) {
            User user = userMapper.selectOne(
                    new LambdaQueryWrapper<User>()
                            .eq(User::getUsername, targetUsername)
            );

            if (user == null) {
                // 账号不存在时绝不创建/提升：注册开放，抢注即可获得管理员
                log.info("用户 {} 不存在，跳过管理员权限更新", targetUsername);
                continue;
            }

            if ("admin".equals(user.getRole())) {
                log.info("用户 {} 已是管理员，无需更新", targetUsername);
                continue;
            }

            userMapper.update(
                    new LambdaUpdateWrapper<User>()
                            .eq(User::getId, user.getId())
                            .eq(User::getUsername, targetUsername)
                            .set(User::getRole, "admin")
            );
            log.info("用户 {} 已自动提升为管理员", targetUsername);
        }
    }
}
