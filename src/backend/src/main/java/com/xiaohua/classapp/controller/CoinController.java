package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.CoinService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/coins")
@RequiredArgsConstructor
public class CoinController {

    private final CoinService coinService;

    @GetMapping("/balance")
    public ApiResponse<Map<String, Integer>> getBalance() {
        int balance = coinService.getBalance(getCurrentUserId());
        return ApiResponse.ok(Map.of("balance", balance));
    }

    @GetMapping("/transactions")
    public ApiResponse<Map<String, Object>> getTransactions(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ApiResponse.ok(coinService.getTransactions(getCurrentUserId(), page, size));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
