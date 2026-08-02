package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class HistoryReciteScheduleTest {

    @Test
    void isPassed_requiresFullMarksOnFillAndDictation() {
        // 填空/默写必须 100%，背诵 70 达标
        assertTrue(HistoryReciteSchedule.isPassed(100, 70, 100, 70));
        // 填空差一点不通过
        assertFalse(HistoryReciteSchedule.isPassed(99, 70, 100, 70));
        // 默写差一点不通过
        assertFalse(HistoryReciteSchedule.isPassed(100, 70, 99, 70));
        // 背诵低于阈值不通过
        assertFalse(HistoryReciteSchedule.isPassed(100, 69, 100, 70));
        // 背诵等于阈值通过
        assertTrue(HistoryReciteSchedule.isPassed(100, 70, 100, 70));
    }

    @Test
    void recite_usesConfigurableThreshold() {
        // 背诵阈值可配（如设置改 90）
        assertFalse(HistoryReciteSchedule.isPassed(100, 80, 100, 90));
        assertTrue(HistoryReciteSchedule.isPassed(100, 90, 100, 90));
        assertTrue(HistoryReciteSchedule.isPassed(100, 60, 100, 60));
    }

    @Test
    void daysForStage_matchesEbbinghausIntervals() {
        int[] expected = {1, 2, 4, 7, 15, 30};
        for (int stage = 1; stage <= 6; stage++) {
            assertEquals(expected[stage - 1], HistoryReciteSchedule.daysForStage(stage));
        }
    }

    @Test
    void daysForStage_invalidStageThrows() {
        assertThrows(IllegalArgumentException.class, () -> HistoryReciteSchedule.daysForStage(0));
        assertThrows(IllegalArgumentException.class, () -> HistoryReciteSchedule.daysForStage(7));
    }

    @Test
    void graduated_afterSixReviews() {
        assertFalse(HistoryReciteSchedule.isGraduated(6));
        assertTrue(HistoryReciteSchedule.isGraduated(7));
    }
}
