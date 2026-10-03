package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.AiGradingResult;
import com.xiaohua.classapp.dto.ExamHistoryItemVO;
import com.xiaohua.classapp.dto.SubmitAnswerRequest;
import com.xiaohua.classapp.entity.ExamPaper;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.entity.ExamUserAnswer;
import com.xiaohua.classapp.entity.ExamUserResult;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.mapper.ExamPaperMapper;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.mapper.ExamRandomPaperMapper;
import com.xiaohua.classapp.mapper.ExamUserAnswerMapper;
import com.xiaohua.classapp.mapper.ExamUserResultMapper;
import com.xiaohua.classapp.mapper.WrongQuestionMapper;
import com.xiaohua.classapp.entity.ExamRandomPaper;
import com.xiaohua.classapp.entity.WrongQuestion;
import com.xiaohua.classapp.service.AiGradingService;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.ExamQuestionImageService;
import com.xiaohua.classapp.service.ExamService;
import com.xiaohua.classapp.service.GeographyImageService;
import com.fasterxml.jackson.databind.JsonNode;
import jakarta.annotation.PreDestroy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class ExamServiceImpl implements ExamService {

    private final ExamPaperMapper examPaperMapper;
    private final ExamQuestionMapper examQuestionMapper;
    private final ExamUserResultMapper examUserResultMapper;
    private final ExamUserAnswerMapper examUserAnswerMapper;
    private final ExamRandomPaperMapper examRandomPaperMapper;
    private final ObjectMapper objectMapper;
    private final AiGradingService aiGradingService;
    private final CoinService coinService;
    private final CoinSettingService coinSettingService;
    private final WrongQuestionMapper wrongQuestionMapper;
    private final ExamQuestionImageService examQuestionImageService;
    private final GeographyImageService geographyImageService;

    /** 地理SVG题后台转AI生图用线程池 */
    private static final ExecutorService PROGRAM_FIGURE_EXECUTOR = Executors.newFixedThreadPool(3, r -> {
        Thread t = new Thread(r, "program-figure-img");
        t.setDaemon(true);
        return t;
    });
    /** 地理SVG转AI生图的提示词（svgContent 题目无原始提示词，按题干情境生成示意图） */
    private static final String GEO_SVG_IMAGE_PROMPT = "根据题干描述的地理情境绘制一张教学示意图";
    /** 地理题后台预热在途集合，防止同一题并发重复生图 */
    private final Set<String> warmingGeographyQuestions = ConcurrentHashMap.newKeySet();

    @PreDestroy
    public void shutdownProgramFigureExecutor() {
        PROGRAM_FIGURE_EXECUTOR.shutdownNow();
    }

    @Override
    public List<Map<String, Object>> getSubjectsWithCount() {
        return examPaperMapper.countBySubject();
    }

    @Override
    public List<ExamPaper> getPapersBySubject(String subjectId, String gradeId, String semester) {
        LambdaQueryWrapper<ExamPaper> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(ExamPaper::getSubjectId, subjectId)
               .eq(ExamPaper::getPaperType, 1)
               .eq(ExamPaper::getStatus, 1);
        if (gradeId != null && !gradeId.isBlank()) {
            wrapper.eq(ExamPaper::getGradeId, gradeId);
        }
        if (semester != null && !semester.isBlank()) {
            wrapper.eq(ExamPaper::getSemester, semester);
        }
        wrapper.orderByDesc(ExamPaper::getCreatedAt);
        return examPaperMapper.selectList(wrapper);
    }

    @Override
    public Map<String, Object> getPaperDetail(String paperId) {
        // 随机试卷处理
        if (paperId.startsWith("rand-")) {
            return getRandomPaperDetail(paperId);
        }

        ExamPaper paper = examPaperMapper.selectOne(
            new LambdaQueryWrapper<ExamPaper>().eq(ExamPaper::getPaperId, paperId));
        if (paper == null) {
            throw new BusinessException(404, "试卷不存在");
        }
        List<ExamQuestion> questions = examQuestionMapper.selectByPaperId(paperId);
        convertProgramFiguresToApiImages(questions);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("paper", paper);
        result.put("questions", questions);
        return result;
    }

    /**
     * 程序绘图（figure 结构化几何图 / svgContent 矢量图）已全面废弃，配图统一为 AI 生图。
     * 下发时只读缓存保证接口快速返回：命中直接带图；未命中本次降级为纯文字，
     * 同时后台预热生图（含在途去重），下一次加载即可出图；任何失败都不影响本次下发。
     */
    private void convertProgramFiguresToApiImages(List<ExamQuestion> questions) {
        for (ExamQuestion q : questions) {
            boolean hasFigure = q.getFigure() != null && !q.getFigure().isBlank();
            boolean hasSvg = q.getSvgContent() != null && !q.getSvgContent().isBlank();
            if (!hasFigure && !hasSvg) {
                continue;
            }
            // 已有图片（生图结果或PDF导入图）的题目只需去掉程序绘图数据
            if (q.getImageUrls() == null || q.getImageUrls().isBlank()) {
                applyFigureImage(q, hasFigure);
            }
            // 无论是否出图，程序绘图数据一律不再下发
            q.setFigure(null);
            q.setSvgContent(null);
        }
    }

    /** 数学figure题：优先读生图缓存，未命中则后台预热，本次按纯文字下发 */
    private void applyFigureImage(ExamQuestion q, boolean hasFigure) {
        try {
            if (hasFigure) {
                String imagePrompt = buildFigureImagePrompt(q.getFigure());
                String cached = examQuestionImageService.findCached(
                        q.getQuestionId(), q.getContent(), imagePrompt,
                        ExamQuestionImageService.TYPE_GEOMETRY);
                if (cached != null) {
                    q.setImageUrls(objectMapper.writeValueAsString(List.of(cached)));
                    q.setHasImage(1);
                } else {
                    examQuestionImageService.warmAsync(
                            q.getQuestionId(), q.getContent(), imagePrompt,
                            ExamQuestionImageService.TYPE_GEOMETRY);
                }
            } else {
                warmGeographyImageAsync(q);
            }
        } catch (Exception e) {
            log.warn("程序绘图配图处理失败，本次按纯文字下发: questionId={}, error={}",
                    q.getQuestionId(), e.getMessage());
        }
    }

    /** 地理SVG题后台转AI生图：生成成功后持久化到题库，下次加载直接带图 */
    private void warmGeographyImageAsync(ExamQuestion q) {
        String questionId = q.getQuestionId();
        if (!warmingGeographyQuestions.add(questionId)) {
            return;
        }
        PROGRAM_FIGURE_EXECUTOR.submit(() -> {
            try {
                String imageUrl = geographyImageService.generate(q.getContent(),
                        GEO_SVG_IMAGE_PROMPT, "示意图");
                if (imageUrl != null) {
                    q.setImageUrls(objectMapper.writeValueAsString(List.of(imageUrl)));
                    q.setHasImage(1);
                    persistGeographyImageReplacement(q);
                }
            } catch (Exception e) {
                log.warn("地理题后台转AI配图失败: questionId={}, error={}", questionId, e.getMessage());
            } finally {
                warmingGeographyQuestions.remove(questionId);
            }
        });
    }

    /**
     * 地理SVG题替换结果持久化到题库（geography_images 目录无过期清理，路径可长期使用）；
     * 数学figure题走 exam_question_images 30天缓存，不持久化，由缓存负责复用与续期重建。
     */
    private void persistGeographyImageReplacement(ExamQuestion q) {
        try {
            examQuestionMapper.update(null,
                    new LambdaUpdateWrapper<ExamQuestion>()
                            .eq(ExamQuestion::getQuestionId, q.getQuestionId())
                            .set(ExamQuestion::getImageUrls, q.getImageUrls())
                            .set(ExamQuestion::getHasImage, 1)
                            .set(ExamQuestion::getSvgContent, null));
        } catch (Exception e) {
            log.warn("地理题AI配图持久化失败（不影响本次下发）: questionId={}, error={}",
                    q.getQuestionId(), e.getMessage());
        }
    }

    /** 从 figure 结构化数据归纳生图提示词：描述图形结构，并提取原有标注（点名称、角度值）要求转绘到图上 */
    private String buildFigureImagePrompt(String figureJson) {
        try {
            JsonNode fig = objectMapper.readTree(figureJson);
            List<String> parts = new ArrayList<>();
            int lineCount = fig.path("lines").size();
            int angleCount = fig.path("angles").size();
            int parallelCount = fig.path("parallels").size();
            if (lineCount > 0) {
                parts.add("由" + lineCount + "条线段连接构成的几何图形");
            }
            if (angleCount > 0) {
                parts.add("图中标有角度关系");
            }
            if (parallelCount > 0) {
                parts.add("包含互相平行的线段");
            }
            if (parts.isEmpty()) {
                parts.add("几何示意图");
            }
            // 原程序绘图中的文字标注（点名称、角度值等）原样转成生图标注要求
            Set<String> labels = new LinkedHashSet<>();
            for (JsonNode angle : fig.path("angles")) {
                String label = angle.path("label").asText(null);
                if (label != null && !label.isBlank()) {
                    labels.add(label.trim());
                }
            }
            for (JsonNode label : fig.path("labels")) {
                String text = label.path("text").asText(null);
                if (text != null && !text.isBlank()) {
                    labels.add(text.trim());
                }
            }
            StringBuilder prompt = new StringBuilder(String.join("，", parts));
            if (!labels.isEmpty()) {
                prompt.append("，图中标注：").append(String.join("、", labels));
            }
            return prompt.toString();
        } catch (Exception e) {
            return "与题干描述对应的几何示意图，并标注题干给出的关键数据";
        }
    }

    private Map<String, Object> getRandomPaperDetail(String randomPaperId) {
        return getRandomPaperDetail(randomPaperId, false);
    }

    private Map<String, Object> getRandomPaperDetail(String randomPaperId, boolean skipExpiryCheck) {
        ExamRandomPaper randomPaper = examRandomPaperMapper.selectByRandomPaperId(randomPaperId);
        if (randomPaper == null) {
            log.warn("随机试卷查询为空: randomPaperId={}", randomPaperId);
            throw new BusinessException(404, "试卷不存在或已过期");
        }
        if (!skipExpiryCheck && randomPaper.getExpiresAt() != null && randomPaper.getExpiresAt().isBefore(LocalDateTime.now())) {
            throw new BusinessException(404, "试卷已过期");
        }

        // 构建模拟的 ExamPaper
        ExamPaper paper = new ExamPaper();
        paper.setPaperId(randomPaper.getRandomPaperId());
        paper.setTitle(randomPaper.getTitle());
        paper.setSubjectId(randomPaper.getSubjectId());
        paper.setGradeId(randomPaper.getGradeId());
        paper.setSemester(randomPaper.getSemester());
        paper.setPaperType(3);
        paper.setSourcePdf("");
        paper.setTotalQuestions(randomPaper.getTotalQuestions());
        paper.setTotalScore(randomPaper.getTotalScore());
        paper.setTimeLimit(120);
        paper.setDifficulty(2);
        paper.setStatus(1);

        List<ExamQuestion> questions = new ArrayList<>();
        try {
            List<Map<String, Object>> sections = objectMapper.readValue(randomPaper.getSectionsJson(), List.class);
            int fallbackOrder = 1;
            for (Map<String, Object> section : sections) {
                List<Map<String, Object>> questionDataList = (List<Map<String, Object>>) section.get("questions");
                for (Map<String, Object> qData : questionDataList) {
                    String questionId = (String) qData.get("questionId");
                    ExamQuestion q = examQuestionMapper.selectOne(
                        new LambdaQueryWrapper<ExamQuestion>()
                            .eq(ExamQuestion::getQuestionId, questionId));
                    if (q != null) {
                        // 覆盖为 assignedScore
                        Object assignedScore = qData.get("assignedScore");
                        if (assignedScore instanceof Number) {
                            q.setScore(((Number) assignedScore).intValue());
                        }
                        // 覆盖 questionType（PDF fallback 逻辑可能临时修改了题型，未持久化到数据库）
                        Object questionType = qData.get("questionType");
                        if (questionType instanceof Number) {
                            q.setQuestionType(((Number) questionType).intValue());
                        }
                        // 覆盖 questionOrder（随机试卷中的顺序与 PDF 题库原始顺序不同）
                        Object questionOrder = qData.get("questionOrder");
                        if (questionOrder instanceof Number) {
                            q.setQuestionOrder(((Number) questionOrder).intValue());
                        } else {
                            // 兼容旧试卷：按 sectionsJson 中的列表顺序设置
                            q.setQuestionOrder(fallbackOrder);
                        }
                        fallbackOrder++;
                        questions.add(q);
                    }
                }
            }
        } catch (JsonProcessingException e) {
            throw new BusinessException(500, "试卷数据解析失败");
        }

        convertProgramFiguresToApiImages(questions);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("paper", paper);
        result.put("questions", questions);
        return result;
    }

    @Override
    @Transactional
    public ExamUserResult startExam(Integer userId, String paperId) {
        ExamPaper paper = examPaperMapper.selectOne(
            new LambdaQueryWrapper<ExamPaper>().eq(ExamPaper::getPaperId, paperId));
        if (paper == null) {
            throw new BusinessException(404, "试卷不存在");
        }

        ExamUserResult result = new ExamUserResult();
        result.setResultId(UUID.randomUUID().toString());
        result.setUserId(userId);
        result.setPaperId(paperId);
        result.setTotalScore(paper.getTotalScore());
        result.setTotalQuestions(paper.getTotalQuestions());
        result.setStatus(0);
        result.setStartedAt(LocalDateTime.now());
        examUserResultMapper.insert(result);
        return result;
    }

    @Override
    @Transactional
    public Map<String, Object> submitAnswer(Integer userId, SubmitAnswerRequest request) {
        ExamUserResult result = examUserResultMapper.selectOne(
            new LambdaQueryWrapper<ExamUserResult>()
                .eq(ExamUserResult::getResultId, request.getResultId())
                .eq(ExamUserResult::getUserId, userId));
        if (result == null) {
            throw new BusinessException(404, "考试记录不存在");
        }
        if (result.getStatus() == 1) {
            throw new BusinessException(400, "考试已结束");
        }

        ExamQuestion question = examQuestionMapper.selectOne(
            new LambdaQueryWrapper<ExamQuestion>()
                .eq(ExamQuestion::getQuestionId, request.getQuestionId()));
        if (question == null) {
            throw new BusinessException(404, "题目不存在");
        }

        boolean isCorrect;
        int score;
        boolean pendingAiGrading = false;

        if (aiGradingService.needAiGrading(question.getQuestionType())) {
            // 主观题：提交时只保存答案，待交卷后由 AI 批改
            isCorrect = false;
            score = 0;
            pendingAiGrading = true;
        } else {
            // 客观题：保持原有即时批改逻辑
            isCorrect = checkAnswer(question, request.getUserAnswer());
            int questionScore = getQuestionScore(result.getPaperId(), question.getQuestionId(), question.getScore());
            score = isCorrect ? questionScore : 0;
        }

        LambdaQueryWrapper<ExamUserAnswer> delWrapper = new LambdaQueryWrapper<>();
        delWrapper.eq(ExamUserAnswer::getResultId, request.getResultId())
                  .eq(ExamUserAnswer::getQuestionId, request.getQuestionId());
        examUserAnswerMapper.delete(delWrapper);

        ExamUserAnswer answer = new ExamUserAnswer();
        answer.setResultId(request.getResultId());
        answer.setQuestionId(request.getQuestionId());
        answer.setUserAnswer(request.getUserAnswer());
        answer.setIsCorrect(isCorrect ? 1 : 0);
        answer.setScore(score);
        answer.setAnswerTime(request.getAnswerTime() != null ? request.getAnswerTime() : 0);
        answer.setCreatedAt(LocalDateTime.now());
        examUserAnswerMapper.insert(answer);

        Map<String, Object> map = new LinkedHashMap<>();
        map.put("isCorrect", isCorrect);
        map.put("score", score);
        map.put("correctAnswer", question.getCorrectAnswer());
        map.put("explanation", question.getExplanation());
        map.put("pendingAiGrading", pendingAiGrading);
        return map;
    }

    @Override
    @Transactional
    public ExamUserResult finishExam(Integer userId, String resultId) {
        ExamUserResult result = examUserResultMapper.selectOne(
            new LambdaQueryWrapper<ExamUserResult>()
                .eq(ExamUserResult::getResultId, resultId)
                .eq(ExamUserResult::getUserId, userId));
        if (result == null) {
            throw new BusinessException(404, "考试记录不存在");
        }
        int oldStatus = result.getStatus() != null ? result.getStatus() : 0;

        List<ExamUserAnswer> answers = examUserAnswerMapper.selectByResultId(resultId);

        // ===== 批量 AI 批改主观题 =====
        List<ExamQuestion> allQuestions;
        if (result.getPaperId() != null && result.getPaperId().startsWith("rand-")) {
            Map<String, Object> paperDetail = getRandomPaperDetail(result.getPaperId(), true);
            allQuestions = (List<ExamQuestion>) paperDetail.get("questions");
        } else {
            allQuestions = examQuestionMapper.selectByPaperId(result.getPaperId());
        }

        Map<String, AiGradingResult> aiResults = aiGradingService.gradeSubjectiveQuestions(allQuestions, answers);

        for (ExamUserAnswer answer : answers) {
            if (aiResults.containsKey(answer.getQuestionId())) {
                AiGradingResult grading = aiResults.get(answer.getQuestionId());
                answer.setScore(grading.getScore());
                answer.setIsCorrect(grading.getIsCorrect() ? 1 : 0);
                answer.setAiComment(grading.getComment());
                answer.setIsAiGraded(grading.getIsAiGraded() ? 1 : 0);
                examUserAnswerMapper.updateById(answer);
            }
        }

        // 重新查询更新后的答案
        answers = examUserAnswerMapper.selectByResultId(resultId);

        int totalScore = answers.stream().mapToInt(ExamUserAnswer::getScore).sum();
        int correctCount = (int) answers.stream().filter(a -> a.getIsCorrect() == 1).count();

        BigDecimal accuracy = result.getTotalQuestions() > 0
            ? BigDecimal.valueOf(correctCount)
                .multiply(BigDecimal.valueOf(100))
                .divide(BigDecimal.valueOf(result.getTotalQuestions()), 2, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;

        result.setScore(totalScore);
        result.setCorrectCount(correctCount);
        result.setAccuracy(accuracy);
        result.setStatus(1);
        result.setCompletedAt(LocalDateTime.now());

        if (result.getStartedAt() != null && result.getCompletedAt() != null) {
            result.setTimeSpent((int) java.time.Duration.between(
                result.getStartedAt(), result.getCompletedAt()).getSeconds());
        }

        examUserResultMapper.updateById(result);

        // ===== 记录错题到错题本 =====
        try {
            ExamPaper paper = examPaperMapper.selectOne(
                new LambdaQueryWrapper<ExamPaper>().eq(ExamPaper::getPaperId, result.getPaperId()));
            String subjectId = paper != null ? paper.getSubjectId() : "";

            for (ExamUserAnswer answer : answers) {
                if (answer.getIsCorrect() == null || answer.getIsCorrect() != 1) {
                    ExamQuestion question = examQuestionMapper.selectOne(
                        new LambdaQueryWrapper<ExamQuestion>()
                            .eq(ExamQuestion::getQuestionId, answer.getQuestionId()));
                    if (question != null) {
                        WrongQuestion wq = new WrongQuestion();
                        wq.setUserId(userId);
                        wq.setSubjectId(subjectId);
                        wq.setSourceType("exam");
                        wq.setSourceId(resultId);
                        wq.setQuestionContent(question.getContent());
                        wq.setCorrectAnswer(question.getCorrectAnswer());
                        wq.setUserAnswer(answer.getUserAnswer());
                        wq.setKnowledgePoint(question.getKnowledgePoint());
                        wrongQuestionMapper.insert(wq);
                    }
                }
            }
        } catch (Exception e) {
            log.error("记录错题失败: userId={}, resultId={}", userId, resultId, e);
        }

        // 考试试炼金币奖励：首次完成且正确率达标时奖励
        int examAccuracyThreshold = coinSettingService.getValue("exam_accuracy_threshold", 60);
        int examReward = coinSettingService.getValue("exam_reward", 10);
        if (oldStatus == 0 && accuracy.compareTo(BigDecimal.valueOf(examAccuracyThreshold)) >= 0) {
            try {
                coinService.addCoins(userId, examReward, "exam", resultId,
                        "考试试炼达标奖励（正确率 " + accuracy + "%）");
                result.setCoinReward(examReward);
            } catch (Exception e) {
                log.error("考试金币发放失败: userId={}, resultId={}", userId, resultId, e);
            }
        }

        return result;
    }

    @Override
    public List<ExamHistoryItemVO> getUserExamHistory(Integer userId) {
        List<ExamUserResult> results = examUserResultMapper.selectByUserId(userId);

        Set<String> paperIds = results.stream()
                .map(ExamUserResult::getPaperId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());

        Map<String, ExamPaper> paperMap = new HashMap<>();
        if (!paperIds.isEmpty()) {
            List<ExamPaper> papers = examPaperMapper.selectList(
                    new LambdaQueryWrapper<ExamPaper>()
                            .in(ExamPaper::getPaperId, paperIds));
            paperMap = papers.stream()
                    .collect(Collectors.toMap(ExamPaper::getPaperId, p -> p));
        }

        List<ExamHistoryItemVO> vos = new ArrayList<>();
        for (ExamUserResult result : results) {
            ExamHistoryItemVO vo = new ExamHistoryItemVO();
            vo.setResultId(result.getResultId());
            vo.setUserId(result.getUserId());
            vo.setPaperId(result.getPaperId());
            vo.setScore(result.getScore());
            vo.setTotalScore(result.getTotalScore());
            vo.setCorrectCount(result.getCorrectCount());
            vo.setTotalQuestions(result.getTotalQuestions());
            vo.setAccuracy(result.getAccuracy());
            vo.setTimeSpent(result.getTimeSpent());
            vo.setStatus(result.getStatus());
            vo.setStartedAt(result.getStartedAt());
            vo.setCompletedAt(result.getCompletedAt());

            ExamPaper paper = paperMap.get(result.getPaperId());
            if (paper != null) {
                vo.setSubjectId(paper.getSubjectId());
                vo.setPaperTitle(paper.getTitle());
            } else if (result.getPaperId() != null && result.getPaperId().startsWith("rand-")) {
                ExamRandomPaper randomPaper = examRandomPaperMapper.selectByRandomPaperId(result.getPaperId());
                if (randomPaper != null) {
                    vo.setSubjectId(randomPaper.getSubjectId());
                    vo.setPaperTitle(randomPaper.getTitle());
                }
            }
            vos.add(vo);
        }
        return vos;
    }

    @Override
    public Map<String, Object> getExamResultDetail(Integer userId, String resultId) {
        // 必须校验归属：resultId 是 UUID，一旦泄露（截图/分享）不能让他人读到答题记录
        ExamUserResult result = examUserResultMapper.selectOne(
            new LambdaQueryWrapper<ExamUserResult>()
                .eq(ExamUserResult::getResultId, resultId)
                .eq(ExamUserResult::getUserId, userId));
        if (result == null) {
            throw new BusinessException(404, "考试记录不存在");
        }

        List<ExamUserAnswer> answers = examUserAnswerMapper.selectByResultId(resultId);

        Map<String, Object> detail;
        if (result.getPaperId() != null && result.getPaperId().startsWith("rand-")) {
            detail = buildRandomExamResultDetail(result, answers);
        } else {
            detail = buildNormalExamResultDetail(result, answers);
        }

        // 计算金币奖励信息
        int examAccuracyThreshold = coinSettingService.getValue("exam_accuracy_threshold", 60);
        int examReward = coinSettingService.getValue("exam_reward", 10);
        if (result.getAccuracy() != null
                && result.getAccuracy().compareTo(BigDecimal.valueOf(examAccuracyThreshold)) >= 0) {
            detail.put("coinReward", examReward);
        }

        return detail;
    }

    private Map<String, Object> buildNormalExamResultDetail(ExamUserResult result, List<ExamUserAnswer> answers) {
        ExamPaper paper = examPaperMapper.selectOne(
            new LambdaQueryWrapper<ExamPaper>()
                .eq(ExamPaper::getPaperId, result.getPaperId()));
        List<ExamQuestion> questions = examQuestionMapper.selectByPaperId(result.getPaperId());
        convertProgramFiguresToApiImages(questions);

        Map<String, ExamUserAnswer> answerMap = answers.stream()
            .collect(Collectors.toMap(ExamUserAnswer::getQuestionId, a -> a));

        List<Map<String, Object>> questionResults = questions.stream().map(q -> {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("question", q);
            ExamUserAnswer ans = answerMap.get(q.getQuestionId());
            item.put("userAnswer", ans != null ? ans.getUserAnswer() : null);
            item.put("isCorrect", ans != null ? ans.getIsCorrect() : 0);
            item.put("gotScore", ans != null ? ans.getScore() : 0);
            item.put("aiComment", ans != null ? ans.getAiComment() : null);
            item.put("isAiGraded", ans != null ? ans.getIsAiGraded() : 0);
            return item;
        }).toList();

        Map<String, Object> detail = new LinkedHashMap<>();
        detail.put("result", result);
        detail.put("paper", paper);
        detail.put("questionResults", questionResults);
        return detail;
    }

    private Map<String, Object> buildRandomExamResultDetail(ExamUserResult result, List<ExamUserAnswer> answers) {
        Map<String, Object> detail = new LinkedHashMap<>();
        detail.put("result", result);

        try {
            Map<String, Object> paperDetail = getRandomPaperDetail(result.getPaperId());
            detail.put("paper", paperDetail.get("paper"));

            List<ExamQuestion> questions = (List<ExamQuestion>) paperDetail.get("questions");
            Map<String, ExamUserAnswer> answerMap = answers.stream()
                .collect(Collectors.toMap(ExamUserAnswer::getQuestionId, a -> a));

            List<Map<String, Object>> questionResults = questions.stream().map(q -> {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("question", q);
                ExamUserAnswer ans = answerMap.get(q.getQuestionId());
                item.put("userAnswer", ans != null ? ans.getUserAnswer() : null);
                item.put("isCorrect", ans != null ? ans.getIsCorrect() : 0);
                item.put("gotScore", ans != null ? ans.getScore() : 0);
                item.put("aiComment", ans != null ? ans.getAiComment() : null);
                item.put("isAiGraded", ans != null ? ans.getIsAiGraded() : 0);
                return item;
            }).toList();
            detail.put("questionResults", questionResults);
        } catch (BusinessException e) {
            detail.put("paper", null);
            detail.put("questionResults", List.of());
        }
        return detail;
    }

    private boolean checkAnswer(ExamQuestion question, String userAnswer) {
        if (userAnswer == null || userAnswer.trim().isEmpty()) {
            return false;
        }
        String correct = question.getCorrectAnswer();
        String normalizedUser = normalize(userAnswer);
        String normalizedCorrect = normalize(correct);

        if (question.getQuestionType() == 1 || question.getQuestionType() == 4) {
            return normalizedUser.equals(normalizedCorrect);
        }

        if (question.getQuestionType() == 2) {
            String[] correctParts = normalizedCorrect.split("\\s+");
            String[] userParts = normalizedUser.split("\\s+");
            if (correctParts.length == userParts.length) {
                for (int i = 0; i < correctParts.length; i++) {
                    if (!correctParts[i].equals(userParts[i])) {
                        return false;
                    }
                }
                return true;
            }
            // When segment counts differ, require strict equality only.
            // Using contains() would mark wrong answers as correct when the user's
            // answer includes the correct text as a substring (e.g. user types extra blanks).
            return normalizedUser.equals(normalizedCorrect);
        }

        if (question.getQuestionType() == 5) {
            Double userNum = parseNumber(normalizedUser);
            Double correctNum = parseNumber(normalizedCorrect);
            if (userNum != null && correctNum != null) {
                return Math.abs(userNum - correctNum) < 1e-6;
            }
        }

        // 综合题（材料分析题等）：采用关键词匹配，包含关键得分点即判对
        if (question.getQuestionType() == 8) {
            return checkComprehensiveAnswer(normalizedUser, normalizedCorrect);
        }

        // For shortAnswer/默写题 and all other types: strict check only.
        // Using contains() would mark single-character answers as correct
        // (e.g. correct="水何澹澹" and user writes "水" → true, which is wrong).
        return normalizedUser.equals(normalizedCorrect);
    }

    /**
     * 综合题答案校验：提取参考答案中的关键词，检查用户答案是否包含足够的关键词
     * 包含率 >= 50% 判为正确
     */
    private boolean checkComprehensiveAnswer(String userAnswer, String correctAnswer) {
        if (correctAnswer == null || correctAnswer.isEmpty()) {
            return false;
        }
        if (userAnswer == null || userAnswer.isEmpty()) {
            return false;
        }

        // 将参考答案按常见分隔符拆分为关键词
        String[] keywords = correctAnswer.split("[、,，.。;；!！?？\\n\\r\\t\\s]+");
        if (keywords.length == 0) {
            return false;
        }

        int matchCount = 0;
        int validKeywordCount = 0;
        for (String keyword : keywords) {
            String trimmed = keyword.trim();
            // 只统计长度 >= 2 的关键词（过滤掉"的"、"了"等无意义词）
            if (trimmed.length() >= 2) {
                validKeywordCount++;
                if (userAnswer.contains(trimmed)) {
                    matchCount++;
                }
            }
        }

        if (validKeywordCount == 0) {
            return false;
        }

        double ratio = (double) matchCount / validKeywordCount;
        return ratio >= 0.5;
    }

    private String normalize(String s) {
        return s.replaceAll("，", ",")
                .replaceAll("。", ".")
                .replaceAll("[\\u201C\\u201D]", "\"")  // 中文左右双引号统一为英文双引号
                .trim()
                .toLowerCase();
    }

    private int getQuestionScore(String paperId, String questionId, int defaultScore) {
        if (!paperId.startsWith("rand-")) {
            return defaultScore;
        }
        ExamRandomPaper randomPaper = examRandomPaperMapper.selectByRandomPaperId(paperId);
        if (randomPaper == null || randomPaper.getSectionsJson() == null) {
            return defaultScore;
        }
        try {
            List<Map<String, Object>> sections = objectMapper.readValue(randomPaper.getSectionsJson(), List.class);
            for (Map<String, Object> section : sections) {
                List<Map<String, Object>> questions = (List<Map<String, Object>>) section.get("questions");
                for (Map<String, Object> q : questions) {
                    if (questionId.equals(q.get("questionId"))) {
                        Object assignedScore = q.get("assignedScore");
                        if (assignedScore instanceof Number) {
                            return ((Number) assignedScore).intValue();
                        }
                    }
                }
            }
        } catch (JsonProcessingException e) {
            log.warn("解析随机试卷数据失败: {}", paperId, e);
        }
        return defaultScore;
    }

    private Double parseNumber(String s) {
        try {
            if (s.contains("/")) {
                String[] parts = s.split("/");
                if (parts.length == 2) {
                    return Double.parseDouble(parts[0]) / Double.parseDouble(parts[1]);
                }
            }
            return Double.parseDouble(s);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    @Override
    public Map<String, Object> getOngoingExam(Integer userId) {
        ExamUserResult ongoing = examUserResultMapper.selectOngoingByUserId(userId);
        if (ongoing == null) {
            Map<String, Object> result = new LinkedHashMap<>();
            result.put("hasOngoing", false);
            return result;
        }

        // 根据 startedAt 和当前时间动态计算已用时间（避免退出后计时重置）
        if (ongoing.getStartedAt() != null) {
            int elapsed = (int) java.time.Duration.between(
                    ongoing.getStartedAt(), LocalDateTime.now()).getSeconds();
            ongoing.setTimeSpent(elapsed);
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("hasOngoing", true);
        result.put("result", ongoing);

        // 获取已提交的答案
        List<ExamUserAnswer> answers = examUserAnswerMapper.selectByResultId(ongoing.getResultId());
        List<Map<String, Object>> answerList = answers.stream().map(a -> {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("questionId", a.getQuestionId());
            item.put("userAnswer", a.getUserAnswer());
            item.put("isCorrect", a.getIsCorrect());
            item.put("score", a.getScore());
            return item;
        }).toList();
        result.put("answers", answerList);

        // 获取试卷信息（兼容随机试卷）
        if (ongoing.getPaperId() != null && ongoing.getPaperId().startsWith("rand-")) {
            ExamRandomPaper randomPaper = examRandomPaperMapper.selectByRandomPaperId(ongoing.getPaperId());
            if (randomPaper == null) {
                // 随机试卷已不存在（可能被删除或过期），视为没有未完成考试
                log.warn("用户有未完成考试但试卷已不存在: userId={}, resultId={}, paperId={}",
                        userId, ongoing.getResultId(), ongoing.getPaperId());
                Map<String, Object> emptyResult = new LinkedHashMap<>();
                emptyResult.put("hasOngoing", false);
                return emptyResult;
            }
            try {
                Map<String, Object> paperDetail = getRandomPaperDetail(ongoing.getPaperId());
                result.put("paper", paperDetail.get("paper"));
                result.put("questions", paperDetail.get("questions"));
            } catch (BusinessException e) {
                result.put("paper", null);
                result.put("questions", List.of());
            }
        } else {
            ExamPaper paper = examPaperMapper.selectOne(
                new LambdaQueryWrapper<ExamPaper>()
                    .eq(ExamPaper::getPaperId, ongoing.getPaperId()));
            List<ExamQuestion> questions = examQuestionMapper.selectByPaperId(ongoing.getPaperId());
            result.put("paper", paper);
            result.put("questions", questions);
        }

        return result;
    }

    @Override
    public List<Map<String, Object>> getResultAnswers(Integer userId, String resultId) {
        ExamUserResult result = examUserResultMapper.selectOne(
            new LambdaQueryWrapper<ExamUserResult>()
                .eq(ExamUserResult::getResultId, resultId)
                .eq(ExamUserResult::getUserId, userId));
        if (result == null) {
            throw new BusinessException(404, "考试记录不存在");
        }

        List<ExamUserAnswer> answers = examUserAnswerMapper.selectByResultId(resultId);
        return answers.stream().map(a -> {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("questionId", a.getQuestionId());
            item.put("userAnswer", a.getUserAnswer());
            item.put("isCorrect", a.getIsCorrect());
            item.put("score", a.getScore());
            return item;
        }).toList();
    }

    @Override
    @Transactional
    public void abandonOngoingExam(Integer userId) {
        ExamUserResult ongoing = examUserResultMapper.selectOngoingByUserId(userId);
        if (ongoing == null) {
            return;
        }
        // 删除作答明细
        examUserAnswerMapper.delete(
            new LambdaQueryWrapper<ExamUserAnswer>()
                .eq(ExamUserAnswer::getResultId, ongoing.getResultId()));
        // 删除考试记录
        examUserResultMapper.deleteById(ongoing.getId());
        log.info("用户放弃未完成考试: userId={}, resultId={}, paperId={}",
                userId, ongoing.getResultId(), ongoing.getPaperId());
    }
}
