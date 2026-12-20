package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.CategoryStatDTO;
import com.xiaohua.classapp.dto.RandomPaperDTO;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.entity.ExamRandomPaper;
import com.xiaohua.classapp.entity.ExamUserAnswer;
import com.xiaohua.classapp.entity.ExamUserResult;
import com.xiaohua.classapp.entity.Poem;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.mapper.ExamRandomPaperMapper;
import com.xiaohua.classapp.mapper.ExamUserAnswerMapper;
import com.xiaohua.classapp.mapper.ExamUserResultMapper;
import com.xiaohua.classapp.mapper.PoemMapper;
import com.xiaohua.classapp.service.BiologyQuizImageService;
import com.xiaohua.classapp.service.ExamQuestionImageService;
import com.xiaohua.classapp.service.HistoryExamImageService;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

@Slf4j
@Service
@RequiredArgsConstructor
public class RandomPaperService {

    private final ExamQuestionMapper examQuestionMapper;
    private final ExamRandomPaperMapper examRandomPaperMapper;
    private final ExamUserResultMapper examUserResultMapper;
    private final ExamUserAnswerMapper examUserAnswerMapper;
    private final PoemMapper poemMapper;
    private final AiQuestionGeneratorService aiQuestionGeneratorService;
    private final MathAiQuestionGeneratorService mathAiQuestionGeneratorService;
    private final HistoryAiQuestionGeneratorService historyAiQuestionGeneratorService;
    private final PoliticsAiQuestionGeneratorService politicsAiQuestionGeneratorService;
    private final BiologyAiQuestionGeneratorService biologyAiQuestionGeneratorService;
    private final GeographyAiQuestionGeneratorService geographyAiQuestionGeneratorService;
    private final RecitationGeneratorService recitationGeneratorService;
    private final BiologyQuizImageService biologyQuizImageService;
    private final ExamQuestionImageService examQuestionImageService;
    private final HistoryExamImageService historyExamImageService;
    private final ObjectMapper objectMapper;

    /** 生物题配图并行生图线程池 */
    private final ExecutorService biologyImageExecutor = Executors.newFixedThreadPool(3);
    /** 每套生物试卷最多生成的配图数（含综合题情境图） */
    private static final int BIOLOGY_MAX_IMAGES_PER_PAPER = 6;
    /** 生物配图生成总限时，超时的题目降级为纯文字 */
    private static final long BIOLOGY_IMAGE_TIMEOUT_SECONDS = 90;

    /** 数学题配图并行生图线程池 */
    private final ExecutorService mathImageExecutor = Executors.newFixedThreadPool(3);
    /** 每套数学试卷最多生成的配图数（几何示意图 + 应用题情境图） */
    private static final int MATH_MAX_IMAGES_PER_PAPER = 6;
    /** 数学每个模块最多配图数，保证图片分布在各大题 */
    private static final int MATH_MAX_IMAGES_PER_CATEGORY = 2;
    /** 数学配图生成总限时，超时的题目降级为纯文字（预留出题150秒后仍需在前端240秒内返回） */
    private static final long MATH_IMAGE_TIMEOUT_SECONDS = 60;

    /** 历史题配图并行生图线程池 */
    private final ExecutorService historyImageExecutor = Executors.newFixedThreadPool(4);
    /** 每套历史试卷最多生成的配图数（选择识图 + 看图填空 + 材料情境图） */
    private static final int HISTORY_MAX_IMAGES_PER_PAPER = 8;
    /** 历史配图生成总限时，超时的题目降级为纯文字 */
    private static final long HISTORY_IMAGE_TIMEOUT_SECONDS = 150;

    @PreDestroy
    public void shutdownBiologyImageExecutor() {
        biologyImageExecutor.shutdown();
        mathImageExecutor.shutdown();
        historyImageExecutor.shutdown();
    }

    // 原有3模块模板（非语文科目使用）
    private static final List<SectionConfig> TEMPLATE_7A = List.of(
        new SectionConfig("jiyu", "一、积累题", 1, 10, 3),
        new SectionConfig("reading", "二、阅读题", 2, 11, 5),
        new SectionConfig("recitation", "三、默写题", 3, 3, 5)
    );

    private static final List<SectionConfig> TEMPLATE_7B = List.of(
        new SectionConfig("jiyu", "一、积累题", 1, 10, 3),
        new SectionConfig("reading", "二、阅读题", 2, 11, 5),
        new SectionConfig("recitation", "三、默写题", 3, 3, 5)
    );

    // 语文六模块模板（120分，35题，120分钟）
    private static final List<SectionConfig> TEMPLATE_CHINESE = List.of(
        new SectionConfig("jiyu", "一、积累与运用", 1, 10, 3),
        new SectionConfig("recitation", "二、古诗文默写", 2, 5, 2),
        new SectionConfig("poem_appreciation", "三、古诗词鉴赏", 3, 5, 3),
        new SectionConfig("classical_reading", "四、文言文阅读", 4, 5, 4),
        new SectionConfig("modern_reading", "五、现代文阅读", 5, 5, 4),
        new SectionConfig("classic_literature", "六、名著阅读", 6, 5, 5)
    );

    // 数学四模块模板（120分，26题，120分钟）
    private static final List<SectionConfig> TEMPLATE_MATH = List.of(
        new SectionConfig("math_choice", "一、基础与概念", 1, 10, 3),
        new SectionConfig("math_fill", "二、运算与推理", 2, 8, 3),
        new SectionConfig("math_calc", "三、计算与证明", 3, 6, 6),
        new SectionConfig("math_answer", "四、综合与应用", 4, 2, 15)
    );

    // 历史三模块模板（100分，32题，60分钟）
    private static final List<SectionConfig> TEMPLATE_HISTORY = List.of(
        new SectionConfig("history_choice", "一、选择题", 1, 20, 3),
        new SectionConfig("history_fill", "二、填空题", 2, 10, 2),
        new SectionConfig("history_material", "三、材料分析题", 3, 2, 10)
    );

    // 政治三模块模板（100分，32题，60分钟）
    private static final List<SectionConfig> TEMPLATE_POLITICS = List.of(
        new SectionConfig("politics_choice", "一、选择题", 1, 20, 3),
        new SectionConfig("politics_fill", "二、填空题", 2, 10, 2),
        new SectionConfig("politics_material", "三、材料分析题", 3, 2, 10)
    );

    // 生物三模块模板（100分，32题，60分钟）
    private static final List<SectionConfig> TEMPLATE_BIOLOGY = List.of(
        new SectionConfig("biology_choice", "一、基础与概念", 1, 20, 3),
        new SectionConfig("biology_fill", "二、核心概念填空", 2, 10, 2),
        new SectionConfig("biology_comprehensive", "三、实验与探究", 3, 2, 10)
    );

    // 地理三模块模板（100分，32题，60分钟）
    private static final List<SectionConfig> TEMPLATE_GEOGRAPHY = List.of(
        new SectionConfig("geography_choice", "一、选择题", 1, 20, 3),
        new SectionConfig("geography_fill", "二、填空题", 2, 10, 2),
        new SectionConfig("geography_map", "三、综合分析题", 3, 2, 10)
    );

    record SectionConfig(String category, String name, int order, int questionCount, int assignedScore) {}

    // ========== 数学章节模板 ==========
    // 统一分值方案：选择题10×3 + 填空题8×3 + 计算题6×5 + 解决问题3×12 = 120分
    record MathQuestionSpec(int questionType, int count, int score, String sectionName) {}

    private static final Map<String, List<MathQuestionSpec>> MATH_CHAPTER_TEMPLATES = Map.ofEntries(
        Map.entry("math_rational", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_polynomial", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_equation", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_real_number", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_system_inequality", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_geometry_basic", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_intersect_parallel", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_coordinate", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        )),
        Map.entry("math_statistics", List.of(
            new MathQuestionSpec(1, 10, 3, "一、选择题"),
            new MathQuestionSpec(2, 8, 3, "二、填空题"),
            new MathQuestionSpec(5, 6, 5, "三、计算题"),
            new MathQuestionSpec(3, 3, 12, "四、解决问题")
        ))
    );

    // 章节ID → 中文名称映射（用于按knowledge_point查询PDF题库）
    private static final Map<String, String> CHAPTER_ID_TO_NAME = Map.of(
        "math_rational", "有理数",
        "math_polynomial", "整式的加减",
        "math_equation", "一元一次方程",
        "math_geometry_basic", "几何图形初步",
        "math_intersect_parallel", "相交线与平行线",
        "math_real_number", "实数",
        "math_coordinate", "平面直角坐标系",
        "math_system_inequality", "二元一次方程组与不等式",
        "math_statistics", "数据的收集、整理与描述"
    );

    // 章节ID → paper_id前缀映射（用于从特定PDF抽取，null表示使用knowledge_point通用查询）
    private static final Map<String, String> CHAPTER_ID_TO_PAPER_PATTERN = Map.of(
        "math_geometry_basic", "pdf-math-7a-geometry-bank"
        // 下册章节统一使用knowledge_point查询（数据集中在pdf-math-7b-bank，已按knowledge_point分类）
    );

    // 全部章节改为纯AI出题
    private static final Set<String> AI_ONLY_CHAPTERS = Set.of(
        "math_rational", "math_polynomial", "math_equation",
        "math_real_number", "math_system_inequality",
        "math_geometry_basic", "math_intersect_parallel",
        "math_coordinate", "math_statistics"
    );

    /**
     * 生成随机试卷
     */
    @Transactional
    public RandomPaperDTO generateRandomPaper(Integer userId, String subjectId, String gradeId, String semester) {
        return generateRandomPaper(userId, subjectId, gradeId, semester, null);
    }

    public RandomPaperDTO generateRandomPaper(Integer userId, String subjectId, String gradeId, String semester, String chapter) {
        // 检查并清理未完成的随机试卷考试（随机试卷为临时生成，旧记录可直接清理）
        ExamUserResult ongoing;
        while ((ongoing = examUserResultMapper.selectOngoingByUserId(userId)) != null) {
            if (ongoing.getPaperId() != null && ongoing.getPaperId().startsWith("rand-")) {
                log.info("生成新试卷前自动清理旧未完成随机考试: userId={}, resultId={}, paperId={}",
                        userId, ongoing.getResultId(), ongoing.getPaperId());
                examUserAnswerMapper.delete(
                        new LambdaQueryWrapper<ExamUserAnswer>()
                                .eq(ExamUserAnswer::getResultId, ongoing.getResultId()));
                examUserResultMapper.deleteById(ongoing.getId());
            } else {
                // 非随机试卷（固定考试）不阻止生成新的随机试卷
                log.info("用户有未完成固定考试，但不阻止生成随机试卷: userId={}, resultId={}, paperId={}",
                        userId, ongoing.getResultId(), ongoing.getPaperId());
                // 固定考试记录不清理，直接退出循环避免无限循环
                ongoing = null;
                break;
            }
        }

        // 数学AI试卷练习（无章节参数时）
        if ("math".equals(subjectId) && (chapter == null || chapter.isBlank())) {
            return generateMathPaper(userId, gradeId, semester);
        }

        // 数学章节练习（有章节参数时，保留兼容）
        if ("math".equals(subjectId) && chapter != null && !chapter.isBlank()) {
            return generateMathChapterPaper(userId, gradeId, semester, chapter);
        }

        // 语文科目使用六模块AI生成模板
        if ("chinese".equals(subjectId)) {
            return generateChinesePaper(userId, gradeId, semester);
        }

        // 历史科目使用三模块AI生成模板
        if ("history".equals(subjectId)) {
            return generateHistoryPaper(userId, gradeId, semester);
        }

        // 政治科目使用三模块AI生成模板
        if ("politics".equals(subjectId)) {
            return generatePoliticsPaper(userId, gradeId, semester);
        }

        // 生物科目使用三模块AI生成模板
        if ("biology".equals(subjectId)) {
            return generateBiologyPaper(userId, gradeId, semester);
        }

        // 地理科目使用三模块AI生成模板
        if ("geography".equals(subjectId)) {
            return generateGeographyPaper(userId, gradeId, semester);
        }

        // 其他科目保留原有逻辑
        return generateLegacyPaper(userId, subjectId, gradeId, semester);
    }

    /**
     * 语文六模块试卷生成（AI实时生成 + 古诗随机抽取）
     */
    @Transactional
    public RandomPaperDTO generateChinesePaper(Integer userId, String gradeId, String semester) {
        log.info("开始生成语文六模块试卷: userId={}, gradeId={}, semester={}", userId, gradeId, semester);

        try {
            // 1. 不再搜索网上真实试卷（搜索真题功能已删除）
            String realPaperContext = "";

            // 2. 先选一首诗词给鉴赏模块（需要提前知道，用于prompt）
            List<Poem> targetPoems = poemMapper.selectRandomBySemester(gradeId, semester, 1);
            if (targetPoems.isEmpty()) {
                targetPoems = poemMapper.selectRandomByGrade(gradeId, 1);
            }
            Poem targetPoem = targetPoems.isEmpty() ? null : targetPoems.get(0);

            // 3. 并行生成5个AI模块（积累与运用、古诗词鉴赏、文言文、现代文、名著），传入真实试卷上下文
            final String context = realPaperContext;
            CompletableFuture<List<ExamQuestion>> jiyuFuture = CompletableFuture.supplyAsync(() ->
                aiQuestionGeneratorService.generateJiyu(gradeId, semester, 10, context));

            CompletableFuture<List<ExamQuestion>> poemAppFuture = CompletableFuture.supplyAsync(() -> {
                if (targetPoem == null) {
                    throw new BusinessException(500, "古诗词数据不足，无法生成鉴赏题");
                }
                return aiQuestionGeneratorService.generatePoemAppreciation(targetPoem, 5, context);
            });

            CompletableFuture<List<ExamQuestion>> classicalFuture = CompletableFuture.supplyAsync(() ->
                aiQuestionGeneratorService.generateClassicalReading(gradeId, semester, 5, context));

            CompletableFuture<List<ExamQuestion>> modernFuture = CompletableFuture.supplyAsync(() ->
                aiQuestionGeneratorService.generateModernReading(gradeId, semester, 5, context));

            CompletableFuture<List<ExamQuestion>> literatureFuture = CompletableFuture.supplyAsync(() ->
                aiQuestionGeneratorService.generateClassicLiterature(gradeId, semester, 5, context));

            // 4. 同步生成默写题（不依赖AI）
            List<ExamQuestion> recitationQuestions = recitationGeneratorService.generate(gradeId, semester, 5);

            // 5. 等待所有AI生成完成（120秒超时）
            CompletableFuture.allOf(jiyuFuture, poemAppFuture, classicalFuture, modernFuture, literatureFuture)
                    .get(120, TimeUnit.SECONDS);

            // 5. 收集所有题目
            List<ExamQuestion> allQuestions = new ArrayList<>();
            List<ExamQuestion> jiyuQuestions = jiyuFuture.get();
            List<ExamQuestion> poemAppQuestions = poemAppFuture.get();
            List<ExamQuestion> classicalQuestions = classicalFuture.get();
            List<ExamQuestion> modernQuestions = modernFuture.get();
            List<ExamQuestion> literatureQuestions = literatureFuture.get();

            allQuestions.addAll(jiyuQuestions);
            allQuestions.addAll(recitationQuestions);
            allQuestions.addAll(poemAppQuestions);
            allQuestions.addAll(classicalQuestions);
            allQuestions.addAll(modernQuestions);
            allQuestions.addAll(literatureQuestions);

            // 6. 保存题目到数据库
            saveQuestionsToDatabase(allQuestions);

            // 7. 按模块构建试卷
            return buildChinesePaperDTO(userId, gradeId, semester, allQuestions);

        } catch (Exception e) {
            String msg = extractErrorMessage(e);
            log.error("生成语文试卷失败: {}", msg, e);
            if (e instanceof BusinessException) {
                throw (BusinessException) e;
            }
            throw new BusinessException(500, "试卷生成失败：" + msg);
        }
    }

    private void saveQuestionsToDatabase(List<ExamQuestion> questions) {
        int successCount = 0;
        String lastError = null;
        for (ExamQuestion q : questions) {
            try {
                // questionId非主键（主键为自增id），重复insert会插入重复行膨胀题库；
                // AI题库回填的题已在库中，必须按questionId幂等跳过
                Long exists = examQuestionMapper.selectCount(
                        new LambdaQueryWrapper<ExamQuestion>().eq(ExamQuestion::getQuestionId, q.getQuestionId()));
                if (exists != null && exists > 0) {
                    continue;
                }
                examQuestionMapper.insert(q);
                successCount++;
            } catch (Exception e) {
                lastError = e.getMessage();
                log.error("保存题目失败: questionId={}, error={}", q.getQuestionId(), lastError, e);
            }
        }
        log.info("题目保存结果: 成功 {}/{} 题", successCount, questions.size());
        if (successCount == 0 && !questions.isEmpty()) {
            throw new BusinessException(500,
                "题目保存失败，请检查 exam_questions 表结构是否正确（需要 category 和 is_classified 字段）。真实错误: "
                    + (lastError != null ? lastError : "未知"));
        }
    }

    private RandomPaperDTO buildChinesePaperDTO(Integer userId, String gradeId, String semester,
                                                 List<ExamQuestion> allQuestions) {
        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;

        // 按category分组
        Map<String, List<ExamQuestion>> questionMap = new LinkedHashMap<>();
        for (SectionConfig cfg : TEMPLATE_CHINESE) {
            questionMap.put(cfg.category(), new ArrayList<>());
        }
        for (ExamQuestion q : allQuestions) {
            String cat = q.getCategory();
            if (cat != null && questionMap.containsKey(cat)) {
                questionMap.get(cat).add(q);
            }
        }

        int globalOrder = 1;
        for (SectionConfig cfg : TEMPLATE_CHINESE) {
            List<ExamQuestion> candidates = questionMap.get(cfg.category());
            if (candidates == null || candidates.isEmpty()) {
                continue;
            }

            // 限制数量
            if (candidates.size() > cfg.questionCount()) {
                candidates = candidates.subList(0, cfg.questionCount());
            }

            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            for (ExamQuestion q : candidates) {
                q.setQuestionOrder(globalOrder++);
                // 不修改 PDF 题库原始记录，题目顺序由 sectionsJson 独立维护

                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(cfg.assignedScore())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", cfg.assignedScore());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * cfg.assignedScore();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(cfg.category())
                    .name(cfg.name())
                    .order(cfg.order())
                    .targetScore(cfg.questionCount() * cfg.assignedScore())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", cfg.category());
            sectionData.put("name", cfg.name());
            sectionData.put("order", cfg.order());
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        // 保存随机试卷
        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String title = String.format("七年级语文%s随机试卷（AI生成）", semester);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId("chinese");
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        int insertCount = examRandomPaperMapper.insert(randomPaper);
        log.info("语文试卷已保存: randomPaperId={}, insertCount={}, id={}", randomPaperId, insertCount, randomPaper.getId());

        // 立即验证是否写入成功
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            log.error("试卷保存后查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(500, "试卷保存失败，请检查 exam_random_papers 表是否存在");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(120)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    /**
     * 历史三模块试卷生成（AI实时生成）
     */
    @Transactional
    public RandomPaperDTO generateHistoryPaper(Integer userId, String gradeId, String semester) {
        log.info("开始生成历史AI试卷: userId={}, gradeId={}, semester={}", userId, gradeId, semester);

        try {
            // 并行生成三个模块
            CompletableFuture<List<ExamQuestion>> choiceFuture = CompletableFuture.supplyAsync(() ->
                historyAiQuestionGeneratorService.generateChoiceModule(gradeId, semester, 20, 3));

            CompletableFuture<List<ExamQuestion>> fillFuture = CompletableFuture.supplyAsync(() ->
                historyAiQuestionGeneratorService.generateFillBlankModule(gradeId, semester, 10, 2));

            CompletableFuture<List<ExamQuestion>> materialFuture = CompletableFuture.supplyAsync(() ->
                historyAiQuestionGeneratorService.generateMaterialModule(gradeId, semester, 2, 10));

            // 等待全部完成（120秒超时）
            CompletableFuture.allOf(choiceFuture, fillFuture, materialFuture)
                    .get(120, TimeUnit.SECONDS);

            List<ExamQuestion> choiceQuestions = choiceFuture.get();
            List<ExamQuestion> fillQuestions = fillFuture.get();
            List<ExamQuestion> materialQuestions = materialFuture.get();

            List<ExamQuestion> allQuestions = new ArrayList<>();
            allQuestions.addAll(choiceQuestions);
            allQuestions.addAll(fillQuestions);
            allQuestions.addAll(materialQuestions);

            // AI 标记的识图/情境配图在此阶段并行生成，失败/超时自动降级为纯文字题
            attachHistoryImages(allQuestions);

            saveQuestionsToDatabase(allQuestions);

            log.info("历史AI试卷生成完成: 共{}题", allQuestions.size());
            return buildHistoryPaperDTO(userId, gradeId, semester, allQuestions);

        } catch (Exception e) {
            String msg = extractErrorMessage(e);
            log.error("生成历史AI试卷失败: {}", msg, e);
            if (e instanceof BusinessException) {
                throw (BusinessException) e;
            }
            throw new BusinessException(500, "试卷生成失败：" + msg);
        }
    }

    /**
     * 为 AI 标记 needsImage 的历史题并行生成配图：
     * 每卷最多 HISTORY_MAX_IMAGES_PER_PAPER 张，总限时 HISTORY_IMAGE_TIMEOUT_SECONDS 秒，
     * 单题失败或整体超时不阻断出卷，对应题目自动降级为纯文字。
     */
    private void attachHistoryImages(List<ExamQuestion> allQuestions) {
        List<ExamQuestion> pending = new ArrayList<>();
        for (ExamQuestion q : allQuestions) {
            if (pending.size() >= HISTORY_MAX_IMAGES_PER_PAPER) break;
            if (Boolean.TRUE.equals(q.getNeedsImage())
                    && q.getImagePrompt() != null && !q.getImagePrompt().isBlank()) {
                pending.add(q);
            }
        }
        if (pending.isEmpty()) {
            clearHistoryImageFields(allQuestions);
            return;
        }

        List<CompletableFuture<Void>> futures = new ArrayList<>();
        for (ExamQuestion q : pending) {
            futures.add(CompletableFuture.runAsync(() -> {
                try {
                    String imageUrl = historyExamImageService.getOrGenerate(q.getContent(), q.getImagePrompt());
                    q.setHasImage(1);
                    q.setImageUrls(List.of(imageUrl).toString());
                } catch (Exception e) {
                    log.warn("历史题配图生成失败，降级为纯文字题: questionId={}, error={}",
                            q.getQuestionId(), e.getMessage());
                }
            }, historyImageExecutor));
        }
        log.info("历史试卷配图生成: 提交生图={}张, 上限={}, 限时={}秒",
                pending.size(), HISTORY_MAX_IMAGES_PER_PAPER, HISTORY_IMAGE_TIMEOUT_SECONDS);

        try {
            CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
                    .get(HISTORY_IMAGE_TIMEOUT_SECONDS, TimeUnit.SECONDS);
        } catch (Exception e) {
            log.warn("历史试卷配图生成超时或中断，未完成题目降级为纯文字: {}", e.getMessage());
        } finally {
            clearHistoryImageFields(allQuestions);
        }
    }

    /** 清理瞬态配图字段，避免提示词随实体继续传递 */
    private void clearHistoryImageFields(List<ExamQuestion> allQuestions) {
        for (ExamQuestion q : allQuestions) {
            q.setNeedsImage(null);
            q.setImagePrompt(null);
        }
    }

    private RandomPaperDTO buildHistoryPaperDTO(Integer userId, String gradeId, String semester,
                                                 List<ExamQuestion> allQuestions) {
        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;

        // 按category分组
        Map<String, List<ExamQuestion>> questionMap = new LinkedHashMap<>();
        for (SectionConfig cfg : TEMPLATE_HISTORY) {
            questionMap.put(cfg.category(), new ArrayList<>());
        }
        for (ExamQuestion q : allQuestions) {
            String cat = q.getCategory();
            if (cat != null && questionMap.containsKey(cat)) {
                questionMap.get(cat).add(q);
            }
        }

        int globalOrder = 1;
        for (SectionConfig cfg : TEMPLATE_HISTORY) {
            List<ExamQuestion> candidates = questionMap.get(cfg.category());
            if (candidates == null || candidates.isEmpty()) {
                continue;
            }

            // 限制数量
            if (candidates.size() > cfg.questionCount()) {
                candidates = candidates.subList(0, cfg.questionCount());
            }

            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            for (ExamQuestion q : candidates) {
                q.setQuestionOrder(globalOrder++);

                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(cfg.assignedScore())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", cfg.assignedScore());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * cfg.assignedScore();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(cfg.category())
                    .name(cfg.name())
                    .order(cfg.order())
                    .targetScore(cfg.questionCount() * cfg.assignedScore())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", cfg.category());
            sectionData.put("name", cfg.name());
            sectionData.put("order", cfg.order());
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        // 保存随机试卷
        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String title = String.format("七年级历史%s随机试卷（AI生成）", semester);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId("history");
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        int insertCount = examRandomPaperMapper.insert(randomPaper);
        log.info("历史试卷已保存: randomPaperId={}, insertCount={}, id={}", randomPaperId, insertCount, randomPaper.getId());

        // 立即验证是否写入成功
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            log.error("试卷保存后查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(500, "试卷保存失败，请检查 exam_random_papers 表是否存在");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(60)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    /**
     * 政治三模块试卷生成（AI实时生成）
     */
    @Transactional
    public RandomPaperDTO generatePoliticsPaper(Integer userId, String gradeId, String semester) {
        log.info("开始生成政治AI试卷: userId={}, gradeId={}, semester={}", userId, gradeId, semester);

        try {
            // 并行生成三个模块
            CompletableFuture<List<ExamQuestion>> choiceFuture = CompletableFuture.supplyAsync(() ->
                politicsAiQuestionGeneratorService.generateChoiceModule(gradeId, semester, 20, 3));

            CompletableFuture<List<ExamQuestion>> fillFuture = CompletableFuture.supplyAsync(() ->
                politicsAiQuestionGeneratorService.generateFillBlankModule(gradeId, semester, 10, 2));

            CompletableFuture<List<ExamQuestion>> materialFuture = CompletableFuture.supplyAsync(() ->
                politicsAiQuestionGeneratorService.generateMaterialModule(gradeId, semester, 2, 10));

            // 等待全部完成（180秒超时：模块LLM生成与生图并行，单模块生图另有90秒预算）
            CompletableFuture.allOf(choiceFuture, fillFuture, materialFuture)
                    .get(180, TimeUnit.SECONDS);

            List<ExamQuestion> choiceQuestions = choiceFuture.get();
            List<ExamQuestion> fillQuestions = fillFuture.get();
            List<ExamQuestion> materialQuestions = materialFuture.get();

            List<ExamQuestion> allQuestions = new ArrayList<>();
            allQuestions.addAll(choiceQuestions);
            allQuestions.addAll(fillQuestions);
            allQuestions.addAll(materialQuestions);

            saveQuestionsToDatabase(allQuestions);

            log.info("政治AI试卷生成完成: 共{}题", allQuestions.size());
            return buildPoliticsPaperDTO(userId, gradeId, semester, allQuestions);

        } catch (Exception e) {
            String msg = extractErrorMessage(e);
            log.error("生成政治AI试卷失败: {}", msg, e);
            if (e instanceof BusinessException) {
                throw (BusinessException) e;
            }
            throw new BusinessException(500, "试卷生成失败：" + msg);
        }
    }

    private RandomPaperDTO buildPoliticsPaperDTO(Integer userId, String gradeId, String semester,
                                                  List<ExamQuestion> allQuestions) {
        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;

        // 按category分组
        Map<String, List<ExamQuestion>> questionMap = new LinkedHashMap<>();
        for (SectionConfig cfg : TEMPLATE_POLITICS) {
            questionMap.put(cfg.category(), new ArrayList<>());
        }
        for (ExamQuestion q : allQuestions) {
            String cat = q.getCategory();
            if (cat != null && questionMap.containsKey(cat)) {
                questionMap.get(cat).add(q);
            }
        }

        int globalOrder = 1;
        for (SectionConfig cfg : TEMPLATE_POLITICS) {
            List<ExamQuestion> candidates = questionMap.get(cfg.category());
            if (candidates == null || candidates.isEmpty()) {
                continue;
            }

            // 限制数量
            if (candidates.size() > cfg.questionCount()) {
                candidates = candidates.subList(0, cfg.questionCount());
            }

            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            for (ExamQuestion q : candidates) {
                q.setQuestionOrder(globalOrder++);

                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(cfg.assignedScore())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", cfg.assignedScore());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * cfg.assignedScore();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(cfg.category())
                    .name(cfg.name())
                    .order(cfg.order())
                    .targetScore(cfg.questionCount() * cfg.assignedScore())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", cfg.category());
            sectionData.put("name", cfg.name());
            sectionData.put("order", cfg.order());
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        // 保存随机试卷
        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String title = String.format("七年级政治%s随机试卷（AI生成）", semester);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId("politics");
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        int insertCount = examRandomPaperMapper.insert(randomPaper);
        log.info("政治试卷已保存: randomPaperId={}, insertCount={}, id={}", randomPaperId, insertCount, randomPaper.getId());

        // 立即验证是否写入成功
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            log.error("试卷保存后查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(500, "试卷保存失败，请检查 exam_random_papers 表是否存在");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(60)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    /**
     * 生物三模块试卷生成（AI实时生成）
     */
    @Transactional
    public RandomPaperDTO generateBiologyPaper(Integer userId, String gradeId, String semester) {
        log.info("开始生成生物AI试卷: userId={}, gradeId={}, semester={}", userId, gradeId, semester);

        try {
            // 并行生成三个模块
            CompletableFuture<List<ExamQuestion>> choiceFuture = CompletableFuture.supplyAsync(() ->
                biologyAiQuestionGeneratorService.generateChoiceModule(gradeId, semester, 20, 3));

            CompletableFuture<List<ExamQuestion>> fillFuture = CompletableFuture.supplyAsync(() ->
                biologyAiQuestionGeneratorService.generateFillBlankModule(gradeId, semester, 10, 2));

            CompletableFuture<List<ExamQuestion>> comprehensiveFuture = CompletableFuture.supplyAsync(() ->
                biologyAiQuestionGeneratorService.generateComprehensiveModule(gradeId, semester, 2, 10));

            // 等待全部完成（120秒超时）
            CompletableFuture.allOf(choiceFuture, fillFuture, comprehensiveFuture)
                    .get(120, TimeUnit.SECONDS);

            List<ExamQuestion> choiceQuestions = choiceFuture.get();
            List<ExamQuestion> fillQuestions = fillFuture.get();
            List<ExamQuestion> comprehensiveQuestions = comprehensiveFuture.get();

            List<ExamQuestion> allQuestions = new ArrayList<>();
            allQuestions.addAll(choiceQuestions);
            allQuestions.addAll(fillQuestions);
            allQuestions.addAll(comprehensiveQuestions);

            // AI 标记的情境配图在此阶段并行生成，失败/超时自动降级为纯文字题
            attachBiologyImages(allQuestions);

            saveQuestionsToDatabase(allQuestions);

            log.info("生物AI试卷生成完成: 共{}题", allQuestions.size());
            return buildBiologyPaperDTO(userId, gradeId, semester, allQuestions);

        } catch (Exception e) {
            String msg = extractErrorMessage(e);
            log.error("生成生物AI试卷失败: {}", msg, e);
            if (e instanceof BusinessException) {
                throw (BusinessException) e;
            }
            throw new BusinessException(500, "试卷生成失败：" + msg);
        }
    }

    /**
     * 为 AI 标记 needsImage 的生物题并行生成情境配图：
     * 每卷最多 BIOLOGY_MAX_IMAGES_PER_PAPER 张，总限时 BIOLOGY_IMAGE_TIMEOUT_SECONDS 秒，
     * 单题失败或整体超时不阻断出卷，对应题目自动降级为纯文字。
     */
    private void attachBiologyImages(List<ExamQuestion> allQuestions) {
        List<ExamQuestion> pending = new ArrayList<>();
        for (ExamQuestion q : allQuestions) {
            if (pending.size() >= BIOLOGY_MAX_IMAGES_PER_PAPER) break;
            if (Boolean.TRUE.equals(q.getNeedsImage())
                    && q.getImagePrompt() != null && !q.getImagePrompt().isBlank()) {
                pending.add(q);
            }
        }
        if (pending.isEmpty()) {
            clearBiologyImageFields(allQuestions);
            return;
        }

        List<CompletableFuture<Void>> futures = new ArrayList<>();
        for (ExamQuestion q : pending) {
            futures.add(CompletableFuture.runAsync(() -> {
                try {
                    String imageUrl = biologyQuizImageService.getOrGenerate(q.getContent(), q.getImagePrompt());
                    q.setHasImage(1);
                    q.setImageUrls(objectMapper.writeValueAsString(List.of(imageUrl)));
                } catch (Exception e) {
                    log.warn("生物题配图生成失败，降级为纯文字题: questionId={}, error={}",
                            q.getQuestionId(), e.getMessage());
                }
            }, biologyImageExecutor));
        }
        log.info("生物试卷配图生成: 提交生图={}张, 上限={}, 限时={}秒",
                pending.size(), BIOLOGY_MAX_IMAGES_PER_PAPER, BIOLOGY_IMAGE_TIMEOUT_SECONDS);

        try {
            CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
                    .get(BIOLOGY_IMAGE_TIMEOUT_SECONDS, TimeUnit.SECONDS);
        } catch (Exception e) {
            log.warn("生物试卷配图生成超时或中断，未完成题目降级为纯文字: {}", e.getMessage());
        } finally {
            clearBiologyImageFields(allQuestions);
        }
    }

    /** 清理瞬态配图字段，避免提示词随实体继续传递 */
    private void clearBiologyImageFields(List<ExamQuestion> allQuestions) {
        for (ExamQuestion q : allQuestions) {
            q.setNeedsImage(null);
            q.setImagePrompt(null);
        }
    }

    private RandomPaperDTO buildBiologyPaperDTO(Integer userId, String gradeId, String semester,
                                                 List<ExamQuestion> allQuestions) {
        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;

        // 按category分组
        Map<String, List<ExamQuestion>> questionMap = new LinkedHashMap<>();
        for (SectionConfig cfg : TEMPLATE_BIOLOGY) {
            questionMap.put(cfg.category(), new ArrayList<>());
        }
        for (ExamQuestion q : allQuestions) {
            String cat = q.getCategory();
            if (cat != null && questionMap.containsKey(cat)) {
                questionMap.get(cat).add(q);
            }
        }

        int globalOrder = 1;
        for (SectionConfig cfg : TEMPLATE_BIOLOGY) {
            List<ExamQuestion> candidates = questionMap.get(cfg.category());
            if (candidates == null || candidates.isEmpty()) {
                continue;
            }

            // 限制数量
            if (candidates.size() > cfg.questionCount()) {
                candidates = candidates.subList(0, cfg.questionCount());
            }

            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            for (ExamQuestion q : candidates) {
                q.setQuestionOrder(globalOrder++);

                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(cfg.assignedScore())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", cfg.assignedScore());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * cfg.assignedScore();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(cfg.category())
                    .name(cfg.name())
                    .order(cfg.order())
                    .targetScore(cfg.questionCount() * cfg.assignedScore())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", cfg.category());
            sectionData.put("name", cfg.name());
            sectionData.put("order", cfg.order());
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        // 保存随机试卷
        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String title = String.format("七年级生物%s随机试卷（AI生成）", semester);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId("biology");
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        int insertCount = examRandomPaperMapper.insert(randomPaper);
        log.info("生物试卷已保存: randomPaperId={}, insertCount={}, id={}", randomPaperId, insertCount, randomPaper.getId());

        // 立即验证是否写入成功
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            log.error("试卷保存后查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(500, "试卷保存失败，请检查 exam_random_papers 表是否存在");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(60)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    /**
     * 地理三模块试卷生成（AI实时生成）
     * 注意：使用串行生成而非并行，避免并发调用DeepSeek API导致JSON返回不完整的问题
     */
    @Transactional
    public RandomPaperDTO generateGeographyPaper(Integer userId, String gradeId, String semester) {
        log.info("开始生成地理AI试卷: userId={}, gradeId={}, semester={}", userId, gradeId, semester);

        try {
            // 串行生成三个模块（避免并发API调用导致返回JSON不完整）
            List<ExamQuestion> choiceQuestions = geographyAiQuestionGeneratorService
                    .generateChoiceModule(gradeId, semester, 20, 3);
            log.info("地理选择题模块生成完成: {}题", choiceQuestions.size());

            List<ExamQuestion> fillQuestions = geographyAiQuestionGeneratorService
                    .generateFillBlankModule(gradeId, semester, 10, 2);
            log.info("地理填空题模块生成完成: {}题", fillQuestions.size());

            List<ExamQuestion> mapQuestions = geographyAiQuestionGeneratorService
                    .generateMapAnalysisModule(gradeId, semester, 2, 10);
            log.info("地理综合分析题模块生成完成: {}题", mapQuestions.size());

            List<ExamQuestion> allQuestions = new ArrayList<>();
            allQuestions.addAll(choiceQuestions);
            allQuestions.addAll(fillQuestions);
            allQuestions.addAll(mapQuestions);

            // 出卷时同步并行生成配图（失败自动降级为纯文字），随题目一起落库
            geographyAiQuestionGeneratorService.attachImages(allQuestions);

            saveQuestionsToDatabase(allQuestions);

            log.info("地理AI试卷生成完成: 共{}题", allQuestions.size());
            return buildGeographyPaperDTO(userId, gradeId, semester, allQuestions);

        } catch (Exception e) {
            String msg = extractErrorMessage(e);
            log.error("生成地理AI试卷失败: {}", msg, e);
            if (e instanceof BusinessException) {
                throw (BusinessException) e;
            }
            throw new BusinessException(500, "试卷生成失败：" + msg);
        }
    }

    private RandomPaperDTO buildGeographyPaperDTO(Integer userId, String gradeId, String semester,
                                                 List<ExamQuestion> allQuestions) {
        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;

        // 按category分组
        Map<String, List<ExamQuestion>> questionMap = new LinkedHashMap<>();
        for (SectionConfig cfg : TEMPLATE_GEOGRAPHY) {
            questionMap.put(cfg.category(), new ArrayList<>());
        }
        for (ExamQuestion q : allQuestions) {
            String cat = q.getCategory();
            if (cat != null && questionMap.containsKey(cat)) {
                questionMap.get(cat).add(q);
            }
        }

        int globalOrder = 1;
        for (SectionConfig cfg : TEMPLATE_GEOGRAPHY) {
            List<ExamQuestion> candidates = questionMap.get(cfg.category());
            if (candidates == null || candidates.isEmpty()) {
                continue;
            }

            // 限制数量
            if (candidates.size() > cfg.questionCount()) {
                candidates = candidates.subList(0, cfg.questionCount());
            }

            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            for (ExamQuestion q : candidates) {
                q.setQuestionOrder(globalOrder++);

                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(cfg.assignedScore())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", cfg.assignedScore());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * cfg.assignedScore();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(cfg.category())
                    .name(cfg.name())
                    .order(cfg.order())
                    .targetScore(cfg.questionCount() * cfg.assignedScore())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", cfg.category());
            sectionData.put("name", cfg.name());
            sectionData.put("order", cfg.order());
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        // 保存随机试卷
        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String title = String.format("七年级地理%s随机试卷（AI生成）", semester);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId("geography");
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        int insertCount = examRandomPaperMapper.insert(randomPaper);
        log.info("地理试卷已保存: randomPaperId={}, insertCount={}, id={}", randomPaperId, insertCount, randomPaper.getId());

        // 立即验证是否写入成功
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            log.error("试卷保存后查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(500, "试卷保存失败，请检查 exam_random_papers 表是否存在");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(60)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    /**
     * 数学四模块试卷生成（AI 试卷练习入口）：纯AI实时生成，不使用PDF题库
     */
    @Transactional
    public RandomPaperDTO generateMathPaper(Integer userId, String gradeId, String semester) {
        log.info("开始生成数学AI试卷: userId={}, gradeId={}, semester={}", userId, gradeId, semester);

        try {
            // AI直接根据知识范围出题，不联网搜索真实试卷
            final String context = "";

            // 并行AI生成四个模块
            CompletableFuture<List<ExamQuestion>> choiceFuture = CompletableFuture.supplyAsync(() ->
                mathAiQuestionGeneratorService.generateChoiceModule(gradeId, semester, 10, 3, context));

            CompletableFuture<List<ExamQuestion>> fillFuture = CompletableFuture.supplyAsync(() ->
                mathAiQuestionGeneratorService.generateFillBlankModule(gradeId, semester, 8, 3, context));

            CompletableFuture<List<ExamQuestion>> calcFuture = CompletableFuture.supplyAsync(() ->
                mathAiQuestionGeneratorService.generateCalculationModule(gradeId, semester, 6, 5, context));

            CompletableFuture<List<ExamQuestion>> answerFuture = CompletableFuture.supplyAsync(() ->
                mathAiQuestionGeneratorService.generateComprehensiveModule(gradeId, semester, 3, 12, context));

            // 等待全部完成（180秒超时：单次AI调用HTTP超时120秒，需容纳一次慢失败+一次成功重试；
            // 超时或单模块失败时下方collectModuleQuestions会用AI题库回填兜底，不再直接报废整卷）
            try {
                CompletableFuture.allOf(choiceFuture, fillFuture, calcFuture, answerFuture)
                        .get(180, TimeUnit.SECONDS);
            } catch (Exception e) {
                log.warn("数学试卷部分模块未按时完成: {}", e.getMessage());
            }

            List<ExamQuestion> aiChoice = collectModuleQuestions(choiceFuture, "math_choice", 1, 10, 3);
            List<ExamQuestion> aiFill = collectModuleQuestions(fillFuture, "math_fill", 2, 8, 3);
            List<ExamQuestion> aiCalc = collectModuleQuestions(calcFuture, "math_calc", 5, 6, 5);
            List<ExamQuestion> aiAnswer = collectModuleQuestions(answerFuture, "math_answer", 3, 3, 12);

            List<ExamQuestion> allQuestions = new ArrayList<>();
            allQuestions.addAll(aiChoice);
            allQuestions.addAll(aiFill);
            allQuestions.addAll(aiCalc);
            allQuestions.addAll(aiAnswer);

            if (allQuestions.isEmpty()) {
                throw new BusinessException(500, "试卷生成失败：AI服务暂时不可用，请稍后重试");
            }

            // AI 标记的几何示意图/应用题情境图在此阶段并行生成，失败/超时自动降级为纯文字题
            attachMathPaperImages(allQuestions);

            saveQuestionsToDatabase(allQuestions);

            log.info("数学AI试卷生成完成: 共{}题", allQuestions.size());
            return buildMathPaperDTO(userId, gradeId, semester, allQuestions);

        } catch (Exception e) {
            String msg = extractErrorMessage(e);
            log.error("生成数学AI试卷失败: {}", msg, e);
            if (e instanceof BusinessException) {
                throw (BusinessException) e;
            }
            throw new BusinessException(500, "试卷生成失败：" + msg);
        }
    }

    /**
     * 收集单个模块的生成结果：模块按时完成则直接使用；
     * 未完成或失败时从AI题库按分类+题型回填，尽最大努力保证组卷成功（少出题也好过整卷失败）。
     */
    private List<ExamQuestion> collectModuleQuestions(CompletableFuture<List<ExamQuestion>> future,
                                                      String category, int questionType, int count, int score) {
        if (!future.isDone()) {
            future.cancel(true);
        }
        try {
            List<ExamQuestion> questions = future.getNow(null);
            if (questions != null && !questions.isEmpty()) {
                return questions;
            }
        } catch (Exception e) {
            log.warn("数学模块[{}]生成失败: {}", category, e.getMessage());
        }
        log.warn("数学模块[{}]未完成或无产出，从AI题库回填{}题", category, count);
        return mathAiQuestionGeneratorService.backfillFromBank(category, questionType, count, score, List.of());
    }

    /**
     * 为 AI 标记 needsImage 的数学题并行生成配图（几何示意图 / 应用题情境图）：
     * 每卷最多 MATH_MAX_IMAGES_PER_PAPER 张、每个模块最多 MATH_MAX_IMAGES_PER_CATEGORY 张，
     * 总限时 MATH_IMAGE_TIMEOUT_SECONDS 秒；单题失败或整体超时不阻断出卷，对应题目降级为纯文字。
     */
    private void attachMathPaperImages(List<ExamQuestion> allQuestions) {
        int modelMarkedCount = 0;
        Map<String, Integer> categoryCount = new HashMap<>();
        List<CompletableFuture<Void>> futures = new ArrayList<>();
        for (ExamQuestion q : allQuestions) {
            boolean marked = Boolean.TRUE.equals(q.getNeedsImage())
                    && q.getImagePrompt() != null && !q.getImagePrompt().isBlank();
            if (marked) modelMarkedCount++;
            String categoryKey = q.getCategory() == null ? "" : q.getCategory();
            int used = categoryCount.getOrDefault(categoryKey, 0);
            boolean budgetLeft = futures.size() < MATH_MAX_IMAGES_PER_PAPER
                    && used < MATH_MAX_IMAGES_PER_CATEGORY;
            if (!marked || !budgetLeft) {
                clearMathImageFields(q);
                continue;
            }
            categoryCount.put(categoryKey, used + 1);
            futures.add(CompletableFuture.runAsync(() -> {
                try {
                    String imageUrl = examQuestionImageService.getOrGenerate(
                            q.getQuestionId(), q.getContent(), q.getImagePrompt(), q.getImageType());
                    // 必须是合法JSON数组，List.toString()不带引号会导致前端解析失败
                    q.setImageUrls(objectMapper.writeValueAsString(List.of(imageUrl)));
                    q.setHasImage(1);
                } catch (Exception e) {
                    log.warn("数学题配图生成失败，降级为纯文字题: questionId={}, error={}",
                            q.getQuestionId(), e.getMessage());
                }
            }, mathImageExecutor));
        }
        log.info("数学AI试卷配图处理: 模型标记={}题, 提交生图={}张, 每卷上限={}, 限时={}秒",
                modelMarkedCount, futures.size(), MATH_MAX_IMAGES_PER_PAPER, MATH_IMAGE_TIMEOUT_SECONDS);

        try {
            if (!futures.isEmpty()) {
                CompletableFuture.allOf(futures.toArray(new CompletableFuture[0]))
                        .get(MATH_IMAGE_TIMEOUT_SECONDS, TimeUnit.SECONDS);
            }
        } catch (Exception e) {
            log.warn("数学AI试卷配图生成超时或中断，未完成题目降级为纯文字: {}", e.getMessage());
        } finally {
            for (ExamQuestion q : allQuestions) {
                clearMathImageFields(q);
            }
        }
    }

    /** 清理瞬态配图字段，避免提示词随实体继续传递 */
    private void clearMathImageFields(ExamQuestion q) {
        q.setNeedsImage(null);
        q.setImagePrompt(null);
        q.setImageType(null);
    }

    /**
     * 从PDF题库按题型抽取题目
     */
    private List<ExamQuestion> fetchPdfQuestions(String gradeId, String semester,
                                                  int questionType, int need, String category) {
        String paperPattern = determinePaperPattern(gradeId, semester, questionType);
        if (paperPattern == null) {
            return List.of();
        }

        List<ExamQuestion> result = examQuestionMapper.selectRandomByPaperPatternAndType(
                paperPattern, questionType, need);

        // PDF题库中计算题(question_type=5)不足时，从解答题(question_type=3)补充
        if (result.size() < need && questionType == 5) {
            int stillNeed = need - result.size();
            List<ExamQuestion> fallback = examQuestionMapper.selectRandomByPaperPatternAndType(
                    paperPattern, 3, stillNeed);
            Set<String> existingIds = result.stream()
                    .map(ExamQuestion::getQuestionId)
                    .collect(java.util.stream.Collectors.toSet());
            for (ExamQuestion q : fallback) {
                if (!existingIds.contains(q.getQuestionId())) {
                    q.setQuestionType(5); // 临时改为计算题类型
                    result.add(q);
                }
            }
        }

        // 设置分类
        for (ExamQuestion q : result) {
            q.setCategory(category);
        }
        return result;
    }

    /**
     * 用PDF题库带图题替换AI生成的画图题（AI几何图形渲染质量不佳）
     */
    private List<ExamQuestion> replaceAiImageQuestions(List<ExamQuestion> aiQuestions,
                                                        String paperPattern, int questionType,
                                                        String category) {
        if (paperPattern == null || aiQuestions == null || aiQuestions.isEmpty()) {
            return aiQuestions != null ? aiQuestions : List.of();
        }

        // 找出AI生成的带图题目（figure != null）
        List<ExamQuestion> aiImageQuestions = aiQuestions.stream()
                .filter(q -> q.getFigure() != null && !q.getFigure().isEmpty())
                .toList();

        if (aiImageQuestions.isEmpty()) {
            return aiQuestions;
        }

        int need = aiImageQuestions.size();

        // 从PDF题库抽取带图题目
        List<ExamQuestion> pdfImageQuestions = examQuestionMapper.selectRandomByPaperPatternAndTypeAndHasImage(
                paperPattern, questionType, 1, need);

        // 计算题(qType=5)带图不足时，从解答题(qType=3)带图补充
        if (questionType == 5 && pdfImageQuestions.size() < need) {
            int fallbackNeed = need - pdfImageQuestions.size();
            List<ExamQuestion> fallback = examQuestionMapper.selectRandomByPaperPatternAndTypeAndHasImage(
                    paperPattern, 3, 1, fallbackNeed);
            for (ExamQuestion q : fallback) {
                q.setQuestionType(5);
            }
            pdfImageQuestions.addAll(fallback);
        }

        if (pdfImageQuestions.isEmpty()) {
            log.warn("[{}] PDF题库无带图题目，保留AI画图题{}题", category, need);
            return aiQuestions;
        }

        // 用PDF带图题目一对一替换AI画图题
        List<ExamQuestion> result = new ArrayList<>();
        int pdfIndex = 0;
        for (ExamQuestion q : aiQuestions) {
            boolean isImageQuestion = q.getFigure() != null && !q.getFigure().isEmpty();
            if (isImageQuestion && pdfIndex < pdfImageQuestions.size()) {
                ExamQuestion pdfQ = pdfImageQuestions.get(pdfIndex++);
                pdfQ.setCategory(category);
                result.add(pdfQ);
            } else {
                result.add(q);
            }
        }

        log.info("[{}] AI画图题替换: AI画图{}题, PDF替换{}题, 保留AI{}题",
                category, need, pdfIndex, aiQuestions.size() - pdfIndex);
        return result;
    }

    /**
     * 根据年级学期确定PDF paper_id 模式
     */
    private String determinePaperPattern(String gradeId, String semester, int questionType) {
        if ("7".equals(gradeId)) {
            if ("下册".equals(semester)) {
                // 七年级下册：全部用PDF
                return "pdf-math-7b-bank";
            }
            if ("上册".equals(semester)) {
                // 七年级上册：仅几何图形初步用PDF
                // 对于几何相关题型(1,2,3)使用几何PDF，计算题(5)也用
                return "pdf-math-7a-geometry-bank";
            }
        }
        return null;
    }

    private RandomPaperDTO buildMathPaperDTO(Integer userId, String gradeId, String semester,
                                              List<ExamQuestion> allQuestions) {
        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;

        // 按category分组
        Map<String, List<ExamQuestion>> questionMap = new LinkedHashMap<>();
        for (SectionConfig cfg : TEMPLATE_MATH) {
            questionMap.put(cfg.category(), new ArrayList<>());
        }
        for (ExamQuestion q : allQuestions) {
            String cat = q.getCategory();
            if (cat != null && questionMap.containsKey(cat)) {
                questionMap.get(cat).add(q);
            }
        }

        int globalOrder = 1;
        for (SectionConfig cfg : TEMPLATE_MATH) {
            List<ExamQuestion> candidates = questionMap.get(cfg.category());
            if (candidates == null || candidates.isEmpty()) {
                continue;
            }

            // 限制数量
            if (candidates.size() > cfg.questionCount()) {
                candidates = candidates.subList(0, cfg.questionCount());
            }
            if (candidates == null || candidates.isEmpty()) {
                continue;
            }

            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            for (ExamQuestion q : candidates) {
                q.setQuestionOrder(globalOrder++);
                // 不修改 PDF 题库原始记录，题目顺序由 sectionsJson 独立维护

                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(cfg.assignedScore())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", cfg.assignedScore());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * cfg.assignedScore();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(cfg.category())
                    .name(cfg.name())
                    .order(cfg.order())
                    .targetScore(cfg.questionCount() * cfg.assignedScore())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", cfg.category());
            sectionData.put("name", cfg.name());
            sectionData.put("order", cfg.order());
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        // 保存随机试卷
        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String title = String.format("七年级数学%s随机试卷（AI生成）", semester);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId("math");
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        int insertCount = examRandomPaperMapper.insert(randomPaper);
        log.info("数学试卷已保存: randomPaperId={}, insertCount={}, id={}", randomPaperId, insertCount, randomPaper.getId());

        // 立即验证是否写入成功
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            log.error("试卷保存后查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(500, "试卷保存失败，请检查 exam_random_papers 表是否存在");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(120)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    /**
     * 原有随机试卷生成逻辑（非语文科目）
     */
    @Transactional
    public RandomPaperDTO generateLegacyPaper(Integer userId, String subjectId, String gradeId, String semester) {
        List<SectionConfig> template = getLegacyTemplate(gradeId, semester);
        if (template == null) {
            throw new BusinessException(404, "该年级学期暂无组卷模板");
        }

        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;

        for (SectionConfig cfg : template) {
            List<ExamQuestion> candidates = fetchCandidates(cfg.category(), subjectId, gradeId, semester);

            if (candidates.size() < cfg.questionCount()) {
                int actualCount = Math.min(candidates.size(), cfg.questionCount());
                if (actualCount == 0) {
                    continue;
                }
                candidates = candidates.subList(0, actualCount);
            } else {
                Collections.shuffle(candidates);
                candidates = candidates.subList(0, cfg.questionCount());
            }

            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            for (ExamQuestion q : candidates) {
                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(cfg.assignedScore())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", cfg.assignedScore());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * cfg.assignedScore();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(cfg.category())
                    .name(cfg.name())
                    .order(cfg.order())
                    .targetScore(cfg.questionCount() * cfg.assignedScore())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", cfg.category());
            sectionData.put("name", cfg.name());
            sectionData.put("order", cfg.order());
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String title = String.format("%s年级%s随机试卷", gradeId, semester);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId(subjectId);
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        int insertCount = examRandomPaperMapper.insert(randomPaper);
        log.info("试卷已保存: randomPaperId={}, insertCount={}, id={}", randomPaperId, insertCount, randomPaper.getId());

        // 立即验证是否写入成功
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            log.error("试卷保存后查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(500, "试卷保存失败，请检查 exam_random_papers 表是否存在");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(120)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    /**
     * 获取随机试卷详情
     */
    public RandomPaperDTO getRandomPaperDetail(String randomPaperId) {
        ExamRandomPaper paper = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (paper == null) {
            log.warn("获取随机试卷详情时试卷不存在: randomPaperId={}", randomPaperId);
            throw new BusinessException(404, "试卷不存在或已过期");
        }
        if (paper.getExpiresAt() != null && paper.getExpiresAt().isBefore(LocalDateTime.now())) {
            throw new BusinessException(404, "试卷已过期");
        }

        List<Map<String, Object>> sectionDataList;
        try {
            sectionDataList = objectMapper.readValue(paper.getSectionsJson(), List.class);
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "试卷数据解析失败");
        }

        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        for (Map<String, Object> sectionData : sectionDataList) {
            List<Map<String, Object>> questionDataList = (List<Map<String, Object>>) sectionData.get("questions");
            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();

            for (Map<String, Object> qData : questionDataList) {
                String questionId = (String) qData.get("questionId");
                ExamQuestion q = examQuestionMapper.selectOne(
                        new LambdaQueryWrapper<ExamQuestion>()
                                .eq(ExamQuestion::getQuestionId, questionId));
                if (q != null) {
                    questionDTOs.add(RandomPaperDTO.QuestionDTO.builder()
                            .questionId(q.getQuestionId())
                            .content(q.getContent())
                            .questionType(q.getQuestionType())
                            .originalScore(q.getScore())
                            .assignedScore((Integer) qData.get("assignedScore"))
                            .options(q.getOptionsList())
                            .previousLine(q.getPreviousLine())
                            .build());
                }
            }

            sections.add(RandomPaperDTO.SectionDTO.builder()
                    .category((String) sectionData.get("category"))
                    .name((String) sectionData.get("name"))
                    .order((Integer) sectionData.get("order"))
                    .actualScore((Integer) sectionData.get("score"))
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build());
        }

        return RandomPaperDTO.builder()
                .randomPaperId(paper.getRandomPaperId())
                .title(paper.getTitle())
                .totalQuestions(paper.getTotalQuestions())
                .totalScore(paper.getTotalScore())
                .timeLimit(120)
                .sections(sections)
                .createdAt(paper.getCreatedAt())
                .expiresAt(paper.getExpiresAt())
                .build();
    }

    /**
     * 开始随机试卷考试
     */
    @Transactional
    public ExamUserResult startRandomExam(Integer userId, String randomPaperId) {
        ExamRandomPaper paper = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (paper == null) {
            log.warn("开始随机考试时试卷不存在: randomPaperId={}", randomPaperId);
            throw new BusinessException(404, "试卷不存在或已过期");
        }
        if (paper.getExpiresAt() != null && paper.getExpiresAt().isBefore(LocalDateTime.now())) {
            throw new BusinessException(404, "试卷已过期");
        }

        ExamUserResult result = new ExamUserResult();
        result.setResultId(UUID.randomUUID().toString());
        result.setUserId(userId);
        result.setPaperId(randomPaperId);
        result.setTotalScore(paper.getTotalScore());
        result.setTotalQuestions(paper.getTotalQuestions());
        result.setStatus(0);
        result.setStartedAt(LocalDateTime.now());
        examUserResultMapper.insert(result);
        return result;
    }

    /**
     * 获取分类统计
     */
    public List<CategoryStatDTO> getCategoryStats(String subjectId, String gradeId, String semester) {
        List<Map<String, Object>> raw = examQuestionMapper.selectCategoryStats(subjectId, gradeId, semester);

        Map<String, String> nameMap = new LinkedHashMap<>();
        nameMap.put("jiyu", "积累与运用");
        nameMap.put("reading", "阅读题");
        nameMap.put("recitation", "古诗文默写");
        nameMap.put("poem_appreciation", "古诗词鉴赏");
        nameMap.put("classical_reading", "文言文阅读");
        nameMap.put("modern_reading", "现代文阅读");
        nameMap.put("classic_literature", "名著阅读");
        nameMap.put("math_choice", "基础与概念");
        nameMap.put("math_fill", "运算与推理");
        nameMap.put("math_calc", "计算与证明");
        nameMap.put("math_answer", "综合与应用");
        nameMap.put("history_choice", "选择题");
        nameMap.put("history_fill", "填空题");
        nameMap.put("history_material", "材料分析题");
        nameMap.put("politics_choice", "选择题");
        nameMap.put("politics_fill", "填空题");
        nameMap.put("politics_material", "材料分析题");
        nameMap.put("biology_choice", "基础与概念");
        nameMap.put("biology_fill", "核心概念填空");
        nameMap.put("biology_comprehensive", "实验与探究");
        nameMap.put("geography_choice", "选择题");
        nameMap.put("geography_fill", "填空题");
        nameMap.put("geography_map", "综合分析题");

        List<CategoryStatDTO> result = new ArrayList<>();
        for (Map<String, Object> row : raw) {
            String cat = (String) row.get("category");
            if (cat == null) continue;
            Long cnt = ((Number) row.get("cnt")).longValue();
            Long totalScore = ((Number) row.get("total_score")).longValue();
            result.add(CategoryStatDTO.builder()
                    .category(cat)
                    .name(nameMap.getOrDefault(cat, cat))
                    .questionCount(cnt.intValue())
                    .totalScore(totalScore.intValue())
                    .avgScore(cnt > 0 ? (int) Math.round(totalScore.doubleValue() / cnt) : 0)
                    .build());
        }
        return result;
    }

    // ========== 数学章节组卷 ==========

    @Transactional
    public RandomPaperDTO generateMathChapterPaper(Integer userId, String gradeId, String semester, String chapter) {
        log.info("开始生成数学章节试卷: userId={}, gradeId={}, semester={}, chapter={}", userId, gradeId, semester, chapter);

        List<MathQuestionSpec> template = MATH_CHAPTER_TEMPLATES.get(chapter);
        if (template == null) {
            throw new BusinessException(400, "未知数学章节: " + chapter);
        }

        boolean isAiOnly = AI_ONLY_CHAPTERS.contains(chapter);
        String knowledgePoint = CHAPTER_ID_TO_NAME.get(chapter);
        String paperPattern = CHAPTER_ID_TO_PAPER_PATTERN.get(chapter);

        log.info("[{}] 组卷模式: {}, 章节中文名: {}, paper模式: {}",
                chapter, isAiOnly ? "纯AI" : "PDF优先", knowledgePoint, paperPattern);

        try {
            List<ExamQuestion> allQuestions = new ArrayList<>();

            // 1. 按题型分别组卷
            for (MathQuestionSpec spec : template) {
                int need = spec.count();
                List<ExamQuestion> pdfQuestions = new ArrayList<>();

                if (!isAiOnly && knowledgePoint != null) {
                    // PDF优先章节：先按knowledge_point + question_type抽取
                    if (paperPattern != null) {
                        // 有指定paper_id模式：按模式+题型抽取
                        pdfQuestions = examQuestionMapper.selectRandomPdfByPaperIdPatternAndType(
                                paperPattern, spec.questionType(), need);
                    } else {
                        // 无指定模式：按章节中文名+题型抽取
                        pdfQuestions = examQuestionMapper.selectRandomPdfByKnowledgePointAndType(
                                knowledgePoint, spec.questionType(), need);
                    }

                    // 计算题(qType=5)PDF不足时，尝试从同章节简答题(qType=3)补充
                    // （PDF提取时大量计算题被归类为简答题）
                    if (spec.questionType() == 5 && pdfQuestions.size() < need) {
                        int fallbackNeed = need - pdfQuestions.size();
                        List<ExamQuestion> fallback;
                        if (paperPattern != null) {
                            fallback = examQuestionMapper.selectRandomPdfByPaperIdPatternAndType(
                                    paperPattern, 3, fallbackNeed);
                        } else {
                            fallback = examQuestionMapper.selectRandomPdfByKnowledgePointAndType(
                                    knowledgePoint, 3, fallbackNeed);
                        }
                        if (fallback != null) {
                            for (ExamQuestion q : fallback) {
                                q.setQuestionType(5); // 内存中临时改为计算题，不写回数据库
                            }
                            pdfQuestions.addAll(fallback);
                            log.info("[{}] 计算题PDF不足，从简答题补充{}题", chapter, fallback.size());
                        }
                    }
                }
                // 纯AI章节：pdfQuestions保持为空

                int pdfCount = pdfQuestions != null ? pdfQuestions.size() : 0;
                allQuestions.addAll(pdfQuestions != null ? pdfQuestions : List.of());

                int aiNeed = need - pdfCount;
                if (aiNeed > 0) {
                    log.info("[{}] PDF提供{}题，AI需生成{}题（题型={}）", chapter, pdfCount, aiNeed, spec.questionType());
                    List<ExamQuestion> aiQuestions = mathAiQuestionGeneratorService.generateQuestions(
                            chapter, spec.questionType(), aiNeed, spec.score());
                    allQuestions.addAll(aiQuestions);
                    mathAiQuestionGeneratorService.saveQuestions(aiQuestions);
                }
            }

            // 2. 构建试卷DTO
            return buildMathPaperDTO(userId, gradeId, semester, chapter, allQuestions, template);

        } catch (Exception e) {
            String msg = extractErrorMessage(e);
            log.error("生成数学试卷失败: {}", msg, e);
            if (e instanceof BusinessException) {
                throw (BusinessException) e;
            }
            throw new BusinessException(500, "试卷生成失败：" + msg);
        }
    }

    /**
     * 提取真正的异常信息（处理 ExecutionException 等包装异常）
     */
    private String extractErrorMessage(Throwable e) {
        Throwable cause = e;
        while (cause.getMessage() == null && cause.getCause() != null) {
            cause = cause.getCause();
        }
        String msg = cause.getMessage();
        if (msg == null || msg.isBlank()) {
            msg = cause.getClass().getSimpleName();
        }
        return msg;
    }

    private RandomPaperDTO buildMathPaperDTO(Integer userId, String gradeId, String semester,
                                              String chapter, List<ExamQuestion> allQuestions,
                                              List<MathQuestionSpec> template) {
        List<RandomPaperDTO.SectionDTO> sections = new ArrayList<>();
        List<Map<String, Object>> sectionDataList = new ArrayList<>();
        int totalQuestions = 0;
        int totalScore = 0;
        int globalOrder = 1;

        // 按模板中的section顺序组织题目
        int qIndex = 0;
        int sectionOrder = 1;
        for (MathQuestionSpec spec : template) {
            List<RandomPaperDTO.QuestionDTO> questionDTOs = new ArrayList<>();
            List<Map<String, Object>> questionDataList = new ArrayList<>();

            int takeCount = Math.min(spec.count(), allQuestions.size() - qIndex);
            for (int i = 0; i < takeCount; i++) {
                ExamQuestion q = allQuestions.get(qIndex++);
                q.setQuestionOrder(globalOrder++);
                // 不修改 PDF 题库原始记录，题目顺序由 sectionsJson 独立维护

                var questionDTO = RandomPaperDTO.QuestionDTO.builder()
                        .questionId(q.getQuestionId())
                        .content(q.getContent())
                        .questionType(q.getQuestionType())
                        .originalScore(q.getScore())
                        .assignedScore(spec.score())
                        .options(q.getOptionsList())
                        .previousLine(q.getPreviousLine())
                        .build();
                questionDTOs.add(questionDTO);

                Map<String, Object> qData = new LinkedHashMap<>();
                qData.put("questionId", q.getQuestionId());
                qData.put("assignedScore", spec.score());
                qData.put("questionType", q.getQuestionType());
                qData.put("questionOrder", q.getQuestionOrder());
                questionDataList.add(qData);
            }

            int sectionScore = questionDTOs.size() * spec.score();

            var sectionDTO = RandomPaperDTO.SectionDTO.builder()
                    .category(chapter + "_" + spec.questionType())
                    .name(spec.sectionName())
                    .order(sectionOrder++)
                    .targetScore(spec.count() * spec.score())
                    .actualScore(sectionScore)
                    .questionCount(questionDTOs.size())
                    .questions(questionDTOs)
                    .build();
            sections.add(sectionDTO);

            Map<String, Object> sectionData = new LinkedHashMap<>();
            sectionData.put("category", chapter + "_" + spec.questionType());
            sectionData.put("name", spec.sectionName());
            sectionData.put("order", sectionOrder - 1);
            sectionData.put("score", sectionScore);
            sectionData.put("questions", questionDataList);
            sectionDataList.add(sectionData);

            totalQuestions += questionDTOs.size();
            totalScore += sectionScore;
        }

        // 保存随机试卷
        String randomPaperId = "rand-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String chapterName = getMathChapterName(chapter);
        String title = String.format("七年级数学%s·%s（章节练习）", semester, chapterName);

        ExamRandomPaper randomPaper = new ExamRandomPaper();
        randomPaper.setRandomPaperId(randomPaperId);
        randomPaper.setUserId(userId);
        randomPaper.setSubjectId("math");
        randomPaper.setGradeId(gradeId);
        randomPaper.setSemester(semester);
        randomPaper.setTitle(title);
        randomPaper.setTotalQuestions(totalQuestions);
        randomPaper.setTotalScore(totalScore);

        try {
            randomPaper.setSectionsJson(objectMapper.writeValueAsString(sectionDataList));
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "组卷数据序列化失败");
        }

        randomPaper.setExpiresAt(LocalDateTime.now().plusDays(7));
        examRandomPaperMapper.insert(randomPaper);

        // 验证写入
        ExamRandomPaper verify = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (verify == null) {
            throw new BusinessException(500, "试卷保存失败");
        }

        return RandomPaperDTO.builder()
                .randomPaperId(randomPaperId)
                .title(title)
                .totalQuestions(totalQuestions)
                .totalScore(totalScore)
                .timeLimit(120)
                .sections(sections)
                .createdAt(randomPaper.getCreatedAt())
                .expiresAt(randomPaper.getExpiresAt())
                .build();
    }

    private String getMathChapterName(String chapter) {
        return switch (chapter) {
            case "math_rational" -> "有理数";
            case "math_polynomial" -> "整式的加减";
            case "math_equation" -> "一元一次方程";
            case "math_geometry_basic" -> "几何图形初步";
            case "math_intersect_parallel" -> "相交线与平行线";
            case "math_real_number" -> "实数";
            case "math_coordinate" -> "平面直角坐标系";
            case "math_system_inequality" -> "二元一次方程组与不等式";
            case "math_statistics" -> "数据的收集、整理与描述";
            default -> "数学";
        };
    }

    private List<SectionConfig> getLegacyTemplate(String gradeId, String semester) {
        if ("7".equals(gradeId) && "上册".equals(semester)) {
            return TEMPLATE_7A;
        }
        if ("7".equals(gradeId) && "下册".equals(semester)) {
            return TEMPLATE_7B;
        }
        return null;
    }

    private List<ExamQuestion> fetchCandidates(String category, String subjectId, String gradeId, String semester) {
        return examQuestionMapper.selectRandomByCategory(category, subjectId, gradeId, semester);
    }
}
