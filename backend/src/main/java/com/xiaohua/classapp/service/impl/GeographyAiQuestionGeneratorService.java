package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.util.QuestionDedupUtil;
import com.xiaohua.classapp.util.RecentQuestionFingerprints;
import com.xiaohua.classapp.service.GeographyImageService;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

@Slf4j
@Service
@RequiredArgsConstructor
public class GeographyAiQuestionGeneratorService {

    private final AiService aiService;
    private final ExamQuestionMapper examQuestionMapper;
    private final ObjectMapper objectMapper;
    private final GeographyImageService geographyImageService;

    private static final int MAX_RETRIES = 5;
    private static final String AI_PAPER_ID = "ai-geography-bank";
    private static final double DUPLICATE_THRESHOLD = 0.80;
    /** 每卷选择题配图数量上限，控制生图成本与出卷耗时 */
    private static final int CHOICE_IMAGE_LIMIT = 5;
    /** 单张配图生成的等待上限；超时该题降级为纯文字 */
    private static final long IMAGE_TIMEOUT_SECONDS = 180;

    private final ExecutorService imageExecutor = Executors.newFixedThreadPool(6, r -> {
        Thread t = new Thread(r, "geo-image-gen");
        t.setDaemon(true);
        return t;
    });

    @PreDestroy
    public void shutdownImageExecutor() {
        imageExecutor.shutdown();
    }

    // ==================== 模块生成方法 ====================

    public List<ExamQuestion> generateChoiceModule(String gradeId, String semester, int count, int score) {
        String moduleName = "选择题";
        String prompt = buildChoicePrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "geography_choice", 1, score);
    }

    public List<ExamQuestion> generateFillBlankModule(String gradeId, String semester, int count, int score) {
        String moduleName = "填空题";
        String prompt = buildFillBlankPrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "geography_fill", 2, score);
    }

    public List<ExamQuestion> generateMapAnalysisModule(String gradeId, String semester, int count, int score) {
        String moduleName = "综合分析题";
        String prompt = buildMapAnalysisPrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "geography_map", 8, score);
    }

    // ==================== 配图生成 ====================

    /**
     * 为标记了 needsImage 的题目并行生成配图，结果写入 imageUrls/hasImage 后随题目落库。
     * 生图失败或超时的题目自动降级为纯文字，不阻塞出卷。
     */
    public void attachImages(List<ExamQuestion> questions) {
        List<ExamQuestion> toGenerate = new ArrayList<>();
        int choiceCount = 0;
        for (ExamQuestion q : questions) {
            boolean wantsImage = Boolean.TRUE.equals(q.getNeedsImage())
                    && q.getImagePrompt() != null && !q.getImagePrompt().isBlank();
            if (!wantsImage) {
                continue;
            }
            if ("geography_choice".equals(q.getCategory())) {
                if (choiceCount >= CHOICE_IMAGE_LIMIT) {
                    continue;
                }
                choiceCount++;
            }
            toGenerate.add(q);
        }
        if (toGenerate.isEmpty()) {
            log.info("[配图] 本卷没有需要配图的地理题目");
            return;
        }

        log.info("[配图] 开始并行生成{}张地理题配图...", toGenerate.size());
        long start = System.currentTimeMillis();
        Map<ExamQuestion, CompletableFuture<String>> futures = new LinkedHashMap<>();
        for (ExamQuestion q : toGenerate) {
            futures.put(q, CompletableFuture.supplyAsync(() ->
                    geographyImageService.generate(q.getContent(), q.getImagePrompt(), q.getImageType()), imageExecutor));
        }

        int success = 0;
        for (Map.Entry<ExamQuestion, CompletableFuture<String>> entry : futures.entrySet()) {
            ExamQuestion q = entry.getKey();
            try {
                String path = entry.getValue().get(IMAGE_TIMEOUT_SECONDS, TimeUnit.SECONDS);
                if (path != null) {
                    q.setImageUrls(objectMapper.writeValueAsString(List.of(path)));
                    q.setHasImage(1);
                    success++;
                }
            } catch (Exception e) {
                log.warn("[配图] 配图生成失败或超时，题目降级为纯文字: questionId={}, error={}",
                        q.getQuestionId(), e.getMessage());
                entry.getValue().cancel(false);
            } finally {
                q.setNeedsImage(null);
                q.setImagePrompt(null);
                q.setImageType(null);
            }
        }
        log.info("[配图] 地理题配图生成完成: 成功{}/{}张，耗时{}ms",
                success, toGenerate.size(), System.currentTimeMillis() - start);
    }

    // ==================== Prompt 构建 ====================

    private String buildChoicePrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        String distributionHint = getChoiceDistributionHint(gradeId, semester);
        return String.format("""
你是一位资深的初中地理出题老师。请为%s学生生成%d道地理选择题，每题%d分。

考查范围：%s

知识点分布要求：%s

通用要求：
1. 每题4个选项，只有1个正确答案
2. 选项以 "A. "、"B. "、"C. "、"D. " 开头
3. correctAnswer 必须是完整选项文本（如 "B. 亚洲"）
4. 难度适中，符合初中生认知水平
5. 涵盖不同知识点，避免重复
6. 题型包括：概念理解、地图判读、数据分析、区域比较、地理现象解释
7. 挑选3-5道适合配图的题目（优先地图判读、地理现象解释类）标记 needsImage=true，并给出 imagePrompt（描述配图的具体画面）和 imageType："景观图"（地貌、自然景观等场景插图）或"示意图"（等高线地形图、区域地图、气候图表等教学图）
8. 配图的题目必须完整自足：所有关键信息（数据、地名、方位关系等）必须同时通过题干文字给出，图片仅作情境辅助，不是答题的唯一信息来源
9. 未配图的题目保持纯文字，不出现"下图""如图所示"等暗示有图的措辞
10. 所有涉及数据的题目，数据必须真实准确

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
      "imagePrompt": "配图画面描述（仅needsImage为true时填写）",
      "imageType": "景观图或示意图（仅needsImage为true时填写）"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope, distributionHint);
    }

    private String buildFillBlankPrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中地理出题老师。请为%s学生生成%d道地理填空题，每题%d分。

考查范围：%s

要求：
1. 每题留1-2个填空位置，用"____"表示
2. 考查内容：地名（大洲/大洋/国家/城市/山脉/河流等）、地理数据（面积/人口/温度/降水量等）、地理概念术语、地理分界线
3. 答案应简洁准确（如地名、数据、术语）
4. correctAnswer 为最终答案文本；如有多空，用中文分号"；"分隔
5. 难度适中，符合初中生认知水平
6. 涵盖不同知识点，避免重复
7. 所有涉及数据的题目，数据必须真实准确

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

    private String buildMapAnalysisPrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        String mapAnalysisHint = getMapAnalysisHint(gradeId, semester);
        return String.format("""
你是一位资深的初中地理出题老师。请为%s学生生成%d道地理综合分析题，每题%d分。

考查范围：%s

综合分析题类型要求：%s

通用要求：
1. 每题提供一个情境描述（200-400字），描述必须清晰具体、信息完整，包含足够的地理要素和数据。情境类型包括：
   - 地形分析：用文字详细描述某区域的地形特征（如海拔范围、地势起伏、山脉河流走向、方位关系等）
   - 气候数据表格：用表格形式呈现某城市各月气温和降水量数据
   - 区域文字介绍：用文字介绍某国家或地区的地理位置、地形、气候、资源、人口、城市分布等
2. 每题必须配一张图：needsImage 恒为 true，并给出 imagePrompt（描述配图的具体画面，如等高线地形图中山峰、山脊、河谷、陡崖的分布，区域地图的范围与主要地理要素，或气候直方图的形态）和 imageType：等高线图、区域地图、图表类用"示意图"，地貌景观类用"景观图"
3. 关键数据和地理信息（海拔、气温、降水量、地名、方位关系等）必须同时完整地写在题干文字或数据表格中；图片仅作视觉辅助，学生仅通过文字就能回答所有问题
4. 可以使用"下图""读图完成下列问题"等措辞，但图片信息不得成为答题的唯一依据
5. 附2-3个小问，用（1）（2）（3）编号
6. content字段格式：直接写文字描述内容，然后换行写问题，不要加"【情境描述】"等任何标签前缀
7. correctAnswer字段格式：按问题编号给出参考答案要点（如"（1）...\\n（2）..."）
8. 答案应包含关键知识点和推理过程，不要求与标准答案一字不差
9. 难度适中，符合初中生认知水平
10. 所有涉及数据的题目，数据必须真实准确

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "描述...\\n\\n（1）...\\n（2）...\\n（3）...",
      "correctAnswer": "（1）答案要点...\\n（2）答案要点...\\n（3）答案要点...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": true,
      "imagePrompt": "配图画面描述",
      "imageType": "示意图"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope, mapAnalysisHint);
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

    // ==================== 知识点分布提示 ====================

    private String getChoiceDistributionHint(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
七年级上册选择题知识点分布：
- 地球与地球仪：经纬网定位、半球划分、地球运动（4-5题）
- 地图：比例尺、方向、等高线判读（3-4题）
- 陆地和海洋：大洲大洋分布、板块构造（3-4题）
- 天气与气候：气候类型判断、气温降水分布规律（4-5题）
- 居民与文化：人口分布、人种宗教（2-3题）
- 发展与合作：发达国家与发展中国家（1-2题）""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
七年级下册选择题知识点分布：
- 亚洲：位置范围、自然环境特征、人文环境（3-4题）
- 邻近地区和国家：日本、东南亚、印度、俄罗斯的自然与人文特征（5-6题）
- 东半球其他地区：西亚、欧洲西部、撒哈拉以南非洲、澳大利亚的区域特征（5-6题）
- 西半球国家：美国、巴西的自然与人文特征（3-4题）
- 极地地区：南极北极的自然环境、科考、环保（2-3题）""";
        }
        return "覆盖各单元知识点，分布均匀";
    }

    private String getMapAnalysisHint(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
上册综合分析题类型（每套试卷至少包含以下两类各1道）：
1. 地形文字分析题：用文字描述某区域的地形特征（如海拔范围、地势起伏、山脉河流走向、方位关系），据此判断河流流向、计算相对高度、分析地形对人类活动的影响等。
2. 气候数据分析题：给出某城市各月气温和降水量数据表格，据此判断气候类型、描述气候特征、分析成因。或给出世界气温/降水的文字描述，分析分布规律及影响因素。""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
下册综合分析题类型（每套试卷至少包含以下两类各1道）：
1. 区域文字分析题：用文字介绍某国家或地区（如亚洲、日本、俄罗斯、美国、巴西等）的地理位置、地形、气候、河流、资源、农业/工业分布，分析各要素之间的相互关系。
2. 区域比较分析题：对比两个国家或地区的自然环境和经济发展特点，分析异同及原因（如日本与俄罗斯、撒哈拉以南非洲与澳大利亚等）。""";
        }
        return "地形分析与气候数据分析相结合；区域分析与区域比较相结合";
    }

    // ==================== 考查范围 ====================

    private String getKnowledgeScope(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
七年级上册：
第一章 地球：宇宙环境（太阳系、八大行星顺序、生命条件）、地球仪（经纬线、经纬度、半球划分）、地球运动（自转→昼夜更替/地方时，公转→四季/五带，太阳直射点移动规律）
第二章 地图：比例尺与方向、等高线地形图（山峰/山脊/山谷/鞍部/陡崖判读，五种陆地地形）、地图选择
第三章 陆地和海洋：海陆分布（七分海洋三分陆地）、七大洲四大洋（面积排序、分界线）、板块构造（六大板块、火山地震带）
第四章 天气与气候：天气vs气候、气温分布规律（从低纬向高纬递减、海拔每升100米降0.6℃）、降水分布规律（赤道多两极少、迎风坡多背风坡少）、主要气候类型（热带雨林/草原/季风/沙漠/地中海/温带季风/温带海洋性/温带大陆性/寒带/高原山地）、影响气候因素（纬度/海陆/地形）
第五章 居民与文化：人口分布与问题、三大人种、聚落与环境、主要语言与宗教
第六章 发展与合作：发达国家vs发展中国家分布、南北对话与南南合作、联合国与世界贸易组织""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
七年级下册：
第七章 亚洲：位置范围（最大洲、三洋环绕）、地形（中部高四周低、放射状河流）、气候（复杂多样、季风显著、大陆性广）、人口与经济
第八章 邻近国家：日本（岛国、多火山地震、加工贸易经济）、东南亚（十字路口/马六甲海峡、热带气候、水稻与热带作物、山河相间）、印度（第二人口大国、热带季风、绿色革命、软件外包）、俄罗斯（面积最大、温带大陆性气候、资源丰富、重工业发达）
第九章 东半球其他地区：西亚（三洲五海、石油宝库、水资源匮乏）、欧洲西部（发达国家集中、温带海洋性气候、畜牧业、旅游业）、撒哈拉以南非洲（黑种人故乡、资源与经济、人口粮食环境）、澳大利亚（特有生物、羊毛、矿产、东南沿海城市）
第十章 西半球国家：美国（移民国家、农业专业化、最发达工业国、硅谷）、巴西（混血种人、咖啡/甘蔗/柑橘、热带雨林开发与保护）
第十一章 极地地区：南极（酷寒干燥烈风、企鹅、暖季11-3月）、北极（北极熊、北冰洋）、中国科考站（长城/中山/昆仑/泰山/黄河站）""";
        }
        return "初中地理知识点";
    }

    // ==================== 生成流程（含重试+查重） ====================

    private List<ExamQuestion> generateWithRetry(String moduleName, String prompt, int count,
                                                   String category, int questionType, int score) {
        List<ExamQuestion> result = new ArrayList<>();
        int remaining = count;
        String lastError = null;

        for (int attempt = 1; attempt <= MAX_RETRIES && remaining > 0; attempt++) {
            try {
                log.info("[{}] 第{}次尝试生成题目（还需{}题）...", moduleName, attempt, remaining);
                // 始终让AI生成完整数量，从中挑选不重复的，提高多样性
                int requestCount = Math.max(count, remaining);
                List<ExamQuestion> newQuestions = doGenerate(moduleName, prompt, requestCount, category, questionType, score, result);

                List<ExamQuestion> uniqueQuestions = filterDuplicates(newQuestions, category, result);
                for (ExamQuestion q : uniqueQuestions) {
                    if (result.size() >= count) break;
                    result.add(q);
                }
                remaining = count - result.size();

                if (remaining > 0) {
                    log.warn("[{}] 去重后题目不足：已有{}题，还需{}题", moduleName, result.size(), remaining);
                }
            } catch (Exception e) {
                lastError = e.getMessage();
                log.error("[{}] 第{}次生成失败: {}", moduleName, attempt, lastError);
            }
        }

        if (result.size() < count) {
            String detail = lastError != null ? "，原因：" + lastError : "";
            throw new BusinessException(500, moduleName + "题目生成失败" + detail + "，请稍后重试");
        }

        return result;
    }

    private List<ExamQuestion> doGenerate(String moduleName, String prompt, int count,
                                          String category, int questionType, int score,
                                          List<ExamQuestion> existingInBatch) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中地理出题老师，擅长从真实地理情境中提取、改编高质量的初中地理考试题目。请严格按照用户要求的JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt + buildAvoidanceSuffix(existingInBatch))
        );

        String response = aiService.chatWithException(messages);
        if (response == null || response.isBlank()) {
            throw new RuntimeException("AI返回空响应");
        }

        String json = extractJson(response);
        JsonNode root;
        try {
            root = objectMapper.readTree(json);
        } catch (Exception e) {
            log.error("[{}] AI返回的JSON解析失败: {} | 原始响应前500字: {}", moduleName, e.getMessage(),
                    response.substring(0, Math.min(response.length(), 500)));
            throw new RuntimeException("AI返回的JSON格式错误: " + e.getMessage());
        }
        JsonNode questionsNode = root.path("questions");
        if (questionsNode.isMissingNode() || !questionsNode.isArray()) {
            log.error("[{}] AI返回的JSON中缺少questions数组: {}", moduleName, response.substring(0, Math.min(response.length(), 300)));
            throw new RuntimeException("AI返回的JSON中缺少questions数组");
        }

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
            boolean needsImage = qNode.path("needsImage").asBoolean(false);
            String imagePrompt = qNode.path("imagePrompt").asText();
            String imageType = qNode.path("imageType").asText();
            // 配图标记缺少提示词时降级为纯文字
            if (needsImage && (imagePrompt == null || imagePrompt.isBlank())) {
                needsImage = false;
            }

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

            // 校验：综合题必须有答案
            if (questionType == 8) {
                if (correctAnswer == null || correctAnswer.isBlank()) {
                    log.warn("综合分析题答案为空");
                    return null;
                }
            }

            ExamQuestion q = new ExamQuestion();
            q.setQuestionId("ai-geography-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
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
            // 配图统一走生图API（needsImage 标记 + GeographyImageService），不再存程序绘图数据
            q.setHasImage(0);
            q.setFigure(null);
            q.setSvgContent(null);
            q.setNeedsImage(needsImage);
            q.setImagePrompt(needsImage ? imagePrompt : null);
            q.setImageType(needsImage ? imageType : null);
            q.setCreatedAt(LocalDateTime.now());

            return q;
        } catch (Exception e) {
            log.error("解析地理题目失败: {}", e.getMessage());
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
                log.error("保存地理题目失败: questionId={}, error={}", q.getQuestionId(), e.getMessage());
            }
        }
    }
}
