package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.util.QuestionDedupUtil;
import com.xiaohua.classapp.util.RecentQuestionFingerprints;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class HistoryAiQuestionGeneratorService {

    private final AiService aiService;
    private final ExamQuestionMapper examQuestionMapper;
    private final ObjectMapper objectMapper;

    private static final int MAX_RETRIES = 5;
    private static final String AI_PAPER_ID = "ai-history-bank";
    private static final double DUPLICATE_THRESHOLD = 0.65;

    // ==================== 模块生成方法 ====================

    public List<ExamQuestion> generateChoiceModule(String gradeId, String semester, int count, int score) {
        String moduleName = "选择题";
        String prompt = buildChoicePrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "history_choice", 1, score);
    }

    public List<ExamQuestion> generateFillBlankModule(String gradeId, String semester, int count, int score) {
        String moduleName = "填空题";
        String prompt = buildFillBlankPrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "history_fill", 2, score);
    }

    public List<ExamQuestion> generateMaterialModule(String gradeId, String semester, int count, int score) {
        String moduleName = "材料分析题";
        String prompt = buildMaterialPrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "history_material", 8, score);
    }

    // ==================== Prompt 构建 ====================

    private String buildChoicePrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中历史出题老师。请为%s学生生成%d道历史选择题，每题%d分。

考查范围：%s

要求：
1. 题目覆盖考查范围内的各个历史时期，分布均匀
2. 每题4个选项，只有1个正确答案
3. 选项以 "A. "、"B. "、"C. "、"D. " 开头
4. correctAnswer 必须是完整选项文本（如 "B. 秦始皇"）
5. 难度适中，符合初中生认知水平
6. 涵盖不同知识点，避免重复
7. 题型包括：史实识记、时序判断、概念理解、因果分析

配图要求：
1. 从全部题目中挑选4道最适合配图的题，设置 needsImage 为 true，并在 imagePrompt 中详细描述画面内容（主体、场景、要素、视角），供画师据此绘图
2. 识图题类型优先从以下选择：历史文物（青铜器、陶器、货币、兵器等）、历史人物（服饰与时代特征）、历史场景（生产劳作、战役、航海、商贸等）、示意地图（疆域、路线、水利工程等纯示意，不含地名文字）
3. 识图题为图文互证式：题干用文字概括图片主体的关键特征（如"下图所示为一艘多桅大型帆船"），学生看图或读题干文字均可作答；imagePrompt 只描述画面，不得包含题目答案、选项内容或任何文字标注要求
4. 其余题目 needsImage 为 false，imagePrompt 留空字符串

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "题目内容",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": false,
      "imagePrompt": "配图画面描述（仅 needsImage 为 true 时填写，否则留空字符串）"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope);
    }

    private String buildFillBlankPrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中历史出题老师。请为%s学生生成%d道历史填空题，每题%d分。

考查范围：%s

要求：
1. 每题留1-2个填空位置，用"____"表示
2. 考查内容：重要年代、历史人物、历史事件、地点、制度名称等
3. 答案应简洁准确（如人名、年代、事件名称）
4. correctAnswer 为最终答案文本，多个空用空格分隔
5. 难度适中，符合初中生认知水平
6. 涵盖不同知识点，避免重复

配图要求：
1. 从全部题目中挑选2道适合看图填空的题，设置 needsImage 为 true，并在 imagePrompt 中详细描述画面内容（文物、建筑、场景或纯示意地图），供画师据此绘图
2. 看图填空为图文互证式：题干用文字概括图片主体的关键特征（如"下图所示的一条贯通南北的人工运河"），学生看图或读题干文字均可作答；imagePrompt 只描述画面，不得包含题目答案或任何文字标注要求
3. 其余题目 needsImage 为 false，imagePrompt 留空字符串

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "题目内容，用____表示填空位置",
      "correctAnswer": "答案",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": false,
      "imagePrompt": "配图画面描述（仅 needsImage 为 true 时填写，否则留空字符串）"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope);
    }

    private String buildMaterialPrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中历史出题老师。请为%s学生生成%d道历史材料分析题，每题%d分。

考查范围：%s

要求：
1. 每题提供一段50-100字的历史史料材料（基于真实历史事件改编）
2. 材料后附2-3个小问，引导考生分析材料、结合所学知识作答
3. 问题类型包括：从材料中提取信息、分析原因/影响、评价历史事件或人物
4. content字段格式：先写【材料】，换行后写材料原文，再换行后写问题（用（1）（2）（3）编号）
5. correctAnswer字段格式：按问题编号给出参考答案（如"（1）...\\n（2）..."）
6. 答案应包含关键知识点，不要求与标准答案一字不差
7. 难度适中，符合初中生认知水平
8. 材料内容积极向上，符合历史事实

配图要求：
1. 每题设置 needsImage 为 true，并在 imagePrompt 中描述一幅与材料主题相关的历史情境配图（如史料所述事件的人物活动、生产场景、都会风貌等），供画师据此绘图
2. 配图仅作情境烘托，作答不依赖图片，题干中不得出现"如图""下图"等表述；imagePrompt 只描述画面，不得包含题目答案或任何文字标注要求

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "【材料】\\n史料原文...\\n\\n（1）根据材料，...\\n（2）结合所学知识，...",
      "correctAnswer": "（1）答案...\\n（2）答案...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": true,
      "imagePrompt": "历史情境配图描述"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope);
    }

    private String gradeSemesterName(String gradeId, String semester) {
        String grade = switch (gradeId) {
            case "7" -> "七年级";
            case "8" -> "八年级";
            case "9" -> "九年级";
            default -> gradeId;
        };
        return grade + semester;
    }

    private String getKnowledgeScope(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
七年级上册全部内容：
1. 史前时期：远古人类（元谋人、北京人、山顶洞人）、原始农业（河姆渡、半坡）、中华文明起源（炎帝黄帝、尧舜禹禅让）
2. 夏商周时期：奴隶制王朝更替（夏、商、西周）、春秋战国社会变革（铁器牛耕、商鞅变法）、百家争鸣（儒墨道法）
3. 秦汉时期：秦统一（秦始皇、郡县制、统一度量衡）、西汉东汉（文景之治、汉武帝、光武中兴）、丝绸之路（张骞通西域、丝绸之路路线）、科技文化（造纸术、司马迁《史记》）
4. 三国两晋南北朝：三国鼎立（赤壁之战、三国建立）、江南开发（人口南迁、江南经济发展）、民族交融（北魏孝文帝改革）""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
七年级下册全部内容：
1. 隋唐时期：隋朝统一与灭亡（大运河、科举制）、贞观之治到开元盛世（唐太宗、武则天、唐玄宗）、盛唐气象（经济繁荣、社会开放）、中外文化交流（玄奘西行、鉴真东渡、遣唐使）、安史之乱
2. 辽宋夏金元时期：北宋政治（赵匡胤、重文轻武）、民族政权并立（辽、西夏、金与宋的关系）、宋代经济（商业繁荣、交子、海外贸易）、元朝建立与统治（忽必烈、行省制度）、都市文化和科技（宋词、活字印刷、指南针）
3. 明清时期（至鸦片战争前）：明朝统治与对外关系（朱元璋、郑和下西洋、戚继光抗倭）、清朝建立与统一多民族国家巩固（清朝疆域、驻藏大臣、伊犁将军）、君主专制强化（军机处、文字狱）、科技文化（本草纲目、天工开物、红楼梦）""";
        }
        return "初中历史知识点";
    }

    // ==================== 生成流程（含重试+查重） ====================

    private List<ExamQuestion> generateWithRetry(String moduleName, String prompt, int count,
                                                   String category, int questionType, int score) {
        List<ExamQuestion> result = new ArrayList<>();
        int remaining = count;

        for (int attempt = 1; attempt <= MAX_RETRIES && remaining > 0; attempt++) {
            try {
                log.info("[{}] 第{}次尝试生成题目（还需{}题）...", moduleName, attempt, remaining);
                List<ExamQuestion> newQuestions = doGenerate(moduleName, prompt, remaining, category, questionType, score, result);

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

    private List<ExamQuestion> doGenerate(String moduleName, String prompt, int count,
                                          String category, int questionType, int score,
                                          List<ExamQuestion> existingInBatch) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中历史出题老师，擅长从真实历史事件中提取、改编高质量的初中历史考试题目。请严格按照用户要求的JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt + buildAvoidanceSuffix(existingInBatch))
        );

        String response = aiService.chatWithException(messages);
        if (response == null || response.isBlank()) {
            throw new RuntimeException("AI返回空响应");
        }

        String json = extractJson(response);
        JsonNode root = objectMapper.readTree(json);
        JsonNode questionsNode = root.path("questions");

        List<ExamQuestion> questions = new ArrayList<>();
        for (int i = 0; i < questionsNode.size() && questions.size() < count; i++) {
            JsonNode qNode = questionsNode.get(i);
            ExamQuestion q = parseQuestion(qNode, category, questionType, score);
            if (q != null) {
                questions.add(q);
            }
        }

        return questions;
    }

    /** 重试时列出已采纳题目，避免 AI 复读同类题被查重拦截导致重试空转 */
    private String buildAvoidanceSuffix(List<ExamQuestion> existing) {
        if (existing == null || existing.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder("\n\n重要：以下题目已经采用，请考查不同知识点、从不同设问角度生成全新的题目，严禁与它们重复或高度相似：\n");
        for (int i = 0; i < existing.size(); i++) {
            String c = existing.get(i).getContent();
            if (c == null || c.isBlank()) continue;
            c = c.replaceAll("\\s+", "");
            sb.append(i + 1).append(". ").append(c, 0, Math.min(50, c.length())).append('\n');
        }
        return sb.toString();
    }

    private ExamQuestion parseQuestion(JsonNode qNode, String category, int questionType, int score) {
        try {
            String content = qNode.path("content").asText();
            if (content == null || content.isBlank()) {
                return null;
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

            // 校验：选择题必须有4个选项且正确答案在选项中
            if (questionType == 1) {
                if (options.size() != 4) {
                    log.warn("选择题选项数量不正确：期望4，实际{}", options.size());
                    return null;
                }
                if (!options.contains(correctAnswer)) {
                    log.warn("正确答案不在选项中：{}", correctAnswer);
                    return null;
                }
            }

            // 校验：填空题必须有答案
            if (questionType == 2) {
                if (correctAnswer == null || correctAnswer.isBlank()) {
                    log.warn("填空题答案为空");
                    return null;
                }
            }

            // 校验：材料分析题必须有答案
            if (questionType == 8) {
                if (correctAnswer == null || correctAnswer.isBlank()) {
                    log.warn("材料分析题答案为空");
                    return null;
                }
            }

            // 配图：needsImage=true 但缺少提示词时按无图处理
            boolean needsImage = qNode.path("needsImage").asBoolean(false);
            String imagePrompt = qNode.path("imagePrompt").asText("").trim();
            if (needsImage && imagePrompt.isEmpty()) {
                needsImage = false;
            }

            ExamQuestion q = new ExamQuestion();
            q.setQuestionId("ai-history-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
            q.setPaperId(AI_PAPER_ID);
            q.setQuestionType(questionType);
            q.setContent(content);
            q.setOptions(options.isEmpty() ? null : objectMapper.writeValueAsString(options));
            q.setCorrectAnswer(correctAnswer);
            q.setExplanation(explanation);
            q.setScore(score);
            q.setKnowledgePoint(knowledgePoint);
            q.setCategory(category);
            q.setIsClassified(1);
            q.setHasImage(0);
            q.setFigure(null);
            if (needsImage) {
                q.setNeedsImage(true);
                q.setImagePrompt(imagePrompt);
            }
            q.setCreatedAt(LocalDateTime.now());

            return q;
        } catch (Exception e) {
            log.error("解析历史题目失败: {}", e.getMessage());
            return null;
        }
    }

    // ==================== 查重逻辑 ====================

    private List<ExamQuestion> filterDuplicates(List<ExamQuestion> newQuestions, String category,
                                                 List<ExamQuestion> existingInBatch) {
        if (newQuestions == null || newQuestions.isEmpty()) {
            return new ArrayList<>();
        }

        List<ExamQuestion> dbQuestions = examQuestionMapper.selectRecentFromAiBank(category, 1000);

        List<ExamQuestion> unique = new ArrayList<>();
        for (ExamQuestion newQ : newQuestions) {
            if (newQ == null || newQ.getContent() == null) continue;

            boolean isDuplicate = false;
            String newFingerprint = buildFingerprint(newQ);

            for (ExamQuestion dbQ : dbQuestions) {
                if (dbQ == null || dbQ.getContent() == null) continue;
                double sim = calculateSimilarity(newFingerprint, buildFingerprint(dbQ));
                if (sim >= DUPLICATE_THRESHOLD) {
                    isDuplicate = true;
                    break;
                }
            }

            if (!isDuplicate) {
                for (ExamQuestion existQ : existingInBatch) {
                    if (existQ == null || existQ.getContent() == null) continue;
                    double sim = calculateSimilarity(newFingerprint, buildFingerprint(existQ));
                    if (sim >= DUPLICATE_THRESHOLD) {
                        isDuplicate = true;
                        break;
                    }
                }
            }

            // 近期指纹缓存：模块并行生成/多人同时出卷时，对方题目尚未入库，库查重看不到
            if (!isDuplicate && RecentQuestionFingerprints.isNearDuplicate(newFingerprint, DUPLICATE_THRESHOLD)) {
                isDuplicate = true;
            }

            if (!isDuplicate) {
                unique.add(newQ);
                RecentQuestionFingerprints.add(newFingerprint);
            }
        }

        return unique;
    }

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

    private String normalizeForCompare(String text) {
        return QuestionDedupUtil.normalize(text);
    }

    private double calculateSimilarity(String s1, String s2) {
        return QuestionDedupUtil.similarity(s1, s2);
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

    public void saveQuestions(List<ExamQuestion> questions) {
        for (ExamQuestion q : questions) {
            try {
                examQuestionMapper.insert(q);
            } catch (Exception e) {
                log.error("保存历史题目失败: questionId={}, error={}", q.getQuestionId(), e.getMessage());
            }
        }
    }
}
