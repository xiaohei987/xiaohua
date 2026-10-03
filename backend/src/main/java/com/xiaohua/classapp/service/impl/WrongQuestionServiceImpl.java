package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.TrainingResultDTO;
import com.xiaohua.classapp.entity.WrongQuestion;
import com.xiaohua.classapp.entity.WrongTrainingAnswer;
import com.xiaohua.classapp.entity.WrongTrainingSession;
import com.xiaohua.classapp.mapper.WrongQuestionMapper;
import com.xiaohua.classapp.mapper.WrongTrainingAnswerMapper;
import com.xiaohua.classapp.mapper.WrongTrainingSessionMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.MathVideoImageService;
import com.xiaohua.classapp.service.WrongQuestionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class WrongQuestionServiceImpl implements WrongQuestionService {

    private final WrongQuestionMapper wrongQuestionMapper;
    private final WrongTrainingSessionMapper sessionMapper;
    private final WrongTrainingAnswerMapper answerMapper;
    private final AiService aiService;
    private final MathVideoImageService mathVideoImageService;
    private final CoinService coinService;
    private final CoinSettingService coinSettingService;
    private final ObjectMapper objectMapper;

    private static final Map<String, String> SUBJECT_NAMES = Map.of(
        "chinese", "语文",
        "math", "数学",
        "english", "英语",
        "history", "历史",
        "geography", "地理",
        "politics", "政治",
        "biology", "生物"
    );

    @Override
    public void addWrongQuestion(WrongQuestion question) {
        wrongQuestionMapper.insert(question);
    }

    @Override
    public Map<String, Integer> getStats(Integer userId) {
        try {
            List<Map<String, Object>> stats = wrongQuestionMapper.selectStatsByUserId(userId);
            Map<String, Integer> result = new LinkedHashMap<>();
            for (Map<String, Object> row : stats) {
                Object subjectIdObj = row.get("subject_id");
                if (subjectIdObj == null) subjectIdObj = row.get("SUBJECT_ID");
                Object countObj = row.get("count");
                if (countObj == null) countObj = row.get("COUNT");
                String subjectId = subjectIdObj != null ? subjectIdObj.toString() : "unknown";
                int count = countObj instanceof Number ? ((Number) countObj).intValue() : 0;
                result.put(subjectId, count);
            }
            return result;
        } catch (Exception e) {
            log.error("获取错题统计失败: userId={}", userId, e);
            return new LinkedHashMap<>();
        }
    }

    @Override
    public List<WrongQuestion> listBySubject(Integer userId, String subjectId, int page, int size) {
        try {
            LambdaQueryWrapper<WrongQuestion> wrapper = Wrappers.lambdaQuery();
            wrapper.eq(WrongQuestion::getUserId, userId)
                   .eq(WrongQuestion::getSubjectId, subjectId)
                   .orderByDesc(WrongQuestion::getCreatedAt);
            com.baomidou.mybatisplus.extension.plugins.pagination.Page<WrongQuestion> mpPage =
                new com.baomidou.mybatisplus.extension.plugins.pagination.Page<>(page, size);
            wrongQuestionMapper.selectPage(mpPage, wrapper);
            return mpPage.getRecords();
        } catch (Exception e) {
            log.error("获取错题列表失败: userId={}, subjectId={}", userId, subjectId, e);
            return new ArrayList<>();
        }
    }

    @Override
    public void deleteWrongQuestion(Integer userId, Long id) {
        LambdaQueryWrapper<WrongQuestion> wrapper = Wrappers.lambdaQuery();
        wrapper.eq(WrongQuestion::getId, id)
               .eq(WrongQuestion::getUserId, userId);
        wrongQuestionMapper.delete(wrapper);
    }

    @Override
    @Transactional
    public Map<String, Object> startTraining(Integer userId, String subjectId) {
        // 1. 查询该学科错题作为AI参考样本，最多20条
        LambdaQueryWrapper<WrongQuestion> wrapper = Wrappers.lambdaQuery();
        wrapper.eq(WrongQuestion::getUserId, userId)
               .eq(WrongQuestion::getSubjectId, subjectId)
               .orderByDesc(WrongQuestion::getCreatedAt)
               .last("LIMIT 20");
        List<WrongQuestion> wrongQuestions = wrongQuestionMapper.selectList(wrapper);

        if (wrongQuestions.isEmpty()) {
            throw new BusinessException(400, "该学科暂无错题");
        }

        // 2. 生成sessionId
        String sessionId = "wts-" + UUID.randomUUID().toString().replace("-", "");

        // 3. 尝试AI生成，失败则使用错题直接复习
        // 样本中含图形题错题时，要求 AI 出图形题并附带图片描述
        boolean hasImageWrongQuestions = wrongQuestions.stream().anyMatch(
                wq -> "math_quiz_image".equals(wq.getSourceType()) || "图形题".equals(wq.getKnowledgePoint()));
        List<Map<String, Object>> questions;
        try {
            String subjectName = SUBJECT_NAMES.getOrDefault(subjectId, subjectId);
            String prompt = buildAiPrompt(wrongQuestions, subjectName, hasImageWrongQuestions);

            List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中" + subjectName + "教师，擅长根据学生错题设计针对性训练题目。请严格按JSON格式输出。"),
                Map.of("role", "user", "content", prompt)
            );

            String aiResponse = aiService.chatWithException(messages);
            questions = parseAiResponse(aiResponse);
            log.info("AI生成错题训练题目成功: userId={}, subjectId={}, count={}", userId, subjectId, questions.size());
        } catch (Exception e) {
            log.warn("AI生成错题训练题目失败，回退到错题直接复习模式: userId={}, subjectId={}", userId, subjectId, e);
            questions = buildFallbackQuestions(wrongQuestions);
        }

        // 4. 打乱选择题选项顺序，避免 LLM 位置偏差导致正确答案总是 A
        for (Map<String, Object> q : questions) {
            Integer type = (Integer) q.get("type");
            if (type != null && type == 1) {
                shuffleOptions(q);
            }
        }

        // 5. 仅当错题样本中确有图形题错题时，才为 AI 标记的图形题调用生图 API；
        //    普通错题训练一律不生图，避免 AI 擅自标记 needsImage 产生无谓调用
        if (hasImageWrongQuestions) {
            attachTrainingImages(sessionId, questions);
        }

        // 6. 保存会话和题目
        WrongTrainingSession session = new WrongTrainingSession();
        session.setSessionId(sessionId);
        session.setUserId(userId);
        session.setSubjectId(subjectId);
        List<Long> wrongIds = wrongQuestions.stream().map(WrongQuestion::getId).toList();
        try {
            session.setWrongIdsJson(objectMapper.writeValueAsString(wrongIds));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "错题ID序列化失败");
        }
        session.setStatus(0);
        session.setTotalCount(questions.size());
        sessionMapper.insert(session);

        // 保存题目到训练作答表
        int order = 1;
        for (Map<String, Object> q : questions) {
            WrongTrainingAnswer answer = new WrongTrainingAnswer();
            answer.setSessionId(sessionId);
            answer.setQuestionOrder(order++);
            answer.setQuestionContent((String) q.get("content"));
            answer.setQuestionType((Integer) q.get("type"));
            List<String> options = (List<String>) q.get("options");
            if (options != null) {
                try {
                    answer.setOptionsJson(objectMapper.writeValueAsString(options));
                } catch (JsonProcessingException e) {
                    answer.setOptionsJson("[]");
                }
            }
            answer.setCorrectAnswer((String) q.get("correctAnswer"));
            answer.setScore((Integer) q.getOrDefault("score", 5));
            answer.setImageUrl((String) q.get("imageUrl"));
            answerMapper.insert(answer);
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("sessionId", sessionId);
        result.put("questions", questions);
        result.put("wrongCount", wrongQuestions.size());
        return result;
    }

    /**
     * 为 AI 标记 needsImage 的训练题生成配图（走生图 API，带30天缓存）。
     * 单题失败只记日志并降级为纯文字题，不影响训练创建。
     */
    private void attachTrainingImages(String sessionId, List<Map<String, Object>> questions) {
        for (Map<String, Object> q : questions) {
            if (!Boolean.TRUE.equals(q.get("needsImage"))) continue;
            String content = (String) q.get("content");
            String imagePrompt = (String) q.get("imagePrompt");
            if (content == null || content.isBlank() || imagePrompt == null || imagePrompt.isBlank()) {
                continue;
            }
            try {
                String imageUrl = mathVideoImageService.getOrGenerate(
                        "wrong-training-" + sessionId, content, imagePrompt);
                q.put("imageUrl", imageUrl);
            } catch (Exception e) {
                log.warn("错题训练图形题配图生成失败，降级为纯文字题: sessionId={}, content={}",
                        sessionId, content, e);
            }
        }
    }

    @SuppressWarnings("unchecked")
    private void shuffleOptions(Map<String, Object> question) {
        List<String> options = (List<String>) question.get("options");
        String correctAnswer = (String) question.get("correctAnswer");
        if (options == null || options.size() < 2 || correctAnswer == null || correctAnswer.isBlank()) return;

        // 提取正确答案对应的选项索引（AI 可能返回 "B" 或 "B. xxx"）
        String correctLetter = extractOptionLetter(correctAnswer);
        // 校验：correctLetter 必须是单个 A-Z 字母，否则 indexOf("") 等会误判，
        // 此时跳过打乱，保留 AI 给定的原始选项顺序（Bug 2/3 修复）
        if (correctLetter.length() != 1 || correctLetter.charAt(0) < 'A' || correctLetter.charAt(0) > 'Z') {
            log.warn("选择题 correctAnswer 无法解析为合法选项字母，跳过打乱: correctAnswer={}", correctAnswer);
            return;
        }
        int correctIndex = correctLetter.charAt(0) - 'A';

        // 去掉选项中的字母前缀（如 "A. xxx" → "xxx"）
        List<String> stripped = new ArrayList<>();
        for (String opt : options) {
            stripped.add(stripOptionPrefix(opt));
        }

        String correctText = (correctIndex >= 0 && correctIndex < stripped.size())
                ? stripped.get(correctIndex) : "";

        // 打乱
        Collections.shuffle(stripped);

        // 找到正确答案的新位置
        // 注意：correctText 不能是空串，否则 indexOf("") 恒返回 0，会把正确答案强制改成 A
        int newCorrectIndex = (correctText != null && !correctText.isEmpty())
                ? stripped.indexOf(correctText) : -1;
        if (newCorrectIndex < 0) {
            log.warn("打乱选项后未找到原始正确答案，放弃打乱以避免答案错位: correctAnswer={}", correctAnswer);
            return;
        }

        question.put("options", stripped);
        question.put("correctAnswer", String.valueOf((char) ('A' + newCorrectIndex)));
    }

    private String stripOptionPrefix(String option) {
        if (option == null) return "";
        String trimmed = option.trim();
        // 匹配 "A. "、"A、"、"A " 等前缀
        if (trimmed.length() >= 2 && Character.isLetter(trimmed.charAt(0))) {
            char next = trimmed.charAt(1);
            if (next == '.' || next == '、' || next == ' ') {
                return trimmed.substring(2).trim();
            }
            if (trimmed.length() >= 3 && (trimmed.startsWith("A.") || trimmed.startsWith("B.") ||
                    trimmed.startsWith("C.") || trimmed.startsWith("D."))) {
                return trimmed.substring(2).trim();
            }
        }
        return trimmed;
    }

    private String buildAiPrompt(List<WrongQuestion> wrongQuestions, String subjectName, boolean hasImageWrongQuestions) {
        StringBuilder sb = new StringBuilder();
        sb.append("你是一位资深初中").append(subjectName).append("教师。请根据以下学生的错题，生成针对性的训练题目。\n\n");
        sb.append("## 学生错题（共").append(wrongQuestions.size()).append("题）\n");

        int i = 1;
        for (WrongQuestion wq : wrongQuestions) {
            sb.append("错题").append(i++).append("：\n");
            sb.append("- 题目：").append(wq.getQuestionContent() != null ? wq.getQuestionContent() : "").append("\n");
            sb.append("- 学生错误答案：").append(wq.getUserAnswer() != null ? wq.getUserAnswer() : "").append("\n");
            sb.append("- 正确答案：").append(wq.getCorrectAnswer() != null ? wq.getCorrectAnswer() : "").append("\n");
            sb.append("- 知识点：").append(wq.getKnowledgePoint() != null ? wq.getKnowledgePoint() : "").append("\n\n");
        }

        sb.append("## 要求\n");
        sb.append("## 重要：不论错题样本有多少道，必须恰好生成10道训练题目！\n");
        sb.append("1. 题型分布：选择题4道、填空题3道、简答题3道（一共10道）\n");
        sb.append("2. 如错题样本不足10道，针对相同知识点从不同角度多出几道同类题凑满10道\n");
        sb.append("3. 如错题样本超过10道，选取最典型的10个知识点各出1道\n");
        sb.append("4. 难度略高于原题，帮助学生真正掌握\n");
        sb.append("5. 题目必须与原题不同，但考查相同知识点\n");
        sb.append("6. 选择题每题4个选项，只有1个正确答案\n");
        sb.append("7. 每题5分\n");
        if (hasImageWrongQuestions) {
            sb.append("8. 学生的错题中包含图形题（几何图/函数图像/统计图等），必须生成至少2道图形题，");
            sb.append("并给这些题加上 \"needsImage\": true 和 \"imagePrompt\" 字段；");
            sb.append("imagePrompt 只描述图形结构（如\"一个三角形，内部有一条从顶点到底边的高\"），");
            sb.append("禁止包含数字、字母、角度值、公式或答案；其他题固定 \"needsImage\": false\n");
        }
        sb.append("\n## 输出格式\n");
        sb.append("请以严格JSON格式返回，不要添加任何额外说明：\n\n");
        sb.append("{\n");
        sb.append("  \"questions\": [\n");
        sb.append("    {\n");
        sb.append("      \"questionId\": \"wq-ai-001\",\n");
        sb.append("      \"type\": 1,\n");
        sb.append("      \"content\": \"题目内容\",\n");
        sb.append("      \"options\": [\"A. xxx\", \"B. xxx\", \"C. xxx\", \"D. xxx\"],\n");
        sb.append("      \"correctAnswer\": \"B\",\n");
        sb.append("      \"explanation\": \"解析\",\n");
        sb.append("      \"knowledgePoint\": \"知识点\",\n");
        sb.append("      \"score\": 5,\n");
        sb.append("      \"needsImage\": false,\n");
        sb.append("      \"imagePrompt\": null\n");
        sb.append("    }\n");
        sb.append("  ]\n");
        sb.append("}");

        return sb.toString();
    }

    private List<Map<String, Object>> parseAiResponse(String response) {
        try {
            // 去除可能的markdown代码块
            String cleaned = response.trim();
            if (cleaned.startsWith("```json")) {
                cleaned = cleaned.substring(7);
            } else if (cleaned.startsWith("```")) {
                cleaned = cleaned.substring(3);
            }
            if (cleaned.endsWith("```")) {
                cleaned = cleaned.substring(0, cleaned.length() - 3);
            }
            cleaned = cleaned.trim();

            Map<String, Object> root = objectMapper.readValue(cleaned, new TypeReference<>() {});
            List<Map<String, Object>> questions = (List<Map<String, Object>>) root.get("questions");
            if (questions == null || questions.isEmpty()) {
                throw new BusinessException(500, "AI未生成有效题目");
            }
            return questions;
        } catch (Exception e) {
            log.error("AI题目解析失败: response={}", response, e);
            throw new BusinessException(500, "AI题目生成失败，请稍后重试");
        }
    }

    private List<Map<String, Object>> buildFallbackQuestions(List<WrongQuestion> wrongQuestions) {
        List<Map<String, Object>> questions = new ArrayList<>();
        int i = 1;
        for (WrongQuestion wq : wrongQuestions) {
            Map<String, Object> q = new LinkedHashMap<>();
            q.put("questionId", "wq-fb-" + String.format("%03d", i++));
            q.put("type", 2); // 填空题，用户直接作答
            q.put("content", wq.getQuestionContent() != null ? wq.getQuestionContent() : "");
            q.put("options", List.of());
            q.put("correctAnswer", wq.getCorrectAnswer() != null ? wq.getCorrectAnswer() : "");
            q.put("explanation", "你之前的答案是：" + (wq.getUserAnswer() != null ? wq.getUserAnswer() : "无"));
            q.put("knowledgePoint", wq.getKnowledgePoint() != null ? wq.getKnowledgePoint() : "");
            q.put("score", 5);
            questions.add(q);
        }
        return questions;
    }

    @Override
    @Transactional
    public Map<String, Object> submitAnswer(Integer userId, String sessionId, int questionOrder, String userAnswer) {
        // 会话归属校验：sessionId 泄露（日志/截图）不能让他人替答、拿到正确答案
        WrongTrainingSession session = sessionMapper.selectById(sessionId);
        if (session == null) {
            throw new BusinessException(404, "训练会话不存在");
        }
        if (!session.getUserId().equals(userId)) {
            throw new BusinessException(403, "无权访问该训练会话");
        }

        LambdaQueryWrapper<WrongTrainingAnswer> wrapper = Wrappers.lambdaQuery();
        wrapper.eq(WrongTrainingAnswer::getSessionId, sessionId)
               .eq(WrongTrainingAnswer::getQuestionOrder, questionOrder);
        WrongTrainingAnswer answer = answerMapper.selectOne(wrapper);

        if (answer == null) {
            throw new BusinessException(404, "题目不存在");
        }

        // 查询会话获取学科名，用于 AI 批改的教师身份（不同学科判分尺度不同）
        String subjectName = SUBJECT_NAMES.getOrDefault(session.getSubjectId(), "");

        boolean isCorrect = false;
        int score = 0;
        String explanation = "";

        if (answer.getQuestionType() == 1) {
            // 选择题：字母匹配
            String correct = answer.getCorrectAnswer() != null ? answer.getCorrectAnswer().trim() : "";
            String user = userAnswer != null ? userAnswer.trim() : "";
            String correctLetter = extractOptionLetter(correct);
            String userLetter = extractOptionLetter(user);
            isCorrect = !correctLetter.isEmpty() && correctLetter.equalsIgnoreCase(userLetter);
            score = isCorrect ? answer.getScore() : 0;
        } else if (answer.getQuestionType() == 2) {
            // 填空题：先尝试本地匹配（含 LaTeX/全角/数值归一化），匹配不上再走 AI 批改
            String correct = answer.getCorrectAnswer() != null ? answer.getCorrectAnswer().trim() : "";
            String user = userAnswer != null ? userAnswer.trim() : "";
            if (isNumericEqual(correct, user) || isTextMatch(correct, user)) {
                isCorrect = true;
            }
            if (!isCorrect) {
                // 本地匹配失败，调用 AI 灵活判分
                Map<String, Object> aiResult = aiGradeAnswer(
                        answer.getQuestionContent(), correct, user, "填空题", subjectName);
                isCorrect = (boolean) aiResult.get("isCorrect");
                explanation = (String) aiResult.get("explanation");
            }
            score = isCorrect ? answer.getScore() : 0;
        } else {
            // 简答题：AI 批改
            String correct = answer.getCorrectAnswer() != null ? answer.getCorrectAnswer().trim() : "";
            String user = userAnswer != null ? userAnswer.trim() : "";
            Map<String, Object> aiResult = aiGradeAnswer(
                    answer.getQuestionContent(), correct, user, "简答题", subjectName);
            isCorrect = (boolean) aiResult.get("isCorrect");
            explanation = (String) aiResult.get("explanation");
            score = isCorrect ? answer.getScore() : 0;
        }

        answer.setUserAnswer(userAnswer);
        answer.setIsCorrect(isCorrect ? 1 : 0);
        answer.setScore(score);
        answerMapper.updateById(answer);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("isCorrect", isCorrect);
        result.put("score", score);
        result.put("correctAnswer", answer.getCorrectAnswer());
        result.put("explanation", explanation);
        return result;
    }

    private String extractOptionLetter(String option) {
        if (option == null || option.isEmpty()) return "";
        option = option.trim();
        char first = option.charAt(0);
        if ((first >= 'A' && first <= 'Z') || (first >= 'a' && first <= 'z')) {
            return String.valueOf(first).toUpperCase();
        }
        // AI 可能返回 "答案：B"、"正确答案是B" 等带前缀的格式，提取首个 A-Z 字母
        // 注意：不能用 Character.isLetter()，否则中文（如"答"）会被误当成选项字母
        for (int i = 0; i < option.length(); i++) {
            char c = option.charAt(i);
            if ((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')) {
                return String.valueOf(c).toUpperCase();
            }
        }
        return "";
    }

    /**
     * 填空题文本判分：忽略大小写、空白、中文标点、全角字符、LaTeX 分数后精确比较
     * 注意：不能用 contains()，否则 "水" 会匹配 "水何澹澹" 等短答案误判
     */
    private boolean isTextMatch(String correct, String user) {
        if (correct == null || correct.isEmpty() || user == null || user.isEmpty()) return false;
        if (correct.equalsIgnoreCase(user)) return true;
        String cleanCorrect = normalizeAnswerText(correct);
        String cleanUser = normalizeAnswerText(user);
        return !cleanCorrect.isEmpty() && cleanCorrect.equals(cleanUser);
    }

    /**
     * 填空题数值判分：分数（7/10、\frac{7}{10}）、小数（0.7）、百分数（70%）等值比较。
     * 先于文本判分执行，避免 "1/2" 归一化后变成 "12" 与用户填 "12" 误匹配
     */
    private boolean isNumericEqual(String correct, String user) {
        Double correctNum = parseAnswerNumber(correct);
        Double userNum = parseAnswerNumber(user);
        return correctNum != null && userNum != null && Math.abs(correctNum - userNum) < 1e-6;
    }

    /**
     * 答案文本归一化：LaTeX 分数 → a/b，全角转半角，去空白和中文标点，统一小写
     */
    private String normalizeAnswerText(String s) {
        if (s == null) return "";
        String t = s.trim();
        // LaTeX 分数：\frac{7}{10} / \dfrac{7}{10} → 7/10
        t = t.replaceAll("\\\\d?frac\\{([^{}]*)\\}\\{([^{}]*)\\}", "$1/$2");
        // 全角转半角
        StringBuilder sb = new StringBuilder(t.length());
        for (char c : t.toCharArray()) {
            if (c >= '０' && c <= '９') sb.append((char) (c - '０' + '0'));
            else if (c >= 'Ａ' && c <= 'Ｚ') sb.append((char) (c - 'Ａ' + 'A'));
            else if (c >= 'ａ' && c <= 'ｚ') sb.append((char) (c - 'ａ' + 'a'));
            else if (c == '．') sb.append('.');
            else if (c == '／') sb.append('/');
            else if (c == '（') sb.append('(');
            else if (c == '）') sb.append(')');
            else sb.append(c);
        }
        // 去空白（含全角空格）和中文标点；保留 . / 以便与数值比较保持同一基准
        return sb.toString().replaceAll("[\\s\\u3000。，、；：！？…]+", "").toLowerCase();
    }

    /**
     * 解析数值答案：支持小数（0.7）、分数（7/10、\frac{7}{10}）、百分数（70%）；解析失败返回 null
     */
    private Double parseAnswerNumber(String s) {
        if (s == null || s.isBlank()) return null;
        String t = s.trim();
        // LaTeX 分数 → a/b
        t = t.replaceAll("\\\\d?frac\\{([^{}]*)\\}\\{([^{}]*)\\}", "$1/$2");
        // 全角数字/点/斜杠转半角
        StringBuilder sb = new StringBuilder(t.length());
        for (char c : t.toCharArray()) {
            if (c >= '０' && c <= '９') sb.append((char) (c - '０' + '0'));
            else if (c == '．') sb.append('.');
            else if (c == '／') sb.append('/');
            else sb.append(c);
        }
        t = sb.toString().trim();
        if (t.contains("/")) {
            String[] parts = t.split("/");
            if (parts.length != 2) return null;
            try {
                double num = Double.parseDouble(parts[0].trim());
                double den = Double.parseDouble(parts[1].trim());
                return den == 0 ? null : num / den;
            } catch (NumberFormatException e) {
                return null;
            }
        }
        if (t.endsWith("%")) {
            try {
                return Double.parseDouble(t.substring(0, t.length() - 1).trim()) / 100.0;
            } catch (NumberFormatException e) {
                return null;
            }
        }
        try {
            return Double.parseDouble(t);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /**
     * AI 批改不可用时的宽松回退：用户答案完整包含参考答案即判对。
     * 仅当用户答案长度 >= 参考答案长度，避免 "水" 匹配 "水何澹澹" 这类误判
     */
    private Map<String, Object> looseFallback(String correct, String user) {
        boolean isCorrect = false;
        if (correct != null && user != null && !correct.isEmpty() && !user.isEmpty()) {
            String cleanCorrect = normalizeAnswerText(correct);
            String cleanUser = normalizeAnswerText(user);
            isCorrect = !cleanCorrect.isEmpty()
                    && cleanUser.length() >= cleanCorrect.length()
                    && cleanUser.contains(cleanCorrect);
        }
        Map<String, Object> fallback = new LinkedHashMap<>();
        fallback.put("isCorrect", isCorrect);
        fallback.put("explanation", "AI批改暂不可用");
        return fallback;
    }

    /**
     * 调用 AI 批改填空题/简答题
     *
     * @param subjectName 学科名（如"数学"），决定批改教师的身份；为空时用通用身份
     */
    private Map<String, Object> aiGradeAnswer(String question, String correctAnswer, String userAnswer, String questionType, String subjectName) {
        try {
            String teacher = subjectName == null || subjectName.isBlank()
                    ? "初中阅卷老师" : "初中" + subjectName + "阅卷老师";
            String prompt = String.format(
                "你是一位严格的%s，请批改以下%s。\n\n" +
                "## 题目\n%s\n\n" +
                "## 参考答案\n%s\n\n" +
                "## 学生答案\n%s\n\n" +
                "## 批改要求\n" +
                "1. 判断学生答案是否正确（语义等价即可，不必字字相同）\n" +
                "2. 填空题：核心知识点答对即算正确，允许简写、同义词\n" +
                "3. 简答题：要点齐全即可，允许表述不同，但缺少关键要点算错\n" +
                "4. 给出简短的批改说明（30字以内）\n\n" +
                "请严格按以下 JSON 格式返回，不要添加任何额外内容：\n" +
                "{\"isCorrect\": true/false, \"explanation\": \"批改说明\"}",
                teacher, questionType, question, correctAnswer, userAnswer
            );

            List<Map<String, String>> messages = List.of(
                Map.of("role", "user", "content", prompt)
            );

            String aiResponse = aiService.chatWithException(messages);
            return parseGradeResponse(aiResponse, correctAnswer, userAnswer);
        } catch (Exception e) {
            // 注意：AI 不可用时不能一律判错，否则用户答对也会被判错。
            // 回退为宽松本地匹配：用户答案完整包含参考答案即判对
            log.warn("AI批改失败，回退为宽松本地匹配: questionType={}, err={}", questionType, e.getMessage());
            return looseFallback(correctAnswer, userAnswer);
        }
    }

    private Map<String, Object> parseGradeResponse(String response, String correctAnswer, String userAnswer) {
        try {
            String cleaned = response.trim();
            if (cleaned.startsWith("```json")) cleaned = cleaned.substring(7);
            else if (cleaned.startsWith("```")) cleaned = cleaned.substring(3);
            if (cleaned.endsWith("```")) cleaned = cleaned.substring(0, cleaned.length() - 3);
            cleaned = cleaned.trim();

            Map<String, Object> parsed = objectMapper.readValue(cleaned, new TypeReference<>() {});
            Object isCorrectVal = parsed.get("isCorrect");
            // LLM 有时把布尔写成字符串 "true"/"false"，统一兼容，避免答对被判错
            boolean isCorrect = Boolean.TRUE.equals(isCorrectVal)
                    || (isCorrectVal instanceof String s && "true".equalsIgnoreCase(s.trim()));
            Map<String, Object> result = new LinkedHashMap<>();
            result.put("isCorrect", isCorrect);
            result.put("explanation", parsed.getOrDefault("explanation", "").toString());
            return result;
        } catch (Exception e) {
            log.warn("AI批改结果解析失败，回退为宽松本地匹配: {}", e.getMessage());
            return looseFallback(correctAnswer, userAnswer);
        }
    }

    @Override
    @Transactional
    public TrainingResultDTO finishTraining(Integer userId, String sessionId) {
        WrongTrainingSession session = sessionMapper.selectById(sessionId);
        if (session == null) {
            throw new BusinessException(404, "训练会话不存在");
        }
        if (!session.getUserId().equals(userId)) {
            throw new BusinessException(403, "无权访问该训练会话");
        }
        // 防止重复结算刷金币：已完成的会话拒绝再次结算
        if (session.getStatus() != null && session.getStatus() == 1) {
            throw new BusinessException(400, "该训练会话已完成结算，请勿重复提交");
        }

        // 查询所有作答
        LambdaQueryWrapper<WrongTrainingAnswer> wrapper = Wrappers.lambdaQuery();
        wrapper.eq(WrongTrainingAnswer::getSessionId, sessionId);
        List<WrongTrainingAnswer> answers = answerMapper.selectList(wrapper);

        int correctCount = 0;
        for (WrongTrainingAnswer a : answers) {
            if (a.getIsCorrect() != null && a.getIsCorrect() == 1) {
                correctCount++;
            }
        }
        int totalCount = answers.size();
        BigDecimal accuracy = totalCount > 0
            ? BigDecimal.valueOf(correctCount * 100)
                .divide(BigDecimal.valueOf(totalCount), 2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;

        // 读取配置
        int threshold = coinSettingService.getValue("wrong_training_accuracy_threshold", 50);
        int reward = coinSettingService.getValue("wrong_training_reward", 5);

        boolean cleared = accuracy.compareTo(BigDecimal.valueOf(threshold)) >= 0;
        int earnedCoins = 0;

        if (cleared) {
            // 删除对应错题
            try {
                List<Long> wrongIds = objectMapper.readValue(session.getWrongIdsJson(), new TypeReference<List<Long>>() {});
                if (!wrongIds.isEmpty()) {
                    wrongQuestionMapper.deleteBatchIds(wrongIds);
                }
            } catch (JsonProcessingException e) {
                log.error("错题ID解析失败: sessionId={}", sessionId, e);
            }

            // 发放金币
            try {
                coinService.addCoins(userId, reward, "wrong_training", sessionId,
                    "错题训练达标奖励（正确率 " + accuracy + "%）");
                earnedCoins = reward;
            } catch (Exception e) {
                log.error("错题训练金币发放失败: userId={}, sessionId={}", userId, sessionId, e);
            }
        }

        // 更新会话
        session.setStatus(1);
        session.setCorrectCount(correctCount);
        session.setTotalCount(totalCount);
        session.setAccuracy(accuracy);
        session.setEarnedCoins(earnedCoins);
        session.setCompletedAt(LocalDateTime.now());
        sessionMapper.updateById(session);

        TrainingResultDTO dto = new TrainingResultDTO();
        dto.setCorrectCount(correctCount);
        dto.setTotalCount(totalCount);
        dto.setAccuracy(accuracy);
        dto.setEarnedCoins(earnedCoins);
        dto.setCleared(cleared);
        dto.setMessage(cleared ? "恭喜！已掌握对应错题，错题已从错题本中移除。" : "继续加油！错题仍保留在错题本中。");
        return dto;
    }

    @Override
    public List<Map<String, Object>> getTrainingQuestions(Integer userId, String sessionId) {
        // 会话归属校验，与 submitAnswer/finishTraining 保持一致
        WrongTrainingSession session = sessionMapper.selectById(sessionId);
        if (session == null) {
            throw new BusinessException(404, "训练会话不存在");
        }
        if (!session.getUserId().equals(userId)) {
            throw new BusinessException(403, "无权访问该训练会话");
        }

        LambdaQueryWrapper<WrongTrainingAnswer> wrapper = Wrappers.lambdaQuery();
        wrapper.eq(WrongTrainingAnswer::getSessionId, sessionId)
               .orderByAsc(WrongTrainingAnswer::getQuestionOrder);
        List<WrongTrainingAnswer> answers = answerMapper.selectList(wrapper);

        List<Map<String, Object>> questions = new ArrayList<>();
        for (WrongTrainingAnswer a : answers) {
            Map<String, Object> q = new LinkedHashMap<>();
            q.put("questionId", "wq-" + a.getQuestionOrder());
            q.put("questionOrder", a.getQuestionOrder());
            q.put("type", a.getQuestionType());
            q.put("content", a.getQuestionContent());
            if (a.getOptionsJson() != null && !a.getOptionsJson().isEmpty()) {
                try {
                    q.put("options", objectMapper.readValue(a.getOptionsJson(), List.class));
                } catch (JsonProcessingException e) {
                    q.put("options", List.of());
                }
            }
            // 不下发 correctAnswer：抓包即可全对通关领金币；正确答案只随 submitAnswer 的判分结果返回
            q.put("score", a.getScore());
            if (a.getImageUrl() != null && !a.getImageUrl().isEmpty()) {
                q.put("imageUrl", a.getImageUrl());
            }
            questions.add(q);
        }
        return questions;
    }
}
