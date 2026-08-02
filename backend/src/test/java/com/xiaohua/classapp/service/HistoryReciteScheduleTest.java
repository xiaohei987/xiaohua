package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class HistoryReciteScheduleTest {

    @Test
    void isPassed_requiresAllThreeAboveThreshold() {
        assertTrue(HistoryReciteSchedule.isPassed(80, 80, 80, 60));
        assertFalse(HistoryReciteSchedule.isPassed(59, 80, 80, 60));
        assertFalse(HistoryReciteSchedule.isPassed(80, 59, 80, 60));
        assertFalse(HistoryReciteSchedule.isPassed(80, 80, 59, 60));
        assertTrue(HistoryReciteSchedule.isPassed(60, 60, 60, 60));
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
