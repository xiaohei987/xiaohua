package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.GenerateMathQuizRequest;
import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.dto.MathVideoVO;
import com.xiaohua.classapp.service.MathVideoQuizService;
import com.xiaohua.classapp.service.MathVideoService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/challenge/math")
@RequiredArgsConstructor
public class MathVideoController {

    private final MathVideoService mathVideoService;
    private final MathVideoQuizService mathVideoQuizService;

    @GetMapping("/videos")
    public ApiResponse<List<MathVideoVO>> listVideos(
            @RequestParam(value = "grade", defaultValue = "7") Integer grade) {
        return ApiResponse.ok(mathVideoService.listVideos(getCurrentUserId(), grade));
    }

    @GetMapping("/videos/{videoId}/subtitles")
    public ApiResponse<String> getSubtitles(@PathVariable String videoId) {
        return ApiResponse.ok(mathVideoService.getSubtitleJson(videoId));
    }

    @PostMapping("/videos/{videoId}/watched")
    public ApiResponse<Void> markWatched(@PathVariable String videoId) {
        mathVideoService.markWatched(getCurrentUserId(), videoId);
        return ApiResponse.ok(null);
    }

    @PostMapping("/quiz/generate")
    public ApiResponse<List<GeneratedQuizQuestion>> generateQuiz(
            @Valid @RequestBody GenerateMathQuizRequest request) {
        return ApiResponse.ok(mathVideoQuizService.generateQuiz(getCurrentUserId(), request.getVideoId()));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
