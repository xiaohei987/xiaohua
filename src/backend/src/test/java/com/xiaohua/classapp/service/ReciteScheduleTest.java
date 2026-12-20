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
        int[] expected = {3, 8, 20};
        for (int stage = 1; stage <= 3; stage++) {
            assertEquals(expected[stage - 1], ReciteSchedule.daysForStage(ReciteSchedule.INTERVALS, stage));
        }
    }

    @Test
    void daysForStage_invalidStageThrows() {
        assertThrows(IllegalArgumentException.class,
                () -> ReciteSchedule.daysForStage(ReciteSchedule.INTERVALS, 0));
        assertThrows(IllegalArgumentException.class,
                () -> ReciteSchedule.daysForStage(ReciteSchedule.INTERVALS, 4));
    }

    @Test
    void graduated_afterThreeReviews() {
        assertFalse(ReciteSchedule.isGraduated(ReciteSchedule.INTERVALS, 3));
        assertTrue(ReciteSchedule.isGraduated(ReciteSchedule.INTERVALS, 4));
    }

    @Test
    void resolveIntervals_usesConfiguredRoundsAndDays() {
        assertArrayEquals(new int[]{5, 10}, ReciteSchedule.resolveIntervals(2, i -> i == 1 ? 5 : 10));
    }

    @Test
    void resolveIntervals_invalidRoundsFallBackToDefaultLadder() {
        // 轮数越界整体回退默认 {3,8,20}，而非收敛
        assertArrayEquals(new int[]{3, 8, 20}, ReciteSchedule.resolveIntervals(0, i -> 5));
        assertArrayEquals(new int[]{3, 8, 20}, ReciteSchedule.resolveIntervals(-7, i -> null));
        assertArrayEquals(new int[]{3, 8, 20}, ReciteSchedule.resolveIntervals(99, i -> null));
    }

    @Test
    void resolveIntervals_fillsDefaultDaysForMissingOrInvalid() {
        // 合法轮数下：缺失间隔回退默认（第 1~3 轮 3/8/20，之后固定 30）
        int[] twelve = ReciteSchedule.resolveIntervals(12, i -> null);
        assertEquals(12, twelve.length);
        assertEquals(3, twelve[0]);
        assertEquals(8, twelve[1]);
        assertEquals(20, twelve[2]);
        assertEquals(30, twelve[3]);
        assertEquals(30, twelve[11]);
        // 非法间隔（<1）回退该轮默认
        assertArrayEquals(new int[]{7, 8, 7}, ReciteSchedule.resolveIntervals(3, i -> i == 2 ? 0 : 7));
    }

    @Test
    void validateIntervals_rejectsBadRoundsOrDays() {
        // 合法阶梯通过
        assertNull(ReciteSchedule.validateIntervals(3, i -> switch (i) { case 1 -> 3; case 2 -> 8; default -> 20; }));
        // 轮数越界
        assertNotNull(ReciteSchedule.validateIntervals(0, i -> 3));
        assertNotNull(ReciteSchedule.validateIntervals(13, i -> 30));
        // 天数缺失或 <1
        assertNotNull(ReciteSchedule.validateIntervals(3, i -> i == 2 ? 0 : 8));
        assertNotNull(ReciteSchedule.validateIntervals(2, i -> i == 2 ? null : 8));
    }

    @Test
    void arrayOverloadsFollowGivenLadder() {
        int[] ladder = {2, 6};
        assertEquals(6, ReciteSchedule.daysForStage(ladder, 2));
        assertFalse(ReciteSchedule.isGraduated(ladder, 2));
        assertTrue(ReciteSchedule.isGraduated(ladder, 3));
    }
}
