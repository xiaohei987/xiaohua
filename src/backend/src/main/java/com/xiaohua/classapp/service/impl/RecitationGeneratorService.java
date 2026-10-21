package com.xiaohua.classapp.service.impl;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.entity.Poem;
import com.xiaohua.classapp.mapper.ExamQuestionMapper;
import com.xiaohua.classapp.mapper.PoemMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class RecitationGeneratorService {

    private final PoemMapper poemMapper;
    private final ExamQuestionMapper examQuestionMapper;
    private final ObjectMapper objectMapper;

    private static final String AI_PAPER_ID = "ai-chinese-bank";

    /**
     * 从 poems 表随机抽取古诗，生成默写填空题
     */
    public List<ExamQuestion> generate(String gradeId, String semester, int count) {
        List<Poem> poems = poemMapper.selectRandomBySemester(gradeId, semester, count);
        if (poems.size() < count) {
            // 如果学期内不足，从全年级补充
            List<Poem> extra = poemMapper.selectRandomByGrade(gradeId, count - poems.size());
            poems.addAll(extra);
        }

        List<ExamQuestion> questions = new ArrayList<>();
        for (int i = 0; i < Math.min(poems.size(), count); i++) {
            Poem poem = poems.get(i);
            ExamQuestion q = generateSingleRecitation(poem, i + 1);
            if (q != null) {
                questions.add(q);
            }
        }

        return questions;
    }

    private ExamQuestion generateSingleRecitation(Poem poem, int order) {
        try {
            String[] lines = poem.getContent().split("\\n");
            if (lines.length < 2) {
                return null;
            }

            // 随机选一句（非首句，这样有前一句作为提示）
            int targetIndex = new Random().nextInt(lines.length - 1) + 1;
            String previousLine = lines[targetIndex - 1].trim();
            String targetLine = lines[targetIndex].trim();

            // 清理标点，方便匹配
            String cleanTarget = targetLine.replaceAll("[，。；：？！、\"\"''（）《》]", "").trim();

            ExamQuestion q = new ExamQuestion();
            q.setQuestionId("ai-rec-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12));
            q.setPaperId(AI_PAPER_ID);
            q.setQuestionType(2); // 填空题
            q.setQuestionOrder(order);
            q.setContent(String.format("《%s》 — %s", poem.getTitle(), poem.getAuthor()));
            q.setCorrectAnswer(cleanTarget);
            q.setExplanation(String.format("出自%s《%s》。%s，%s", poem.getAuthor(), poem.getTitle(), previousLine, targetLine));
            q.setScore(2);
            q.setKnowledgePoint("古诗文默写");
            q.setCategory("recitation");
            q.setPreviousLine(previousLine);
            q.setIsClassified(1);
            q.setCreatedAt(LocalDateTime.now());

            return q;
        } catch (Exception e) {
            log.error("生成默写题失败: {}", e.getMessage());
            return null;
        }
    }

    public void saveQuestions(List<ExamQuestion> questions) {
        for (ExamQuestion q : questions) {
            examQuestionMapper.insert(q);
        }
    }
}
