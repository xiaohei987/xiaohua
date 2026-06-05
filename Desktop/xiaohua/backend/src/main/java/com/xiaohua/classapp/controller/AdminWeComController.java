package com.xiaohua.classapp.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.config.WeComAccounts;
import com.xiaohua.classapp.config.WeComConfigLoader;
import com.xiaohua.classapp.entity.DailyCheckin;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserTask;
import com.xiaohua.classapp.mapper.DailyCheckinMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserTaskMapper;
import com.xiaohua.classapp.service.WeComAppService;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.io.File;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 管理员管理用户企业微信绑定 API
 */
@RestController
@RequestMapping("/api/admin/users/wecom")
@RequiredArgsConstructor
public class AdminWeComController {

    private final UserMapper userMapper;
    private final UserTaskMapper userTaskMapper;
    private final DailyCheckinMapper dailyCheckinMapper;
    private final WeComAppService weComAppService;
    private final WeComConfigLoader configLoader;

    @Value("${xiaohua.wecom.accounts-path:config/wecom_accounts.json}")
    private String accountsPath;

    /** 可配置的截图打卡类型 */
    private static final Set<String> CHECKIN_TYPES = Set.of("duolingo", "beiwords");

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

    // ── wecomNotifier 管理 ─────────────────────────────────

    /** 查看所有用户的 wecom_notifier 绑定状态 */
    @GetMapping("/notifier")
    public ApiResponse<List<Map<String, Object>>> listNotifierBindings() {
        checkAdmin();
        List<User> users = userMapper.selectList(null);
        List<Map<String, Object>> result = users.stream().map(u -> {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("userId", u.getId());
            item.put("username", u.getUsername());
            item.put("realName", u.getRealName());
            item.put("role", u.getRole());
            item.put("wecomNotifier", u.getWecomNotifier());
            item.put("wecomUserid", u.getWecomUserid());
            return item;
        }).collect(Collectors.toList());
        return ApiResponse.ok(result);
    }

    /** 设置/修改用户的 wecom_notifier */
    @PutMapping("/{userId}/notifier")
    public ApiResponse<Void> setWecomNotifier(@PathVariable Long userId, @RequestBody Map<String, String> body) {
        checkAdmin();
        String wecomNotifier = body.get("wecomNotifier");
        if (wecomNotifier == null || wecomNotifier.isBlank()) {
            throw new BusinessException(400, "wecomNotifier 不能为空");
        }
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        user.setWecomNotifier(wecomNotifier);
        userMapper.updateById(user);
        log.info("管理员设置了用户 {} 的 wecom_notifier = {}", userId, wecomNotifier);
        return ApiResponse.ok(null);
    }

    /** 清除用户的 wecom_notifier（恢复为使用全局 touser） */
    @DeleteMapping("/{userId}/notifier")
    public ApiResponse<Void> removeWecomNotifier(@PathVariable Long userId) {
        checkAdmin();
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        user.setWecomNotifier(null);
        userMapper.updateById(user);
        log.info("管理员清除了用户 {} 的 wecom_notifier（将使用全局 touser）", userId);
        return ApiResponse.ok(null);
    }

    /** 发送测试消息（当前管理员的今日任务状态）到 touser + adminNotifiers */
    @PostMapping("/test")
    public ApiResponse<Map<String, Object>> sendTestMessage() {
        checkAdmin();
        Integer adminId = Integer.valueOf(
            SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString()
        );
        User admin = userMapper.selectById(adminId);
        return doSendTest(admin);
    }

    /** 发送测试消息（指定用户的今日任务状态）到 touser + adminNotifiers */
    @GetMapping("/test/{userId}")
    public ApiResponse<Map<String, Object>> sendTestMessageForUser(@PathVariable Long userId) {
        checkAdmin();
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        return doSendTest(user);
    }

    /**
     * 查询用户今天的任务状态，组装测试消息并发送到 touser + adminNotifiers
     */
    private ApiResponse<Map<String, Object>> doSendTest(User user) {
        LocalDate today = LocalDate.now();
        LocalDate weekStart = today.with(DayOfWeek.MONDAY);
        Integer userId = user.getId().intValue();
        String name = user.getRealName() != null ? user.getRealName() : ("用户" + userId);
        String role = user.getRole() != null ? user.getRole() : "unknown";

        // 查询每日任务
        List<UserTask> dailyTasks = userTaskMapper.selectByUserAndDate(userId, today, 1);
        long dailyDone = dailyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();

        // 查询每周任务
        List<UserTask> weeklyTasks = userTaskMapper.selectByUserAndWeek(userId, weekStart, 2);
        long weeklyDone = weeklyTasks.stream().filter(t -> t.getStatus() != null && t.getStatus() == 2).count();

        // 查询截图打卡
        boolean checkinAllDone = true;
        for (String type : CHECKIN_TYPES) {
            long count = dailyCheckinMapper.selectCount(
                new LambdaQueryWrapper<DailyCheckin>()
                    .eq(DailyCheckin::getUserId, userId)
                    .eq(DailyCheckin::getCheckinDate, today)
                    .eq(DailyCheckin::getCheckinType, type)
            );
            if (count == 0) {
                checkinAllDone = false;
                break;
            }
        }

        // 组装测试消息
        String dateStr = today.format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));
        StringBuilder sb = new StringBuilder();
        sb.append("🧪 企业微信通知测试\n");
        sb.append("📅 ").append(dateStr).append("\n\n");
        sb.append("👤 测试用户：").append(name).append("（").append(role).append("）\n\n");
        sb.append("今日任务状态：\n");

        // 每日任务
        if (!dailyTasks.isEmpty()) {
            String status = dailyDone == dailyTasks.size() ? "✅" : "❌";
            sb.append(status).append(" 每日任务：").append(dailyDone).append("/").append(dailyTasks.size()).append("\n");
        } else {
            sb.append("ℹ️ 每日任务：今日无任务\n");
        }

        // 每周任务
        if (!weeklyTasks.isEmpty()) {
            String status = weeklyDone == weeklyTasks.size() ? "✅" : "❌";
            sb.append(status).append(" 每周任务：").append(weeklyDone).append("/").append(weeklyTasks.size()).append("\n");
        } else {
            sb.append("ℹ️ 每周任务：本周无任务\n");
        }

        // 截图打卡
        if (!CHECKIN_TYPES.isEmpty()) {
            sb.append(checkinAllDone ? "✅" : "❌").append(" 截图打卡：");
            if (checkinAllDone) {
                sb.append("全部完成\n");
            } else {
                sb.append("未完成\n");
            }
        }

        sb.append("\n🔔 通知发送至：touser + adminNotifiers\n");
        sb.append("✅ 测试通过 — ").append(LocalDateTime.now().format(DateTimeFormatter.ofPattern("HH:mm:ss")));

        // 发送到 touser + adminNotifiers
        weComAppService.sendTextToAll(sb.toString());
        log.info("管理员发送了企业微信测试消息（用户 {} - {}）", userId, name);

        // 返回测试消息内容
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("userId", userId);
        result.put("userName", name);
        result.put("role", role);
        result.put("message", sb.toString());
        result.put("sentAt", LocalDateTime.now().toString());
        return ApiResponse.ok(result);
    }

    // ── adminNotifiers 管理 ────────────────────────────────

    /** 获取当前 adminNotifiers 配置 + 有 wecom_userid 的管理员/老师列表 */
    @GetMapping("/admin-notifiers")
    public ApiResponse<Map<String, Object>> getAdminNotifiers() {
        checkAdmin();
        WeComAccounts accounts = configLoader.getAccounts();
        String current = (accounts != null && accounts.hasAdminNotifiers())
            ? accounts.getAdminNotifiers() : "";

        // 查找所有有 wecom_userid 的管理员和老师
        List<Map<String, Object>> adminUsers = userMapper.selectList(null).stream()
            .filter(u -> ("admin".equals(u.getRole()) || "teacher".equals(u.getRole()))
                && u.getWecomUserid() != null && !u.getWecomUserid().isEmpty())
            .map(u -> {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("userId", u.getId());
                item.put("realName", u.getRealName());
                item.put("role", u.getRole());
                item.put("wecomUserid", u.getWecomUserid());
                // 判断该用户是否已启用（在 adminNotifiers 列表中）
                boolean enabled = current.contains(u.getWecomUserid());
                item.put("enabled", enabled);
                return item;
            }).collect(Collectors.toList());

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("adminNotifiers", current);
        result.put("adminUsers", adminUsers);
        return ApiResponse.ok(result);
    }

    /** 更新 adminNotifiers 配置 */
    @PutMapping("/admin-notifiers")
    public ApiResponse<Void> setAdminNotifiers(@RequestBody Map<String, String> body) {
        checkAdmin();
        String notifiers = body.get("adminNotifiers");
        if (notifiers == null) {
            notifiers = "";
        }
        try {
            // 读取当前 wecom_accounts.json
            File file = new File(new File(System.getProperty("user.dir")), accountsPath);
            ObjectMapper mapper = new ObjectMapper();
            @SuppressWarnings("unchecked")
            Map<String, Object> config = mapper.readValue(file, Map.class);
            if (notifiers.isEmpty()) {
                config.remove("adminNotifiers");
            } else {
                config.put("adminNotifiers", notifiers.trim());
            }
            mapper.writerWithDefaultPrettyPrinter().writeValue(file, config);
            // 热重载配置
            configLoader.reload();
            log.info("管理员更新了 adminNotifiers = {}", notifiers);
        } catch (Exception e) {
            log.warn("更新 adminNotifiers 失败: {}", e.getMessage());
            throw new BusinessException(500, "更新配置失败: " + e.getMessage());
        }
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
