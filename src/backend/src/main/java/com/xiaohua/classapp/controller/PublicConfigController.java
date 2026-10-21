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

    /** 针对练习·数学计算各年级是否默认开放（true=默认开放，false=按学习闯关进度解锁） */
    @GetMapping("/math-calc-grades")
    public ApiResponse<Map<String, Boolean>> getMathCalcGrades() {
        Map<String, Boolean> grades = new LinkedHashMap<>();
        grades.put("7", coinSettingService.getValue("math_calc_grade_7_default_open", 1) == 1);
        grades.put("8", coinSettingService.getValue("math_calc_grade_8_default_open", 0) == 1);
        grades.put("9", coinSettingService.getValue("math_calc_grade_9_default_open", 0) == 1);
        return ApiResponse.ok(grades);
    }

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
