package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class HistoryReciteScheduleTest {

    @Test
    void isPassed_requiresAllThreeAboveThreshold() {
        assertTrue(HistoryReciteSchedule.isPassed(80, 80, 80, 60, 60));
        assertFalse(HistoryReciteSchedule.isPassed(59, 80, 80, 60, 60));
        assertFalse(HistoryReciteSchedule.isPassed(80, 59, 80, 60, 60));
        assertFalse(HistoryReciteSchedule.isPassed(80, 80, 59, 60, 60));
        assertTrue(HistoryReciteSchedule.isPassed(60, 60, 60, 60, 60));
    }

    @Test
    void recite_usesIndependentThreshold() {
        // 背诵步阈值独立于练习步：recite 80 < reciteThreshold 90，即使其余两步达标也不通过
        assertFalse(HistoryReciteSchedule.isPassed(80, 80, 80, 60, 90));
        // 全部超过各自阈值则通过
        assertTrue(HistoryReciteSchedule.isPassed(90, 90, 90, 60, 60));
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
