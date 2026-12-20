package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.ProtectedReciteCompletionRequest;
import com.xiaohua.classapp.common.ReciteSubject;
import com.xiaohua.classapp.service.SubjectReciteService;
import com.xiaohua.classapp.service.ProtectedReciteCompletionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/geography-recite")
@RequiredArgsConstructor
public class GeographyReciteController {

    private final SubjectReciteService reciteService;
    private final ProtectedReciteCompletionService protectedCompletionService;

    private static final ReciteSubject SUBJECT = ReciteSubject.GEOGRAPHY;

    private Long currentUserId() {
        return Long.valueOf(SecurityContextHolder.getContext()
                .getAuthentication().getPrincipal().toString());
    }

    @GetMapping("/today")
    public ApiResponse<Map<String, Object>> getToday() {
        return ApiResponse.ok(reciteService.getToday(SUBJECT, currentUserId()));
    }

    @PostMapping("/complete")
    public ApiResponse<Map<String, Object>> complete(@Valid @RequestBody ProtectedReciteCompletionRequest body) {
        return ApiResponse.ok(protectedCompletionService.complete(currentUserId(), "geography", body));
    }

    @GetMapping("/progress")
    public ApiResponse<Map<String, Object>> getProgress() {
        return ApiResponse.ok(reciteService.getProgress(SUBJECT, currentUserId()));
    }

    @GetMapping("/points")
    public ApiResponse<Map<String, Object>> getPoints(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "50") int size) {
        return ApiResponse.ok(reciteService.getPoints(SUBJECT, currentUserId(), page, size));
    }

    @GetMapping("/settings")
    public ApiResponse<Map<String, Object>> getSettings() {
        return ApiResponse.ok(reciteService.getSettings());
    }
}
