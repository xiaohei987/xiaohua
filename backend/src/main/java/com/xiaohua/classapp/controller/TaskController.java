package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.TaskProgressEventDTO;
import com.xiaohua.classapp.service.ChallengeCoinService;
import com.xiaohua.classapp.service.TaskService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/tasks")
@RequiredArgsConstructor
public class TaskController {

    private final TaskService taskService;
    private final ChallengeCoinService challengeCoinService;

    @GetMapping("/today")
    public ApiResponse<Map<String, Object>> getTodayTasks() {
        return ApiResponse.ok(taskService.getTodayTasks(getCurrentUserId()));
    }

    @PostMapping("/report")
    public ApiResponse<Void> reportProgress(@RequestBody TaskProgressEventDTO event) {
        taskService.handleProgressEvent(getCurrentUserId(), event);
        return ApiResponse.ok(null);
    }

    @PostMapping("/challenge/reward")
    public ApiResponse<Map<String, Object>> rewardChallenge(@RequestBody Map<String, Object> body) {
        String lessonId = (String) body.get("lessonId");
        double accuracy = ((Number) body.get("accuracy")).doubleValue();
        int earned = challengeCoinService.rewardChallengeCompletion(getCurrentUserId(), lessonId, accuracy);
        return ApiResponse.ok(Map.of("earnedCoins", earned));
    }

    @PostMapping("/practice/reward")
    public ApiResponse<Map<String, Object>> rewardPractice(@RequestBody Map<String, Object> body) {
        String practiceType = (String) body.get("practiceType");
        double accuracy = ((Number) body.get("accuracy")).doubleValue();
        int earned = challengeCoinService.rewardPracticeCompletion(getCurrentUserId(), practiceType, accuracy);
        return ApiResponse.ok(Map.of("earnedCoins", earned));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
