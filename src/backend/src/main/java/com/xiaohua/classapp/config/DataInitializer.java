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
 * Seeds development-only accounts when explicitly enabled.
 * The password is supplied through INIT_TEST_PASSWORD and is never hard-coded.
 */
@Slf4j
@Component
@Profile("dev")
@ConditionalOnProperty(name = "xiaohua.init-test-users", havingValue = "true")
public class DataInitializer implements CommandLineRunner {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;
    private final String testPassword;

    public DataInitializer(UserMapper userMapper,
                           PasswordEncoder passwordEncoder,
                           @Value("${xiaohua.init-test-password:}") String testPassword) {
        this.userMapper = userMapper;
        this.passwordEncoder = passwordEncoder;
        this.testPassword = testPassword;
    }

    @Override
    public void run(String... args) {
        Long count = userMapper.selectCount(null);
        if (count != null && count > 0) {
            log.info("Users table already contains {} records; skipping test account initialization", count);
            return;
        }
        if (testPassword == null || testPassword.isBlank()) {
            throw new IllegalStateException(
                    "INIT_TEST_USERS=true requires INIT_TEST_PASSWORD"
            );
        }

        String hash = passwordEncoder.encode(testPassword);
        List<User> seeds = List.of(
                build("admin", hash, "13800000000", "管理员", "admin"),
                build("teacher1", hash, "13800000001", "张老师", "teacher"),
                build("student1", hash, "13800000002", "王小桦", "student")
        );
        seeds.forEach(userMapper::insert);
        log.info("Initialized development test accounts with INIT_TEST_PASSWORD");
    }

    private static User build(String username, String password, String phone,
                              String realName, String role) {
        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setPhone(phone);
        user.setRealName(realName);
        user.setRole(role);
        user.setStatus(1);
        return user;
    }
}
