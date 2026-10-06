package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.common.ReciteSubject;
import com.xiaohua.classapp.entity.RecitePoint;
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

class EbbinghausDailyQuotaTest {

    @Test
    void doesNotReplaceNewTaskAfterDailyQuotaIsComplete() {
        for (ReciteSubject subject : ReciteSubject.values()) {
            ReciteStoreMapper store = storeWithLearnedToday(subject, 1, List.of());

            SubjectReciteServiceImpl service = new SubjectReciteServiceImpl(
                    store, mock(CoinService.class), defaultSettings());

            Map<String, Object> result = service.getToday(subject, 7L);

            assertEquals(0, ((List<?>) result.get("newPoints")).size());
            verify(store, never()).selectNewForUser(anyString(), anyString(), anyLong(), anyInt());
        }
    }

    @Test
    void unfinishedNewTaskRemainsEvenWhenQuotaWasReached() {
        ReciteSubject subject = ReciteSubject.HISTORY;
        ReciteStoreMapper store = storeWithLearnedToday(subject, 1, List.of(new RecitePoint()));

        SubjectReciteServiceImpl service = new SubjectReciteServiceImpl(
                store, mock(CoinService.class), defaultSettings());

        Map<String, Object> result = service.getToday(subject, 7L);

        assertEquals(1, ((List<?>) result.get("newPoints")).size());
        verify(store, never()).selectNewForUser(anyString(), anyString(), anyLong(), anyInt());
    }

    private ReciteStoreMapper storeWithLearnedToday(ReciteSubject subject, int learnedToday,
                                                    List<RecitePoint> unfinishedNew) {
        ReciteStoreMapper store = mock(ReciteStoreMapper.class);
        when(store.selectDueRecords(eq(subject.recordTable()), anyLong(), any(LocalDate.class), anyInt()))
                .thenReturn(List.of());
        when(store.countLearnedToday(eq(subject.recordTable()), anyLong(), any(LocalDate.class)))
                .thenReturn(learnedToday);
        when(store.selectUnfinishedNew(eq(subject.pointTable()), eq(subject.recordTable()), anyLong()))
                .thenReturn(unfinishedNew);
        return store;
    }

    private CoinSettingService defaultSettings() {
        CoinSettingService settings = mock(CoinSettingService.class);
        when(settings.getValue(anyString(), anyInt()))
                .thenAnswer(invocation -> invocation.getArgument(1));
        return settings;
    }
}
