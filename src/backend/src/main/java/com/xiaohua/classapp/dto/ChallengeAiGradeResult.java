package com.xiaohua.classapp.dto;

import lombok.Data;

@Data
public class ChallengeAiGradeResult {
    /** 正确率 0-100 */
    private Integer accuracy;
    /** 是否算正确（accuracy >= 60 视为正确） */
    private Boolean isCorrect;
    /** AI 评语：为什么给这个正确率 */
    private String comment;

    public static ChallengeAiGradeResult of(int accuracy, boolean isCorrect, String comment) {
        ChallengeAiGradeResult r = new ChallengeAiGradeResult();
        r.setAccuracy(accuracy);
        r.setIsCorrect(isCorrect);
        r.setComment(comment);
        return r;
    }
}
