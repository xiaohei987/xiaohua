package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.ExamHistoryItemVO;
import com.xiaohua.classapp.dto.FinishExamRequest;
import com.xiaohua.classapp.dto.GeneratePaperRequest;
import com.xiaohua.classapp.dto.RandomPaperDTO;
import com.xiaohua.classapp.dto.StartExamRequest;
import com.xiaohua.classapp.dto.SubmitAnswerRequest;
import com.xiaohua.classapp.entity.ExamPaper;
import com.xiaohua.classapp.entity.ExamUserResult;
import com.xiaohua.classapp.service.ExamService;
import com.xiaohua.classapp.service.impl.RandomPaperService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/exam")
@RequiredArgsConstructor
public class ExamController {

    private final ExamService examService;
    private final RandomPaperService randomPaperService;

    @GetMapping("/subjects")
    public ApiResponse<List<Map<String, Object>>> getSubjects() {
        return ApiResponse.ok(examService.getSubjectsWithCount());
    }

    @GetMapping("/papers")
    public ApiResponse<List<ExamPaper>> getPapers(
            @RequestParam String subjectId,
            @RequestParam(required = false) String gradeId,
            @RequestParam(required = false) String semester) {
        return ApiResponse.ok(examService.getPapersBySubject(subjectId, gradeId, semester));
    }

    @GetMapping("/papers/{paperId}")
    public ApiResponse<Map<String, Object>> getPaperDetail(@PathVariable String paperId) {
        return ApiResponse.ok(examService.getPaperDetail(paperId));
    }

    @PostMapping("/start")
    public ApiResponse<ExamUserResult> startExam(@RequestBody @Valid StartExamRequest request) {
        return ApiResponse.ok(examService.startExam(getCurrentUserId(), request.getPaperId()));
    }

    @PostMapping("/submit")
    public ApiResponse<Map<String, Object>> submitAnswer(@RequestBody @Valid SubmitAnswerRequest request) {
        return ApiResponse.ok(examService.submitAnswer(getCurrentUserId(), request));
    }

    @PostMapping("/finish")
    public ApiResponse<ExamUserResult> finishExam(@RequestBody @Valid FinishExamRequest request) {
        return ApiResponse.ok(examService.finishExam(getCurrentUserId(), request.getResultId()));
    }

    @GetMapping("/history")
    public ApiResponse<List<ExamHistoryItemVO>> getHistory() {
        return ApiResponse.ok(examService.getUserExamHistory(getCurrentUserId()));
    }

    @GetMapping("/results/{resultId}")
    public ApiResponse<Map<String, Object>> getResultDetail(@PathVariable String resultId) {
        return ApiResponse.ok(examService.getExamResultDetail(getCurrentUserId(), resultId));
    }

    // ============ 随机组卷接口 ============

    @PostMapping("/generate")
    public ApiResponse<RandomPaperDTO> generateRandomPaper(@RequestBody @Valid GeneratePaperRequest request) {
        return ApiResponse.ok(randomPaperService.generateRandomPaper(
            getCurrentUserId(),
            request.getSubjectId(),
            request.getGradeId(),
            request.getSemester(),
            request.getChapter()
        ));
    }

    @GetMapping("/generate/{randomPaperId}")
    public ApiResponse<RandomPaperDTO> getRandomPaperDetail(@PathVariable String randomPaperId) {
        return ApiResponse.ok(randomPaperService.getRandomPaperDetail(randomPaperId));
    }

    @PostMapping("/generate/{randomPaperId}/start")
    public ApiResponse<ExamUserResult> startRandomExam(@PathVariable String randomPaperId) {
        return ApiResponse.ok(randomPaperService.startRandomExam(getCurrentUserId(), randomPaperId));
    }

    @GetMapping("/category-stats")
    public ApiResponse<List<Map<String, Object>>> getCategoryStats(
            @RequestParam String subjectId,
            @RequestParam String gradeId,
            @RequestParam String semester) {
        return ApiResponse.ok(
            randomPaperService.getCategoryStats(subjectId, gradeId, semester)
                .stream()
                .map(dto -> {
                    Map<String, Object> map = new java.util.LinkedHashMap<>();
                    map.put("category", dto.getCategory());
                    map.put("name", dto.getName());
                    map.put("questionCount", dto.getQuestionCount());
                    map.put("totalScore", dto.getTotalScore());
                    map.put("avgScore", dto.getAvgScore());
                    return map;
                })
                .toList()
        );
    }

    @GetMapping("/ongoing")
    public ApiResponse<Map<String, Object>> getOngoingExam() {
        return ApiResponse.ok(examService.getOngoingExam(getCurrentUserId()));
    }

    @PostMapping("/abandon")
    public ApiResponse<Void> abandonOngoingExam() {
        examService.abandonOngoingExam(getCurrentUserId());
        return ApiResponse.ok(null);
    }

    @GetMapping("/results/{resultId}/answers")
    public ApiResponse<List<Map<String, Object>>> getResultAnswers(@PathVariable String resultId) {
        return ApiResponse.ok(examService.getResultAnswers(getCurrentUserId(), resultId));
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
