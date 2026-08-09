package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.BiologyReciteService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/biology-recite")
@RequiredArgsConstructor
public class BiologyReciteController {

    private final BiologyReciteService biologyReciteService;

    private Long currentUserId() {
        return Long.valueOf(SecurityContextHolder.getContext()
                .getAuthentication().getPrincipal().toString());
    }

    @GetMapping("/today")
    public ApiResponse<Map<String, Object>> getToday() {
        return ApiResponse.ok(biologyReciteService.getToday(currentUserId()));
    }

    @PostMapping("/complete")
    public ApiResponse<Map<String, Object>> complete(@RequestBody Map<String, Object> body) {
        Long pointId = ((Number) body.get("pointId")).longValue();
        Double fill = body.get("fillAccuracy") == null ? null : ((Number) body.get("fillAccuracy")).doubleValue();
        Double recite = body.get("reciteAccuracy") == null ? null : ((Number) body.get("reciteAccuracy")).doubleValue();
        Double dict = body.get("dictationAccuracy") == null ? null : ((Number) body.get("dictationAccuracy")).doubleValue();
        return ApiResponse.ok(biologyReciteService.complete(currentUserId(), pointId, fill, recite, dict));
    }

    @GetMapping("/progress")
    public ApiResponse<Map<String, Object>> getProgress() {
        return ApiResponse.ok(biologyReciteService.getProgress(currentUserId()));
    }

    @GetMapping("/points")
    public ApiResponse<Map<String, Object>> getPoints(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "50") int size) {
        return ApiResponse.ok(biologyReciteService.getPoints(currentUserId(), page, size));
    }

    @GetMapping("/settings")
    public ApiResponse<Map<String, Object>> getSettings() {
        return ApiResponse.ok(biologyReciteService.getSettings());
    }
}
