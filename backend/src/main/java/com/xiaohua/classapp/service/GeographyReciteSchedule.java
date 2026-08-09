package com.xiaohua.classapp.service;

/** 历史背诵排期算法：艾宾浩斯 1-2-4-7-15-30 天，6 轮复习后毕业。纯静态，便于单测。 */
public class GeographyReciteSchedule {

    /** stage 1~6 对应第 1~6 轮复习的间隔天数 */
    public static final int[] INTERVALS = {1, 2, 4, 7, 15, 30};

    private GeographyReciteSchedule() {
    }

    /** 三步全部达标才算通过；三个步骤的阈值均可配置 */
    public static boolean isPassed(double fill, double recite, double dictation,
                                   int fillThreshold, int reciteThreshold, int dictationThreshold) {
        return fill >= fillThreshold && recite >= reciteThreshold && dictation >= dictationThreshold;
    }

    /** 第 stage 轮复习通过后，距下次复习的天数 */
    public static int daysForStage(int stage) {
        if (stage < 1 || stage > INTERVALS.length) {
            throw new IllegalArgumentException("stage 超出范围: " + stage);
        }
        return INTERVALS[stage - 1];
    }

    /** stage 大于 6 表示已毕业 */
    public static boolean isGraduated(int stage) {
        return stage > 6;
    }
}
