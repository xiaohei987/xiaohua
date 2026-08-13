package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.mapper.BiologyRecitePointMapper;
import com.xiaohua.classapp.mapper.BiologyReciteRecordMapper;
import com.xiaohua.classapp.mapper.GeographyRecitePointMapper;
import com.xiaohua.classapp.mapper.GeographyReciteRecordMapper;
import com.xiaohua.classapp.mapper.HistoryRecitePointMapper;
import com.xiaohua.classapp.mapper.HistoryReciteRecordMapper;
import com.xiaohua.classapp.mapper.PoliticsRecitePointMapper;
import com.xiaohua.classapp.mapper.PoliticsReciteRecordMapper;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.CoinSettingService;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class EbbinghausDailyQuotaTest {

    @Test
    void historyDoesNotReplaceNewTaskAfterDailyQuotaIsComplete() {
        HistoryRecitePointMapper pointMapper = mock(HistoryRecitePointMapper.class);
        HistoryReciteRecordMapper recordMapper = mock(HistoryReciteRecordMapper.class);
        CoinSettingService settings = defaultSettings();
        when(recordMapper.selectDueList(anyLong(), any(LocalDate.class))).thenReturn(List.of());
        when(recordMapper.countLearnedToday(anyLong(), any(LocalDate.class))).thenReturn(1);
        when(pointMapper.selectUnfinishedNew(anyLong())).thenReturn(List.of());

        HistoryReciteServiceImpl service = new HistoryReciteServiceImpl(
                pointMapper, recordMapper, mock(CoinService.class), settings);

        Map<String, Object> result = service.getToday(7L);

        assertEquals(0, ((List<?>) result.get("newPoints")).size());
        verify(pointMapper, never()).selectNewForUser(anyLong(), anyInt());
    }

    @Test
    void unfinishedHistoryNewTaskRemainsEvenWhenQuotaWasReached() {
        HistoryRecitePointMapper pointMapper = mock(HistoryRecitePointMapper.class);
        HistoryReciteRecordMapper recordMapper = mock(HistoryReciteRecordMapper.class);
        CoinSettingService settings = defaultSettings();
        when(recordMapper.selectDueList(anyLong(), any(LocalDate.class))).thenReturn(List.of());
        when(recordMapper.countLearnedToday(anyLong(), any(LocalDate.class))).thenReturn(1);
        when(pointMapper.selectUnfinishedNew(anyLong()))
                .thenReturn(List.of(new com.xiaohua.classapp.entity.HistoryRecitePoint()));

        HistoryReciteServiceImpl service = new HistoryReciteServiceImpl(
                pointMapper, recordMapper, mock(CoinService.class), settings);

        Map<String, Object> result = service.getToday(7L);

        assertEquals(1, ((List<?>) result.get("newPoints")).size());
        verify(pointMapper, never()).selectNewForUser(anyLong(), anyInt());
    }

    @Test
    void geographyDoesNotReplaceNewTaskAfterDailyQuotaIsComplete() {
        GeographyRecitePointMapper pointMapper = mock(GeographyRecitePointMapper.class);
        GeographyReciteRecordMapper recordMapper = mock(GeographyReciteRecordMapper.class);
        CoinSettingService settings = defaultSettings();
        when(recordMapper.selectDueList(anyLong(), any(LocalDate.class))).thenReturn(List.of());
        when(recordMapper.countLearnedToday(anyLong(), any(LocalDate.class))).thenReturn(1);
        when(pointMapper.selectUnfinishedNew(anyLong())).thenReturn(List.of());

        GeographyReciteServiceImpl service = new GeographyReciteServiceImpl(
                pointMapper, recordMapper, mock(CoinService.class), settings);

        Map<String, Object> result = service.getToday(7L);

        assertEquals(0, ((List<?>) result.get("newPoints")).size());
        verify(pointMapper, never()).selectNewForUser(anyLong(), anyInt());
    }

    @Test
    void biologyDoesNotReplaceNewTaskAfterDailyQuotaIsComplete() {
        BiologyRecitePointMapper pointMapper = mock(BiologyRecitePointMapper.class);
        BiologyReciteRecordMapper recordMapper = mock(BiologyReciteRecordMapper.class);
        CoinSettingService settings = defaultSettings();
        when(recordMapper.selectDueList(anyLong(), any(LocalDate.class))).thenReturn(List.of());
        when(recordMapper.countLearnedToday(anyLong(), any(LocalDate.class))).thenReturn(1);
        when(pointMapper.selectUnfinishedNew(anyLong())).thenReturn(List.of());

        BiologyReciteServiceImpl service = new BiologyReciteServiceImpl(
                pointMapper, recordMapper, mock(CoinService.class), settings);

        Map<String, Object> result = service.getToday(7L);

        assertEquals(0, ((List<?>) result.get("newPoints")).size());
        verify(pointMapper, never()).selectNewForUser(anyLong(), anyInt());
    }

    @Test
    void politicsDoesNotReplaceNewTaskAfterDailyQuotaIsComplete() {
        PoliticsRecitePointMapper pointMapper = mock(PoliticsRecitePointMapper.class);
        PoliticsReciteRecordMapper recordMapper = mock(PoliticsReciteRecordMapper.class);
        CoinSettingService settings = defaultSettings();
        when(recordMapper.selectDueList(anyLong(), any(LocalDate.class))).thenReturn(List.of());
        when(recordMapper.countLearnedToday(anyLong(), any(LocalDate.class))).thenReturn(1);
        when(pointMapper.selectUnfinishedNew(anyLong())).thenReturn(List.of());

        PoliticsReciteServiceImpl service = new PoliticsReciteServiceImpl(
                pointMapper, recordMapper, mock(CoinService.class), settings);

        Map<String, Object> result = service.getToday(7L);

        assertEquals(0, ((List<?>) result.get("newPoints")).size());
        verify(pointMapper, never()).selectNewForUser(anyLong(), anyInt());
    }

    private CoinSettingService defaultSettings() {
        CoinSettingService settings = mock(CoinSettingService.class);
        when(settings.getValue(anyString(), anyInt()))
                .thenAnswer(invocation -> invocation.getArgument(1));
        return settings;
    }
}
