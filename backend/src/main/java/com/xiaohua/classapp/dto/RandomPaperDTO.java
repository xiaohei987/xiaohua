package com.xiaohua.classapp.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
public class RandomPaperDTO {
    private String randomPaperId;
    private String title;
    private Integer totalQuestions;
    private Integer totalScore;
    private Integer timeLimit;
    private List<SectionDTO> sections;
    private LocalDateTime createdAt;
    private LocalDateTime expiresAt;

    @Data
    @Builder
    public static class SectionDTO {
        private String category;
        private String name;
        private Integer order;
        private Integer targetScore;
        private Integer actualScore;
        private Integer questionCount;
        private List<QuestionDTO> questions;
    }

    @Data
    @Builder
    public static class QuestionDTO {
        private String questionId;
        private String content;
        private Integer questionType;
        private Integer originalScore;
        private Integer assignedScore;
        private List<String> options;
        private String previousLine;
    }
}
