package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.TrainingResultDTO;
import com.xiaohua.classapp.entity.WrongQuestion;
import java.util.List;
import java.util.Map;

public interface WrongQuestionService {
    void addWrongQuestion(WrongQuestion question);
    Map<String, Integer> getStats(Integer userId);
    List<WrongQuestion> listBySubject(Integer userId, String subjectId, int page, int size);
    void deleteWrongQuestion(Integer userId, Long id);
    Map<String, Object> startTraining(Integer userId, String subjectId);
    Map<String, Object> submitAnswer(Integer userId, String sessionId, int questionOrder, String userAnswer);
    TrainingResultDTO finishTraining(Integer userId, String sessionId);
    List<Map<String, Object>> getTrainingQuestions(Integer userId, String sessionId);
}
