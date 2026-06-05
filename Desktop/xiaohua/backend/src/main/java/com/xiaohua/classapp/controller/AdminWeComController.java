package com.xiaohua.classapp.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.DailyCheckin;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserTask;
import com.xiaohua.classapp.mapper.DailyCheckinMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserTaskMapper;
import com.xiaohua.classapp.service.WeComAppService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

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
     * 查询用户今天的任务状态，组装测试消息并发送。
     * 优先发送到用户的个人 wecomNotifier，未设置则使用全局 touser。
     * 同时始终发送到 adminNotifiers。
     * 此逻辑与 WeComReminderService.dailyReport() 保持一致。
     */
    private ApiResponse<Map<String, Object>> doSendTest(User user) {
        // 前置校验：企业微信必须已配置
        if (!weComAppService.isAvailable()) {
            throw new BusinessException(400, "企业微信未配置，请先在 backend/config/ 目录下配置 wecom_config.json，并设置环境变量 WECOM_SECRET");
        }

        String userWecomNotifier = user.getWecomNotifier();
        boolean hasUserNotifier = userWecomNotifier != null && !userWecomNotifier.isBlank();

        // 校验：至少要有接收人（个人通知人、全局touser、或adminNotifiers）
        if (!hasUserNotifier && !weComAppService.hasAnyRecipients()) {
            throw new BusinessException(400, "该用户未设置个人通知人，且 wecom_accounts.json 中也未配置 touser 或 adminNotifiers，无接收人可发");
        }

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

        // 发送消息（与 WeComReminderService 策略一致：优先个人 notifier，兜底全局 touser）
        String content = sb.toString();
        String recipientInfo;

        if (hasUserNotifier) {
            weComAppService.sendTextToUser(content, userWecomNotifier);
            recipientInfo = "个人通知人: " + userWecomNotifier;
            log.info("管理员发送了企业微信测试消息（用户 {} - {}）→ 个人通知人 {}", userId, name, userWecomNotifier);
        } else {
            weComAppService.sendTextToAccounts(content);
            recipientInfo = "全局 touser";
            log.info("管理员发送了企业微信测试消息（用户 {} - {}）→ 全局 touser", userId, name);
        }
        // 始终抄送 adminNotifiers
        weComAppService.sendTextToAdminNotifiers(content);

        sb.append("\n🔔 通知发送至：").append(recipientInfo).append(" + adminNotifiers\n");
        sb.append("✅ 测试通过 — ").append(LocalDateTime.now().format(DateTimeFormatter.ofPattern("HH:mm:ss")));

        // 返回测试消息内容
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("userId", userId);
        result.put("userName", name);
        result.put("role", role);
        result.put("message", sb.toString());
        result.put("sentAt", LocalDateTime.now().toString());
        return ApiResponse.ok(result);
    }

    // ── 可用通知人列表（含管理员/老师） ────────────────────────

    /** 获取所有有 wecom_userid 的用户列表（供前端选择通知人） */
    @GetMapping("/available-notifiers")
    public ApiResponse<List<Map<String, Object>>> getAvailableNotifiers() {
        checkAdmin();
        List<Map<String, Object>> result = userMapper.selectList(null).stream()
            .filter(u -> u.getWecomUserid() != null && !u.getWecomUserid().isEmpty())
            .map(u -> {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("userId", u.getId());
                item.put("realName", u.getRealName());
                item.put("role", u.getRole());
                item.put("wecomUserid", u.getWecomUserid());
                return item;
            }).collect(Collectors.toList());
        return ApiResponse.ok(result);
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
