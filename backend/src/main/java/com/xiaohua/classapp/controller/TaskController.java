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
import com.xiaohua.classapp.service.WeComAppService;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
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
    private final WeComAppService weComAppService;
    private final UserMapper userMapper;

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
        double accuracy = body.get("accuracy") instanceof Number n ? n.doubleValue() : 0.0;
        int earned = challengeCoinService.rewardChallengeCompletion(getCurrentUserId(), lessonId, accuracy);
        return ApiResponse.ok(Map.of("earnedCoins", earned));
    }

    @PostMapping("/practice/reward")
    public ApiResponse<Map<String, Object>> rewardPractice(@RequestBody Map<String, Object> body) {
        String practiceType = (String) body.get("practiceType");
        double accuracy = body.get("accuracy") instanceof Number n ? n.doubleValue() : 0.0;
        int earned = challengeCoinService.rewardPracticeCompletion(getCurrentUserId(), practiceType, accuracy);
        return ApiResponse.ok(Map.of("earnedCoins", earned));
    }

    // ── 每日截图打卡 ──────────────────────────────

    private static final Map<String, String> CHECKIN_TYPE_LABELS = Map.of(
        "duolingo", "多邻国",
        "beiwords", "不背单词"
    );

    private static final Map<String, String> CHECKIN_TYPE_COIN_KEYS = Map.of(
        "duolingo", "checkin_duolingo_reward",
        "beiwords", "checkin_beiwords_reward"
    );

    @GetMapping("/checkin/today")
    public ApiResponse<Map<String, Object>> getTodayCheckin(@RequestParam(value = "type", required = false) String type) {
        Integer userId = getCurrentUserId();
        LocalDate today = LocalDate.now();

        Map<String, Object> result = new LinkedHashMap<>();

        if (type != null) {
            DailyCheckin checkin = dailyCheckinMapper.selectOne(
                new LambdaQueryWrapper<DailyCheckin>()
                    .eq(DailyCheckin::getUserId, userId)
                    .eq(DailyCheckin::getCheckinDate, today)
                    .eq(DailyCheckin::getCheckinType, type)
            );
            String coinKey = CHECKIN_TYPE_COIN_KEYS.getOrDefault(type, "checkin_screenshot_reward");
            int rewardAmount = coinSettingService.getValue(coinKey, 3);
            result.put("checkedIn", checkin != null);
            result.put("rewardCoins", rewardAmount);
            if (checkin != null) {
                result.put("screenshotUrl", checkin.getScreenshotUrl());
                result.put("completedAt", checkin.getCreatedAt().toString());
            }
        } else {
            for (String t : CHECKIN_TYPE_LABELS.keySet()) {
                DailyCheckin checkin = dailyCheckinMapper.selectOne(
                    new LambdaQueryWrapper<DailyCheckin>()
                        .eq(DailyCheckin::getUserId, userId)
                        .eq(DailyCheckin::getCheckinDate, today)
                        .eq(DailyCheckin::getCheckinType, t)
                );
                String coinKey = CHECKIN_TYPE_COIN_KEYS.getOrDefault(t, "checkin_screenshot_reward");
                int rewardAmount = coinSettingService.getValue(coinKey, 3);
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("checkedIn", checkin != null);
                item.put("rewardCoins", rewardAmount);
                if (checkin != null) {
                    item.put("screenshotUrl", checkin.getScreenshotUrl());
                    item.put("completedAt", checkin.getCreatedAt().toString());
                }
                result.put(t, item);
            }
        }

        return ApiResponse.ok(result);
    }

    @PostMapping("/checkin/screenshot")
    public ApiResponse<Map<String, Object>> screenshotCheckin(
            @RequestParam("file") MultipartFile file,
            @RequestParam("type") String type) {
        Integer userId = getCurrentUserId();
        LocalDate today = LocalDate.now();

        if (!CHECKIN_TYPE_LABELS.containsKey(type)) {
            throw new BusinessException(400, "无效的打卡类型: " + type);
        }

        DailyCheckin existing = dailyCheckinMapper.selectOne(
            new LambdaQueryWrapper<DailyCheckin>()
                .eq(DailyCheckin::getUserId, userId)
                .eq(DailyCheckin::getCheckinDate, today)
                .eq(DailyCheckin::getCheckinType, type)
        );
        if (existing != null) {
            throw new BusinessException(400, "今日已打卡");
        }

        if (file.isEmpty()) {
            throw new BusinessException(400, "请选择截图");
        }

        // 扩展名白名单：截图上传只允许图片，防止上传 html/svg 等经 inline 渲染造成 XSS
        String extension = FileController.safeImageExtension(file.getOriginalFilename());
        if (extension == null) {
            throw new BusinessException(400, "截图仅支持图片格式（jpg/jpeg/png/webp/gif/bmp/heic）");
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
        String coinKey = CHECKIN_TYPE_COIN_KEYS.getOrDefault(type, "checkin_screenshot_reward");
        int rewardAmount = coinSettingService.getValue(coinKey, 3);
        String label = CHECKIN_TYPE_LABELS.get(type);

        DailyCheckin checkin = new DailyCheckin();
        checkin.setUserId(userId);
        checkin.setCheckinType(type);
        checkin.setScreenshotUrl(screenshotUrl);
        checkin.setCheckinDate(today);
        checkin.setRewardCoins(rewardAmount);
        checkin.setCreatedAt(LocalDateTime.now());
        dailyCheckinMapper.insert(checkin);

        coinService.addCoins(userId, rewardAmount, "daily_checkin_" + type,
                "checkin-" + type + "-" + today, "每日" + label + "截图打卡奖励");

        log.info("用户 {} 完成每日{}截图打卡，奖励 {} 金币", userId, label, rewardAmount);

        // 异步推送打卡通知到企业微信（发给用户个人通知人）
        try {
            User userInfo = userMapper.selectById(userId);
            String userName = (userInfo != null && userInfo.getRealName() != null)
                ? userInfo.getRealName() : ("用户" + userId);
            String notifier = (userInfo != null) ? userInfo.getWecomNotifier() : null;

            if (notifier != null && !notifier.isBlank()) {
                String text = "📸 " + userName + " 同学完成了" + label + "打卡";
                weComAppService.sendTextToUserAsync(text, notifier);

                // 再发图片（异步）
                try {
                    Path imagePath = Paths.get(uploadDir, filename).toAbsolutePath().normalize();
                    if (Files.exists(imagePath) && Files.size(imagePath) <= 2 * 1024 * 1024) {
                        byte[] imageBytes = Files.readAllBytes(imagePath);
                        weComAppService.sendImageToUserAsync(imageBytes, notifier);
                    } else if (Files.exists(imagePath)) {
                        log.warn("打卡图片超过 2MB，仅发送文字通知");
                        weComAppService.sendTextToUserAsync(
                            "📸 " + userName + " 完成了" + label + "打卡（图片超过大小限制，请在 APP 内查看）",
                            notifier
                        );
                    }
                } catch (Exception imgEx) {
                    log.warn("读取打卡图片失败，仅发送文字通知: {}", imgEx.getMessage());
                    weComAppService.sendTextToUserAsync(text, notifier);
                }
            } else {
                log.info("用户 {} 未设置通知人，跳过打卡通知", userId);
            }
        } catch (Exception notifyEx) {
            log.warn("发送打卡通知失败: {}", notifyEx.getMessage());
        }

        // 打卡可能是当天最后一个完成动作，补做一次今日全部任务检查
        taskService.checkAndNotifyCompletion(userId);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("checkedIn", true);
        result.put("screenshotUrl", screenshotUrl);
        result.put("rewardCoins", rewardAmount);

        return ApiResponse.ok(result);
    }

    private Integer getCurrentUserId() {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null) {
            throw new BusinessException(401, "未认证");
        }
        Object principal = auth.getPrincipal();
        if (principal == null) {
            throw new BusinessException(401, "未认证");
        }
        return Integer.valueOf(principal.toString());
    }
}
