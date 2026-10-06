package com.xiaohua.classapp.service;

import java.util.function.IntFunction;

/** 背诵排期算法（四学科共用）：默认艾宾浩斯 3-8-20 天，3 轮复习后毕业；阶梯可由配置覆盖。纯静态，便于单测。 */
public class ReciteSchedule {

    /** stage 1~N 对应第 1~N 轮复习的间隔天数，N 即毕业轮数（代码默认阶梯，配置缺失/非法时兜底） */
    public static final int[] INTERVALS = {3, 8, 20};

    /** 配置允许的最大复习轮数 */
    public static final int MAX_ROUNDS = 12;

    /** 配置键：复习轮数（存 coin_settings，整型） */
    public static final String ROUNDS_KEY = "knowledge_recite_rounds";

    /** 配置键前缀：第 N 轮间隔键 knowledge_recite_interval_1..N */
    public static final String INTERVAL_KEY_PREFIX = "knowledge_recite_interval_";

    /** 配置键：第 round 轮复习距上一轮的天数（存 coin_settings，整型） */
    public static String intervalKey(int round) {
        return "knowledge_recite_interval_" + round;
    }

    private ReciteSchedule() {
    }

    /** 三步全部达标才算通过；三个步骤的阈值均可配置 */
    public static boolean isPassed(double fill, double recite, double dictation,
                                   int fillThreshold, int reciteThreshold, int dictationThreshold) {
        return fill >= fillThreshold && recite >= reciteThreshold && dictation >= dictationThreshold;
    }

    /** 第 stage 轮复习通过后，距下次复习的天数（默认阶梯） */
    public static int daysForStage(int stage) {
        return daysForStage(INTERVALS, stage);
    }

    /** 第 stage 轮复习通过后，距下次复习的天数（按指定阶梯） */
    public static int daysForStage(int[] intervals, int stage) {
        if (stage < 1 || stage > intervals.length) {
            throw new IllegalArgumentException("stage 超出范围: " + stage);
        }
        return intervals[stage - 1];
    }

    /** stage 超过阶梯轮数表示已毕业（默认阶梯） */
    public static boolean isGraduated(int stage) {
        return isGraduated(INTERVALS, stage);
    }

    /** stage 超过阶梯轮数表示已毕业（按指定阶梯） */
    public static boolean isGraduated(int[] intervals, int stage) {
        return stage > intervals.length;
    }

    /** 配置缺失或非法时第 round 轮的兜底间隔：前几轮用默认阶梯，之后固定 30 天 */
    public static int defaultInterval(int round) {
        return round <= INTERVALS.length ? INTERVALS[round - 1] : 30;
    }

    /** 解析配置阶梯：rounds 越界（<1 或 >MAX_ROUNDS）整体回退默认阶梯；
     *  intervalAt 返回第 i 轮配置天数，缺失或 <1 时回退该轮默认 */
    public static int[] resolveIntervals(int rounds, IntFunction<Integer> intervalAt) {
        if (rounds < 1 || rounds > MAX_ROUNDS) {
            return INTERVALS.clone();
        }
        int[] intervals = new int[rounds];
        for (int i = 1; i <= rounds; i++) {
            Integer configured = intervalAt.apply(i);
            intervals[i - 1] = configured == null || configured < 1 ? defaultInterval(i) : configured;
        }
        return intervals;
    }

    /** 保存时校验各轮间隔：全部 ≥1 返回 null，否则返回错误信息（轮数范围由调用方先验） */
    public static String validateIntervals(int[] intervals) {
        for (int i = 0; i < intervals.length; i++) {
            if (intervals[i] < 1) {
                return "第 " + (i + 1) + " 轮复习间隔必须不小于 1 天";
            }
        }
        return null;
    }
}
