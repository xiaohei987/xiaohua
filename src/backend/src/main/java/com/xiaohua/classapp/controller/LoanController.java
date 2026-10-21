package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.LoanService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.Map;

/**
 * 用户端贷款接口（JWT 鉴权）。
 */
@RestController
@RequestMapping("/api/loan")
@RequiredArgsConstructor
public class LoanController {

    private final LoanService loanService;

    /** 贷款首页：额度、进行中贷款、可选期限/利率、是否可申请 */
    @GetMapping("/info")
    public ApiResponse<Map<String, Object>> info() {
        return ApiResponse.ok(loanService.getMyLoanInfo(getCurrentUserId()));
    }

    /** 申请借款 */
    @PostMapping("/apply")
    public ApiResponse<Map<String, Object>> apply(@RequestBody Map<String, Object> body) {
        // principal 缺失/非数字、termDays 缺失时给 400，而不是 NPE/格式异常 500
        Object principalRaw = body.get("principal");
        BigDecimal principal;
        try {
            principal = new BigDecimal(String.valueOf(principalRaw));
        } catch (NumberFormatException e) {
            principal = BigDecimal.ZERO;
        }
        int termDays = body.get("termDays") instanceof Number n ? n.intValue() : 0;
        String channel = (String) body.get("channel");
        Map<String, Object> detail = loanService.apply(getCurrentUserId(), principal, termDays, channel);
        return ApiResponse.ok(Map.of("loan", detail, "message", "借款申请已提交，等待放款"));
    }

    /** 我的贷款列表 */
    @GetMapping("/loans")
    public ApiResponse<Map<String, Object>> loans(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ApiResponse.ok(loanService.getMyLoans(getCurrentUserId(), page, size));
    }

    /** 单笔贷款详情（含分期计划） */
    @GetMapping("/loans/{id}")
    public ApiResponse<Map<String, Object>> detail(@PathVariable Integer id) {
        return ApiResponse.ok(loanService.getLoanDetail(getCurrentUserId(), id));
    }

    /** 主动还一期 */
    @PostMapping("/installments/{id}/repay")
    public ApiResponse<Map<String, Object>> repay(@PathVariable Integer id) {
        return ApiResponse.ok(loanService.repayInstallment(getCurrentUserId(), id));
    }

    /** 取消待放款贷款 */
    @PostMapping("/loans/{id}/cancel")
    public ApiResponse<Void> cancel(@PathVariable Integer id) {
        loanService.cancelPending(getCurrentUserId(), id);
        return ApiResponse.ok("已取消，额度已释放", null);
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
