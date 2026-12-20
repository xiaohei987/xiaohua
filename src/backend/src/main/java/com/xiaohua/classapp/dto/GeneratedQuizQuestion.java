package com.xiaohua.classapp.dto;

import lombok.Data;

import java.util.List;

@Data
public class GeneratedQuizQuestion {
    private String questionId;
    private Integer questionType;
    private String content;
    private List<String> options;
    private String correctAnswer;
    private String explanation;
    private String knowledgePoint;
    private boolean needsImage;
    private String imagePrompt;
    private String imageUrl;
}
