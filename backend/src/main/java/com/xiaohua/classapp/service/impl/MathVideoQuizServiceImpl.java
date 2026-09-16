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
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Locale;
import java.util.Set;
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

    private static final int MAX_RETRIES = 4;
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

        List<GeneratedQuizQuestion> choices = new ArrayList<>();
        List<GeneratedQuizQuestion> fillBlanks = new ArrayList<>();
        Set<String> acceptedContents = new HashSet<>();
        for (int attempt = 1; attempt <= MAX_RETRIES; attempt++) {
            int missingChoices = CHOICE_COUNT - choices.size();
            int missingFillBlanks = FILL_BLANK_COUNT - fillBlanks.size();
            try {
                String prompt = buildPrompt(video, missingChoices, missingFillBlanks, attempt,
                        choices, fillBlanks);
                List<GeneratedQuizQuestion> batch = doGenerate(prompt);
                mergeQuestions(batch, choices, fillBlanks, acceptedContents);
                log.info("[{}] 第{}次生成后累计: 选择题={}/{}, 填空题={}/{}",
                        videoId, attempt, choices.size(), CHOICE_COUNT,
                        fillBlanks.size(), FILL_BLANK_COUNT);
                if (choices.size() == CHOICE_COUNT && fillBlanks.size() == FILL_BLANK_COUNT) {
                    List<GeneratedQuizQuestion> questions = new ArrayList<>(CHOICE_COUNT + FILL_BLANK_COUNT);
                    questions.addAll(choices);
                    questions.addAll(fillBlanks);
                    ensureImageQuestion(video, questions);
                    attachImages(video, questions);
                    return questions;
                }
            } catch (Exception e) {
                log.error("[{}] 第{}次生成失败: {}", videoId, attempt, e.getMessage());
            }
        }
        log.error("[{}] AI出题最终未补齐: 选择题={}/{}, 填空题={}/{}",
                videoId, choices.size(), CHOICE_COUNT, fillBlanks.size(), FILL_BLANK_COUNT);
        throw new BusinessException(500, "AI 出题失败，请稍后重试");
    }

    private void mergeQuestions(List<GeneratedQuizQuestion> batch,
                                List<GeneratedQuizQuestion> choices,
                                List<GeneratedQuizQuestion> fillBlanks,
                                Set<String> acceptedContents) {
        for (GeneratedQuizQuestion question : batch) {
            String contentKey = buildDuplicateKey(question);
            if (contentKey.isEmpty() || acceptedContents.contains(contentKey)) {
                continue;
            }
            if (question.getQuestionType() == 1 && choices.size() < CHOICE_COUNT) {
                choices.add(question);
                acceptedContents.add(contentKey);
            } else if (question.getQuestionType() == 2 && fillBlanks.size() < FILL_BLANK_COUNT) {
                fillBlanks.add(question);
                acceptedContents.add(contentKey);
            }
        }
    }

    private String normalizeContent(String content) {
        return content == null ? "" : content.replaceAll("\\s+", "").trim();
    }

    /**
     * 选择题的去重键必须包含选项：题干相同、选项不同的题目
     * （如"下列说法正确的是"）是有效题目，仅按题干去重会误杀。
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

    private String buildPrompt(MathVideo video, int choiceCount, int fillBlankCount, int attempt,
                               List<GeneratedQuizQuestion> acceptedChoices,
                               List<GeneratedQuizQuestion> acceptedFillBlanks) {
        int totalCount = choiceCount + fillBlankCount;
        List<String> acceptedContents = new ArrayList<>();
        acceptedChoices.forEach(question -> acceptedContents.add(question.getContent()));
        acceptedFillBlanks.forEach(question -> acceptedContents.add(question.getContent()));
        String acceptedInstruction = acceptedContents.isEmpty()
                ? ""
                : "\n【已通过校验的题目】\n- " + String.join("\n- ", acceptedContents)
                        + "\n本次生成不得与上述题目重复或仅改写数字。\n";
        boolean imageAllowed = MathVideoImagePolicy.supports(video.getVideoId());
        String imageInstruction = imageAllowed
                ? "本视频属于图片题范围。如果题目涉及几何、坐标、函数图象或统计图表，请将 needsImage 设为 true，并提供非空 imagePrompt。图片只作示意，关键数字、字母、角度和答案必须写在题干中。"
                : "本视频不属于图片题范围，只生成纯文字或纯代数题，needsImage 必须为 false，imagePrompt 必须为 null。";
        String choiceExample = imageAllowed
                ? "{\"content\": \"需要图形示意的题目内容\", \"options\": [\"A. ...\", \"B. ...\", \"C. ...\", \"D. ...\"], \"correctAnswer\": \"A. ...\", \"explanation\": \"详细解析\", \"knowledgePoint\": \"具体知识点\", \"needsImage\": true, \"imagePrompt\": \"只描述图形结构、位置和关系，不含数字字母\"}"
                : "{\"content\": \"题目内容\", \"options\": [\"A. ...\", \"B. ...\", \"C. ...\", \"D. ...\"], \"correctAnswer\": \"A. ...\", \"explanation\": \"详细解析\", \"knowledgePoint\": \"具体知识点\", \"needsImage\": false, \"imagePrompt\": null}";
        List<String> examples = new ArrayList<>();
        if (choiceCount > 0) {
            examples.add(choiceExample);
        }
        if (fillBlankCount > 0) {
            examples.add("{\"content\": \"填空题内容，含____\", \"correctAnswer\": \"答案\", \"explanation\": \"详细解析\", \"knowledgePoint\": \"具体知识点\", \"needsImage\": false, \"imagePrompt\": null}");
        }
        return """
你是一位资深的初中数学出题老师。下面是某节教学视频的完整文字稿，请基于这段文字稿，为刚学完该视频的学生生成%d道闯关题目（%d道单选题 + %d道填空题），用来检验学习效果。

【视频标题】%s
【视频文字稿】
%s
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
9. 本次是第%d次生成。严格生成上述数量和题型，不要用选项数量错误的题目凑数

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    %s
  ]
}
""".formatted(totalCount, choiceCount, fillBlankCount,
                video.getTitle(), video.getTranscript(), acceptedInstruction,
                imageInstruction, attempt, String.join(",\n    ", examples));
    }

    private List<GeneratedQuizQuestion> doGenerate(String prompt) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中数学出题老师，擅长根据教学视频文字稿出题。请严格按照JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt)
        );
        // 10 题含选项/解析输出量大，用更大 max_tokens 防止 JSON 被截断（此前 8000 偶发截断导致解析失败）
        String response = aiService.chatWithJson(messages, 16000);
        if (response == null || response.isBlank()) {
            throw new RuntimeException("AI返回空响应");
        }
        String json = extractJson(response);
        JsonNode root;
        try {
            root = objectMapper.readTree(json);
        } catch (Exception firstError) {
            try {
                root = objectMapper.readTree(sanitizeJson(json));
            } catch (Exception secondError) {
                throw new RuntimeException("AI返回JSON解析失败，长度=" + response.length(), secondError);
            }
        }
        JsonNode questionsNode = root.isArray() ? root : root.path("questions");
        if (!questionsNode.isArray()) {
            throw new RuntimeException("AI返回JSON缺少questions数组");
        }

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
        log.info("AI数学题解析完成: 原始题目数={}, 有效题目数={}, 选择题={}, 填空题={}",
                questionsNode.size(), questions.size(), choiceCount, fillBlankCount);
        return questions;
    }

    /**
     * 图片白名单视频至少补足一道图片题，避免模型因遗漏字段导致整套题完全不生图。
     * 优先使用模型已有的 imagePrompt；没有时根据视频/题目主题生成不含答案数据的示意提示词。
     */
    private void ensureImageQuestion(MathVideo video, List<GeneratedQuizQuestion> questions) {
        if (!MathVideoImagePolicy.supports(video.getVideoId())) {
            return;
        }

        GeneratedQuizQuestion candidate = null;
        int bestScore = -1;
        for (GeneratedQuizQuestion question : questions) {
            int score = visualKeywordScore(video.getTitle(), question);
            if (question.isNeedsImage() && question.getImagePrompt() != null
                    && !question.getImagePrompt().isBlank()) {
                score += 100;
            }
            if (score > bestScore) {
                bestScore = score;
                candidate = question;
            }
        }
        if (candidate == null) {
            return;
        }

        boolean hasImageQuestion = questions.stream()
                .anyMatch(question -> question.isNeedsImage()
                        && question.getImagePrompt() != null
                        && !question.getImagePrompt().isBlank());
        if (hasImageQuestion) {
            return;
        }

        candidate.setNeedsImage(true);
        if (candidate.getImagePrompt() == null || candidate.getImagePrompt().isBlank()) {
            candidate.setImagePrompt(buildFallbackImagePrompt(video.getTitle(), candidate));
        }
        log.warn("[{}] 文本模型未返回图片题标记，已启用图片题兜底: questionId={}, score={}",
                video.getVideoId(), candidate.getQuestionId(), bestScore);
    }

    private int visualKeywordScore(String title, GeneratedQuizQuestion question) {
        String text = ((title == null ? "" : title) + " "
                + (question.getContent() == null ? "" : question.getContent()) + " "
                + (question.getKnowledgePoint() == null ? "" : question.getKnowledgePoint()))
                .toLowerCase(Locale.ROOT);
        String[] keywords = {"数轴", "坐标", "函数", "图象", "图像", "几何", "三角形", "四边形",
                "多边形", "圆", "切线", "弦", "弧", "角", "线段", "平行", "垂直", "对称",
                "平移", "旋转", "面积", "体积", "勾股", "相似", "投影", "三视图", "展开图",
                "统计", "平均数", "中位数", "方差", "扇形"};
        int score = 0;
        for (String keyword : keywords) {
            if (text.contains(keyword)) score++;
        }
        return score;
    }

    private String buildFallbackImagePrompt(String title, GeneratedQuizQuestion question) {
        String text = ((title == null ? "" : title) + " "
                + (question.getContent() == null ? "" : question.getContent()))
                .toLowerCase(Locale.ROOT);
        if (text.contains("数轴")) {
            return "绘制一条水平数轴的结构示意，表现原点、正负方向和点的相对位置，不添加数字、字母、刻度或文字。";
        }
        if (text.contains("坐标")) {
            return "绘制平面直角坐标系及点或图形的相对位置示意，不添加数字、字母、刻度或文字。";
        }
        if (text.contains("函数") || text.contains("图象") || text.contains("图像")) {
            return "绘制坐标轴和函数曲线的结构示意，不添加数字、字母、刻度、公式或文字。";
        }
        if (text.contains("圆") || text.contains("切线") || text.contains("弦") || text.contains("弧")) {
            return "绘制圆及相关线段、切线或弦的几何关系示意，不添加数字、字母、角度或文字。";
        }
        if (text.contains("三角形") || text.contains("四边形") || text.contains("多边形")) {
            return "绘制相关多边形及必要辅助线的几何结构示意，不添加数字、字母、角度或文字。";
        }
        return "绘制题目涉及图形的简洁几何结构和空间关系示意，不添加数字、字母、角度、刻度或文字。";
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
                String normalizedAnswer = normalizeChoiceAnswer(options, correctAnswer);
                if (normalizedAnswer == null) {
                    log.warn("选择题正确答案无法匹配选项: answer={}", correctAnswer);
                    return null;
                }
                correctAnswer = normalizedAnswer;
                q.setQuestionType(1);
                q.setOptions(options);
            } else if (options.isEmpty()) {
                q.setQuestionType(2);
                q.setOptions(null);
            } else {
                log.warn("题目选项数量无效: options={}", options.size());
                return null;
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

    /** 兼容模型只返回 A/B/C/D 或带空格、括号的答案。 */
    private String normalizeChoiceAnswer(List<String> options, String answer) {
        if (answer == null || answer.isBlank()) return null;
        String normalized = answer.trim();
        for (String option : options) {
            if (option != null && option.trim().equals(normalized)) {
                return option;
            }
        }
        String letter = normalized
                .replaceFirst("(?i)^答案(?:是|为)?[：:]?\\s*", "")
                .replaceAll("[.、：:）)\\s].*$", "")
                .toUpperCase(Locale.ROOT);
        if (letter.length() == 1 && letter.charAt(0) >= 'A' && letter.charAt(0) <= 'D') {
            int index = letter.charAt(0) - 'A';
            return options.get(index);
        }
        String answerText = stripOptionLabel(normalized);
        for (String option : options) {
            if (answerText.equals(stripOptionLabel(option))) {
                return option;
            }
        }
        return null;
    }

    private String stripOptionLabel(String value) {
        if (value == null) return "";
        return value.trim()
                .replaceFirst("(?i)^[A-D]\\s*[.、：:）)]\\s*", "")
                .replaceAll("\\s+", "");
    }

    private void attachImages(MathVideo video, List<GeneratedQuizQuestion> questions) {
        if (!MathVideoImagePolicy.supports(video.getVideoId())) {
            for (GeneratedQuizQuestion question : questions) {
                clearImageFields(question);
            }
            return;
        }

        int imageCount = 0;
        int modelMarkedCount = (int) questions.stream()
                .filter(question -> question.isNeedsImage()
                        && question.getImagePrompt() != null
                        && !question.getImagePrompt().isBlank())
                .count();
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
        log.info("[{}] 图片题处理: 模型标记={}, 提交生图={}, 上限={}",
                video.getVideoId(), modelMarkedCount, imageCount, MAX_IMAGE_QUESTIONS);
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
        if (!trimmed.startsWith("{") && !trimmed.startsWith("[")) {
            int objectStart = trimmed.indexOf("{");
            int arrayStart = trimmed.indexOf("[");
            int start;
            if (objectStart < 0) {
                start = arrayStart;
            } else if (arrayStart < 0) {
                start = objectStart;
            } else {
                start = Math.min(objectStart, arrayStart);
            }
            int objectEnd = trimmed.lastIndexOf("}");
            int arrayEnd = trimmed.lastIndexOf("]");
            int end = Math.max(objectEnd, arrayEnd);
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
