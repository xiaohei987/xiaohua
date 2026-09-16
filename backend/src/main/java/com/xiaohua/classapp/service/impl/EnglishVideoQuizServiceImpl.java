package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.entity.EnglishVideo;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.EnglishVideoMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.EnglishVideoQuizService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class EnglishVideoQuizServiceImpl implements EnglishVideoQuizService {
    private static final int MAX_RETRIES = 4;
    private static final int CHOICE_COUNT = 7;
    private static final int FILL_COUNT = 3;

    private final AiService aiService;
    private final EnglishVideoMapper englishVideoMapper;
    private final UserVideoProgressMapper userVideoProgressMapper;
    private final UserMapper userMapper;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public List<GeneratedQuizQuestion> generateQuiz(Integer userId, String videoId) {
        EnglishVideo video = englishVideoMapper.selectByVideoId(videoId);
        if (video == null) throw new BusinessException(404, "视频不存在");
        if (video.getQuizRequired() == null || video.getQuizRequired() != 1) {
            throw new BusinessException(400, "先导视频无需答题");
        }
        if (video.getTranscript() == null || video.getTranscript().isBlank()) {
            throw new BusinessException(500, "该视频转写稿未就绪，暂无法出题");
        }
        if (!isAdmin()) {
            UserVideoProgress progress = userVideoProgressMapper.selectByUserAndVideo(userId, videoId);
            if (progress == null || progress.getFirstWatched() == null || progress.getFirstWatched() != 1) {
                throw new BusinessException(403, "请先完整观看视频再答题");
            }
        }

        List<GeneratedQuizQuestion> choices = new ArrayList<>();
        List<GeneratedQuizQuestion> fills = new ArrayList<>();
        Set<String> seen = new HashSet<>();
        for (int attempt = 1; attempt <= MAX_RETRIES; attempt++) {
            try {
                List<GeneratedQuizQuestion> accepted = new ArrayList<>(choices);
                accepted.addAll(fills);
                List<GeneratedQuizQuestion> batch = generateBatch(video,
                        CHOICE_COUNT - choices.size(), FILL_COUNT - fills.size(), attempt, accepted);
                for (GeneratedQuizQuestion question : batch) {
                    String key = buildDuplicateKey(question);
                    if (key.isEmpty() || !seen.add(key)) continue;
                    if (question.getQuestionType() == 1 && choices.size() < CHOICE_COUNT) choices.add(question);
                    else if (question.getQuestionType() == 2 && fills.size() < FILL_COUNT) fills.add(question);
                    else seen.remove(key);
                }
                if (choices.size() == CHOICE_COUNT && fills.size() == FILL_COUNT) {
                    List<GeneratedQuizQuestion> result = new ArrayList<>(choices);
                    result.addAll(fills);
                    return result;
                }
            } catch (Exception e) {
                log.warn("[{}] 英语AI出题第{}次失败: {}", videoId, attempt, e.getMessage());
            }
        }
        throw new BusinessException(500, "AI 出题失败，请稍后重试");
    }

    private List<GeneratedQuizQuestion> generateBatch(EnglishVideo video, int choices, int fills,
                                                       int attempt, List<GeneratedQuizQuestion> accepted) throws Exception {
        if (choices + fills == 0) return List.of();
        StringBuilder acceptedStems = new StringBuilder();
        for (GeneratedQuizQuestion question : accepted) {
            if (acceptedStems.length() > 0) acceptedStems.append("；");
            acceptedStems.append(normalizeContent(question.getContent()));
        }
        String duplicateHint = acceptedStems.length() == 0 ? ""
                : "\n已生成题目的去重特征：" + acceptedStems + "，请勿重复。";
        String prompt = """
            你是一位严谨、通俗的英语语法老师。请只根据下面这一集视频的完整文字稿，生成%d道闯关题（%d道单选、%d道填空）。

            【本集标题】%s
            【所属篇章】%s
            【完整文字稿】
            %s
            %s

            要求：
            1. 题干和解析以中文为主，考查的单词、短语和例句使用英语；只覆盖本集，不得超纲，不得使用图片。
            2. 覆盖文字稿前、中、后不同阶段的知识点，尤其不能只根据开头出题。
            3. 单选题必须恰有4个选项，分别以“A. ”“B. ”“C. ”“D. ”开头且只有一个正确答案；correctAnswer写完整选项。
            4. 填空题用____标出1至2个空；答案简短、唯一、可稳定判分，不要给多个备选答案。填英语单词或短语；考查语法术语、中文释义时也可填中文词（如“一般现在时”）。
            5. explanation不超过80字；knowledgePoint写本集的具体语法点。
            6. 这是第%d次补齐请求，必须严格满足上述数量。
            仅返回JSON：{"questions":[{"content":"...","options":["A. ...","B. ...","C. ...","D. ..."],"correctAnswer":"A. ...","explanation":"...","knowledgePoint":"..."},{"content":"...____","correctAnswer":"...","explanation":"...","knowledgePoint":"..."}]}
            """.formatted(choices + fills, choices, fills, video.getTitle(), video.getSection(),
                video.getTranscript(), duplicateHint, attempt);
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是英语语法闯关出题专家。严格输出合法JSON，不添加说明。"),
                Map.of("role", "user", "content", prompt));
        String response = aiService.chatWithJson(messages, 16000);
        if (response == null || response.isBlank()) throw new IllegalStateException("AI返回空响应");
        JsonNode root = objectMapper.readTree(extractJson(response));
        JsonNode nodes = root.isArray() ? root : root.path("questions");
        if (!nodes.isArray()) throw new IllegalStateException("AI返回缺少questions数组");
        List<GeneratedQuizQuestion> result = new ArrayList<>();
        for (JsonNode node : nodes) {
            GeneratedQuizQuestion question = parseQuestion(node);
            if (question != null) result.add(question);
        }
        return result;
    }

    private GeneratedQuizQuestion parseQuestion(JsonNode node) {
        String content = node.path("content").asText().trim();
        String answer = node.path("correctAnswer").asText().trim();
        if (content.isEmpty() || answer.isEmpty()) return null;
        List<String> options = new ArrayList<>();
        if (node.path("options").isArray()) node.path("options").forEach(item -> options.add(item.asText().trim()));

        GeneratedQuizQuestion question = new GeneratedQuizQuestion();
        if (options.size() == 4 && validOptionLabels(options)) {
            answer = normalizeChoiceAnswer(options, answer);
            if (answer == null) return null;
            question.setQuestionType(1);
            question.setOptions(options);
        } else if (options.isEmpty() && content.contains("____")) {
            question.setQuestionType(2);
            question.setOptions(null);
        } else {
            return null;
        }
        question.setQuestionId("ai-ev-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
        question.setContent(content);
        question.setCorrectAnswer(answer);
        question.setExplanation(node.path("explanation").asText());
        question.setKnowledgePoint(node.path("knowledgePoint").asText());
        return question;
    }

    private boolean validOptionLabels(List<String> options) {
        for (int i = 0; i < 4; i++) {
            if (!options.get(i).matches("(?i)^" + (char) ('A' + i) + "\\.\\s+.+")) return false;
        }
        return true;
    }

    private String normalizeChoiceAnswer(List<String> options, String answer) {
        for (String option : options) if (option.equals(answer)) return option;
        String cleaned = answer.replaceFirst("(?i)^答案(?:是|为)?[：:]?\\s*", "").trim();
        if (cleaned.matches("(?i)^[A-D][.、：:）)]?$")) return options.get(Character.toUpperCase(cleaned.charAt(0)) - 'A');
        String answerText = stripLabel(cleaned);
        for (String option : options) if (stripLabel(option).equals(answerText)) return option;
        return null;
    }

    private String stripLabel(String value) {
        return value.replaceFirst("(?i)^[A-D]\\s*[.、：:）)]\\s*", "").replaceAll("\\s+", "");
    }

    private String normalizeContent(String content) {
        return content == null ? "" : content.replaceAll("\\s+", "").toLowerCase(Locale.ROOT);
    }

    /**
     * 选择题的去重键必须包含选项：题干相同、选项不同的题目是有效题目，
     * 仅按题干去重会误杀，导致重试也无法凑齐题目数。
     */
    private String buildDuplicateKey(GeneratedQuizQuestion question) {
        String key = normalizeContent(question.getContent());
        if (key.isEmpty()) {
            return "";
        }
        if (question.getOptions() != null) {
            for (String option : question.getOptions()) {
                key += "|" + normalizeContent(option);
            }
        }
        return key;
    }

    private String extractJson(String response) {
        String text = response.trim().replaceFirst("^```(?:json)?\\s*", "").replaceFirst("\\s*```$", "");
        int objectStart = text.indexOf('{');
        int arrayStart = text.indexOf('[');
        int start = objectStart < 0 ? arrayStart : arrayStart < 0 ? objectStart : Math.min(objectStart, arrayStart);
        int end = Math.max(text.lastIndexOf('}'), text.lastIndexOf(']'));
        return start >= 0 && end > start ? text.substring(start, end + 1) : text;
    }

    private boolean isAdmin() {
        try {
            Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
            User user = userMapper.selectById(Integer.valueOf(principal.toString()));
            return user != null && "admin".equals(user.getRole());
        } catch (Exception ignored) {
            return false;
        }
    }
}
