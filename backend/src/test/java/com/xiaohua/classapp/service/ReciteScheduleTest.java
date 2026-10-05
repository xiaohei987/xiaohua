package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class ReciteScheduleTest {

    @Test
    void isPassed_defaultsRequireFullMarksOnFillAndDictation() {
        // 默认阈值：填空/默写 100%，背诵 70
        assertTrue(ReciteSchedule.isPassed(100, 70, 100, 100, 70, 100));
        // 填空差一点不通过
        assertFalse(ReciteSchedule.isPassed(99, 70, 100, 100, 70, 100));
        // 默写差一点不通过
        assertFalse(ReciteSchedule.isPassed(100, 70, 99, 100, 70, 100));
        // 背诵低于阈值不通过
        assertFalse(ReciteSchedule.isPassed(100, 69, 100, 100, 70, 100));
        // 等于阈值通过
        assertTrue(ReciteSchedule.isPassed(100, 70, 100, 100, 70, 100));
    }

    @Test
    void allThreeThresholdsAreConfigurable() {
        // 填空阈值调到 80
        assertTrue(ReciteSchedule.isPassed(80, 70, 100, 80, 70, 100));
        assertFalse(ReciteSchedule.isPassed(79, 70, 100, 80, 70, 100));
        // 背诵阈值调到 90
        assertFalse(ReciteSchedule.isPassed(100, 80, 100, 100, 90, 100));
        assertTrue(ReciteSchedule.isPassed(100, 90, 100, 100, 90, 100));
        // 默写阈值调到 60
        assertTrue(ReciteSchedule.isPassed(100, 70, 60, 100, 70, 60));
        assertFalse(ReciteSchedule.isPassed(100, 70, 59, 100, 70, 60));
    }

    @Test
    void daysForStage_matchesEbbinghausIntervals() {
        int[] expected = {1, 2, 4, 7, 15, 30};
        for (int stage = 1; stage <= 6; stage++) {
            assertEquals(expected[stage - 1], ReciteSchedule.daysForStage(stage));
        }
    }

    @Test
    void daysForStage_invalidStageThrows() {
        assertThrows(IllegalArgumentException.class, () -> ReciteSchedule.daysForStage(0));
        assertThrows(IllegalArgumentException.class, () -> ReciteSchedule.daysForStage(7));
    }

    @Test
    void graduated_afterSixReviews() {
        assertFalse(ReciteSchedule.isGraduated(6));
        assertTrue(ReciteSchedule.isGraduated(7));
    }
}
