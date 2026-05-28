package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.entity.Poem;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.service.AiService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiQuestionGeneratorService {

    private final AiService aiService;
    private final ExamQuestionMapper examQuestionMapper;
    private final ObjectMapper objectMapper;

    private static final int MAX_RETRIES = 5;
    private static final String AI_PAPER_ID = "ai-chinese-bank";
    private static final double DUPLICATE_THRESHOLD = 0.60; // 相似度阈值60%

    // ========== 模块1：积累与运用 ==========
    public List<ExamQuestion> generateJiyu(String gradeId, String semester, int count, String realPaperContext) {
        String prompt = String.format("""
你是一位资深初中语文出题老师。请为%s年级%s学生生成%d道"积累与运用"选择题。

要求：
1. 题型覆盖：字音字形（2-3题）、词语/成语运用（2题）、病句辨析（2题）、标点符号（1题）、句子排序（1题）、修辞手法（1题）、仿写句子（1题）
2. 每题4个选项，只有1个正确答案
3. 选项以 "A. "、"B. "、"C. "、"D. " 开头
4. correctAnswer 必须是完整选项文本（如 "B. 应和(hè)"）
5. 难度适中，符合初中生水平

%s

请以JSON格式返回：
{
  "questions": [
    {
      "content": "题目内容",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "解析",
      "knowledgePoint": "字音/成语/病句/标点/排序/修辞/仿写"
    }
  ]
}
""", gradeId, semester, count, realPaperContext);

        return generateWithRetry("积累与运用", prompt, count, "jiyu", 3, null);
    }

    // ========== 模块3：古诗词鉴赏 ==========
    public List<ExamQuestion> generatePoemAppreciation(Poem poem, int count, String realPaperContext) {
        String prompt = String.format("""
请基于以下古诗词生成%d道古诗词鉴赏选择题：

诗词标题：《%s》
作者：%s（%s）
全文：
%s

要求：
1. 题型覆盖：炼字题（1-2题）、修辞/表现手法（1-2题）、情感概括（1题）、画面/意境描述（1题）
2. 每题4个选项，只有1个正确答案
3. correctAnswer 必须是完整选项文本
4. 解析要说明为什么正确、其他选项为何错误

%s

请以JSON格式返回：
{
  "questions": [
    {
      "content": "题目内容",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "解析",
      "knowledgePoint": "炼字/修辞/情感/意境"
    }
  ]
}
""", count, poem.getTitle(), poem.getAuthor(), poem.getDynasty(), poem.getContent(), realPaperContext);

        return generateWithRetry("古诗词鉴赏", prompt, count, "poem_appreciation", 3, null);
    }

    // ========== 模块4：文言文阅读 ==========
    public List<ExamQuestion> generateClassicalReading(String gradeId, String semester, int count, String realPaperContext) {
        String prompt = String.format("""
请为%s年级%s学生生成1篇适合初中生阅读的文言文和%d道选择题。

要求：
1. 文言文篇幅200-400字，内容积极向上
2. 题目包括：词语解释、句子翻译、内容理解、主旨把握
3. 每题4个选项，只有1个正确答案
4. 第一道题的content要包含完整文言文原文（以"阅读下面的文言文，完成题目。"开头），并在原文后给出第一题的题目
5. 后续题目基于该文言文，content中可引用原文句子

%s

请以JSON格式返回：
{
  "material": "文言文全文（不含题目）",
  "questions": [
    {
      "content": "题目内容（第一题需包含material全文+第一题题目）",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "解析",
      "knowledgePoint": "文言文"
    }
  ]
}
""", gradeId, semester, count, realPaperContext);

        return generateWithRetry("文言文阅读", prompt, count, "classical_reading", 4, true);
    }

    // ========== 模块5：现代文阅读 ==========
    public List<ExamQuestion> generateModernReading(String gradeId, String semester, int count, String realPaperContext) {
        String prompt = String.format("""
请为%s年级%s学生生成1篇适合初中生阅读的现代文（记叙文/散文/说明文）和%d道选择题。

要求：
1. 文章篇幅300-500字，内容积极向上
2. 题目包括：词语理解、句子赏析、内容概括、主旨把握、写作手法
3. 每题4个选项，只有1个正确答案
4. 第一道题的content要包含完整文章原文（以"阅读下面的文章，完成题目。"开头），并在原文后给出第一题的题目
5. 后续题目基于该文章，content中可引用原文句子

%s

请以JSON格式返回：
{
  "material": "文章全文（不含题目）",
  "questions": [
    {
      "content": "题目内容（第一题需包含material全文+第一题题目）",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "解析",
      "knowledgePoint": "现代文"
    }
  ]
}
""", gradeId, semester, count, realPaperContext);

        return generateWithRetry("现代文阅读", prompt, count, "modern_reading", 4, true);
    }

    // ========== 模块6：名著阅读 ==========
    public List<ExamQuestion> generateClassicLiterature(String gradeId, String semester, int count, String realPaperContext) {
        String prompt = String.format("""
请为初中生生成%d道名著阅读选择题。

考查范围（任选）：西游记、水浒传、骆驼祥子、朝花夕拾、钢铁是怎样炼成的、简·爱

要求：
1. 题型：人物分析、情节判断、主题理解、细节识记
2. 每题4个选项，只有1个正确答案
3. 难度适中，初中生应掌握
4. correctAnswer 必须是完整选项文本

%s

请以JSON格式返回：
{
  "questions": [
    {
      "content": "题目内容",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "解析",
      "knowledgePoint": "名著"
    }
  ]
}
""", count, realPaperContext);

        return generateWithRetry("名著阅读", prompt, count, "classic_literature", 5, null);
    }

    // ========== 通用生成方法（含重试+查重） ==========
    private List<ExamQuestion> generateWithRetry(String moduleName, String prompt, int count,
                                                   String category, int score, Boolean isReading) {
        List<ExamQuestion> result = new ArrayList<>();
        int remaining = count;

        for (int attempt = 1; attempt <= MAX_RETRIES && remaining > 0; attempt++) {
            try {
                log.info("[{}] 第{}次尝试生成题目（还需{}题）...", moduleName, attempt, remaining);
                List<ExamQuestion> newQuestions = doGenerate(moduleName, prompt, remaining, category, score, isReading);

                // 查重：与数据库已有题目和本次已生成题目对比
                List<ExamQuestion> uniqueQuestions = filterDuplicates(newQuestions, category, result);
                result.addAll(uniqueQuestions);
                remaining = count - result.size();

                if (remaining > 0) {
                    log.warn("[{}] 去重后题目不足：已有{}题，还需{}题", moduleName, result.size(), remaining);
                }
            } catch (Exception e) {
                log.error("[{}] 第{}次生成失败: {}", moduleName, attempt, e.getMessage());
            }
        }

        if (result.size() < count) {
            throw new BusinessException(500, moduleName + "题目生成失败，请重试");
        }

        return result;
    }

    /**
     * 过滤重复题目（比较 content + options + correctAnswer，避免题干模板相同但选项不同被误删）
     */
    private List<ExamQuestion> filterDuplicates(List<ExamQuestion> newQuestions, String category,
                                                 List<ExamQuestion> existingInBatch) {
        if (newQuestions == null || newQuestions.isEmpty()) {
            return new ArrayList<>();
        }

        // 查询数据库中该分类的所有题目
        List<ExamQuestion> dbQuestions = examQuestionMapper.selectRandomFromAiBank(category, 1000);

        List<ExamQuestion> unique = new ArrayList<>();
        for (ExamQuestion newQ : newQuestions) {
            if (newQ == null || newQ.getContent() == null) continue;

            boolean isDuplicate = false;
            String newFingerprint = buildFingerprint(newQ);

            // 与数据库题目对比
            for (ExamQuestion dbQ : dbQuestions) {
                if (dbQ == null || dbQ.getContent() == null) continue;
                double sim = calculateSimilarity(newFingerprint, buildFingerprint(dbQ));
                if (sim >= DUPLICATE_THRESHOLD) {
                    log.warn("题目与数据库重复（相似度{}%），丢弃: {}", String.format("%.1f", sim * 100),
                            newQ.getContent().substring(0, Math.min(30, newQ.getContent().length())));
                    isDuplicate = true;
                    break;
                }
            }

            if (!isDuplicate) {
                // 与本次已生成题目对比
                for (ExamQuestion existQ : existingInBatch) {
                    if (existQ == null || existQ.getContent() == null) continue;
                    double sim = calculateSimilarity(newFingerprint, buildFingerprint(existQ));
                    if (sim >= DUPLICATE_THRESHOLD) {
                        log.warn("题目与本次已生成重复（相似度{}%），丢弃",
                                String.format("%.1f", sim * 100));
                        isDuplicate = true;
                        break;
                    }
                }
            }

            if (!isDuplicate) {
                unique.add(newQ);
            }
        }

        return unique;
    }

    /**
     * 构建题目指纹（content + options + correctAnswer），用于查重
     */
    private String buildFingerprint(ExamQuestion q) {
        StringBuilder sb = new StringBuilder();
        sb.append(normalizeForCompare(q.getContent()));
        if (q.getOptions() != null) {
            sb.append(normalizeForCompare(q.getOptions()));
        }
        if (q.getCorrectAnswer() != null) {
            sb.append(normalizeForCompare(q.getCorrectAnswer()));
        }
        return sb.toString();
    }

    /**
     * 归一化文本用于对比（去除空格、标点、转为小写）
     */
    private String normalizeForCompare(String text) {
        if (text == null) return "";
        return text.replaceAll("[\\s\\p{P}\\p{S}]+", "").toLowerCase();
    }

    /**
     * 计算两个文本的相似度（基于最长公共子串）
     */
    private double calculateSimilarity(String s1, String s2) {
        if (s1 == null || s2 == null || s1.isEmpty() || s2.isEmpty()) {
            return 0.0;
        }
        int lcsLength = longestCommonSubstring(s1, s2);
        int minLen = Math.min(s1.length(), s2.length());
        return minLen == 0 ? 0.0 : (double) lcsLength / minLen;
    }

    /**
     * 最长公共子串长度
     */
    private int longestCommonSubstring(String s1, String s2) {
        int m = s1.length();
        int n = s2.length();
        if (m == 0 || n == 0) return 0;

        int maxLen = 0;
        int[][] dp = new int[m + 1][n + 1];

        for (int i = 1; i <= m; i++) {
            for (int j = 1; j <= n; j++) {
                if (s1.charAt(i - 1) == s2.charAt(j - 1)) {
                    dp[i][j] = dp[i - 1][j - 1] + 1;
                    maxLen = Math.max(maxLen, dp[i][j]);
                }
            }
        }
        return maxLen;
    }

    private List<ExamQuestion> doGenerate(String moduleName, String prompt, int count,
                                          String category, int score, Boolean isReading) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中语文出题老师，擅长从真实试卷中提取、改编高质量的语文考试题目。请严格按照用户要求的JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt)
        );

        String response = aiService.chatWithException(messages);
        if (response == null || response.isBlank()) {
            throw new RuntimeException("AI返回空响应");
        }

        // 提取JSON（AI有时会在JSON外包裹markdown代码块）
        String json = extractJson(response);
        JsonNode root = objectMapper.readTree(json);
        JsonNode questionsNode = root.path("questions");

        List<ExamQuestion> questions = new ArrayList<>();
        String material = null;
        if (isReading != null && isReading) {
            JsonNode materialNode = root.path("material");
            if (!materialNode.isMissingNode()) {
                material = materialNode.asText();
            }
        }

        for (int i = 0; i < questionsNode.size() && questions.size() < count; i++) {
            JsonNode qNode = questionsNode.get(i);
            ExamQuestion q = parseQuestion(qNode, category, score, material, i == 0 && isReading != null && isReading);
            if (q != null) {
                questions.add(q);
            }
        }

        return questions;
    }

    private String extractJson(String response) {
        // 去除markdown代码块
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

        // 如果还不是JSON，尝试提取 { ... } 部分
        if (!trimmed.startsWith("{")) {
            int start = trimmed.indexOf("{");
            int end = trimmed.lastIndexOf("}");
            if (start >= 0 && end > start) {
                trimmed = trimmed.substring(start, end + 1);
            }
        }
        return trimmed;
    }

    private ExamQuestion parseQuestion(JsonNode qNode, String category, int score,
                                       String material, boolean isFirstReading) {
        try {
            String content = qNode.path("content").asText();
            if (content == null || content.isBlank()) {
                return null;
            }

            // 阅读题：第一题把material加进去
            if (isFirstReading && material != null && !material.isBlank()) {
                content = "阅读下面的文章，完成题目。\n\n" + material + "\n\n" + content;
            }

            List<String> options = new ArrayList<>();
            JsonNode optsNode = qNode.path("options");
            if (optsNode.isArray()) {
                for (JsonNode opt : optsNode) {
                    options.add(opt.asText());
                }
            }

            String correctAnswer = qNode.path("correctAnswer").asText();
            String explanation = qNode.path("explanation").asText();
            String knowledgePoint = qNode.path("knowledgePoint").asText();

            // 校验：选项必须4个，正确答案必须在选项中
            if (options.size() != 4) {
                log.warn("题目选项数量不正确：期望4，实际{}", options.size());
                return null;
            }
            if (!options.contains(correctAnswer)) {
                log.warn("正确答案不在选项中：{}", correctAnswer);
                return null;
            }

            ExamQuestion q = new ExamQuestion();
            q.setQuestionId("ai-" + UUID.randomUUID().toString().replace("-", "").substring(0, 16));
            q.setPaperId(AI_PAPER_ID);
            q.setQuestionType(1); // 选择题
            q.setContent(content);
            q.setOptions(objectMapper.writeValueAsString(options));
            q.setCorrectAnswer(correctAnswer);
            q.setExplanation(explanation);
            q.setScore(score);
            q.setKnowledgePoint(knowledgePoint);
            q.setCategory(category);
            q.setIsClassified(1);
            q.setCreatedAt(LocalDateTime.now());

            return q;
        } catch (Exception e) {
            log.error("解析题目失败: {}", e.getMessage());
            return null;
        }
    }

    public void saveQuestions(List<ExamQuestion> questions) {
        for (ExamQuestion q : questions) {
            examQuestionMapper.insert(q);
        }
    }
}
