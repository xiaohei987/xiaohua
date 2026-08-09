package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.PoliticsReciteService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/politics-recite")
@RequiredArgsConstructor
public class PoliticsReciteController {

    private final PoliticsReciteService politicsReciteService;

    private Long currentUserId() {
        return Long.valueOf(SecurityContextHolder.getContext()
                .getAuthentication().getPrincipal().toString());
    }

    @GetMapping("/today")
    public ApiResponse<Map<String, Object>> getToday() {
        return ApiResponse.ok(politicsReciteService.getToday(currentUserId()));
    }

    @PostMapping("/complete")
    public ApiResponse<Map<String, Object>> complete(@RequestBody Map<String, Object> body) {
        Long pointId = ((Number) body.get("pointId")).longValue();
        Double fill = body.get("fillAccuracy") == null ? null : ((Number) body.get("fillAccuracy")).doubleValue();
        Double recite = body.get("reciteAccuracy") == null ? null : ((Number) body.get("reciteAccuracy")).doubleValue();
        Double dict = body.get("dictationAccuracy") == null ? null : ((Number) body.get("dictationAccuracy")).doubleValue();
        return ApiResponse.ok(politicsReciteService.complete(currentUserId(), pointId, fill, recite, dict));
    }

    @GetMapping("/progress")
    public ApiResponse<Map<String, Object>> getProgress() {
        return ApiResponse.ok(politicsReciteService.getProgress(currentUserId()));
    }

    @GetMapping("/points")
    public ApiResponse<Map<String, Object>> getPoints(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "50") int size) {
        return ApiResponse.ok(politicsReciteService.getPoints(currentUserId(), page, size));
    }

    @GetMapping("/settings")
    public ApiResponse<Map<String, Object>> getSettings() {
        return ApiResponse.ok(politicsReciteService.getSettings());
    }
}
