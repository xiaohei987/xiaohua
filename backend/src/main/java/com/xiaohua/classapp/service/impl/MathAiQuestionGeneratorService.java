package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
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
public class MathAiQuestionGeneratorService {

    private final AiService aiService;
    private final ExamQuestionMapper examQuestionMapper;
    private final ObjectMapper objectMapper;
    private ObjectMapper lenientMapper;

    private static final int MAX_RETRIES = 5;
    private static final String AI_PAPER_ID = "ai-math-bank";
    private static final double DUPLICATE_THRESHOLD = 0.75;

    @jakarta.annotation.PostConstruct
    public void init() {
        this.lenientMapper = new ObjectMapper();
        this.lenientMapper.configure(
            com.fasterxml.jackson.core.json.JsonReadFeature.ALLOW_UNESCAPED_CONTROL_CHARS.mappedFeature(),
            true
        );
    }

    // ==================== 原有章节练习兼容方法 ====================

    /**
     * 为指定数学章节生成指定类型和数量的题目（章节练习使用）
     */
    public List<ExamQuestion> generateQuestions(String chapter, int questionType, int count, int score) {
        String chapterName = getChapterName(chapter);
        String typeName = getTypeName(questionType);
        String prompt = buildPrompt(chapter, questionType, count, score);
        return generateWithRetry(chapterName + "-" + typeName, prompt, count, chapter, questionType, score);
    }

    // ==================== AI试卷练习模块生成方法 ====================

    public List<ExamQuestion> generateChoiceModule(String gradeId, String semester, int count, int score, String realPaperContext) {
        String moduleName = "基础与概念-选择题";
        String prompt = buildModulePrompt(gradeId, semester, count, score, 1, moduleName,
            "考查基础概念和简单计算，每题4个选项只有1个正确答案", realPaperContext);
        return generateWithRetry(moduleName, prompt, count, "math_choice", 1, score);
    }

    public List<ExamQuestion> generateFillBlankModule(String gradeId, String semester, int count, int score, String realPaperContext) {
        String moduleName = "运算与推理-填空题";
        String prompt = buildModulePrompt(gradeId, semester, count, score, 2, moduleName,
            "考查计算能力和简单推理，每题留1-2个填空位置用____表示，答案简洁", realPaperContext);
        return generateWithRetry(moduleName, prompt, count, "math_fill", 2, score);
    }

    public List<ExamQuestion> generateCalculationModule(String gradeId, String semester, int count, int score, String realPaperContext) {
        String moduleName = "计算与证明-计算题";
        String prompt = buildModulePrompt(gradeId, semester, count, score, 5, moduleName,
            "给出明确的计算或证明任务，答案为最终计算结果或关键证明步骤", realPaperContext);
        return generateWithRetry(moduleName, prompt, count, "math_calc", 5, score);
    }

    public List<ExamQuestion> generateComprehensiveModule(String gradeId, String semester, int count, int score, String realPaperContext) {
        String moduleName = "综合与应用-解答题";
        String prompt = buildModulePrompt(gradeId, semester, count, score, 3, moduleName,
            "应用题或综合探究题，包含实际场景（行程、工程、利润、几何应用等），需完整解答", realPaperContext);
        return generateWithRetry(moduleName, prompt, count, "math_answer", 3, score);
    }

    // ==================== Prompt 构建 ====================

    private String buildModulePrompt(String gradeId, String semester, int count, int score,
                                     int questionType, String moduleName, String moduleDesc, String realPaperContext) {
        String typeName = getTypeName(questionType);
        String knowledgeScope = getKnowledgeScopeBySemester(gradeId, semester);

        String optionsRequirement = "";
        if (questionType == 1) {
            optionsRequirement = """
                7. 每题4个选项，只有1个正确答案
                8. 选项以 "A. "、"B. "、"C. "、"D. " 开头
                9. correctAnswer 必须是完整选项文本（如 "B. 5"）
                """;
        }

        return String.format("""
你是一位资深的初中数学出题老师。请为%s学生生成%d道"%s"的%s题，每题%d分。

考查范围：%s

要求：
%s
%s
10. 题目难度适中，符合初中生认知水平
11. 涵盖不同知识点，避免重复
12. 数学公式统一使用 LaTeX 格式表示，如 \\(2x+3\\)、\\((-3)^2\\)、\\(|a|\\)、\\(\\ge\\) 等

%s

13. 【配图规则】可以生成几何图形题（线段、角、三角形、平行线、相交线、坐标系、函数图象等），但必须遵守：
    - 题干文字必须完整描述全部关键数据（如"∠A=50°""AB=6cm""点D为BC中点"），学生只看文字就能解题，配图仅作视觉辅助
    - 需要配图的题目将 needsImage 设为 true，imageKind 设为 "geometry"，imagePrompt 前半句描述图形的结构、位置和关系（如"一个三角形，从一个顶点向对边引一条线段"），后半句以"图中标注："列出需要标在图上的关键数据（如"图中标注：A、B、C、D、∠A=50°、AB=6"），标注必须取自题干原文，禁止虚构
    - 应用题（行程、工程、利润、方案设计等）场景生动时可将 needsImage 设为 true，imageKind 设为 "scene"，imagePrompt 描述题目场景画面（如"两辆汽车在笔直公路上相向而行"），情境图禁止任何数字、算式和文字
    - 纯代数计算题（解方程、实数运算、代数式化简等）needsImage 设为 false，imagePrompt 和 imageKind 设为 null
    - 每个模块最多标记2道题需要配图，整卷控制在6道以内
14. 【重要】不要生成统计图表类题目（条形图、扇形图、折线图、频数分布直方图等需要数据与图形精确对应的题目）

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "题目内容（几何题必须在文字中写全关键数据）",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "A. ...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": true,
      "imagePrompt": "一个三角形，从一个顶点向对边引一条线段，图中标注：A、B、C、D、∠A=50°、AB=6",
      "imageKind": "geometry 或 scene"
    }
  ]
}
""", gradeName(gradeId), count, moduleName, typeName, score, knowledgeScope, moduleDesc, realPaperContext, optionsRequirement);
    }

    // 保留原有的章节练习Prompt构建
    private String buildPrompt(String chapter, int questionType, int count, int score) {
        String chapterName = getChapterName(chapter);
        String typeName = getTypeName(questionType);
        String knowledgeScope = getKnowledgeScope(chapter);
        String typeRequirements = getTypeRequirements(questionType);

        return String.format("""
你是一位资深的初中数学出题老师。请为七年级学生生成%d道"%s"的%s题，每题%d分。

考查范围：%s

要求：
%s

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "题目内容（数学公式用简单文本表示，如 2x+3、(-3)^2、|a|、≥ 等）",
      "options": ["A. ...", "B. ...", "C. ...", "D. ..."],
      "correctAnswer": "A. ...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点"
    }
  ]
}
""", count, chapterName, typeName, score, knowledgeScope, typeRequirements);
    }

    private String gradeName(String gradeId) {
        return switch (gradeId) {
            case "7" -> "七年级";
            case "8" -> "八年级";
            case "9" -> "九年级";
            default -> gradeId;
        };
    }

    private String getKnowledgeScopeBySemester(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
七年级上册全部内容：
1. 正数与负数、有理数概念与分类
2. 数轴、相反数、绝对值
3. 有理数加减乘除运算
4. 有理数乘方与混合运算
5. 科学记数法、近似数
6. 代数式、整式（单项式、多项式、系数、次数）
7. 合并同类项、去括号、整式加减
8. 一元一次方程及解法（移项、去分母）
9. 一元一次方程应用题（行程、工程、利润、配套）
10. 几何图形初步（点线面、直线射线线段、角、余角补角、对顶角）
11. 几何体三视图与展开图""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
七年级下册全部内容：
1. 相交线与平行线（对顶角、邻补角、垂线、平行线判定与性质、平行线间距离）
2. 实数（平方根、算术平方根、立方根、无理数、实数与数轴）
3. 平面直角坐标系（象限、坐标轴、点的坐标、对称、平移）
4. 二元一次方程组（代入消元、加减消元、实际应用）
5. 不等式与不等式组（性质、解法、数轴表示、含参不等式）
6. 数据的收集整理与描述（普查抽样、统计图表、频数分布直方图）""";
        }
        if ("8".equals(gradeId) && "上册".equals(semester)) {
            return """
八年级上册纯代数内容（不包含画图题）：
1. 整式的乘法与因式分解（同底数幂乘法、幂的乘方、积的乘方、单项式乘法、多项式乘法、平方差公式、完全平方公式、因式分解：提公因式法、公式法）
2. 分式（分式的概念与性质、分式的乘除与加减、整数指数幂、分式方程及应用）""";
        }
        if ("8".equals(gradeId) && "下册".equals(semester)) {
            return """
八年级下册纯代数内容（不包含画图题）：
1. 二次根式（二次根式的概念与性质、二次根式的乘除、二次根式的加减）
2. 数据的分析（平均数、中位数、众数、方差、标准差）""";
        }
        if ("9".equals(gradeId) && "上册".equals(semester)) {
            return """
九年级上册纯代数内容（不包含画图题）：
1. 一元二次方程（概念、配方法、公式法、因式分解法、根与系数关系、实际应用）
2. 概率初步（随机事件、概率的定义、用列举法求概率、用频率估计概率）""";
        }
        if ("9".equals(gradeId) && "下册".equals(semester)) {
            return """
九年级下册纯代数内容（不包含画图题）：
1. 锐角三角函数（正弦、余弦、正切、特殊角的三角函数值、解直角三角形）
2. 投影与视图的概念性题目（不涉及画图）""";
        }
        return "初中数学知识点";
    }

    private String getChapterName(String chapter) {
        return switch (chapter) {
            case "math_rational" -> "有理数";
            case "math_polynomial" -> "整式的加减";
            case "math_equation" -> "一元一次方程";
            case "math_real_number" -> "实数";
            case "math_system_inequality" -> "二元一次方程组与不等式";
            case "math_geometry_basic" -> "几何图形初步";
            case "math_intersect_parallel" -> "相交线与平行线";
            case "math_coordinate" -> "平面直角坐标系";
            case "math_statistics" -> "数据的收集、整理与描述";
            default -> "数学";
        };
    }

    private String getTypeName(int questionType) {
        return switch (questionType) {
            case 1 -> "选择";
            case 2 -> "填空";
            case 3 -> "解答";
            case 5 -> "计算";
            default -> "综合";
        };
    }

    private String getKnowledgeScope(String chapter) {
        return switch (chapter) {
            case "math_rational" -> """
概念：正数与负数、数轴、相反数、绝对值
运算：有理数加减乘除、乘方、混合运算（符号规则是易错点）
应用：科学记数法、近似数
考试高频：绝对值化简、有理数混合运算、数轴动点问题""";

            case "math_polynomial" -> """
概念：单项式与多项式的概念、系数、次数
运算：同类项识别与合并、去括号与添括号法则（符号变化是重点）、整式加减运算与化简求值
考试高频：先化简再求值（代入数字计算）、不含某项/与某字母无关问题""";

            case "math_equation" -> """
概念：等式性质与方程解法（移项、去分母）
应用题建模：行程问题（相遇、追及）、工程问题、利润/销售问题（打折、盈亏）、配套问题、方案选择问题
考试高频：解方程步骤、应用题列方程（找等量关系是关键）""";

            case "math_real_number" -> """
概念：平方根与算术平方根（定义、性质、双重非负性）、立方根、无理数（π、开方开不尽的数、无限不循环小数）
应用：实数与数轴一一对应、实数大小比较与估算（如 √2 ≈ 1.414）
考试高频：算术平方根的双重非负性（√a 中 a≥0 且结果≥0）、无理数估算整数部分、实数混合运算""";

            case "math_system_inequality" -> """
二元一次方程组：代入消元法、加减消元法；实际应用：配套问题、行程问题、工程问题、利润问题、方案设计
不等式与不等式组：不等式性质（尤其注意两边乘除负数要变号）、一元一次不等式解法、数轴表示解集；不等式组解集：同大取大、同小取小、大小小大中间找、大大小小无解了；含参不等式（根据解集范围求字母取值）
考试高频：消元解方程组、不等式组解集在数轴上表示、应用题找不等关系（至少、不超过、不少于）、含参不等式求参数范围""";

            case "math_geometry_basic" -> """
概念：点、线、面、体；直线、射线、线段；角的概念与度量；余角、补角、对顶角
几何体：长方体、圆柱、圆锥、球的三视图与展开图""";

            case "math_intersect_parallel" -> """
概念：相交线、垂线、对顶角、邻补角；平行线判定与性质；平行线间距离
证明：平行线的判定定理与性质定理的应用""";

            case "math_coordinate" -> """
概念：平面直角坐标系、象限、坐标轴；点的坐标表示
应用：对称点的坐标、平移变换的坐标变化、距离计算""";

            case "math_statistics" -> """
概念：普查与抽样调查；总体、个体、样本、样本容量
图表：条形统计图、折线统计图、扇形统计图、频数分布表与频数分布直方图""";

            default -> "初中数学知识点";
        };
    }

    private String getTypeRequirements(int questionType) {
        return switch (questionType) {
            case 1 -> """
1. 每题4个选项，只有1个正确答案
2. 选项以 "A. "、"B. "、"C. "、"D. " 开头
3. correctAnswer 必须是完整选项文本（如 "B. 5"）
4. 涵盖不同知识点，难度适中""";

            case 2 -> """
1. 每题留1-2个填空位置，用"____"表示
2. 答案应简洁（数值、表达式或概念）
3. correctAnswer 为最终答案文本""";

            case 5 -> """
1. 每题给出一个明确的计算任务
2. correctAnswer 为最终计算结果（数值或最简形式）
3. 解析需写出关键计算步骤""";

            case 3 -> """
1. 每题为应用题或证明题/探究题
2. correctAnswer 为完整解答过程的关键步骤或最终答案
3. 解析需给出完整的解题思路和步骤
4. 应用题需包含实际场景（如行程、工程、利润等）""";

            default -> """
1. 题目符合初中生认知水平
2. 答案准确，解析清晰""";
        };
    }

    // ==================== 生成流程（含重试+查重） ====================

    private List<ExamQuestion> generateWithRetry(String moduleName, String prompt, int count,
                                                   String category, int questionType, int score) {
        List<ExamQuestion> result = new ArrayList<>();
        int remaining = count;

        for (int attempt = 1; attempt <= MAX_RETRIES && remaining > 0; attempt++) {
            try {
                log.info("[{}] 第{}次尝试生成题目（还需{}题）...", moduleName, attempt, remaining);
                // 重试时附加已有题目让AI避开，否则相同prompt会反复生成相似题目、连续被查重过滤
                String attemptPrompt = prompt + buildAvoidSuffix(result);
                List<ExamQuestion> newQuestions = doGenerate(moduleName, attemptPrompt, remaining, category, questionType, score);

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
            int deficit = count - result.size();
            log.warn("[{}] 重试{}次后仍有{}题缺口，从AI题库回填", moduleName, MAX_RETRIES, deficit);
            result.addAll(backfillFromBank(category, questionType, deficit, score, result));
        }

        // 题库回填后仍一题未得才视为失败；部分题目足够时宁可少出几题也不让整卷报废
        if (result.isEmpty()) {
            throw new BusinessException(500, moduleName + "题目生成失败，请稍后重试");
        }

        return result;
    }

    /** 构建重试时附加到prompt的"避开已有题目"指令，降低AI重复出题、连续被查重过滤的概率 */
    private String buildAvoidSuffix(List<ExamQuestion> avoidQuestions) {
        if (avoidQuestions == null || avoidQuestions.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder("""
此试卷中已存在以下题目，新题目不得与它们相同或高度相似（数字、情境、考查角度必须明显不同）：
""");
        int limit = Math.min(avoidQuestions.size(), 15);
        for (int i = 0; i < limit; i++) {
            String content = avoidQuestions.get(i).getContent();
            if (content == null) {
                continue;
            }
            content = content.replaceAll("\\s+", " ").trim();
            if (content.length() > 50) {
                content = content.substring(0, 50) + "…";
            }
            sb.append(i + 1).append(". ").append(content).append('\n');
        }
        return "\n" + sb;
    }

    /**
     * 从AI题库回填指定数量的题目（AI生成失败/被查重过滤殆尽时的兜底）。
     * 题库中的题目都是历史上生成并校验过的，回填复用可保证组卷成功率；
     * 仅与当前批次查重，回填题已在库中，调用方保存时需按questionId幂等跳过。
     */
    public List<ExamQuestion> backfillFromBank(String category, int questionType, int needCount, int score,
                                               List<ExamQuestion> currentBatch) {
        if (needCount <= 0) {
            return new ArrayList<>();
        }
        List<ExamQuestion> bank = examQuestionMapper
                .selectRandomFromAiBankByType(category, questionType, needCount + 20);

        List<String> batchFingerprints = new ArrayList<>();
        for (ExamQuestion q : currentBatch) {
            if (q != null && q.getContent() != null) {
                batchFingerprints.add(buildFingerprint(q));
            }
        }

        List<ExamQuestion> filled = new ArrayList<>();
        for (ExamQuestion bankQ : bank) {
            if (filled.size() >= needCount) {
                break;
            }
            if (bankQ == null || bankQ.getContent() == null || bankQ.getQuestionId() == null) {
                continue;
            }
            String fp = buildFingerprint(bankQ);
            boolean dup = false;
            for (String bfp : batchFingerprints) {
                if (calculateSimilarity(fp, bfp) >= DUPLICATE_THRESHOLD) {
                    dup = true;
                    break;
                }
            }
            // 近期被其他卷用过的回填题尽量避开，降低连续两张卷出到同一题的概率
            if (!dup && RecentQuestionFingerprints.isNearDuplicate(fp, DUPLICATE_THRESHOLD)) {
                dup = true;
            }
            if (!dup) {
                bankQ.setScore(score);
                filled.add(bankQ);
                RecentQuestionFingerprints.add(fp);
            }
        }
        log.info("AI题库回填: category={}, 需要{}题, 实际回填{}题", category, needCount, filled.size());
        return filled;
    }

    private List<ExamQuestion> doGenerate(String moduleName, String prompt, int count,
                                          String category, int questionType, int score) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中数学出题老师，擅长从真实试卷中提取、改编高质量的数学考试题目。请严格按照用户要求的JSON格式返回，不要添加任何额外说明文字。"),
                Map.of("role", "user", "content", prompt)
        );

        // 10题含选项/解析/配图字段输出量大，用更大 max_tokens 防止截断或空响应
        // （数学视频答题模块曾用默认8000出现偶发空响应，已验证16000稳定）
        String response = aiService.chatWithException(messages, 16000);
        if (response == null || response.isBlank()) {
            throw new RuntimeException("AI返回空响应");
        }

        String json = extractJson(response);
        json = sanitizeJson(json);
        JsonNode root = lenientMapper.readTree(json);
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

            // 解析配图字段；figure 编程渲染字段已废弃，统一改走生图示意
            boolean needsImage = qNode.path("needsImage").asBoolean(false);
            String imagePrompt = qNode.path("imagePrompt").asText(null);
            String imageType = qNode.path("imageKind").asText(null);
            if (!needsImage || imagePrompt == null || imagePrompt.isBlank()) {
                needsImage = false;
                imagePrompt = null;
                imageType = null;
            } else if (!"scene".equals(imageType)) {
                imageType = "geometry";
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

            ExamQuestion q = new ExamQuestion();
            q.setQuestionId("ai-math-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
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
            q.setNeedsImage(needsImage);
            q.setImagePrompt(imagePrompt);
            q.setImageType(imageType);
            q.setCreatedAt(LocalDateTime.now());

            return q;
        } catch (Exception e) {
            log.error("解析数学题目失败: {}", e.getMessage());
            return null;
        }
    }

    // ==================== 查重逻辑（与语文出题一致） ====================

    private List<ExamQuestion> filterDuplicates(List<ExamQuestion> newQuestions, String category,
                                                 List<ExamQuestion> existingInBatch) {
        if (newQuestions == null || newQuestions.isEmpty()) {
            return new ArrayList<>();
        }

        List<ExamQuestion> dbQuestions = examQuestionMapper.selectRecentFromAiBank(category, 1000);

        // 指纹预先构建一次，避免内层循环对同一批库题重复做正则归一化
        List<String> dbFingerprints = new ArrayList<>(dbQuestions.size());
        for (ExamQuestion dbQ : dbQuestions) {
            dbFingerprints.add(dbQ == null || dbQ.getContent() == null ? "" : buildFingerprint(dbQ));
        }

        List<ExamQuestion> unique = new ArrayList<>();
        for (ExamQuestion newQ : newQuestions) {
            if (newQ == null || newQ.getContent() == null) continue;

            boolean isDuplicate = false;
            String newFingerprint = buildFingerprint(newQ);

            for (String dbFingerprint : dbFingerprints) {
                if (dbFingerprint.isEmpty()) continue;
                double sim = calculateSimilarity(newFingerprint, dbFingerprint);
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

    /**
     * 修复 AI 返回的 JSON 中未转义的 LaTeX 反斜杠。
     * AI 常在 JSON 字符串内输出 \times、\frac、\( 等，导致 Jackson 解析失败。
     * 此方法将单反斜杠 + LaTeX 命令字符 补成双反斜杠，同时保护已合法转义的序列。
     */
    private String sanitizeJson(String json) {
        if (json == null || json.isEmpty()) {
            return json;
        }

        String result = json;

        // 保护 JSON 中已合法转义的序列（\\、\"、\/、\\uHHHH）
        result = result.replace("\\\\", "<<ESCAPED_BACKSLASH>>");
        result = result.replace("\\\"", "<<ESCAPED_QUOTE>>");
        result = result.replace("\\/", "<<ESCAPED_SLASH>>");
        result = result.replaceAll("\\\\u([0-9a-fA-F]{4})", "<<UNICODE_$1>>");

        // 显式修复会被 JSON 解析器误解释为转义字符的 LaTeX 命令
        // \t(tab)、\f(form feed)、\r(CR) 是 JSON 合法转义，但在 LaTeX 命令中需要保留
        result = result.replaceAll("\\\\times", "\\\\\\\\times");
        result = result.replaceAll("\\\\frac", "\\\\\\\\frac");
        result = result.replaceAll("\\\\left", "\\\\\\\\left");
        result = result.replaceAll("\\\\right", "\\\\\\\\right");

        // 将未转义的反斜杠（后接字母或数学符号）补成双反斜杠
        // 覆盖 \times、\frac、\ge、\left、\right、\(、\) 等常见 LaTeX 命令
        // 排除 JSON 合法单字符转义 \b、\f、\n、\r、\t（\"、\\、\/、\\uHHHH 已保护）
        result = result.replaceAll("\\\\((?![bfnrt])[a-zA-Z()\\[\\]{}|<>^_&%#~$])", "\\\\\\\\$1");

        // 恢复已合法转义的序列
        result = result.replace("<<ESCAPED_BACKSLASH>>", "\\\\");
        result = result.replace("<<ESCAPED_QUOTE>>", "\\\"");
        result = result.replace("<<ESCAPED_SLASH>>", "\\/");
        result = result.replaceAll("<<UNICODE_([0-9a-fA-F]{4})>>", "\\\\u$1");

        return result;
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
                // questionId非主键（主键为自增id），重复insert会插入重复行膨胀题库；
                // 题库回填的题已在库中，必须按questionId幂等跳过
                Long exists = examQuestionMapper.selectCount(
                        new LambdaQueryWrapper<ExamQuestion>().eq(ExamQuestion::getQuestionId, q.getQuestionId()));
                if (exists != null && exists > 0) {
                    continue;
                }
                examQuestionMapper.insert(q);
            } catch (Exception e) {
                log.error("保存数学题目失败: questionId={}, error={}", q.getQuestionId(), e.getMessage());
            }
        }
    }
}
