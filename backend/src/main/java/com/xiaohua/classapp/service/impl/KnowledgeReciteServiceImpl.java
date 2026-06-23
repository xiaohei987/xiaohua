package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.entity.KnowledgeReciteRecord;
import com.xiaohua.classapp.mapper.KnowledgeReciteRecordMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.KnowledgeReciteService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class KnowledgeReciteServiceImpl implements KnowledgeReciteService {

    private final CoinService coinService;
    private final CoinSettingService coinSettingService;
    private final KnowledgeReciteRecordMapper knowledgeReciteRecordMapper;

    @Override
    @Transactional
    public Map<String, Object> submitRecite(Integer userId, String pointId, String mode,
                                            String userSpeech, Integer matchedKeywords,
                                            Integer totalKeywords, Double accuracy) {
        Map<String, Object> result = new LinkedHashMap<>();

        // 检查是否已奖励过
        KnowledgeReciteRecord existing = knowledgeReciteRecordMapper
                .selectByUserPointMode(userId, pointId, mode);

        if (existing != null) {
            result.put("earnedCoins", 0);
            result.put("isFirstTime", false);
            result.put("accuracy", accuracy);
            result.put("message", "该知识点已背诵过，不再重复奖励");
            return result;
        }

        // 读取正确率阈值
        int accuracyThreshold = coinSettingService.getValue("recite_accuracy_threshold", 80);
        boolean passed = accuracy >= accuracyThreshold / 100.0;

        int earnedCoins = 0;
        if (passed) {
            // 根据模式选择奖励值
            String settingKey = "select".equals(mode)
                    ? "recite_select_reward"
                    : "recite_random_reward";
            int reward = coinSettingService.getValue(settingKey, "select".equals(mode) ? 5 : 2);

            String modeLabel = "select".equals(mode) ? "选择背诵" : "随机背诵";
            earnedCoins = coinService.addCoins(userId, reward, "knowledge_recite", pointId,
                    "知识点" + modeLabel + "达标奖励");
        }

        // 保存记录
        KnowledgeReciteRecord record = new KnowledgeReciteRecord();
        record.setUserId(userId);
        record.setPointId(pointId);
        record.setMode(mode);
        record.setAccuracy(accuracy);
        record.setMatchedKeywords(matchedKeywords);
        record.setTotalKeywords(totalKeywords);
        record.setEarnedCoins(earnedCoins);
        record.setUserSpeech(userSpeech);
        knowledgeReciteRecordMapper.insert(record);

        result.put("earnedCoins", earnedCoins);
        result.put("isFirstTime", true);
        result.put("accuracy", accuracy);
        result.put("passed", passed);
        result.put("threshold", accuracyThreshold);
        return result;
    }
}
