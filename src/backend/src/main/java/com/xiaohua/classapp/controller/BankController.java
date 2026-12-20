package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.BankService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/bank")
@RequiredArgsConstructor
public class BankController {

    private final BankService bankService;

    @GetMapping("/account")
    public ApiResponse<Map<String, Object>> getAccount() {
        return ApiResponse.ok(bankService.getAccountDetail(getCurrentUserId()));
    }

    @PostMapping("/deposit")
    public ApiResponse<Map<String, Object>> deposit(@RequestBody Map<String, Object> request) {
        String accountType = (String) request.get("accountType");
        // 非数字/缺失时落到 0，由 service 的 amount<=0 校验返回 400，而不是 NPE 500
        int amount = request.get("amount") instanceof Number n ? n.intValue() : 0;
        bankService.deposit(getCurrentUserId(), accountType, amount);
        // 返回完整账户详情（含预计下次利息计算），保证前端存入后立即看到利息变化，
        // 而不是要重新进入页面才刷新。直接返回实体会缺失 currentInterest/fixedInterest 等动态字段。
        return ApiResponse.ok(Map.of(
                "account", bankService.getAccountDetail(getCurrentUserId()),
                "message", "存入成功"
        ));
    }

    @PostMapping("/withdraw")
    public ApiResponse<Map<String, Object>> withdraw(@RequestBody Map<String, Object> request) {
        String accountType = (String) request.get("accountType");
        int amount = request.get("amount") instanceof Number n ? n.intValue() : 0;
        bankService.withdraw(getCurrentUserId(), accountType, amount);
        return ApiResponse.ok(Map.of(
                "account", bankService.getAccountDetail(getCurrentUserId()),
                "message", "转出成功"
        ));
    }

    @GetMapping("/transactions")
    public ApiResponse<Map<String, Object>> getTransactions(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ApiResponse.ok(bankService.getTransactions(getCurrentUserId(), page, size));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
