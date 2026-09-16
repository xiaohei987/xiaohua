package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.entity.ChineseVideo;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.ChineseVideoMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.ChineseVideoQuizService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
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
public class ChineseVideoQuizServiceImpl implements ChineseVideoQuizService {

    private final AiService aiService;
    private final ChineseVideoMapper chineseVideoMapper;
    private final UserVideoProgressMapper userVideoProgressMapper;
    private final UserMapper userMapper;
    private final ObjectMapper objectMapper = new ObjectMapper();

    private static final int MAX_RETRIES = 4;
    private static final int CHOICE_COUNT = 7;
    private static final int FILL_BLANK_COUNT = 3;
    private static final int MAX_TRANSCRIPT_CHARS = 18000;
    private static final int MAX_PDF_MATERIAL_CHARS = 6000;

    @Override
    public List<GeneratedQuizQuestion> generateQuiz(Integer userId, String videoId) {
        ChineseVideo video = chineseVideoMapper.selectByVideoId(videoId);
        if (video == null) {
            throw new BusinessException(404, "视频不存在");
        }
        if (video.getTranscript() == null || video.getTranscript().isBlank()) {
            throw new BusinessException(500, "该视频转写稿未就绪，暂无法出题");
        }
        // 校验：必须已完整看过；管理员豁免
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
     * 选择题的去重键必须包含选项：语文选择题常为题干相同、选项不同的形态
     * （如"下列成语使用正确的一项是"），仅按题干去重会误杀大量有效题目，
     * 导致重试也无法凑齐题目数。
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

    private String buildPrompt(ChineseVideo video, int choiceCount, int fillBlankCount, int attempt,
                               List<GeneratedQuizQuestion> acceptedChoices,
                               List<GeneratedQuizQuestion> acceptedFillBlanks) {
        int totalCount = choiceCount + fillBlankCount;
        List<String> acceptedContents = new ArrayList<>();
        acceptedChoices.forEach(question -> acceptedContents.add(question.getContent()));
        acceptedFillBlanks.forEach(question -> acceptedContents.add(question.getContent()));
        String acceptedInstruction = acceptedContents.isEmpty()
                ? ""
                : "\n【已通过校验的题目】\n- " + String.join("\n- ", acceptedContents)
                        + "\n本次生成不得与上述题目重复或仅简单改写。\n";
        String transcript = truncate(video.getTranscript(), MAX_TRANSCRIPT_CHARS);
        String pdfMaterial = video.getPdfMaterial();
        String materialSection = pdfMaterial == null || pdfMaterial.isBlank()
                ? ""
                : "【配套教辅资料（万维中考真题分类）】\n" + truncate(pdfMaterial, MAX_PDF_MATERIAL_CHARS) + "\n\n";
        List<String> examples = new ArrayList<>();
        if (choiceCount > 0) {
            examples.add("{\"content\": \"题目内容\", \"options\": [\"A. ...\", \"B. ...\", \"C. ...\", \"D. ...\"], \"correctAnswer\": \"A. ...\", \"explanation\": \"详细解析\", \"knowledgePoint\": \"具体知识点\"}");
        }
        if (fillBlankCount > 0) {
            examples.add("{\"content\": \"填空题内容，含____\", \"correctAnswer\": \"答案\", \"explanation\": \"详细解析\", \"knowledgePoint\": \"具体知识点\"}");
        }
        return """
你是一位资深的初中语文出题老师。下面是某节初中语文教学视频的完整文字稿和配套教辅资料，请基于这些内容，为刚学完该视频的学生生成%d道闯关题目（%d道单选题 + %d道填空题），用来检验学习效果。

【视频标题】%s
【视频文字稿】
%s
%s
%s
要求：
1. 所有题目必须围绕视频中讲解的知识点出题（如字音字形、成语、病句、标点、修辞、名著常识、古诗词鉴赏、文言文实词虚词翻译、现代文阅读方法等），不得超出视频内容范围
2. 单选题：每题4个选项（以 "A. "、"B. "、"C. "、"D. " 开头），只有1个正确答案，correctAnswer 必须是完整选项文本（如 "B. 铜墙铁壁"）
3. 填空题：填空位置用 ____ 表示（留1-2个空），答案应简洁（字词、成语、诗句、概念等）
4. 字音字形类题目如需注音，直接用汉字加括号拼音表示，如“憎(zēng)恶”，不要使用 LaTeX
5. 题目难度适中，符合初中生认知水平，涵盖视频中不同知识点，避免重复
6. 【重要】explanation 解析要简洁（不超过60字），控制整体输出长度
7. 本次是第%d次生成。严格生成上述数量和题型，不要用选项数量错误的题目凑数

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    %s
  ]
}
""".formatted(totalCount, choiceCount, fillBlankCount,
                video.getTitle(), transcript, materialSection, acceptedInstruction,
                attempt, String.join(",\n    ", examples));
    }

    private String truncate(String text, int maxChars) {
        if (text == null || text.length() <= maxChars) {
            return text;
        }
        return text.substring(0, maxChars) + "\n……（内容过长已截断）";
    }

    private List<GeneratedQuizQuestion> doGenerate(String prompt) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中语文出题老师，擅长根据教学视频文字稿和教辅资料出题。请严格按照JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt)
        );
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
        log.info("AI语文题解析完成: 原始题目数={}, 有效题目数={}, 选择题={}, 填空题={}",
                questionsNode.size(), questions.size(), choiceCount, fillBlankCount);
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
            q.setQuestionId("ai-cv-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
            q.setContent(content);
            q.setCorrectAnswer(correctAnswer);
            q.setExplanation(qNode.path("explanation").asText());
            q.setKnowledgePoint(qNode.path("knowledgePoint").asText());
            return q;
        } catch (Exception e) {
            log.warn("解析语文视频题目失败: {}", e.getMessage());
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
        result = result.replace("<<ESCAPED_BACKSLASH>>", "\\\\");
        result = result.replace("<<ESCAPED_QUOTE>>", "\\\"");
        result = result.replace("<<ESCAPED_SLASH>>", "\\/");
        result = result.replaceAll("<<UNICODE_([0-9a-fA-F]{4})>>", "\\\\u$1");
        return result;
    }
}
