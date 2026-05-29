package com.xiaohua.classapp.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.TaskProgressEventDTO;
import com.xiaohua.classapp.entity.DailyCheckin;
import com.xiaohua.classapp.mapper.DailyCheckinMapper;
import com.xiaohua.classapp.service.ChallengeCoinService;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.TaskService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

@Slf4j
@RestController
@RequestMapping("/api/tasks")
@RequiredArgsConstructor
public class TaskController {

    private final TaskService taskService;
    private final ChallengeCoinService challengeCoinService;
    private final DailyCheckinMapper dailyCheckinMapper;
    private final CoinService coinService;
    private final CoinSettingService coinSettingService;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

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

    // ── 每日截图打卡 ──────────────────────────────

    @GetMapping("/checkin/today")
    public ApiResponse<Map<String, Object>> getTodayCheckin() {
        Integer userId = getCurrentUserId();
        LocalDate today = LocalDate.now();

        DailyCheckin checkin = dailyCheckinMapper.selectOne(
            new LambdaQueryWrapper<DailyCheckin>()
                .eq(DailyCheckin::getUserId, userId)
                .eq(DailyCheckin::getCheckinDate, today)
        );

        int rewardAmount = coinSettingService.getValue("checkin_screenshot_reward", 3);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("checkedIn", checkin != null);
        result.put("rewardCoins", rewardAmount);
        if (checkin != null) {
            result.put("screenshotUrl", checkin.getScreenshotUrl());
            result.put("completedAt", checkin.getCreatedAt().toString());
        }

        return ApiResponse.ok(result);
    }

    @PostMapping("/checkin/screenshot")
    public ApiResponse<Map<String, Object>> screenshotCheckin(@RequestParam("file") MultipartFile file) {
        Integer userId = getCurrentUserId();
        LocalDate today = LocalDate.now();

        // 检查是否已打卡
        DailyCheckin existing = dailyCheckinMapper.selectOne(
            new LambdaQueryWrapper<DailyCheckin>()
                .eq(DailyCheckin::getUserId, userId)
                .eq(DailyCheckin::getCheckinDate, today)
        );
        if (existing != null) {
            throw new BusinessException(400, "今日已打卡");
        }

        // 上传截图
        if (file.isEmpty()) {
            throw new BusinessException(400, "请选择截图");
        }

        String originalFilename = file.getOriginalFilename();
        String extension = "";
        if (originalFilename != null && originalFilename.contains(".")) {
            extension = originalFilename.substring(originalFilename.lastIndexOf("."));
        }
        String filename = UUID.randomUUID().toString() + extension;

        try {
            Path rootPath = Paths.get(uploadDir).toAbsolutePath().normalize();
            Files.createDirectories(rootPath);
            Path targetPath = rootPath.resolve(filename);
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);
        } catch (Exception e) {
            log.error("打卡截图上传失败", e);
            throw new BusinessException(500, "截图上传失败");
        }

        String screenshotUrl = "/api/file/download/" + filename;
        int rewardAmount = coinSettingService.getValue("checkin_screenshot_reward", 3);

        // 保存打卡记录
        DailyCheckin checkin = new DailyCheckin();
        checkin.setUserId(userId);
        checkin.setScreenshotUrl(screenshotUrl);
        checkin.setCheckinDate(today);
        checkin.setRewardCoins(rewardAmount);
        checkin.setCreatedAt(LocalDateTime.now());
        dailyCheckinMapper.insert(checkin);

        // 发放金币
        coinService.addCoins(userId, rewardAmount, "daily_checkin",
                "checkin-" + today, "每日截图打卡奖励");

        log.info("用户 {} 完成每日截图打卡，奖励 {} 金币", userId, rewardAmount);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("checkedIn", true);
        result.put("screenshotUrl", screenshotUrl);
        result.put("rewardCoins", rewardAmount);

        return ApiResponse.ok(result);
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
