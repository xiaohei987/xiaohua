package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.entity.KnowledgeReciteRecord;
import com.xiaohua.classapp.entity.PoemProgress;
import com.xiaohua.classapp.entity.UserLessonCompletion;
import com.xiaohua.classapp.mapper.KnowledgeReciteRecordMapper;
import com.xiaohua.classapp.mapper.PoemProgressMapper;
import com.xiaohua.classapp.mapper.UserLessonCompletionMapper;
import com.xiaohua.classapp.service.PoemProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/progress")
@RequiredArgsConstructor
public class ProgressController {

    private final UserLessonCompletionMapper userLessonCompletionMapper;
    private final PoemProgressMapper poemProgressMapper;
    private final KnowledgeReciteRecordMapper knowledgeReciteRecordMapper;
    private final PoemProgressService poemProgressService;

    @GetMapping("/sync")
    public ApiResponse<Map<String, Object>> sync() {
        Integer userId = getCurrentUserId();

        List<UserLessonCompletion> lessons = userLessonCompletionMapper.selectByUserId(userId);
        List<PoemProgress> poems = poemProgressMapper.selectByUserId(userId);
        List<KnowledgeReciteRecord> knowledge = knowledgeReciteRecordMapper.selectByUserId(userId);

        List<Map<String, Object>> lessonList = lessons.stream()
                .map(c -> {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("lessonId", c.getLessonId());
                    m.put("accuracy", c.getAccuracy());
                    return m;
                })
                .collect(Collectors.toList());

        List<Map<String, Object>> poemList = poems.stream()
                .map(p -> {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("poemId", p.getPoemId());
                    m.put("type", p.getType());
                    m.put("accuracy", p.getAccuracy());
                    return m;
                })
                .collect(Collectors.toList());

        List<Map<String, Object>> knowledgeList = knowledge.stream()
                .map(k -> {
                    Map<String, Object> m = new LinkedHashMap<>();
                    m.put("pointId", k.getPointId());
                    m.put("mode", k.getMode());
                    m.put("accuracy", k.getAccuracy());
                    return m;
                })
                .collect(Collectors.toList());

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("lessons", lessonList);
        result.put("poems", poemList);
        result.put("knowledgePoints", knowledgeList);
        return ApiResponse.ok(result);
    }

    @PostMapping("/poem")
    public ApiResponse<Void> savePoemProgress(@RequestBody Map<String, Object> body) {
        Integer userId = getCurrentUserId();
        String poemId = (String) body.get("poemId");
        String type = (String) body.get("type");
        double accuracy = body.get("accuracy") instanceof Number n ? n.doubleValue() : 0.0;
        poemProgressService.saveProgress(userId, poemId, type, accuracy);
        return ApiResponse.ok(null);
    }

    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
