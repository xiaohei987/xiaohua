package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.AntiCheatProctor;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.AntiCheatProctorMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.WeComAppService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.*;

@RestController
@RequestMapping("/api/admin/anti-cheat")
@RequiredArgsConstructor
public class AdminAntiCheatController {
    private final AppSettingService appSettingService;
    private final AntiCheatProctorMapper proctorMapper;
    private final UserMapper userMapper;
    private final WeComAppService weComAppService;

    @GetMapping("/config")
    public ApiResponse<Map<String, Object>> config() {
        checkAdmin();
        int value;
        try { value = Integer.parseInt(appSettingService.getString("anti_cheat_max_violations", "3")); }
        catch (NumberFormatException ignored) { value = 3; }
        return ApiResponse.ok(Map.of("maxViolations", Math.max(1, Math.min(10, value))));
    }

    @PutMapping("/config")
    public ApiResponse<Void> updateConfig(@RequestBody Map<String, Object> body) {
        checkAdmin();
        Object raw = body.get("maxViolations");
        if (!(raw instanceof Number number) || number.intValue() < 1 || number.intValue() > 10) {
            throw new BusinessException(400, "违规次数必须为 1 到 10");
        }
        appSettingService.updateSettings(Map.of("anti_cheat_max_violations", String.valueOf(number.intValue())));
        return ApiResponse.ok(null);
    }

    @GetMapping("/proctors")
    public ApiResponse<List<Map<String, Object>>> listBindings() {
        checkAdmin();
        List<Map<String, Object>> result = new ArrayList<>();
        for (User user : userMapper.selectList(null)) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("userId", user.getId());
            item.put("username", user.getUsername());
            item.put("realName", user.getRealName());
            item.put("role", user.getRole());
            item.put("wecomUserid", user.getWecomUserid());
            item.put("proctors", proctorMapper.selectByStudentUserId(user.getId()).stream()
                    .map(AntiCheatProctor::getProctorWecomUserid).toList());
            result.add(item);
        }
        return ApiResponse.ok(result);
    }

    @PutMapping("/proctors/{userId}")
    @Transactional
    public ApiResponse<Void> replaceBinding(@PathVariable Long userId,
                                             @RequestBody Map<String, Object> body) {
        Long adminId = checkAdmin();
        if (userMapper.selectById(userId) == null) throw new BusinessException(404, "用户不存在");
        Object raw = body.get("wecomUserids");
        if (!(raw instanceof List<?> list)) throw new BusinessException(400, "监考人列表格式错误");
        LinkedHashSet<String> values = new LinkedHashSet<>();
        for (Object value : list) {
            String id = String.valueOf(value).trim();
            if (!id.isEmpty()) values.add(id);
        }
        if (values.isEmpty()) throw new BusinessException(400, "请至少设置一位监考人");
        proctorMapper.deleteByStudentUserId(userId);
        for (String value : values) {
            AntiCheatProctor proctor = new AntiCheatProctor();
            proctor.setStudentUserId(userId);
            proctor.setProctorWecomUserid(value);
            proctor.setCreatedBy(adminId);
            proctor.setCreatedAt(LocalDateTime.now());
            proctorMapper.insert(proctor);
        }
        return ApiResponse.ok(null);
    }

    @DeleteMapping("/proctors/{userId}")
    public ApiResponse<Void> clearBinding(@PathVariable Long userId) {
        checkAdmin();
        proctorMapper.deleteByStudentUserId(userId);
        return ApiResponse.ok(null);
    }

    @PostMapping("/proctors/{userId}/test")
    public ApiResponse<Map<String, Object>> test(@PathVariable Long userId) {
        checkAdmin();
        User user = userMapper.selectById(userId);
        if (user == null) throw new BusinessException(404, "用户不存在");
        String recipients = proctorMapper.selectByStudentUserId(userId).stream()
                .map(AntiCheatProctor::getProctorWecomUserid).distinct()
                .reduce((a, b) -> a + "|" + b).orElse("");
        if (recipients.isBlank()) throw new BusinessException(400, "该用户未设置监考人");
        String name = user.getRealName() != null && !user.getRealName().isBlank()
                ? user.getRealName() : user.getUsername();
        String accountLabel = "admin".equals(user.getRole()) ? "管理员测试账号" : "学生";
        boolean sent = weComAppService.trySendTextToUser(
                "防作弊监考测试\n" + accountLabel + "：" + name + "\n状态：监考人配置有效", recipients);
        if (!sent) throw new BusinessException(502, "企业微信发送失败，请检查配置");
        return ApiResponse.ok(Map.of("sent", true, "recipientCount", recipients.split("\\|").length));
    }

    private Long checkAdmin() {
        Long userId = Long.valueOf(SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString());
        User user = userMapper.selectById(userId);
        if (user == null || !"admin".equals(user.getRole())) throw new BusinessException(403, "无权限访问");
        return userId;
    }
}
