package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.common.ReciteSubject;
import com.xiaohua.classapp.entity.ReciteRecord;
import com.xiaohua.classapp.mapper.ReciteStoreMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 复习阶梯 coin_settings 配置化后的服务层行为：
 * 配置轮数收窄到期池 maxStage、配置间隔驱动下一次排期、配置缺失/越界回退默认阶梯。
 */
class EbbinghausIntervalSettingsTest {

    @Test
    void configuredRoundsShrinkDuePoolMaxStage() {
        ReciteStoreMapper store = emptyStore();
        CoinSettingService settings = settingsWith(Map.of("knowledge_recite_rounds", 2));

        new SubjectReciteServiceImpl(store, coinService(), settings)
                .getToday(ReciteSubject.HISTORY, 7L);

        verify(store).selectDueRecords(anyString(), anyLong(), any(LocalDate.class), eq(2));
    }

    @Test
    void completeSchedulesNextReviewWithConfiguredIntervalDays() {
        ReciteStoreMapper store = emptyStore();
        // stage=0 首次学会：下一次复习 = 今天 + interval_1（此处配置为 5）
        ReciteRecord record = recordAtStage(0);
        when(store.selectRecord(anyString(), anyLong(), anyLong())).thenReturn(record);
        CoinSettingService settings = settingsWith(Map.of("knowledge_recite_interval_1", 5));

        Map<String, Object> result = new SubjectReciteServiceImpl(store, coinService(), settings)
                .complete(ReciteSubject.GEOGRAPHY, 7L, 1L, 100.0, 70.0, 100.0);

        assertEquals(false, result.get("graduated"));
        assertEquals(LocalDate.now().plusDays(5), record.getDueDate());
    }

    @Test
    void invalidRoundsFallBackToDefaultLadder() {
        ReciteStoreMapper store = emptyStore();
        // 轮数 -7 非法：整体回退默认 3 轮 {3,8,20}，第 1 轮通过后排第 2 轮（+8 天）、不毕业
        ReciteRecord record = recordAtStage(1);
        when(store.selectRecord(anyString(), anyLong(), anyLong())).thenReturn(record);
        CoinSettingService settings = settingsWith(Map.of("knowledge_recite_rounds", -7));

        SubjectReciteServiceImpl service = new SubjectReciteServiceImpl(store, coinService(), settings);
        service.getToday(ReciteSubject.POLITICS, 7L);
        verify(store).selectDueRecords(anyString(), anyLong(), any(LocalDate.class), eq(3));

        Map<String, Object> result = service.complete(ReciteSubject.POLITICS, 7L, 1L, 100.0, 70.0, 100.0);
        assertEquals(false, result.get("graduated"));
        assertEquals(LocalDate.now().plusDays(8), record.getDueDate());
    }

    // ---- helpers ----

    private CoinService coinService() {
        CoinService coinService = mock(CoinService.class);
        when(coinService.hasReward(anyInt(), anyString(), anyString())).thenReturn(true);
        return coinService;
    }

    /** 指定键返回 overrides 中的值，其余键返回默认值（与生产「缺失回退」语义一致） */
    private CoinSettingService settingsWith(Map<String, Integer> overrides) {
        CoinSettingService settings = mock(CoinSettingService.class);
        when(settings.getValue(anyString(), anyInt()))
                .thenAnswer(invocation -> overrides.getOrDefault(
                        invocation.getArgument(0), invocation.getArgument(1)));
        return settings;
    }

    private ReciteStoreMapper emptyStore() {
        ReciteStoreMapper store = mock(ReciteStoreMapper.class);
        when(store.selectDueRecords(anyString(), anyLong(), any(LocalDate.class), anyInt()))
                .thenReturn(List.of());
        when(store.countTotalPoints(anyString())).thenReturn(0);
        when(store.countLearning(anyString(), anyLong())).thenReturn(0);
        when(store.countGraduated(anyString(), anyLong())).thenReturn(0);
        when(store.countLearningBeyondStage(anyString(), anyLong(), anyInt())).thenReturn(0);
        when(store.countLearnedToday(anyString(), anyLong(), any(LocalDate.class))).thenReturn(0);
        when(store.countReviewedToday(anyString(), anyLong(), any(LocalDate.class))).thenReturn(0);
        when(store.selectUnfinishedNew(anyString(), anyString(), anyLong())).thenReturn(List.of());
        return store;
    }

    private ReciteRecord recordAtStage(int stage) {
        ReciteRecord r = new ReciteRecord();
        r.setId(11L);
        r.setUserId(7L);
        r.setPointId(1L);
        r.setStatus("learning");
        r.setStage(stage);
        r.setDueDate(LocalDate.now().minusDays(1));
        r.setLastReviewDate(LocalDate.now().minusDays(2));
        r.setReviewCount(stage);
        return r;
    }
}
