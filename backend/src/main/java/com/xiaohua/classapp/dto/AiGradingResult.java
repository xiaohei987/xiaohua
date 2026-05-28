package com.xiaohua.classapp.dto;

import lombok.Data;

@Data
public class AiGradingResult {
    /** 得分 */
    private Integer score;
    /** 是否正确（得分 > 0 则视为正确） */
    private Boolean isCorrect;
    /** AI 评语 */
    private String comment;
    /** 是否由 AI 批改（false 表示降级到规则批改） */
    private Boolean isAiGraded;
}
