package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.MathCalcProblem;
import com.xiaohua.classapp.mapper.MathCalcProblemMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.MathCalcService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class MathCalcServiceImpl implements MathCalcService {

    private final MathCalcProblemMapper mathCalcProblemMapper;
    private final AiService aiService;
    private final CoinSettingService coinSettingService;
    private final ObjectMapper objectMapper = new ObjectMapper();

    private static final int QUESTION_COUNT = 10;
    private static final int MAX_RETRIES = 5;

    /** 年级 → 人教版知识点范围 */
    private static final Map<String, String> GRADE_KNOWLEDGE = Map.of(
        "7", "有理数的加减乘除与乘方运算、绝对值、整式的加减、一元一次方程（解方程）",
        "8", "整式的乘除与因式分解、分式的运算、二次根式的化简与运算、一次函数的代入计算、勾股定理计算",
        "9", "一元二次方程（解方程）、二次根式的运算、二次函数的代入求值、相似比例计算、圆的周长面积与锐角三角函数计算"
    );

    private static final Map<String, String> GRADE_NAMES = Map.of(
        "7", "七年级", "8", "八年级", "9", "九年级"
    );

    @Override
    public List<Map<String, Object>> getGradeSemesters() {
        // 使用 SQL COUNT 分组查询，避免全表加载
        List<Map<String, Object>> counts = mathCalcProblemMapper.countByGradeSemester();
        Map<String, Long> countMap = counts.stream()
            .collect(Collectors.toMap(
                m -> (String) m.get("gradeSemester"),
                m -> ((Number) m.get("cnt")).longValue()));

        // 年级默认开放由云端 coin_settings 控制（1=默认开放，0=暂不开放），七年级默认开放
        boolean grade7 = coinSettingService.getValue("math_calc_grade_7_default_open", 1) == 1;
        boolean grade8 = coinSettingService.getValue("math_calc_grade_8_default_open", 0) == 1;
        boolean grade9 = coinSettingService.getValue("math_calc_grade_9_default_open", 0) == 1;

        List<Map<String, Object>> result = new ArrayList<>();
        String[][] grades = {
            {"7a", "七年级上册", String.valueOf(grade7)},
            {"7b", "七年级下册", String.valueOf(grade7)},
            {"8a", "八年级上册", String.valueOf(grade8)},
            {"8b", "八年级下册", String.valueOf(grade8)},
            {"9a", "九年级上册", String.valueOf(grade9)},
            {"9b", "九年级下册", String.valueOf(grade9)},
        };
        for (String[] g : grades) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("gradeSemester", g[0]);
            item.put("displayName", g[1]);
            boolean available = Boolean.parseBoolean(g[2]);
            item.put("isAvailable", available);
            item.put("comingSoonText", available ? null : "暂未开放");
            item.put("problemCount", countMap.getOrDefault(g[0], 0L));
            result.add(item);
        }
        return result;
    }

    @Override
    public List<MathCalcProblem> getProblems(String gradeSemester) {
        LambdaQueryWrapper<MathCalcProblem> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(MathCalcProblem::getGradeSemester, gradeSemester)
               .orderByAsc(MathCalcProblem::getProblemId);
        return mathCalcProblemMapper.selectList(wrapper);
    }

    @Override
    public List<MathCalcProblem> generateProblems(String grade) {
        String knowledge = GRADE_KNOWLEDGE.get(grade);
        if (knowledge == null) {
            throw new BusinessException(400, "不支持的年级");
        }
        String prompt = buildPrompt(grade, knowledge);
        for (int attempt = 1; attempt <= MAX_RETRIES; attempt++) {
            try {
                List<MathCalcProblem> problems = doGenerate(prompt, grade);
                if (problems.size() == QUESTION_COUNT) {
                    return problems;
                }
                log.warn("[grade={}] 第{}次AI出题数量不符: {}", grade, attempt, problems.size());
            } catch (Exception e) {
                log.error("[grade={}] 第{}次AI出题失败: {}", grade, attempt, e.getMessage());
            }
        }
        throw new BusinessException(500, "AI 出题失败，请稍后重试");
    }

    private String buildPrompt(String grade, String knowledge) {
        String gradeName = GRADE_NAMES.get(grade);
        return """
你是一位资深的初中数学出题老师。请为%s学生生成%d道数学计算练习题。

【年级】%s
【知识点范围（人教版）】%s

要求：
1. 共%d道纯计算题，题面中的数学式用 LaTeX 格式表示，如 \\( (-3)^2 + 4 \\times 2 \\)、\\( \\frac{3}{4} + \\frac{1}{6} \\)
2. 【重要】correctAnswer 必须是唯一、确定、格式简单的结果：一个数（整数或小数）或分数（写成形如 7/10，不要用 LaTeX）；解方程题答案写成形如 x=3
3. 【重要】严禁生成需要画图的几何题，题干要简短，不出应用题式的长题干
4. %d道题互不重复，覆盖上面不同知识点，难度从易到难分布（difficulty 用 1~5 表示）
5. explanation 解析要简洁（不超过60字），说明关键计算步骤
6. problemType 固定为 "calculation"

请以JSON格式返回（不要添加任何额外说明文字）：
{"problems":[{"content":"计算 \\( (-3)^2 + 4 \\times 2 \\)","correctAnswer":"17","explanation":"先算乘方：(-3)²=9，再算乘法：4×2=8，9+8=17","difficulty":1,"problemType":"calculation"}]}
""".formatted(gradeName, QUESTION_COUNT, gradeName, knowledge, QUESTION_COUNT, QUESTION_COUNT);
    }

    private List<MathCalcProblem> doGenerate(String prompt, String grade) throws Exception {
        List<Map<String, String>> messages = List.of(
            Map.of("role", "system", "content", "你是一位资深的初中数学出题老师，擅长按年级知识点生成计算练习题。请严格按照JSON格式返回，不要添加任何额外说明文字。"),
            Map.of("role", "user", "content", prompt)
        );
        // 10 题含解析输出量大，用更大 max_tokens 防止 JSON 被截断
        String response = aiService.chatWithException(messages, 16000);
        if (response == null || response.isBlank()) {
            throw new RuntimeException("AI返回空响应");
        }
        String json = extractJson(response);
        json = sanitizeJson(json);
        JsonNode root = objectMapper.readTree(json);
        JsonNode problemsNode = root.path("problems");

        List<MathCalcProblem> problems = new ArrayList<>();
        for (int i = 0; i < problemsNode.size() && problems.size() < QUESTION_COUNT; i++) {
            MathCalcProblem p = parseProblem(problemsNode.get(i), grade);
            if (p != null) {
                problems.add(p);
            }
        }
        return problems;
    }

    private MathCalcProblem parseProblem(JsonNode node, String grade) {
        try {
            String content = node.path("content").asText();
            if (content == null || content.isBlank()) return null;
            String correctAnswer = node.path("correctAnswer").asText();
            if (correctAnswer == null || correctAnswer.isBlank()) return null;

            MathCalcProblem p = new MathCalcProblem();
            p.setProblemId("ai-mc-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
            p.setGradeSemester(grade);
            p.setProblemType("calculation");
            p.setContent(content);
            p.setFigure(null);
            p.setCorrectAnswer(correctAnswer.trim());
            p.setExplanation(node.path("explanation").asText());
            p.setDifficulty(Math.max(1, Math.min(5, node.path("difficulty").asInt(2))));
            p.setSource("ai");
            return p;
        } catch (Exception e) {
            log.warn("解析数学计算AI题目失败: {}", e.getMessage());
            return null;
        }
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

    private String sanitizeJson(String json) {
        if (json == null || json.isEmpty()) return json;
        String result = json;
        result = result.replace("\\\\", "<<ESCAPED_BACKSLASH>>");
        result = result.replace("\\\"", "<<ESCAPED_QUOTE>>");
        result = result.replace("\\/", "<<ESCAPED_SLASH>>");
        result = result.replaceAll("\\\\u([0-9a-fA-F]{4})", "<<UNICODE_$1>>");
        result = result.replaceAll("\\\\times", "\\\\\\\\times");
        result = result.replaceAll("\\\\frac", "\\\\\\\\frac");
        result = result.replaceAll("\\\\left", "\\\\\\\\left");
        result = result.replaceAll("\\\\right", "\\\\\\\\right");
        result = result.replaceAll("\\\\((?![bfnrt])[a-zA-Z()\\[\\]{}|<>^_&%#~$])", "\\\\\\\\$1");
        result = result.replace("<<ESCAPED_BACKSLASH>>", "\\\\");
        result = result.replace("<<ESCAPED_QUOTE>>", "\\\"");
        result = result.replace("<<ESCAPED_SLASH>>", "\\/");
        result = result.replaceAll("<<UNICODE_([0-9a-fA-F]{4})>>", "\\\\u$1");
        return result;
    }
}
