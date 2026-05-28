package com.xiaohua.classapp.dto;

import lombok.Data;
import java.math.BigDecimal;

@Data
public class TrainingResultDTO {
    private int correctCount;
    private int totalCount;
    private BigDecimal accuracy;
    private int earnedCoins;
    private boolean cleared;
    private String message;
}
