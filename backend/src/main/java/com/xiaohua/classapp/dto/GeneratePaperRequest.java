package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class GeneratePaperRequest {
    @NotBlank
    private String subjectId;
    @NotBlank
    private String gradeId;
    @NotBlank
    private String semester;
    /** 数学章节分类（仅数学科目使用），如 math_rational, math_polynomial 等 */
    private String chapter;
}
