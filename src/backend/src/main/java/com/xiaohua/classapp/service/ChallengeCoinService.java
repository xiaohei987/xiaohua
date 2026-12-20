package com.xiaohua.classapp.service;

public interface ChallengeCoinService {
    /**
     * 处理闯关完成后的金币奖励
     * @return 实际发放的金币数（0 表示重复完成不发放）
     */
    int rewardChallengeCompletion(Integer userId, String lessonId, double accuracy);

    /**
     * 处理练习完成后的金币奖励
     * @return 实际发放的金币数（0 表示未达标或已达上限）
     */
    int rewardPracticeCompletion(Integer userId, String practiceType, double accuracy);
}
