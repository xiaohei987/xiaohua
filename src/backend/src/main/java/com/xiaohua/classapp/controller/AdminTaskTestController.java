package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.service.TaskService;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 管理员任务测试工具。
 *
 * 提供两个接口方便测试通知流程：
 * 1. 刷新指定用户的所有任务
 * 2. 更换某个特定任务
 */
@RestController
@RequestMapping("/api/admin/tasks")
@RequiredArgsConstructor
public class AdminTaskTestController {

    private static final Logger log = LoggerFactory.getLogger(AdminTaskTestController.class);

    private final TaskService taskService;
    private final UserMapper userMapper;

    /** 刷新指定用户当天的所有任务（删除后重新生成） */
    @PostMapping("/refresh/{userId}")
    public ApiResponse<Map<String, Object>> refreshUserTasks(@PathVariable Integer userId) {
        checkAdmin();
        User user = userMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(404, "用户不存在");
        }
        log.info("管理员刷新用户 {} 的任务", userId);
        Map<String, Object> result = taskService.refreshTodayTasks(userId);
        return ApiResponse.ok(result);
    }

    /** 更换指定任务为另一个随机任务 */
    @PostMapping("/swap")
    public ApiResponse<Map<String, Object>> swapTask(@RequestBody Map<String, Object> body) {
        checkAdmin();
        // 非数字/缺失时给出 400，而不是 NPE 500
        Integer userId = body.get("userId") instanceof Number n ? n.intValue() : null;
        if (userId == null) {
            throw new BusinessException(400, "userId 不能为空");
        }
        String taskId = (String) body.get("taskId");
        if (taskId == null || taskId.isBlank()) {
            throw new BusinessException(400, "taskId 不能为空");
        }
        log.info("管理员更换用户 {} 的任务 {}", userId, taskId);
        Map<String, Object> result = taskService.swapTask(userId, taskId);
        return ApiResponse.ok(result);
    }

    private void checkAdmin() {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getPrincipal() == null) {
            throw new BusinessException(401, "未认证");
        }
        Integer userId = Integer.valueOf(auth.getPrincipal().toString());
        User user = userMapper.selectById(userId);
        if (user == null || !"admin".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
    }
}
