package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.MathVideoVO;
import com.xiaohua.classapp.service.MathVideoService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/challenge/math")
@RequiredArgsConstructor
public class MathVideoController {

    private final MathVideoService mathVideoService;

    @GetMapping("/videos")
    public ApiResponse<List<MathVideoVO>> listVideos() {
        return ApiResponse.ok(mathVideoService.listVideos(getCurrentUserId()));
    }

    @PostMapping("/videos/{videoId}/watched")
    public ApiResponse<Void> markWatched(@PathVariable String videoId) {
        mathVideoService.markWatched(getCurrentUserId(), videoId);
        return ApiResponse.ok(null);
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
