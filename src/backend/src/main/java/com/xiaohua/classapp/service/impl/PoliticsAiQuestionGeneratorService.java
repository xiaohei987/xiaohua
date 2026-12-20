package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.util.QuestionDedupUtil;
import com.xiaohua.classapp.util.RecentQuestionFingerprints;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;

@Slf4j
@Service
@RequiredArgsConstructor
public class PoliticsAiQuestionGeneratorService {

    private final AiService aiService;
    private final ExamQuestionMapper examQuestionMapper;
    private final ObjectMapper objectMapper;
    private final PoliticsExamImageService politicsExamImageService;

    private static final int MAX_RETRIES = 5;
    private static final String AI_PAPER_ID = "ai-politics-bank";
    private static final double DUPLICATE_THRESHOLD = 0.65;

    /** 每份试卷选择题最多配图数量 */
    private static final int CHOICE_IMAGE_LIMIT = 2;
    /** 每份试卷材料分析题最多配图数量 */
    private static final int MATERIAL_IMAGE_LIMIT = 2;
    /** 单模块生图总预算，超时后未完成的题降级为无图 */
    private static final long IMAGE_BUDGET_SECONDS = 90;

    private final ExecutorService politicsImageExecutor = Executors.newFixedThreadPool(3);

    // ==================== 模块生成方法 ====================

    public List<ExamQuestion> generateChoiceModule(String gradeId, String semester, int count, int score) {
        String moduleName = "选择题";
        String prompt = buildChoicePrompt(gradeId, semester, count, score);
        List<ExamQuestion> questions = generateWithRetry(moduleName, prompt, count, "politics_choice", 1, score);
        attachImages(moduleName, questions, CHOICE_IMAGE_LIMIT);
        return questions;
    }

    public List<ExamQuestion> generateFillBlankModule(String gradeId, String semester, int count, int score) {
        String moduleName = "填空题";
        String prompt = buildFillBlankPrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "politics_fill", 2, score);
    }

    public List<ExamQuestion> generateMaterialModule(String gradeId, String semester, int count, int score) {
        String moduleName = "材料分析题";
        String prompt = buildMaterialPrompt(gradeId, semester, count, score);
        List<ExamQuestion> questions = generateWithRetry(moduleName, prompt, count, "politics_material", 8, score);
        attachImages(moduleName, questions, MATERIAL_IMAGE_LIMIT);
        return questions;
    }

    // ==================== Prompt 构建 ====================

    private String buildChoicePrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中道德与法治出题老师。请为%s学生生成%d道道德与法治选择题，每题%d分。

考查范围：%s

要求：
1. 题目覆盖考查范围内的各个单元，分布均匀
2. 每题4个选项，只有1个正确答案
3. 选项以 "A. "、"B. "、"C. "、"D. " 开头
4. correctAnswer 必须是完整选项文本（如 "B. 做更好的自己"）
5. 难度适中，符合初中生认知水平
6. 涵盖不同知识点，避免重复
7. 题型包括：概念理解、情境判断、价值辨析、行为选择
8. 题目情境应贴近初中生实际生活，体现道德与法治课程的实践性
9. 材料内容积极向上，符合社会主义核心价值观
10. 其中恰好2道设计为"情境看图题"：题干以"【情境】"开头，用文字完整描述一个生活场景，不使用"如图""下图"等指代词（保证不看图也能独立作答）；这2道题 needsImage 设为 true，并提供 imagePrompt
11. 其余题目 needsImage 设为 false，imagePrompt 设为 null
12. imagePrompt 要求：用一段话描述画面内容（人物形象、动作、场景、环境氛围），供插画绘制使用；不得包含题目答案或选项内容，画面中不得出现任何文字

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "【情境】小华在公交车上主动给拄拐杖的老人让座，老人连声道谢。小华的做法启示我们（　）",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": true,
      "imagePrompt": "公交车内，一名初中生微笑着起身把座位让给拄拐杖的老人，周围乘客投来赞许的目光，画面温暖明亮"
    },
    {
      "content": "题目内容",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "B. ...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": false,
      "imagePrompt": null
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope);
    }

    private String buildFillBlankPrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中道德与法治出题老师。请为%s学生生成%d道道德与法治填空题，每题%d分。

考查范围：%s

要求：
1. 每题留1-2个填空位置，用"____"表示
2. 考查内容：核心概念、重要观点、法律条文关键词、道德规范等
3. 答案应简洁准确（如关键词、核心观点、法律术语）
4. correctAnswer 为最终答案文本，多个空用空格分隔
5. 难度适中，符合初中生认知水平
6. 涵盖不同知识点，避免重复
7. 题目应引导学生记忆和理解课程中的核心概念与基本观点

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "题目内容，用____表示填空位置",
      "correctAnswer": "答案",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope);
    }

    private String buildMaterialPrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中道德与法治出题老师。请为%s学生生成%d道道德与法治材料分析题，每题%d分。

考查范围：%s

要求：
1. 每题提供一段50-100字的材料（社会现象、名人名言、生活情境、新闻事件等）
2. 材料后附2-3个小问，引导考生分析材料、结合所学知识作答
3. 问题类型包括：从材料中提取信息、分析原因/意义、评价行为/观点、提出做法建议
4. content字段格式：先写【材料】，换行后写材料原文，再换行后写问题（用（1）（2）（3）编号）
5. correctAnswer字段格式：按问题编号给出参考答案（如"（1）...\\n（2）..."）
6. 答案应包含关键知识点，不要求与标准答案一字不差
7. 难度适中，符合初中生认知水平
8. 材料内容积极向上，符合社会主义核心价值观和道德与法治课程价值观
9. 注重考查学生运用所学知识分析解决实际问题的能力
10. 每道题 needsImage 设为 true，imagePrompt 根据材料场景生成：用一段话描述画面（人物形象、动作、场景、环境氛围），供插画绘制使用；不得包含题目答案，画面中不得出现任何文字

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "【材料】\n材料原文...\n\n（1）根据材料，...\n（2）结合所学知识，...",
      "correctAnswer": "（1）答案...\n（2）答案...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": true,
      "imagePrompt": "根据材料场景描述画面，如：教室里几名初中生分工合作打扫卫生，阳光洒进窗户，气氛融洽"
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
第一单元 少年有梦
  第1课 开启初中生活（奏响中学序曲、规划初中生活）
  第2课 正确认识自我（认识自己、做更好的自己）
  第3课 梦想始于当下（做有梦想的少年、学习成就梦想）
第二单元 成长的时空
  第4课 幸福和睦的家庭（家的意味、让家更美好）
  第5课 和谐的师生关系（走近老师、珍惜师生情谊）
  第6课 友谊之树常青（友谊的真谛、交友的智慧）
  第7课 在集体中成长（集体生活成就我、共建美好集体）
第三单元 珍爱我们的生命
  第8课 生命可贵（认识生命、敬畏生命）
  第9课 守护生命安全（增强安全意识、提高防护能力）
  第10课 保持身心健康（爱护身体、滋养心灵）
第四单元 追求美好人生
  第11课 确立人生目标（探问人生目标、树立正确的人生目标）
  第12课 端正人生态度（拥有积极的人生态度、正确对待顺境和逆境）
  第13课 实现人生价值（在劳动中创造人生价值、在奉献中成就精彩人生）""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
七年级下册全部内容：
第一单元 珍惜青春时光
  第1课 青春正当时（青春的邀约、男生女生、学会自我保护）
  第2课 做情绪情感的主人（揭开情绪的面纱、学会管理情绪、品味美好情感）
第二单元 焕发青春活力
  第3课 人贵自尊（人须有自尊、做自尊的人）
  第4课 自信给人力量（人要有自信、做自信的人）
  第5课 人生当自强（人要自强、做自强不息的中国人）
第三单元 传承中华优秀传统文化
  第6课 传承核心思想理念（历久弥新的思想理念、做核心思想理念的传承者）
  第7课 弘扬中华人文精神（影响深远的人文精神、做中华人文精神的弘扬者）
  第8课 践行中华传统美德（薪火相传的传统美德、做中华传统美德的践行者）
第四单元 生活在法治社会
  第9课 法律为我们护航（日益完善的法律体系、法律保障生活）
  第10课 走近民法典（认识民法典、保护人身权、保障财产权）
  第11课 远离违法犯罪（法不可违、犯罪与刑罚、严于律己）""";
        }
        return "初中道德与法治知识点";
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
                Map.of("role", "system", "content", "你是一位资深的初中道德与法治出题老师，擅长从真实生活情境中提取、改编高质量的初中道德与法治考试题目。请严格按照用户要求的JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt + buildAvoidanceSuffix(existingInBatch))
        );

        // 20道选择题含imagePrompt的JSON输出较长，默认8000 tokens容易被截断导致解析失败
        String response = aiService.chatWithException(messages, 16000);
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

            ExamQuestion q = new ExamQuestion();
            q.setQuestionId("ai-politics-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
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
            q.setNeedsImage(qNode.path("needsImage").asBoolean(false));
            String imagePrompt = qNode.path("imagePrompt").asText(null);
            q.setImagePrompt(imagePrompt == null || imagePrompt.isBlank() ? null : imagePrompt.trim());
            q.setCreatedAt(LocalDateTime.now());

            return q;
        } catch (Exception e) {
            log.error("解析道德与法治题目失败: {}", e.getMessage());
            return null;
        }
    }

    // ==================== 配图编排 ====================

    /**
     * 为出题模型标记了 needsImage 的题目并行生成情境插图。
     * 超出上限、生成失败或整体超时的题目自动保持无图状态（hasImage=0），不影响组卷。
     */
    private void attachImages(String moduleName, List<ExamQuestion> questions, int limit) {
        List<CompletableFuture<Void>> futures = new ArrayList<>();
        int submitted = 0;
        for (ExamQuestion q : questions) {
            if (!Boolean.TRUE.equals(q.getNeedsImage())
                    || q.getImagePrompt() == null || q.getImagePrompt().isBlank()
                    || submitted >= limit) {
                clearImageMarks(q);
                continue;
            }
            submitted++;
            futures.add(CompletableFuture.runAsync(() -> {
                try {
                    String imageUrl = politicsExamImageService.getOrGenerate(
                            q.getQuestionId(), q.getContent(), q.getImagePrompt());
                    q.setImageUrls(objectMapper.writeValueAsString(List.of(imageUrl)));
                    q.setHasImage(1);
                } catch (Exception e) {
                    log.warn("[{}] 政治题图片生成失败，降级为无图: questionId={}, error={}",
                            moduleName, q.getQuestionId(), e.getMessage());
                } finally {
                    clearImageMarks(q);
                }
            }, politicsImageExecutor));
        }
        if (futures.isEmpty()) {
            return;
        }
        log.info("[{}] 配图处理: 提交生图={}张, 上限={}张", moduleName, submitted, limit);
        try {
            CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
                    .get(IMAGE_BUDGET_SECONDS, TimeUnit.SECONDS);
        } catch (TimeoutException e) {
            log.warn("[{}] 政治题图片生成超时{}秒，未完成的题降级为无图", moduleName, IMAGE_BUDGET_SECONDS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            log.warn("[{}] 政治题图片生成等待被中断", moduleName);
        } catch (Exception e) {
            log.warn("[{}] 政治题图片生成等待异常: {}", moduleName, e.getMessage());
        }
    }

    private void clearImageMarks(ExamQuestion q) {
        q.setNeedsImage(null);
        q.setImagePrompt(null);
    }

    @PreDestroy
    public void shutdownImageExecutor() {
        politicsImageExecutor.shutdown();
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
                log.error("保存道德与法治题目失败: questionId={}, error={}", q.getQuestionId(), e.getMessage());
            }
        }
    }
}
