package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.service.LoanService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 管理员贷款管理：贷款列表、手动补单放款。
 */
@RestController
@RequestMapping("/api/admin/loan")
@RequiredArgsConstructor
public class AdminLoanController {

    private final LoanService loanService;
    private final UserMapper userMapper;

    /** 贷款列表（可按状态过滤） */
    @GetMapping("/loans")
    public ApiResponse<Map<String, Object>> list(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String status) {
        checkAdmin();
        return ApiResponse.ok(loanService.adminListLoans(page, size, status));
    }

    /** 手动标记放款成功（监控端失效时补单，随后自动生成分期并计息） */
    @PostMapping("/loans/{id}/mark-disbursed")
    public ApiResponse<Void> markDisbursed(@PathVariable Integer id) {
        checkAdmin();
        boolean ok = loanService.adminMarkDisbursed(id);
        if (!ok) {
            // 已取消/已结清等终态未执行放款，不能向管理员误报成功
            throw new BusinessException(409, "该借款已是终态（已取消/已结清），未执行放款");
        }
        return ApiResponse.ok("已标记为放款成功", null);
    }

    private void checkAdmin() {
        Integer userId = Integer.valueOf(
            SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString());
        User user = userMapper.selectById(userId);
        if (user == null || !"admin".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
    }
}
