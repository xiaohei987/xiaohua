package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.ChallengeAiGradeRequest;
import com.xiaohua.classapp.dto.ChallengeAiGradeResult;
import com.xiaohua.classapp.entity.Lesson;
import com.xiaohua.classapp.entity.Question;
import com.xiaohua.classapp.entity.Textbook;
import com.xiaohua.classapp.entity.Unit;
import com.xiaohua.classapp.service.ChallengeAiGradeService;
import com.xiaohua.classapp.service.LessonService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/challenge")
@RequiredArgsConstructor
public class LessonController {

    private final LessonService lessonService;
    private final ChallengeAiGradeService challengeAiGradeService;

    @GetMapping("/textbooks/{gradeId}/{subjectId}")
    public ApiResponse<List<Textbook>> getTextbooks(
            @PathVariable String gradeId,
            @PathVariable String subjectId) {
        return ApiResponse.ok(lessonService.getTextbooks(gradeId, subjectId));
    }

    @GetMapping("/units/{bookId}")
    public ApiResponse<List<Unit>> getUnits(@PathVariable String bookId) {
        return ApiResponse.ok(lessonService.getUnits(bookId));
    }

    @GetMapping("/lessons/unit/{unitId}")
    public ApiResponse<List<Lesson>> getLessonsByUnitId(@PathVariable String unitId) {
        return ApiResponse.ok(lessonService.getLessonsByUnitId(unitId));
    }

    @GetMapping("/lessons/book/{bookId}/unit/{unitId}")
    public ApiResponse<List<Lesson>> getLessonsByUnit(
            @PathVariable String bookId,
            @PathVariable String unitId) {
        return ApiResponse.ok(lessonService.getLessonsByUnit(bookId, unitId));
    }

    @GetMapping("/lessons/{lessonId}")
    public ApiResponse<Lesson> getLesson(@PathVariable String lessonId) {
        Lesson lesson = lessonService.getLessonById(lessonId);
        return lesson != null ? ApiResponse.ok(lesson) : ApiResponse.fail(404, "课文不存在");
    }

    @GetMapping("/questions/{lessonId}")
    public ApiResponse<List<Question>> getQuestions(@PathVariable String lessonId) {
        return ApiResponse.ok(lessonService.getQuestionsByLesson(lessonId));
    }

    /** 批量获取课本完整信息（课本+单元+课文），解决前端 N+1 查询 */
    @GetMapping("/textbooks/{bookId}/detail")
    public ApiResponse<Textbook> getTextbookDetail(@PathVariable String bookId) {
        Textbook textbook = lessonService.getTextbookDetail(bookId);
        return textbook != null ? ApiResponse.ok(textbook) : ApiResponse.fail(404, "课本不存在");
    }

    /** 闯关题目 AI 批改：提交题目内容+参考答案+学生答案，返回正确率和评语 */
    @PostMapping("/ai-grade")
    public ApiResponse<ChallengeAiGradeResult> aiGrade(@Valid @RequestBody ChallengeAiGradeRequest request) {
        ChallengeAiGradeResult result = challengeAiGradeService.grade(request);
        return ApiResponse.ok(result);
    }
}
