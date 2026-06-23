package com.xiaohua.classapp.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.dto.ChallengeAiGradeRequest;
import com.xiaohua.classapp.dto.ChallengeAiGradeResult;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class ChallengeAiGradeService {

    private final AiService aiService;
    private final ObjectMapper objectMapper;

    public ChallengeAiGradeResult grade(ChallengeAiGradeRequest request) {
        String prompt = buildPrompt(request);

        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content",
                        "你是一位经验丰富的初中语文老师，正在批改学生的填空题/简答题。" +
                        "你的任务是判断学生的答案是否正确，给出正确率，并解释你的评判理由。" +
                        "请严格按照 JSON 格式输出，不要添加任何其他文字。"),
                Map.of("role", "user", "content", prompt)
        );

        for (int attempt = 1; attempt <= 2; attempt++) {
            try {
                String aiResponse = aiService.chatWithException(messages);
                return parseResponse(aiResponse);
            } catch (Exception e) {
                log.warn("AI 批改第 {} 次调用失败: {}", attempt, e.getMessage());
            }
        }

        // AI 调用失败，降级：按非空给 50% 默认分
        log.error("AI 批改调用失败，降级处理");
        return ChallengeAiGradeResult.of(50, false, "AI 批改暂时不可用，请以参考答案为准。");
    }

    private String buildPrompt(ChallengeAiGradeRequest req) {
        StringBuilder sb = new StringBuilder();
        sb.append("请批改以下学生的答案，判断正确率并说明理由。\n\n");
        sb.append("【评判规则】\n");
        sb.append("1. 正确率 0-100 的整数：完全正确 100，完全错误 0，部分正确按比例给分\n");
        sb.append("2. 同义词、近义词、不同语序但意思相同的表达均可接受\n");
        sb.append("3. 如果参考答案本身是开放性的（如理解题、感悟题），只要学生答案言之有理即可给较高分\n");
        sb.append("4. 正确率 >= 60 视为通过\n\n");
        sb.append("【题目内容】\n").append(req.getQuestionContent()).append("\n\n");
        sb.append("【参考答案】\n").append(req.getCorrectAnswer()).append("\n\n");
        sb.append("【学生答案】\n").append(req.getUserAnswer()).append("\n\n");
        if (req.getQuestionType() != null) {
            sb.append("【题型】\n").append(req.getQuestionType()).append("\n\n");
        }
        sb.append("【输出格式】\n");
        sb.append("必须返回纯 JSON，不要包含 markdown 代码块标记：\n");
        sb.append("{\"accuracy\": 正确率整数, \"comment\": \"评判理由：说明你为什么给这个正确率，指出学生答对的部分和不足之处\"}\n");
        return sb.toString();
    }

    private ChallengeAiGradeResult parseResponse(String aiResponse) {
        String cleaned = aiResponse.trim();
        // 去掉可能的 markdown 代码块
        if (cleaned.startsWith("```json")) cleaned = cleaned.substring(7);
        else if (cleaned.startsWith("```")) cleaned = cleaned.substring(3);
        if (cleaned.endsWith("```")) cleaned = cleaned.substring(0, cleaned.length() - 3);
        cleaned = cleaned.trim();
        // 提取 JSON 对象
        if (!cleaned.startsWith("{")) {
            int start = cleaned.indexOf('{');
            int end = cleaned.lastIndexOf('}');
            if (start != -1 && end > start) cleaned = cleaned.substring(start, end + 1);
        }

        try {
            JsonNode node = objectMapper.readTree(cleaned);
            int accuracy = Math.max(0, Math.min(100, node.path("accuracy").asInt(0)));
            String comment = node.path("comment").asText("AI 未给出评语");
            boolean isCorrect = accuracy >= 60;
            return ChallengeAiGradeResult.of(accuracy, isCorrect, comment);
        } catch (Exception e) {
            log.error("解析 AI 批改结果失败: {}", aiResponse, e);
            return ChallengeAiGradeResult.of(50, false, "AI 批改结果解析失败，请以参考答案为准。");
        }
    }
}
