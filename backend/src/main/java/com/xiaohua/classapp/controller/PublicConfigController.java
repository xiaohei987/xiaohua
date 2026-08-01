package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.CoinSettingService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/config")
@RequiredArgsConstructor
public class PublicConfigController {

    private final CoinSettingService coinSettingService;

    @GetMapping("/practice-thresholds")
    public ApiResponse<Map<String, Integer>> getPracticeThresholds() {
        Map<String, Integer> thresholds = new LinkedHashMap<>();
        thresholds.put("recite_accuracy_threshold",
                coinSettingService.getValue("recite_accuracy_threshold", 60));
        thresholds.put("practice_accuracy_threshold",
                coinSettingService.getValue("practice_accuracy_threshold", 60));
        thresholds.put("math_calc_accuracy_threshold",
                coinSettingService.getValue("math_calc_accuracy_threshold", 60));
        thresholds.put("poem_recite_accuracy_threshold",
                coinSettingService.getValue("poem_recite_accuracy_threshold", 60));
        thresholds.put("poem_dictation_accuracy_threshold",
                coinSettingService.getValue("poem_dictation_accuracy_threshold", 60));
        thresholds.put("sentence_display_seconds",
                coinSettingService.getValue("sentence_display_seconds", 60));
        thresholds.put("challenge_accuracy_threshold",
                coinSettingService.getValue("challenge_accuracy_threshold", 70));
        return ApiResponse.ok(thresholds);
    }
}
