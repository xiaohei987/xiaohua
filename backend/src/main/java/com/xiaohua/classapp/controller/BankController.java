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
        int amount = ((Number) request.get("amount")).intValue();
        return ApiResponse.ok(Map.of(
                "account", bankService.deposit(getCurrentUserId(), accountType, amount),
                "message", "存入成功"
        ));
    }

    @PostMapping("/withdraw")
    public ApiResponse<Map<String, Object>> withdraw(@RequestBody Map<String, Object> request) {
        String accountType = (String) request.get("accountType");
        int amount = ((Number) request.get("amount")).intValue();
        return ApiResponse.ok(Map.of(
                "account", bankService.withdraw(getCurrentUserId(), accountType, amount),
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
