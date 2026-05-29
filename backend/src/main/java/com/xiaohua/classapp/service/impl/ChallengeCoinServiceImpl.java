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
        int accuracyThreshold = coinSettingService.getValue("practice_accuracy_threshold", 60);
        if (accuracy < accuracyThreshold / 100.0) {
            log.info("闯关正确率不足，不发放金币: userId={}, lessonId={}, accuracy={}", userId, lessonId, accuracy);
            return 0;
        }

        int existingCount = userLessonCompletionMapper.countByUserAndLesson(userId, lessonId);
        if (existingCount > 0) {
            log.info("课文已首次完成过，不重复奖励: userId={}, lessonId={}", userId, lessonId);
            return 0;
        }

        UserLessonCompletion completion = new UserLessonCompletion();
        completion.setUserId(userId);
        completion.setLessonId(lessonId);
        completion.setAccuracy(accuracy);
        userLessonCompletionMapper.insert(completion);

        int reward = coinSettingService.getValue("challenge_first_reward", 5);
        coinService.addCoins(userId, reward, "challenge_first", lessonId,
                "首次完成课文闯关奖励");

        return reward;
    }

    @Override
    @Transactional
    public int rewardPracticeCompletion(Integer userId, String practiceType, double accuracy) {
        int accuracyThreshold = coinSettingService.getValue("practice_accuracy_threshold", 60);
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
