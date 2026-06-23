package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.dto.AiGradingResult;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.entity.ExamUserAnswer;
import com.xiaohua.classapp.service.AiGradingService;
import com.xiaohua.classapp.service.AiService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiGradingServiceImpl implements AiGradingService {

    private final AiService aiService;
    private final ObjectMapper objectMapper;

    /** 需要 AI 批改的题型：填空(2)、简答(3)、计算(5)、材料(6)、连线(7)、综合(8) */
    private static final Set<Integer> SUBJECTIVE_TYPES = Set.of(2, 3, 5, 6, 7, 8);

    @Override
    public boolean needAiGrading(Integer questionType) {
        return questionType != null && SUBJECTIVE_TYPES.contains(questionType);
    }

    @Override
    public Map<String, AiGradingResult> gradeSubjectiveQuestions(
            List<ExamQuestion> questions,
            List<ExamUserAnswer> answers) {

        Map<String, ExamUserAnswer> answerMap = answers.stream()
                .filter(a -> a.getUserAnswer() != null && !a.getUserAnswer().trim().isEmpty())
                .collect(Collectors.toMap(ExamUserAnswer::getQuestionId, a -> a));

        List<ExamQuestion> toGrade = questions.stream()
                .filter(q -> needAiGrading(q.getQuestionType()))
                .filter(q -> answerMap.containsKey(q.getQuestionId()))
                .toList();

        if (toGrade.isEmpty()) {
            return Collections.emptyMap();
        }

        String prompt = buildGradingPrompt(toGrade, answerMap);

        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content",
                        "你是一位严谨的初中教师，擅长批改学生试卷。请根据参考答案，客观公正地评判学生答案，给出得分和简要评语。必须严格按照要求的 JSON 格式输出，不要添加任何解释文字。"),
                Map.of("role", "user", "content", prompt)
        );

        String aiResponse = null;
        Exception lastException = null;
        for (int attempt = 1; attempt <= 3; attempt++) {
            try {
                if (attempt > 1) {
                    log.warn("AI 批改第 {} 次重试...", attempt);
                    Thread.sleep(500); // 短暂延迟后重试
                }
                aiResponse = aiService.chatWithException(messages);
                break; // 成功则跳出循环
            } catch (Exception e) {
                lastException = e;
                log.warn("AI 批改第 {} 次调用失败: {}", attempt, e.getMessage());
            }
        }

        if (aiResponse != null) {
            try {
                return parseAiResponse(aiResponse, toGrade);
            } catch (Exception e) {
                log.error("AI 批改结果解析失败，降级到规则批改", e);
                return fallbackGrading(toGrade, answerMap);
            }
        }

        log.error("AI 批改调用失败（已重试 3 次），降级到规则批改: resultId={}",
                toGrade.isEmpty() ? "unknown" : answerMap.get(toGrade.get(0).getQuestionId()).getResultId(), lastException);
        return fallbackGrading(toGrade, answerMap);
    }

    private String buildGradingPrompt(List<ExamQuestion> questions, Map<String, ExamUserAnswer> answerMap) {
        StringBuilder sb = new StringBuilder();
        sb.append("请批改以下学生答卷中的主观题。对每道题，根据参考答案判断学生答案的正确程度，给出得分和简要评语。\n\n");

        sb.append("【评分规则】\n");
        sb.append("1. 满分即完全正确，0分即完全错误或空答案\n");
        sb.append("2. 填空题：每个空单独判断，按正确比例给分（如5空对3空得60%分数，四舍五入到整数）\n");
        sb.append("3. 简答题/材料题/综合题：根据答案的完整度、准确度酌情给分，允许同义表达和近义词\n");
        sb.append("4. 计算题：数值正确即可得满分，过程不完整可酌情扣少量分\n");
        sb.append("5. 连线题：按正确连线比例给分\n");
        sb.append("6. 空答案、明显敷衍答案（如\"不会\"\"不知道\"\"略\"）直接给0分\n");
        sb.append("7. 同义词、近义词、不同语序但意思相同的表达均可接受，不苛求一字不差\n\n");

        sb.append("【输出格式要求】\n");
        sb.append("必须返回纯JSON数组，不要包含任何markdown代码块标记（如```json），不要添加任何解释文字。格式如下：\n");
        sb.append("[\n");
        sb.append("  {\"questionId\": \"题目ID\", \"score\": 得分整数, \"isCorrect\": true或false, \"comment\": \"评语\"},\n");
        sb.append("  ...\n");
        sb.append("]\n\n");

        sb.append("【题目列表】\n");
        for (int i = 0; i < questions.size(); i++) {
            ExamQuestion q = questions.get(i);
            ExamUserAnswer ans = answerMap.get(q.getQuestionId());
            sb.append("\n--- 第").append(i + 1).append("题 ---\n");
            sb.append("题目ID: ").append(q.getQuestionId()).append("\n");
            sb.append("题型: ").append(q.getTypeLabel()).append("\n");
            sb.append("题目内容: ").append(q.getContent()).append("\n");
            sb.append("满分: ").append(q.getScore()).append("分\n");
            sb.append("参考答案: ").append(q.getCorrectAnswer()).append("\n");
            sb.append("学生答案: ").append(ans.getUserAnswer()).append("\n");
        }

        return sb.toString();
    }

    private Map<String, AiGradingResult> parseAiResponse(String aiResponse, List<ExamQuestion> questions) {
        Map<String, AiGradingResult> resultMap = new HashMap<>();
        Map<String, Integer> maxScoreMap = questions.stream()
                .collect(Collectors.toMap(ExamQuestion::getQuestionId, ExamQuestion::getScore));

        try {
            String cleaned = extractJsonArray(aiResponse);
            JsonNode array = objectMapper.readTree(cleaned);
            if (!array.isArray()) {
                throw new RuntimeException("AI 返回的不是 JSON 数组");
            }

            for (JsonNode node : array) {
                String questionId = node.path("questionId").asText(null);
                if (questionId == null || questionId.isBlank()) {
                    continue;
                }
                int score = node.path("score").asInt(0);
                boolean isCorrect = node.path("isCorrect").asBoolean(false);
                String comment = node.path("comment").asText("");

                // 校验分数范围
                Integer maxScore = maxScoreMap.get(questionId);
                if (maxScore != null) {
                    score = Math.max(0, Math.min(score, maxScore));
                }
                // isCorrect 与 score 保持一致
                isCorrect = score > 0;

                AiGradingResult result = new AiGradingResult();
                result.setScore(score);
                result.setIsCorrect(isCorrect);
                result.setComment(comment);
                result.setIsAiGraded(true);
                resultMap.put(questionId, result);
            }
        } catch (Exception e) {
            log.error("解析 AI 批改结果失败，降级到规则批改: response={}", aiResponse, e);
            return fallbackGrading(questions, null);
        }

        return resultMap;
    }

    /**
     * 从 AI 响应中提取 JSON 数组，去除可能的 markdown 代码块包裹
     */
    private String extractJsonArray(String text) {
        String cleaned = text.trim();
        if (cleaned.startsWith("```json")) {
            cleaned = cleaned.substring(7);
        } else if (cleaned.startsWith("```")) {
            cleaned = cleaned.substring(3);
        }
        if (cleaned.endsWith("```")) {
            cleaned = cleaned.substring(0, cleaned.length() - 3);
        }
        cleaned = cleaned.trim();

        // 如果响应中有额外的非 JSON 文本，尝试提取方括号包裹的内容
        if (!cleaned.startsWith("[")) {
            int start = cleaned.indexOf('[');
            int end = cleaned.lastIndexOf(']');
            if (start != -1 && end != -1 && end > start) {
                cleaned = cleaned.substring(start, end + 1);
            }
        }
        return cleaned;
    }

    /**
     * 降级方案：AI 调用失败或解析失败时，使用原有规则批改逻辑
     */
    private Map<String, AiGradingResult> fallbackGrading(
            List<ExamQuestion> questions,
            Map<String, ExamUserAnswer> answerMap) {

        Map<String, AiGradingResult> resultMap = new HashMap<>();

        for (ExamQuestion q : questions) {
            ExamUserAnswer ans = answerMap != null ? answerMap.get(q.getQuestionId()) : null;
            String userAnswer = ans != null ? ans.getUserAnswer() : "";

            AiGradingResult result = new AiGradingResult();
            result.setIsAiGraded(false);

            int score = gradeByRules(q, userAnswer);
            boolean isCorrect = score > 0;

            result.setScore(score);
            result.setIsCorrect(isCorrect);
            result.setComment(isCorrect ? "回答正确（系统批改）" : "回答错误（系统批改）");
            resultMap.put(q.getQuestionId(), result);
        }

        return resultMap;
    }

    /**
     * 规则批改（降级用），尽量给部分分
     */
    private int gradeByRules(ExamQuestion question, String userAnswer) {
        if (userAnswer == null || userAnswer.trim().isEmpty()) {
            return 0;
        }

        String correct = question.getCorrectAnswer();
        String normalizedUser = normalize(userAnswer);
        String normalizedCorrect = normalize(correct);
        int maxScore = question.getScore() != null ? question.getScore() : 0;
        if (maxScore <= 0) {
            return 0;
        }

        int type = question.getQuestionType();

        // 填空题：按空比例给分
        if (type == 2) {
            String[] correctParts = normalizedCorrect.split("\\s+");
            String[] userParts = normalizedUser.split("\\s+");
            int total = correctParts.length;
            int matched = 0;
            int minLen = Math.min(correctParts.length, userParts.length);
            for (int i = 0; i < minLen; i++) {
                if (correctParts[i].equals(userParts[i])) {
                    matched++;
                }
            }
            if (total > 0) {
                return Math.round((float) matched / total * maxScore);
            }
            return normalizedUser.equals(normalizedCorrect) ? maxScore : 0;
        }

        // 计算题：数值比较
        if (type == 5) {
            Double userNum = parseNumber(normalizedUser);
            Double correctNum = parseNumber(normalizedCorrect);
            if (userNum != null && correctNum != null) {
                return Math.abs(userNum - correctNum) < 1e-6 ? maxScore : 0;
            }
            return normalizedUser.equals(normalizedCorrect) ? maxScore : 0;
        }

        // 综合题：关键词包含率按比例给分
        if (type == 8) {
            double ratio = calculateKeywordRatio(normalizedUser, normalizedCorrect);
            return Math.round((float) ratio * maxScore);
        }

        // 简答题、材料题、连线题：严格匹配（无部分分）
        return normalizedUser.equals(normalizedCorrect) ? maxScore : 0;
    }

    private double calculateKeywordRatio(String userAnswer, String correctAnswer) {
        if (correctAnswer == null || correctAnswer.isEmpty() || userAnswer == null || userAnswer.isEmpty()) {
            return 0.0;
        }
        String[] keywords = correctAnswer.split("[、,，.。;；!！?？\\n\\r\\t\\s]+");
        if (keywords.length == 0) {
            return 0.0;
        }

        int matchCount = 0;
        int validCount = 0;
        for (String keyword : keywords) {
            String trimmed = keyword.trim();
            if (trimmed.length() >= 2) {
                validCount++;
                if (userAnswer.contains(trimmed)) {
                    matchCount++;
                }
            }
        }

        if (validCount == 0) {
            return 0.0;
        }
        return (double) matchCount / validCount;
    }

    private String normalize(String s) {
        if (s == null) return "";
        return s.replaceAll("，", ",")
                .replaceAll("。", ".")
                .replaceAll("[\\u201C\\u201D]", "\"")
                .trim()
                .toLowerCase();
    }

    private Double parseNumber(String s) {
        try {
            if (s.contains("/")) {
                String[] parts = s.split("/");
                if (parts.length == 2) {
                    return Double.parseDouble(parts[0]) / Double.parseDouble(parts[1]);
                }
            }
            return Double.parseDouble(s);
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
