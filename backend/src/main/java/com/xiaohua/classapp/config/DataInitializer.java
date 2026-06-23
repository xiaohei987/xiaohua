package com.xiaohua.classapp.config;

import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * 启动时若 users 表为空，且 xiaohua.init-test-users=true，则插入 3 个测试账号
 *  admin    / REDACTED_TEST_PASSWORD / admin
 *  teacher1 / REDACTED_TEST_PASSWORD / teacher
 *  student1 / REDACTED_TEST_PASSWORD / student
 *
 * 仅在 dev profile 下生效，避免测试账号意外部署到生产环境。
 */
@Slf4j
@Component
@Profile("dev")
@ConditionalOnProperty(name = "xiaohua.init-test-users", havingValue = "true")
public class DataInitializer implements CommandLineRunner {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;

    public DataInitializer(UserMapper userMapper,
                           PasswordEncoder passwordEncoder) {
        this.userMapper = userMapper;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(String... args) {
        Long count = userMapper.selectCount(null);
        if (count != null && count > 0) {
            log.info("users 表已有 {} 条记录，跳过测试账号初始化", count);
            return;
        }
        String hash = passwordEncoder.encode("REDACTED_TEST_PASSWORD");
        List<User> seeds = List.of(
                build("admin",    hash, "13800000000", "管理员",    "admin"),
                build("teacher1", hash, "13800000001", "张老师",    "teacher"),
                build("student1", hash, "13800000002", "王小桦",    "student")
        );
        seeds.forEach(userMapper::insert);
        log.info("已初始化 3 个测试账号（admin / teacher1 / student1，密码均为 REDACTED_TEST_PASSWORD）");
    }

    private static User build(String username, String password, String phone, String realName, String role) {
        User u = new User();
        u.setUsername(username);
        u.setPassword(password);
        u.setPhone(phone);
        u.setRealName(realName);
        u.setRole(role);
        u.setStatus(1);
        return u;
    }
}
