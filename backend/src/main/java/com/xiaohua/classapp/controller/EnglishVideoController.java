package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.EnglishVideoVO;
import com.xiaohua.classapp.dto.GenerateMathQuizRequest;
import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.service.EnglishVideoQuizService;
import com.xiaohua.classapp.service.EnglishVideoService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/challenge/english")
@RequiredArgsConstructor
public class EnglishVideoController {
    private final EnglishVideoService englishVideoService;
    private final EnglishVideoQuizService englishVideoQuizService;

    @GetMapping("/videos")
    public ApiResponse<List<EnglishVideoVO>> listVideos() {
        return ApiResponse.ok(englishVideoService.listVideos(getCurrentUserId()));
    }

    @PostMapping("/videos/{videoId}/watched")
    public ApiResponse<Void> markWatched(@PathVariable String videoId) {
        englishVideoService.markWatched(getCurrentUserId(), videoId);
        return ApiResponse.ok(null);
    }

    @PostMapping("/quiz/generate")
    public ApiResponse<List<GeneratedQuizQuestion>> generateQuiz(
            @Valid @RequestBody GenerateMathQuizRequest request) {
        return ApiResponse.ok(englishVideoQuizService.generateQuiz(getCurrentUserId(), request.getVideoId()));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
