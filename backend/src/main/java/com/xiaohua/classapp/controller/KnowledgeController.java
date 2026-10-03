package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.entity.KnowledgeBook;
import com.xiaohua.classapp.entity.KnowledgePoint;
import com.xiaohua.classapp.entity.KnowledgeSubject;
import com.xiaohua.classapp.service.KnowledgeReciteService;
import com.xiaohua.classapp.service.KnowledgeService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/knowledge")
@RequiredArgsConstructor
public class KnowledgeController {

    private final KnowledgeService knowledgeService;
    private final KnowledgeReciteService knowledgeReciteService;

    @GetMapping("/subjects")
    public ApiResponse<List<KnowledgeSubject>> getSubjects() {
        return ApiResponse.ok(knowledgeService.getSubjects());
    }

    @GetMapping("/books")
    public ApiResponse<List<KnowledgeBook>> getBooks(
            @RequestParam String subjectId,
            @RequestParam String gradeId) {
        return ApiResponse.ok(knowledgeService.getBooks(subjectId, gradeId));
    }

    @GetMapping("/points")
    public ApiResponse<List<KnowledgePoint>> getPoints(
            @RequestParam String bookId) {
        return ApiResponse.ok(knowledgeService.getPoints(bookId));
    }

    @GetMapping("/points/random")
    public ApiResponse<KnowledgePoint> getRandomPoint(
            @RequestParam String bookId) {
        KnowledgePoint point = knowledgeService.getRandomPoint(bookId);
        return ApiResponse.ok(point);
    }

    @GetMapping("/points/{pointId}")
    public ApiResponse<KnowledgePoint> getPointDetail(
            @PathVariable String pointId) {
        return ApiResponse.ok(knowledgeService.getPointDetail(pointId));
    }

    /** 随机抽 1 个当前用户已通过的知识点（用于"随机知识点任务"直接抽题进入；不分背/默模式）。
     *  subjectId 非空时限定在该科目内抽（任务描述绑定的科目）。 */
    @GetMapping("/points/random/passed")
    public ApiResponse<Map<String, String>> getRandomPassedPoint(
            @RequestParam(required = false) String subjectId) {
        Integer userId = Integer.valueOf(
                SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString()
        );
        String pointId = knowledgeService.getRandomPassedPointId(userId, subjectId);
        return ApiResponse.ok(pointId == null ? Map.of() : Map.of("pointId", pointId));
    }

    @PostMapping("/recite")
    public ApiResponse<Map<String, Object>> submitRecite(
            @RequestBody Map<String, Object> body) {
        Integer userId = Integer.valueOf(
                SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString()
        );
        String pointId = (String) body.get("pointId");
        String mode = (String) body.get("mode");
        String userSpeech = (String) body.get("userSpeech");
        Integer matchedKeywords = (Integer) body.get("matchedKeywords");
        Integer totalKeywords = (Integer) body.get("totalKeywords");
        Double accuracy = body.get("accuracy") instanceof Number n ? n.doubleValue() : 0.0;

        Map<String, Object> result = knowledgeReciteService.submitRecite(
                userId, pointId, mode, userSpeech, matchedKeywords, totalKeywords, accuracy);
        return ApiResponse.ok(result);
    }
}
