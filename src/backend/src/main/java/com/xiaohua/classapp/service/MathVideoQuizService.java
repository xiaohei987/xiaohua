package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.GeneratedQuizQuestion;

import java.util.List;

public interface MathVideoQuizService {
    List<GeneratedQuizQuestion> generateQuiz(Integer userId, String videoId);
}
