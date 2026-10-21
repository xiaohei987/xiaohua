package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.entity.UserLessonCompletion;
import com.xiaohua.classapp.entity.UserPracticeCoinRecord;
import com.xiaohua.classapp.mapper.UserLessonCompletionMapper;
import com.xiaohua.classapp.mapper.UserPracticeCoinRecordMapper;
import com.xiaohua.classapp.service.ChallengeCoinService;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;

@Slf4j
@Service
@RequiredArgsConstructor
public class ChallengeCoinServiceImpl implements ChallengeCoinService {

    private final CoinService coinService;
    private final CoinSettingService coinSettingService;
    private final UserLessonCompletionMapper userLessonCompletionMapper;
    private final UserPracticeCoinRecordMapper userPracticeCoinRecordMapper;

    @Override
    @Transactional
    public int rewardChallengeCompletion(Integer userId, String lessonId, double accuracy) {
        // 1. 始终保存进度（accuracy >= 闯关达标阈值即视为通过）
        double accuracyThreshold = coinSettingService.getValue("challenge_accuracy_threshold", 70) / 100.0;
        if (accuracy >= accuracyThreshold) {
            UserLessonCompletion existing = userLessonCompletionMapper.selectByUserAndLesson(userId, lessonId);
            if (existing == null) {
                UserLessonCompletion completion = new UserLessonCompletion();
                completion.setUserId(userId);
                completion.setLessonId(lessonId);
                completion.setAccuracy(accuracy);
                userLessonCompletionMapper.insert(completion);
            } else if (accuracy > existing.getAccuracy()) {
                existing.setAccuracy(accuracy);
                userLessonCompletionMapper.updateById(existing);
            }
        }

        // 2. 金币奖励：同样需要 accuracy >= 阈值 且未奖励过
        if (accuracy < accuracyThreshold) {
            log.info("闯关正确率不足，不发放金币: userId={}, lessonId={}, accuracy={}", userId, lessonId, accuracy);
            return 0;
        }

        if (coinService.hasReward(userId, "challenge_first", lessonId)) {
            log.info("课文闯关金币已奖励过: userId={}, lessonId={}", userId, lessonId);
            return 0;
        }

        int reward = coinSettingService.getValue("challenge_first_reward", 5);
        coinService.addCoins(userId, reward, "challenge_first", lessonId,
                "首次完成课文闯关奖励");

        return reward;
    }

    @Override
    @Transactional
    public int rewardPracticeCompletion(Integer userId, String practiceType, double accuracy) {
        String thresholdKey = "math_calc".equals(practiceType)
                ? "math_calc_accuracy_threshold"
                : "practice_accuracy_threshold";
        int accuracyThreshold = coinSettingService.getValue(thresholdKey, 60);
        if (accuracy < accuracyThreshold / 100.0) {
            log.info("练习正确率不足，不发放金币: userId={}, practiceType={}, accuracy={}", userId, practiceType, accuracy);
            return 0;
        }

        LocalDate today = LocalDate.now();

        UserPracticeCoinRecord record = userPracticeCoinRecordMapper
                .selectByUserAndDate(userId, practiceType, today);

        int alreadyEarned = record != null ? record.getEarnedCoins() : 0;

        int dailyLimit = coinSettingService.getValue("practice_daily_limit", 10);
        if (alreadyEarned >= dailyLimit) {
            log.info("练习金币已达每日上限: userId={}, practiceType={}, alreadyEarned={}", userId, practiceType, alreadyEarned);
            return 0;
        }

        int practiceReward = coinSettingService.getValue("practice_reward", 2);
        int canEarn = Math.min(practiceReward, dailyLimit - alreadyEarned);
        if (canEarn <= 0) {
            return 0;
        }

        if (record == null) {
            UserPracticeCoinRecord newRecord = new UserPracticeCoinRecord();
            newRecord.setUserId(userId);
            newRecord.setPracticeType(practiceType);
            newRecord.setPracticeDate(today);
            newRecord.setEarnedCoins(canEarn);
            userPracticeCoinRecordMapper.insert(newRecord);
        } else {
            record.setEarnedCoins(alreadyEarned + canEarn);
            userPracticeCoinRecordMapper.updateById(record);
        }

        String practiceName = switch (practiceType) {
            case "poem_dictation" -> "古诗默写";
            case "math_calc" -> "数学计算";
            case "knowledge_recite" -> "知识点背诵";
            default -> "练习";
        };
        coinService.addCoins(userId, canEarn, "practice", practiceType,
                practiceName + "练习达标奖励");

        return canEarn;
    }
}
