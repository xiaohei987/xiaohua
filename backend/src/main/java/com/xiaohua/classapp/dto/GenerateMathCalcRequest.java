package com.xiaohua.classapp.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class GenerateMathCalcRequest {
    /** 年级：7 / 8 / 9 */
    @NotBlank
    private String grade;
}
