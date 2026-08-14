package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.xiaohua.classapp.entity.PoliticsRecitePoint;
import com.xiaohua.classapp.entity.PoliticsReciteRecord;
import com.xiaohua.classapp.mapper.PoliticsRecitePointMapper;
import com.xiaohua.classapp.mapper.PoliticsReciteRecordMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.HistoryReciteSchedule;
import com.xiaohua.classapp.service.PoliticsReciteService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class PoliticsReciteServiceImpl implements PoliticsReciteService {

    private final PoliticsRecitePointMapper pointMapper;
    private final PoliticsReciteRecordMapper recordMapper;
    private final CoinService coinService;
    private final CoinSettingService coinSettingService;

    private int threshold(String key, int def) {
        return coinSettingService.getValue(key, def);
    }

    private Map<String, Object> pointVo(PoliticsRecitePoint p) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", p.getId());
        m.put("seq", p.getSeq());
        m.put("chapter", p.getChapter());
        m.put("title", p.getTitle());
        m.put("content", p.getContent());
        m.put("isTable", p.getIsTable());
        return m;
    }

    private Map<String, Object> recordVo(PoliticsReciteRecord r) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("stage", r.getStage());
        m.put("reviewCount", r.getReviewCount());
        m.put("dueDate", r.getDueDate() == null ? null : r.getDueDate().toString());
        m.put("status", r.getStatus());
        return m;
    }

    @Override
    public Map<String, Object> getToday(Long userId) {
        LocalDate today = LocalDate.now();
        List<PoliticsReciteRecord> dueList = recordMapper.selectDueList(userId, today);
        List<Map<String, Object>> reviewPoints = new ArrayList<>();
        for (PoliticsReciteRecord r : dueList) {
            PoliticsRecitePoint p = pointMapper.selectById(r.getPointId());
            if (p == null) continue;
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("point", pointVo(p));
            item.put("record", recordVo(r));
            reviewPoints.add(item);
        }

        int dailyNew = threshold("knowledge_recite_daily_new", 1);
        Map<String, Object> stats = getProgress(userId);
        int learnedToday = numberValue(stats.get("learnedToday"));
        int remainingNewQuota = Math.max(0, dailyNew - learnedToday);
        // 新学池：优先保留「学了但还没掌握」的（stage=0）；只有当今日配额未完成时才补充全新的
        List<PoliticsRecitePoint> newList = pointMapper.selectUnfinishedNew(userId);
        if (newList.isEmpty() && remainingNewQuota > 0) {
            newList = pointMapper.selectNewForUser(userId, remainingNewQuota);
        }
        List<Map<String, Object>> newPoints = new ArrayList<>();
        for (PoliticsRecitePoint p : newList) {
            newPoints.add(pointVo(p));
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("newPoints", newPoints);
        result.put("reviewPoints", reviewPoints);
        result.put("stats", stats);
        result.put("settings", getSettings());
        return result;
    }

    private int numberValue(Object value) {
        return value instanceof Number number ? number.intValue() : 0;
    }

    @Override
    @Transactional
    public Map<String, Object> complete(Long userId, Long pointId,
                                        Double fillAccuracy, Double reciteAccuracy, Double dictationAccuracy) {
        double fill = fillAccuracy == null ? 0 : fillAccuracy;
        double recite = reciteAccuracy == null ? 0 : reciteAccuracy;
        double dict = dictationAccuracy == null ? 0 : dictationAccuracy;
        double avg = Math.round((fill + recite + dict) / 3.0 * 100.0) / 100.0;
        LocalDate today = LocalDate.now();

        PoliticsReciteRecord record = recordMapper.selectByUserPoint(userId, pointId);
        boolean isFirst = record == null;
        if (record == null) {
            record = new PoliticsReciteRecord();
            record.setUserId(userId);
            record.setPointId(pointId);
            record.setStatus("learning");
            record.setStage(0);
            // firstLearnDate 不在此设：首次「学会」（stage 0→1）时才记，避免没学会也算今日新学完成
            record.setDueDate(today.plusDays(1));
            record.setReviewCount(0);
            recordMapper.insert(record);
        }

        // 达标判定：三步阈值均可在设置中调整（历史/地理/政治/生物四科共用 knowledge_recite_* 一套配置）
        int fillThreshold = threshold("knowledge_recite_fill_threshold", 100);
        int reciteThreshold = threshold("knowledge_recite_recite_threshold", 70);
        int dictationThreshold = threshold("knowledge_recite_dictation_threshold", 100);
        boolean passed = HistoryReciteSchedule.isPassed(fill, recite, dict,
                fillThreshold, reciteThreshold, dictationThreshold);
        int earnedCoins = 0;

        if (passed) {
            record.setLastAccuracy(avg);
            // 同日重复提交（超时重试/重复点击）：只更新分数，不推进 stage、不重复发金币
            boolean alreadyReviewedToday = record.getLastReviewDate() != null
                    && record.getLastReviewDate().equals(today);
            if (!alreadyReviewedToday) {
                int prevStage = record.getStage();
                int stage = prevStage + 1;
                record.setStage(stage);
                record.setReviewCount(record.getReviewCount() + 1);
                record.setLastReviewDate(today);
                if (prevStage == 0) {
                    // 首次学会：记录学会日期，用于「今日新学完成」统计
                    record.setFirstLearnDate(today);
                }
                if (HistoryReciteSchedule.isGraduated(stage)) {
                    record.setStatus("graduated");
                } else {
                    record.setDueDate(today.plusDays(HistoryReciteSchedule.daysForStage(stage)));
                }
            }
        } else {
            if (record.getStage() == 0) {
                // 新学未掌握：保持 stage=0，留在「今日新学」继续学，不进复习队列
            } else {
                // 复习未达标：明天继续复习
                record.setDueDate(today);
            }
            record.setLastAccuracy(avg);
        }
        recordMapper.updateById(record);
        int taskRewardCoins = passed ? rewardEbbinghausTaskIfComplete(userId, today) : 0;
        earnedCoins = taskRewardCoins;

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("passed", passed);
        result.put("stage", record.getStage());
        result.put("dueDate", record.getDueDate().toString());
        result.put("graduated", "graduated".equals(record.getStatus()));
        result.put("earnedCoins", earnedCoins);
        result.put("taskRewardCoins", taskRewardCoins);
        result.put("lastAccuracy", avg);
        result.put("isFirst", isFirst);
        return result;
    }

    private int rewardEbbinghausTaskIfComplete(Long userId, LocalDate today) {
        Map<String, Object> todayData = getToday(userId);
        if (!isEmptyList(todayData.get("newPoints")) || !isEmptyList(todayData.get("reviewPoints"))) {
            return 0;
        }
        String sourceId = "politics-" + today;
        if (coinService.hasReward(userId.intValue(), "task_ebbinghaus", sourceId)) return 0;
        int reward = threshold("task_ebbinghaus_reward", 2);
        coinService.addCoins(userId.intValue(), reward, "task_ebbinghaus", sourceId, "政治艾宾浩斯任务完成奖励");
        return reward;
    }

    private boolean isEmptyList(Object value) {
        return !(value instanceof List<?> list) || list.isEmpty();
    }

    @Override
    public Map<String, Object> getProgress(Long userId) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("total", pointMapper.countTotal());
        m.put("learning", recordMapper.countLearning(userId));
        m.put("graduated", recordMapper.countGraduated(userId));
        m.put("learnedToday", recordMapper.countLearnedToday(userId, LocalDate.now()));
        m.put("reviewedToday", recordMapper.countReviewedToday(userId, LocalDate.now()));
        return m;
    }

    @Override
    public Map<String, Object> getPoints(Long userId, int page, int size) {
        QueryWrapper<PoliticsRecitePoint> qw = new QueryWrapper<>();
        qw.orderByAsc("seq");
        qw.last("LIMIT " + (page - 1) * size + ", " + size);
        List<PoliticsRecitePoint> list = pointMapper.selectList(qw);

        List<Map<String, Object>> items = new ArrayList<>();
        for (PoliticsRecitePoint p : list) {
            PoliticsReciteRecord r = recordMapper.selectByUserPoint(userId, p.getId());
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("point", pointVo(p));
            item.put("status", r == null ? "new" : r.getStatus());
            item.put("stage", r == null ? 0 : r.getStage());
            items.add(item);
        }
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("total", pointMapper.countTotal());
        m.put("list", items);
        return m;
    }

    @Override
    public Map<String, Object> getSettings() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("dailyNew", threshold("knowledge_recite_daily_new", 1));
        m.put("fillThreshold", threshold("knowledge_recite_fill_threshold", 100));
        m.put("reciteThreshold", threshold("knowledge_recite_recite_threshold", 70));
        m.put("dictationThreshold", threshold("knowledge_recite_dictation_threshold", 100));
        m.put("displaySeconds", threshold("sentence_display_seconds", 60));
        return m;
    }
}
