package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.BiologyFigureLibrary;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.mapper.BiologyFigureLibraryMapper;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.util.QuestionDedupUtil;
import com.xiaohua.classapp.util.RecentQuestionFingerprints;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class BiologyAiQuestionGeneratorService {

    private final AiService aiService;
    private final ExamQuestionMapper examQuestionMapper;
    private final BiologyFigureLibraryMapper biologyFigureLibraryMapper;
    private final ObjectMapper objectMapper;

    private static final int MAX_RETRIES = 5;
    private static final String AI_PAPER_ID = "ai-biology-bank";
    private static final double DUPLICATE_THRESHOLD = 0.65;

    // ==================== 模块生成方法 ====================

    public List<ExamQuestion> generateChoiceModule(String gradeId, String semester, int count, int score) {
        String moduleName = "选择题";
        // 随机选取已审核的图库素材，用于生成识图题（无可用图时自动退化为纯文字+情境图）
        List<BiologyFigureLibrary> figures = new ArrayList<>();
        try {
            figures = biologyFigureLibraryMapper.selectEnabledRandom(semester, 2);
        } catch (Exception e) {
            log.warn("查询生物图库失败，本次不生成识图题: {}", e.getMessage());
        }
        String prompt = buildChoicePrompt(gradeId, semester, count, score, figures);
        Map<String, String> figureMap = new HashMap<>();
        for (BiologyFigureLibrary figure : figures) {
            figureMap.put(figure.getName(), figure.getImagePath());
        }
        return generateWithRetry(moduleName, prompt, count, "biology_choice", 1, score, figureMap);
    }

    public List<ExamQuestion> generateFillBlankModule(String gradeId, String semester, int count, int score) {
        String moduleName = "填空题";
        String prompt = buildFillBlankPrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "biology_fill", 2, score, null);
    }

    public List<ExamQuestion> generateComprehensiveModule(String gradeId, String semester, int count, int score) {
        String moduleName = "实验与探究综合题";
        String prompt = buildComprehensivePrompt(gradeId, semester, count, score);
        return generateWithRetry(moduleName, prompt, count, "biology_comprehensive", 8, score, null);
    }

    // ==================== Prompt 构建 ====================

    private String buildChoicePrompt(String gradeId, String semester, int count, int score,
                                     List<BiologyFigureLibrary> figures) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        String distributionHint = getChoiceDistributionHint(gradeId, semester);
        String figureMaterial = buildFigureMaterial(figures);
        return String.format("""
你是一位资深的初中生物出题老师。请为%s学生生成%d道生物选择题，每题%d分。

考查范围：%s

知识点分布要求：%s
%s
通用要求：
1. 每题4个选项，只有1个正确答案
2. 选项以 "A. "、"B. "、"C. "、"D. " 开头
3. correctAnswer 必须是完整选项文本（如 "B. 细胞膜"）
4. 难度适中，符合初中生认知水平
5. 涵盖不同知识点，避免重复
6. 题型包括：概念辨析、事实识记、过程推理、实验判断

配图要求：
1. 从全部题目中挑选3-5道最适合配图的题（如实验装置示意、生物形态、生态情境、生理过程示意），设置 needsImage 为 true，并在 imagePrompt 中详细描述画面内容（主体、场景、要素、视角），供画师据此绘图
2. 配图题的题干必须不依赖图片也能独立作答，题干中不得出现"如图""下图""图中"等表述；imagePrompt 只描述画面，不得包含题目答案或文字标注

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
      "imagePrompt": "配图画面描述（仅 needsImage 为 true 时填写，否则留空字符串）",
      "figureName": "识图题所引用的素材图名（仅识图题填写，必须与素材图名完全一致，否则留空字符串）"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope, distributionHint, figureMaterial);
    }

    /**
     * 拼装已审核图库素材说明：AI 基于图名与结构描述生成识图题，题号在 figureName 中回填图名。
     */
    private String buildFigureMaterial(List<BiologyFigureLibrary> figures) {
        if (figures == null || figures.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        sb.append("识图题素材（已有人工审核的结构图，可放心用于出题）：\n");
        for (BiologyFigureLibrary figure : figures) {
            sb.append("- 图名《").append(figure.getName()).append("》：")
                    .append(figure.getFigureDesc() == null ? "" : figure.getFigureDesc()).append("\n");
        }
        sb.append("""
识图题要求：
1. 请基于上述素材图各出1道识图选择题，题干可使用"图中①""图中②"等表述，答案依据素材中的结构描述
2. 识图题的 figureName 字段必须填写所用素材的图名（与素材图名完全一致）
3. 识图题的 needsImage 设为 false（图片由系统自动关联，无需 imagePrompt）
""");
        return sb.toString();
    }

    private String buildFillBlankPrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        return String.format("""
你是一位资深的初中生物出题老师。请为%s学生生成%d道生物填空题，每题%d分。

考查范围：%s

要求：
1. 每题留1-2个填空位置，用"____"表示
2. 考查核心概念、术语名称、生理过程关键环节、实验结论
3. 答案应简洁准确（如结构名称、概念术语、关键数值）
4. correctAnswer 为最终答案文本；如有多空，用中文分号"；"分隔
5. 难度适中，符合初中生认知水平
6. 涵盖不同知识点，避免重复
7. 纯文字题，不涉及任何图片或识图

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

    private String buildComprehensivePrompt(String gradeId, String semester, int count, int score) {
        String knowledgeScope = getKnowledgeScope(gradeId, semester);
        String comprehensiveHint = getComprehensiveHint(gradeId, semester);
        return String.format("""
你是一位资深的初中生物出题老师。请为%s学生生成%d道生物实验与探究综合题，每题%d分。

考查范围：%s

综合题类型要求：%s

通用要求：
1. 每题提供一个实验背景或生理情境描述（80-150字）
2. 附2-3个小问，用（1）（2）（3）编号
3. content字段格式：先写【情境/实验背景】，换行后写描述，再换行后写问题
4. correctAnswer字段格式：按问题编号给出参考答案要点（如"（1）...\\n（2）..."）
5. 答案应包含关键知识点和推理过程，不要求与标准答案一字不差
6. 难度适中，符合初中生认知水平

配图要求：
1. 每题设置 needsImage 为 true，并在 imagePrompt 中详细描述一幅实验情境配图（实验装置、材料、操作场景、观察对象等），供画师据此绘图
2. 题干必须不依赖图片也能独立作答，题干中不得出现"如图""下图"等表述；imagePrompt 只描述画面，不得包含题目答案或文字标注

请以JSON格式返回（不要添加任何额外说明文字）：
{
  "questions": [
    {
      "content": "【实验背景】\\n背景描述...\\n\\n（1）...\\n（2）...\\n（3）...",
      "correctAnswer": "（1）答案要点...\\n（2）答案要点...\\n（3）答案要点...",
      "explanation": "详细解析",
      "knowledgePoint": "具体知识点",
      "needsImage": true,
      "imagePrompt": "实验情境配图描述"
    }
  ]
}
""", gradeSemesterName(gradeId, semester), count, score, knowledgeScope, comprehensiveHint);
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

    private String getChoiceDistributionHint(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
七年级上册选择题知识点分布：
- 生物特征与生物学研究方法（2-3题）
- 细胞结构与功能（3-4题）
- 生物体结构层次（2-3题）
- 植物生理：光合作用/呼吸作用/吸收作用/运输作用/蒸腾作用（4-5题）
- 植物在生物圈中的作用（1-2题）
- 植物生活史：种子萌发/营养器官生长/生殖器官生长（2-3题）
- 实验方法判断（2题）""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
七年级下册选择题知识点分布：
- 人体营养：食物营养成分/消化吸收/合理膳食（3-4题）
- 物质运输：血液组成/血细胞功能/血液循环（3-4题）
- 能量供应：呼吸作用/肺通气/气体交换（2-3题）
- 代谢废物排出：尿的形成/皮肤排汗（2-3题）
- 自我调节：神经系统/反射弧/感觉器官/激素调节（3-4题）
- 运动：骨骼/骨骼肌/运动形成（2-3题）
- 实验方法判断（1-2题）""";
        }
        return "覆盖各单元知识点，分布均匀";
    }

    private String getComprehensiveHint(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
上册综合题类型（每套试卷至少包含以下两类各1道）：
1. 实验探究题：如验证光合作用需要光/需要二氧化碳、探究种子萌发条件、探究呼吸作用产生二氧化碳等。设问包括：变量控制、对照组设置、结果预测、结论推导。
2. 生理综合分析题：如分析蒸腾作用与植物运输的关系、比较光合作用与呼吸作用的异同、说明细胞分裂-分化-组织-器官的结构层次关系。""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
下册综合题类型（每套试卷至少包含以下两类各1道）：
1. 实验探究题：如探究唾液对淀粉的消化作用、验证呼吸作用释放能量、探究激素对生物的影响等。设问包括：变量控制、对照组设置、结果预测、结论推导。
2. 生理综合分析题：如结合血液循环和呼吸系统解释运动时人体的供能机制、分析尿的形成过程中滤过与重吸收的作用、说明神经系统与激素调节如何协调人体生命活动。""";
        }
        return "实验探究题与生理综合分析题相结合";
    }

    private String getKnowledgeScope(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return """
七年级上册全部内容：
1. 探索生命奥秘：生物的特征（新陈代谢、生长发育、繁殖、应激性、遗传变异）、生物分类（植物/动物/微生物/真菌/细菌/病毒）、生物学研究方法（观察法、实验法、调查法、文献法）
2. 细胞：细胞基本结构（细胞壁、细胞膜、细胞质、细胞核、线粒体、叶绿体、液泡）与功能、细胞是生命活动单位、细胞分裂（有丝分裂过程：分裂间期→前期→中期→后期→末期）、细胞分化形成组织（动物组织：上皮/结缔/肌肉/神经；植物组织：分生/保护/营养/输导/机械）、器官与系统概念
3. 植物生活方式：光合作用（场所：叶绿体；条件：光；原料：二氧化碳+水；产物：有机物+氧气；反应式意义）、呼吸作用（有氧呼吸概念和意义：分解有机物释放能量）、吸收作用（根尖结构：根冠/分生区/伸长区/成熟区、成熟区根毛吸水、蒸腾拉力）、运输作用（导管运输水和无机盐、筛管运输有机物）、蒸腾作用（主要通过叶片气孔、促进水分和无机盐运输、降低叶面温度、意义）、植物在生物圈中的作用（维持碳氧平衡、保持水土、提供食物和氧气）
4. 植物生活史：种子萌发条件（外界：适量水/适宜温度/充足空气；自身：完整有活力的胚、供胚发育的营养物质）、营养器官生长（根/茎/叶的生长与功能）、生殖器官生长（花的结构、传粉受精、果实和种子的形成）""";
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return """
七年级下册全部内容：
1. 人体营养：食物营养成分（糖类/脂肪/蛋白质/维生素/无机盐/水，各自功能）、消化系统组成（消化道：口腔→咽→食道→胃→小肠→大肠→肛门；消化腺：唾液腺/胃腺/肠腺/胰腺/肝脏）、食物的消化（口腔初步消化淀粉、胃初步消化蛋白质、小肠彻底消化所有营养物质）和营养物质的吸收（小肠是主要吸收场所、胃吸收少量水和酒精、大肠吸收少量水无机盐维生素）、合理膳食与食品安全（平衡膳食宝塔、食品安全常识）
2. 物质运输：血液组成（血浆：运载血细胞运输养料废物；血细胞：红细胞含血红蛋白运输氧、白细胞防御疾病、血小板止血凝血）、三种血细胞特点比较、血液循环（体循环：左心室→主动脉→全身毛细血管→上下腔静脉→右心房，动脉血变静脉血；肺循环：右心室→肺动脉→肺部毛细血管→肺静脉→左心房，静脉血变动脉血）
3. 能量供应：食物中能量的释放（呼吸作用分解有机物释放能量供生命活动）、人体细胞获得氧气的过程（肺通气：呼吸运动实现；肺换气：肺泡与血液间气体交换；气体在血液中运输：氧与血红蛋白结合、二氧化碳主要血浆运输；组织换气：血液与组织细胞间气体交换）
4. 代谢废物排出：代谢废物种类（二氧化碳/水/无机盐/尿素）、尿的形成与排出（肾单位：肾小球滤过形成原尿、肾小管重吸收形成尿液；排尿意义）、皮肤与汗液分泌（排泄途径之一）
5. 自我调节：神经系统组成（中枢神经系统：脑和脊髓；周围神经系统：脑神经和脊神经）、神经元结构（细胞体/树突/轴突）与功能（接受刺激产生传导兴奋）、反射与反射弧（感受器→传入神经→神经中枢→传出神经→效应器）、感受器和感觉器官（眼：角膜/瞳孔/晶状体/视网膜/视觉形成；耳：外耳/中耳/内耳/听觉形成）、激素调节（生长激素促进生长、甲状腺激素促进新陈代谢和生长发育、胰岛素调节血糖）
6. 运动：骨骼（骨的结构：骨膜/骨质/骨髓；骨的成分：有机物使骨柔韧、无机盐使骨坚硬）、骨骼肌（结构：肌腹/肌腱；特性：受刺激收缩；协作：屈肘时肱二头肌收缩肱三头肌舒张）、运动的形成（骨起杠杆作用、关节起支点作用、骨骼肌提供动力，三者协调配合）""";
        }
        return "初中生物知识点";
    }

    // ==================== 生成流程（含重试+查重） ====================

    private List<ExamQuestion> generateWithRetry(String moduleName, String prompt, int count,
                                                   String category, int questionType, int score,
                                                   Map<String, String> figureMap) {
        List<ExamQuestion> result = new ArrayList<>();
        int remaining = count;

        for (int attempt = 1; attempt <= MAX_RETRIES && remaining > 0; attempt++) {
            try {
                log.info("[{}] 第{}次尝试生成题目（还需{}题）...", moduleName, attempt, remaining);
                List<ExamQuestion> newQuestions = doGenerate(moduleName, prompt, remaining, category, questionType, score, figureMap, result);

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
                                          Map<String, String> figureMap,
                                          List<ExamQuestion> existingInBatch) throws Exception {
        List<Map<String, String>> messages = List.of(
                Map.of("role", "system", "content", "你是一位资深的初中生物出题老师，擅长从真实教学情境中提取、改编高质量的初中生物考试题目。请严格按照用户要求的JSON格式返回，不要添加任何额外说明文字。"),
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
            ExamQuestion q = parseQuestion(qNode, category, questionType, score, figureMap);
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

    private ExamQuestion parseQuestion(JsonNode qNode, String category, int questionType, int score,
                                        Map<String, String> figureMap) {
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

            // 校验：综合题必须有答案
            if (questionType == 8) {
                if (correctAnswer == null || correctAnswer.isBlank()) {
                    log.warn("综合题答案为空");
                    return null;
                }
            }

            // 识图题：figureName 必须能匹配到图库素材，否则题目失去配图依据，整题丢弃待重试
            String figureName = qNode.path("figureName").asText("").trim();
            boolean isFigureQuestion = !figureName.isEmpty();
            String figurePath = null;
            if (isFigureQuestion) {
                if (figureMap == null || figureMap.isEmpty()) {
                    log.warn("识图题 figureName={} 但本次未提供图库素材，丢弃该题", figureName);
                    return null;
                }
                figurePath = figureMap.get(figureName);
                if (figurePath == null || figurePath.isBlank()) {
                    log.warn("识图题 figureName={} 未匹配到图库图片，丢弃该题", figureName);
                    return null;
                }
            }

            // 情境配图：needsImage=true 但缺少提示词时按无图处理
            boolean needsImage = qNode.path("needsImage").asBoolean(false);
            String imagePrompt = qNode.path("imagePrompt").asText("").trim();
            if (needsImage && imagePrompt.isEmpty()) {
                needsImage = false;
            }

            ExamQuestion q = new ExamQuestion();
            q.setQuestionId("ai-biology-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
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
            if (isFigureQuestion) {
                // 识图题直接引用已审核图库图片，无需实时生图
                q.setHasImage(1);
                q.setImageUrls(objectMapper.writeValueAsString(List.of(figurePath)));
                q.setNeedsImage(false);
                q.setImagePrompt(null);
            } else {
                q.setHasImage(0);
                q.setNeedsImage(needsImage);
                q.setImagePrompt(needsImage ? imagePrompt : null);
            }
            q.setFigure(null);
            q.setCreatedAt(LocalDateTime.now());

            return q;
        } catch (Exception e) {
            log.error("解析生物题目失败: {}", e.getMessage());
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
                log.error("保存生物题目失败: questionId={}, error={}", q.getQuestionId(), e.getMessage());
            }
        }
    }
}
