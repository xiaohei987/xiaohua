package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.common.ReciteSubject;
import com.xiaohua.classapp.entity.RecitePoint;
import com.xiaohua.classapp.entity.ReciteRecord;
import com.xiaohua.classapp.mapper.ReciteStoreMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import com.xiaohua.classapp.service.ReciteSchedule;
import com.xiaohua.classapp.service.SubjectReciteService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 学科背诵统一实现：原四份逐字相同的 per-subject 实现收拢为此一份，
 * 学科差异（表名、sourceId 前缀、奖励备注）全部来自 {@link ReciteSubject}。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SubjectReciteServiceImpl implements SubjectReciteService {

    private final ReciteStoreMapper storeMapper;
    private final CoinService coinService;
    private final CoinSettingService coinSettingService;

    private int threshold(String key, int def) {
        return coinSettingService.getValue(key, def);
    }

    /** 当前复习阶梯（来自 coin_settings 配置）：缺失/非法时回退代码默认 {3,8,20}，排期永不中断 */
    private int[] resolveIntervals() {
        int rounds = coinSettingService.getValue(ReciteSchedule.ROUNDS_KEY, ReciteSchedule.INTERVALS.length);
        return ReciteSchedule.resolveIntervals(rounds,
                i -> coinSettingService.getValue(ReciteSchedule.intervalKey(i), ReciteSchedule.defaultInterval(i)));
    }

    private Map<String, Object> pointVo(RecitePoint p) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", p.getId());
        m.put("seq", p.getSeq());
        m.put("chapter", p.getChapter());
        m.put("title", p.getTitle());
        m.put("content", p.getContent());
        m.put("isTable", p.getIsTable());
        return m;
    }

    private Map<String, Object> recordVo(ReciteRecord r) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("stage", r.getStage());
        m.put("reviewCount", r.getReviewCount());
        m.put("dueDate", r.getDueDate() == null ? null : r.getDueDate().toString());
        m.put("status", r.getStatus());
        return m;
    }

    @Override
    public Map<String, Object> getToday(ReciteSubject subject, Long userId) {
        LocalDate today = LocalDate.now();
        int maxStage = resolveIntervals().length;
        List<ReciteRecord> dueList = storeMapper.selectDueRecords(
                subject.recordTable(), userId, today, maxStage);
        List<Map<String, Object>> reviewPoints = new ArrayList<>();
        for (ReciteRecord r : dueList) {
            RecitePoint p = storeMapper.selectPointById(subject.pointTable(), r.getPointId());
            if (p == null) continue;
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("point", pointVo(p));
            item.put("record", recordVo(r));
            reviewPoints.add(item);
        }

        int dailyNew = threshold("knowledge_recite_daily_new", 1);
        Map<String, Object> stats = getProgress(subject, userId, maxStage);
        int learnedToday = numberValue(stats.get("learnedToday"));
        int remainingNewQuota = Math.max(0, dailyNew - learnedToday);
        // 新学池：优先保留「学了但还没掌握」的（stage=0）；只有当今日配额未完成时才补充全新的
        List<RecitePoint> newList = storeMapper.selectUnfinishedNew(subject.pointTable(), subject.recordTable(), userId);
        if (newList.isEmpty() && remainingNewQuota > 0) {
            newList = storeMapper.selectNewForUser(subject.pointTable(), subject.recordTable(), userId, remainingNewQuota);
        }
        List<Map<String, Object>> newPoints = new ArrayList<>();
        for (RecitePoint p : newList) {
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
    public Map<String, Object> complete(ReciteSubject subject, Long userId, Long pointId,
                                        Double fillAccuracy, Double reciteAccuracy, Double dictationAccuracy) {
        double fill = fillAccuracy == null ? 0 : fillAccuracy;
        double recite = reciteAccuracy == null ? 0 : reciteAccuracy;
        double dict = dictationAccuracy == null ? 0 : dictationAccuracy;
        double avg = Math.round((fill + recite + dict) / 3.0 * 100.0) / 100.0;
        LocalDate today = LocalDate.now();

        ReciteRecord record = storeMapper.selectRecord(subject.recordTable(), userId, pointId);
        boolean isFirst = record == null;
        if (record == null) {
            record = new ReciteRecord();
            record.setUserId(userId);
            record.setPointId(pointId);
            record.setStatus("learning");
            record.setStage(0);
            // firstLearnDate 不在此设：首次「学会」（stage 0→1）时才记，避免没学会也算今日新学完成
            record.setDueDate(today.plusDays(1));
            record.setReviewCount(0);
            storeMapper.insertRecord(subject.recordTable(), record);
        }

        // 达标判定：三步阈值均可在设置中调整（历史/地理/政治/生物四科共用 knowledge_recite_* 一套配置）
        int fillThreshold = threshold("knowledge_recite_fill_threshold", 100);
        int reciteThreshold = threshold("knowledge_recite_recite_threshold", 70);
        int dictationThreshold = threshold("knowledge_recite_dictation_threshold", 100);
        boolean passed = ReciteSchedule.isPassed(fill, recite, dict,
                fillThreshold, reciteThreshold, dictationThreshold);
        int[] intervals = resolveIntervals();
        int earnedCoins = 0;

        if (passed) {
            record.setLastAccuracy(avg);
            // 同日重复提交（超时重试/重复点击）：只更新分数，不推进 stage、不重复发金币
            boolean alreadyReviewedToday = record.getLastReviewDate() != null
                    && record.getLastReviewDate().equals(today);
            // 阶梯轮数已刷满的记录（已毕业，或阶梯调短后的高阶段在途）：等效毕业，
            // 重复通过只更新分数——不推进 stage、不写死 graduated，轮数调回后才能回归复习池
            boolean beyondLadder = ReciteSchedule.isGraduated(intervals, record.getStage());
            if (!alreadyReviewedToday && !beyondLadder) {
                int prevStage = record.getStage();
                int stage = prevStage + 1;
                record.setStage(stage);
                record.setReviewCount(record.getReviewCount() + 1);
                record.setLastReviewDate(today);
                if (prevStage == 0) {
                    // 首次学会：记录学会日期，用于「今日新学完成」统计
                    record.setFirstLearnDate(today);
                }
                if (ReciteSchedule.isGraduated(intervals, stage)) {
                    record.setStatus("graduated");
                } else {
                    record.setDueDate(today.plusDays(ReciteSchedule.daysForStage(intervals, stage)));
                }
            }
        } else {
            if (record.getStage() == 0) {
                // 新学未掌握：保持 stage=0，留在「今日新学」继续学，不进复习队列
                // （selectDueRecords 已用 stage>0 排除，dueDate 不参与排期）
            } else {
                // 复习未达标：明天继续复习
                record.setDueDate(today);
            }
            record.setLastAccuracy(avg);
        }
        storeMapper.updateRecordById(subject.recordTable(), record);
        int taskRewardCoins = passed ? rewardEbbinghausTaskIfComplete(subject, userId, today) : 0;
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

    private int rewardEbbinghausTaskIfComplete(ReciteSubject subject, Long userId, LocalDate today) {
        Map<String, Object> todayData = getToday(subject, userId);
        if (!isEmptyList(todayData.get("newPoints")) || !isEmptyList(todayData.get("reviewPoints"))) {
            return 0;
        }
        String sourceId = subject.id() + "-" + today;
        if (coinService.hasReward(userId.intValue(), "task_ebbinghaus", sourceId)) return 0;
        int reward = threshold("task_ebbinghaus_reward", 2);
        coinService.addCoins(userId.intValue(), reward, "task_ebbinghaus", sourceId,
                subject.label() + "艾宾浩斯任务完成奖励");
        return reward;
    }

    private boolean isEmptyList(Object value) {
        return !(value instanceof List<?> list) || list.isEmpty();
    }

    @Override
    public Map<String, Object> getProgress(ReciteSubject subject, Long userId) {
        return getProgress(subject, userId, resolveIntervals().length);
    }

    private Map<String, Object> getProgress(ReciteSubject subject, Long userId, int maxStage) {
        String recordTable = subject.recordTable();
        // stage 超过阶梯轮数的在途记录（阶梯缩短前遗留）不再进入复习池，进度上按已毕业计
        int beyond = storeMapper.countLearningBeyondStage(recordTable, userId, maxStage);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("total", storeMapper.countTotalPoints(subject.pointTable()));
        m.put("learning", storeMapper.countLearning(recordTable, userId) - beyond);
        m.put("graduated", storeMapper.countGraduated(recordTable, userId) + beyond);
        m.put("learnedToday", storeMapper.countLearnedToday(recordTable, userId, LocalDate.now()));
        m.put("reviewedToday", storeMapper.countReviewedToday(recordTable, userId, LocalDate.now()));
        return m;
    }

    @Override
    public Map<String, Object> getPoints(ReciteSubject subject, Long userId, int page, int size) {
        List<RecitePoint> list = storeMapper.selectPointsPage(
                subject.pointTable(), (page - 1) * size, size);

        List<Map<String, Object>> items = new ArrayList<>();
        int maxStage = resolveIntervals().length;
        for (RecitePoint p : list) {
            ReciteRecord r = storeMapper.selectRecord(subject.recordTable(), userId, p.getId());
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("point", pointVo(p));
            item.put("status", displayStatus(r, maxStage));
            item.put("stage", r == null ? 0 : r.getStage());
            items.add(item);
        }
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("total", storeMapper.countTotalPoints(subject.pointTable()));
        m.put("list", items);
        return m;
    }

    /** 列表展示状态：stage 超过阶梯轮数的 learning 记录按已毕业展示（不改库，轮数恢复即还原） */
    private String displayStatus(ReciteRecord r, int maxStage) {
        if (r == null) return "new";
        if ("learning".equals(r.getStatus()) && r.getStage() > maxStage) {
            return "graduated";
        }
        return r.getStatus();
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
