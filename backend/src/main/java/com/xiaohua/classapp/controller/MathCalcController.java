package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.GenerateMathCalcRequest;
import com.xiaohua.classapp.entity.MathCalcProblem;
import com.xiaohua.classapp.service.MathCalcService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/math-calc")
@RequiredArgsConstructor
public class MathCalcController {

    private final MathCalcService mathCalcService;

    @GetMapping("/grade-semesters")
    public ApiResponse<List<Map<String, Object>>> getGradeSemesters() {
        return ApiResponse.ok(mathCalcService.getGradeSemesters());
    }

    @GetMapping("/problems/{gradeSemester}")
    public ApiResponse<List<MathCalcProblem>> getProblems(@PathVariable String gradeSemester) {
        return ApiResponse.ok(mathCalcService.getProblems(gradeSemester));
    }

    @PostMapping("/generate")
    public ApiResponse<List<MathCalcProblem>> generateProblems(
            @Valid @RequestBody GenerateMathCalcRequest request) {
        return ApiResponse.ok(mathCalcService.generateProblems(request.getGrade()));
    }
}
