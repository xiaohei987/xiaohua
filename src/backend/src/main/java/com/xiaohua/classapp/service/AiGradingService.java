package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.AiGradingResult;
import com.xiaohua.classapp.entity.ExamQuestion;
import com.xiaohua.classapp.entity.ExamUserAnswer;

import java.util.List;
import java.util.Map;

public interface AiGradingService {

    /**
     * 判断题型是否需要 AI 批改
     *
     * @param questionType 题型编号
     * @return true 表示需要 AI 批改
     */
    boolean needAiGrading(Integer questionType);

    /**
     * 批量批改主观题
     *
     * @param questions 试卷中的题目列表
     * @param answers   用户已提交的答案列表
     * @return 批改结果，key = questionId，value = AiGradingResult
     */
    Map<String, AiGradingResult> gradeSubjectiveQuestions(
            List<ExamQuestion> questions,
            List<ExamUserAnswer> answers
    );
}
