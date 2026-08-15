package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.ChineseVideoVO;
import com.xiaohua.classapp.dto.GenerateMathQuizRequest;
import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.service.ChineseVideoQuizService;
import com.xiaohua.classapp.service.ChineseVideoService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/challenge/chinese")
@RequiredArgsConstructor
public class ChineseVideoController {

    private final ChineseVideoService chineseVideoService;
    private final ChineseVideoQuizService chineseVideoQuizService;

    @GetMapping("/videos")
    public ApiResponse<List<ChineseVideoVO>> listVideos() {
        return ApiResponse.ok(chineseVideoService.listVideos(getCurrentUserId()));
    }

    @GetMapping("/videos/{videoId}/subtitles")
    public ApiResponse<String> getSubtitles(@PathVariable String videoId) {
        return ApiResponse.ok(chineseVideoService.getSubtitleJson(videoId));
    }

    @PostMapping("/videos/{videoId}/watched")
    public ApiResponse<Void> markWatched(@PathVariable String videoId) {
        chineseVideoService.markWatched(getCurrentUserId(), videoId);
        return ApiResponse.ok(null);
    }

    @PostMapping("/quiz/generate")
    public ApiResponse<List<GeneratedQuizQuestion>> generateQuiz(
            @Valid @RequestBody GenerateMathQuizRequest request) {
        return ApiResponse.ok(chineseVideoQuizService.generateQuiz(getCurrentUserId(), request.getVideoId()));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
