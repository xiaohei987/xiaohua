package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.entity.MathVideo;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.MathVideoMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.MathVideoImageService;
import com.xiaohua.classapp.service.MathVideoImagePolicy;
import com.xiaohua.classapp.service.MathVideoQuizService;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

@Slf4j
@Service
@RequiredArgsConstructor
public class MathVideoQuizServiceImpl implements MathVideoQuizService {

    private final AiService aiService;
    private final MathVideoMapper mathVideoMapper;
    private final UserVideoProgressMapper userVideoProgressMapper;
    private final UserMapper userMapper;
    private final MathVideoImageService mathVideoImageService;
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final ExecutorService imageExecutor = Executors.newFixedThreadPool(3);

    private static final int MAX_RETRIES = 5;
    private static final int CHOICE_COUNT = 7;
    private static final int FILL_BLANK_COUNT = 3;
    private static final int MAX_IMAGE_QUESTIONS = 3;

    @Override
    public List<GeneratedQuizQuestion> generateQuiz(Integer userId, String videoId) {
        MathVideo video = mathVideoMapper.selectByVideoId(videoId);
        if (video == null) {
            throw new BusinessException(404, "视频不存在");
        }
        if (video.getTranscript() == null || video.getTranscript().isBlank()) {
            throw new BusinessException(500, "该视频转写稿未就绪，暂无法出题");
        }
        // 校验：必须已完整看过（已通过的用户必然已看过）；管理员豁免
        if (!isAdmin()) {
            UserVideoProgress progress = userVideoProgressMapper.selectByUserAndVideo(userId, videoId);
            boolean watched = progress != null && progress.getFirstWatched() != null && progress.getFirstWatched() == 1;
            if (!watched) {
                throw new BusinessException(403, "请先完整观看视频再答题");
            }
        }

        String prompt = buildPrompt(video);
        for (int attempt = 1; attempt <= MAX_RETRIES; attempt++) {
            try {
                List<GeneratedQuizQuestion> questions = doGenerate(prompt);
                if (questions.size() == CHOICE_COUNT + FILL_BLANK_COUNT) {
                    attachImages(video, questions);
                    return questions;
                }
                log.warn("[{}] 第{}次生成题目数量不符：{}", videoId, attempt, questions.size());
            } catch (Exception e) {
                log.error("[{}] 第{}次生成失败: {}", videoId, attempt, e.getMessage());
            }
        }
        throw new BusinessException(500, "AI 出题失败，请稍后重试");
    }

    private boolean isAdmin() {
        try {
            Object principal = org.springframework.security.core.context.SecurityContextHolder
                    .getContext().getAuthentication().getPrincipal();
            Integer userId = Integer.valueOf(principal.toString());
            User user = userMapper.selectById(userId);
            return user != null && "admin".equals(user.getRole());
        } catch (Exception e) {
            return false;
        }
    }

    private String buildPrompt(MathVideo video) {
        boolean imageAllowed = MathVideoImagePolicy.supports(video.getVideoId());
        String imageInstruction = imageAllowed
                ? "允许生成几何、坐标、函数图象或统计图表题。需要图片时将 needsImage 设为 true，并提供 imagePrompt；每套题最多 3 道图片题。图片只作示意，关键数字、字母、角度和答案必须写在题干中。"
                : "本视频不属于图片题范围，只生成纯文字或纯代数题，needsImage 必须为 false，imagePrompt 必须为 null。";
        return """
你是一位资深的初中数学出题老师。下面是某节教学视频的完整文字稿，请基于这段文字稿，为刚学完该视频的学生生成%d道闯关题目（%d道单选题 + %d道填空题），用来检验学习效果。

【视频标题】%s
【视频文字稿】
%s

要求：
1. 所有题目必须基于视频中讲解的知识点出题，不得超出视频内容范围
2. 单选题：每题4个选项（以 "A. "、"B. "、"C. "、"D. " 开头），只有1个正确答案，correctAnswer 必须是完整选项文本（如 "B. 5"）
3. 填空题：填空位置用 ____ 表示（留1-2个空），答案应简洁（数值、表达式或概念，**不要用 LaTeX 格式写答案**，如直接写 7/10、x+1）
4. 数学公式统一使用 LaTeX 格式表示，如 \\(2x+3\\)、\\((-3)^2\\)、\\(|a|\\)、\\(\\ge\\) 等
5. %s
6. imagePrompt 只能描述图形的结构、位置和关系，不得包含数字、字母、角度、文字、答案或刻度。
7. 题目难度适中，符合初中生认知水平，涵盖视频中不同知识点，避免重复
8. 【重要】explanation 解析要简洁（不超过60字），控制整体输出长度

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {"content": "题目内容", "options": ["A. ...", "B. ...", "C. ...", "D. ..."], "correctAnswer": "A. ...", "explanation": "详细解析", "knowledgePoint": "具体知识点", "needsImage": false, "imagePrompt": null},
    {"content": "填空题内容，含____", "correctAnswer": "答案", "explanation": "详细解析", "knowledgePoint": "具体知识点", "needsImage": false, "imagePrompt": null}
  ]
}
""".formatted(CHOICE_COUNT + FILL_BLANK_COUNT, CHOICE_COUNT, FILL_BLANK_COUNT,
                video.getTitle(), video.getTranscript(), imageInstruction);
    }

    private List<GeneratedQuizQuestion> doGenerate(String prompt) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中数学出题老师，擅长根据教学视频文字稿出题。请严格按照JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt)
        );
        // 10 题含选项/解析输出量大，用更大 max_tokens 防止 JSON 被截断（此前 8000 偶发截断导致解析失败）
        String response = aiService.chatWithException(messages, 16000);
        if (response == null || response.isBlank()) {
            throw new RuntimeException("AI返回空响应");
        }
        String json = extractJson(response);
        json = sanitizeJson(json);
        JsonNode root = objectMapper.readTree(json);
        JsonNode questionsNode = root.path("questions");

        List<GeneratedQuizQuestion> questions = new ArrayList<>();
        int choiceCount = 0;
        int fillBlankCount = 0;
        for (int i = 0; i < questionsNode.size() && questions.size() < CHOICE_COUNT + FILL_BLANK_COUNT; i++) {
            GeneratedQuizQuestion q = parseQuestion(questionsNode.get(i));
            if (q == null) continue;
            if (q.getQuestionType() == 1) {
                if (choiceCount >= CHOICE_COUNT) continue;
                choiceCount++;
            } else {
                if (fillBlankCount >= FILL_BLANK_COUNT) continue;
                fillBlankCount++;
            }
            questions.add(q);
        }
        return questions;
    }

    private GeneratedQuizQuestion parseQuestion(JsonNode qNode) {
        try {
            String content = qNode.path("content").asText();
            if (content == null || content.isBlank()) return null;

            GeneratedQuizQuestion q = new GeneratedQuizQuestion();
            List<String> options = new ArrayList<>();
            JsonNode optsNode = qNode.path("options");
            if (optsNode.isArray()) {
                for (JsonNode opt : optsNode) {
                    options.add(opt.asText());
                }
            }
            String correctAnswer = qNode.path("correctAnswer").asText();
            if (correctAnswer == null || correctAnswer.isBlank()) return null;

            if (options.size() == 4) {
                if (!options.contains(correctAnswer)) return null;
                q.setQuestionType(1);
                q.setOptions(options);
            } else {
                q.setQuestionType(2);
                q.setOptions(null);
            }
            q.setQuestionId("ai-mv-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
            q.setContent(content);
            q.setCorrectAnswer(correctAnswer);
            q.setExplanation(qNode.path("explanation").asText());
            q.setKnowledgePoint(qNode.path("knowledgePoint").asText());
            q.setNeedsImage(qNode.path("needsImage").asBoolean(false));
            String imagePrompt = qNode.path("imagePrompt").asText(null);
            q.setImagePrompt(imagePrompt == null || imagePrompt.isBlank() ? null : imagePrompt.trim());
            return q;
        } catch (Exception e) {
            log.warn("解析数学视频题目失败: {}", e.getMessage());
            return null;
        }
    }

    private void attachImages(MathVideo video, List<GeneratedQuizQuestion> questions) {
        if (!MathVideoImagePolicy.supports(video.getVideoId())) {
            for (GeneratedQuizQuestion question : questions) {
                clearImageFields(question);
            }
            return;
        }

        int imageCount = 0;
        List<CompletableFuture<Void>> futures = new ArrayList<>();
        for (GeneratedQuizQuestion question : questions) {
            if (!question.isNeedsImage() || question.getImagePrompt() == null || imageCount >= MAX_IMAGE_QUESTIONS) {
                clearImageFields(question);
                continue;
            }
            imageCount++;
            futures.add(CompletableFuture.runAsync(() -> {
                try {
                    String imageUrl = mathVideoImageService.getOrGenerate(
                            video.getVideoId(), question.getContent(), question.getImagePrompt());
                    question.setImageUrl(imageUrl);
                } catch (Exception e) {
                    log.warn("数学闯关题图片生成失败，保留无图题目: videoId={}, questionId={}, error={}",
                            video.getVideoId(), question.getQuestionId(), e.getMessage());
                    question.setImageUrl(null);
                }
            }, imageExecutor));
        }
        futures.forEach(CompletableFuture::join);
    }

    private void clearImageFields(GeneratedQuizQuestion question) {
        question.setNeedsImage(false);
        question.setImagePrompt(null);
        question.setImageUrl(null);
    }

    @PreDestroy
    public void shutdownImageExecutor() {
        imageExecutor.shutdown();
    }

    private String extractJson(String response) {
        String trimmed = response.trim();
        if (trimmed.startsWith("```json")) {
            trimmed = trimmed.substring(7);
        } else if (trimmed.startsWith("```")) {
            trimmed = trimmed.substring(3);
        }
        if (trimmed.endsWith("```")) {
            trimmed = trimmed.substring(0, trimmed.length() - 3);
        }
        trimmed = trimmed.trim();
        if (!trimmed.startsWith("{")) {
            int start = trimmed.indexOf("{");
            int end = trimmed.lastIndexOf("}");
            if (start >= 0 && end > start) {
                trimmed = trimmed.substring(start, end + 1);
            }
        }
        return trimmed;
    }

    private String sanitizeJson(String json) {
        if (json == null || json.isEmpty()) return json;
        String result = json;
        result = result.replace("\\\\", "<<ESCAPED_BACKSLASH>>");
        result = result.replace("\\\"", "<<ESCAPED_QUOTE>>");
        result = result.replace("\\/", "<<ESCAPED_SLASH>>");
        result = result.replaceAll("\\\\u([0-9a-fA-F]{4})", "<<UNICODE_$1>>");
        result = result.replaceAll("\\\\times", "\\\\\\\\times");
        result = result.replaceAll("\\\\frac", "\\\\\\\\frac");
        result = result.replaceAll("\\\\left", "\\\\\\\\left");
        result = result.replaceAll("\\\\right", "\\\\\\\\right");
        result = result.replaceAll("\\\\((?![bfnrt])[a-zA-Z()\\[\\]{}|<>^_&%#~$])", "\\\\\\\\$1");
        result = result.replace("<<ESCAPED_BACKSLASH>>", "\\\\");
        result = result.replace("<<ESCAPED_QUOTE>>", "\\\"");
        result = result.replace("<<ESCAPED_SLASH>>", "\\/");
        result = result.replaceAll("<<UNICODE_([0-9a-fA-F]{4})>>", "\\\\u$1");
        return result;
    }
}
