package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.StoreService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/store")
@RequiredArgsConstructor
public class StoreController {

    private final StoreService storeService;

    @PostMapping("/purchase")
    public ApiResponse<Map<String, Object>> purchase(@RequestBody Map<String, Object> request) {
        String itemId = (String) request.get("itemId");
        int quantity = request.get("quantity") instanceof Number n ? n.intValue() : 1;
        return ApiResponse.ok(storeService.purchase(getCurrentUserId(), itemId, quantity));
    }

    @GetMapping("/inventory")
    public ApiResponse<List<Map<String, Object>>> getInventory() {
        return ApiResponse.ok(storeService.getInventory(getCurrentUserId()));
    }

    @GetMapping("/active-effects")
    public ApiResponse<List<Map<String, Object>>> getActiveEffects() {
        return ApiResponse.ok(storeService.getActiveEffects(getCurrentUserId()));
    }

    @PostMapping("/use-item")
    public ApiResponse<Map<String, Object>> useItem(@RequestBody Map<String, Object> request) {
        String itemId = (String) request.get("itemId");
        int quantity = request.get("quantity") instanceof Number n ? n.intValue() : 1;
        return ApiResponse.ok(storeService.useItem(getCurrentUserId(), itemId, quantity));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
