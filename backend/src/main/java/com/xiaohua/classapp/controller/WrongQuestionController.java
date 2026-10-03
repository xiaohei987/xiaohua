package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.*;
import com.xiaohua.classapp.entity.WrongQuestion;
import com.xiaohua.classapp.service.WrongQuestionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/wrong-questions")
@RequiredArgsConstructor
public class WrongQuestionController {

    private final WrongQuestionService wrongQuestionService;

    private Integer getCurrentUserId() {
        return Integer.valueOf(
            SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString()
        );
    }

    @PostMapping
    public ApiResponse<String> addWrongQuestion(@RequestBody WrongQuestion question) {
        question.setUserId(getCurrentUserId());
        wrongQuestionService.addWrongQuestion(question);
        return ApiResponse.ok("ok");
    }

    @GetMapping("/stats")
    public ApiResponse<Map<String, Integer>> getStats() {
        return ApiResponse.ok(wrongQuestionService.getStats(getCurrentUserId()));
    }

    @GetMapping("/list")
    public ApiResponse<List<WrongQuestion>> listBySubject(
            @RequestParam String subjectId,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ApiResponse.ok(wrongQuestionService.listBySubject(getCurrentUserId(), subjectId, page, size));
    }

    @DeleteMapping("/{id}")
    public ApiResponse<String> deleteWrongQuestion(@PathVariable Long id) {
        wrongQuestionService.deleteWrongQuestion(getCurrentUserId(), id);
        return ApiResponse.ok("ok");
    }

    @PostMapping("/training")
    public ApiResponse<Map<String, Object>> startTraining(@RequestBody @Valid TrainingStartRequest request) {
        return ApiResponse.ok(wrongQuestionService.startTraining(getCurrentUserId(), request.getSubjectId()));
    }

    @GetMapping("/training/{sessionId}")
    public ApiResponse<List<Map<String, Object>>> getTrainingQuestions(@PathVariable String sessionId) {
        return ApiResponse.ok(wrongQuestionService.getTrainingQuestions(getCurrentUserId(), sessionId));
    }

    @PostMapping("/training/submit")
    public ApiResponse<Map<String, Object>> submitAnswer(@RequestBody @Valid TrainingSubmitRequest request) {
        return ApiResponse.ok(wrongQuestionService.submitAnswer(
            getCurrentUserId(), request.getSessionId(), request.getQuestionOrder(), request.getUserAnswer()));
    }

    @PostMapping("/training/finish")
    public ApiResponse<TrainingResultDTO> finishTraining(@RequestBody @Valid TrainingFinishRequest request) {
        return ApiResponse.ok(wrongQuestionService.finishTraining(getCurrentUserId(), request.getSessionId()));
    }
}
