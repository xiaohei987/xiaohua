package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.common.ReciteSubject;
import com.xiaohua.classapp.entity.RecitePoint;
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
 * 减负后复习阶梯 {3,8,20} 的服务层行为：
 * 到期池按阶梯轮数过滤、stage 超轮数的在途记录按已毕业统计与展示、第 3 轮通过即毕业。
 */
class EbbinghausLadderTest {

    @Test
    void duePoolIsFilteredByLadderMaxStage() {
        ReciteStoreMapper store = mock(ReciteStoreMapper.class);
        stubProgressCounts(store);
        SubjectReciteServiceImpl service = service(store);

        service.getToday(ReciteSubject.HISTORY, 7L);

        verify(store).selectDueRecords(eq(ReciteSubject.HISTORY.recordTable()), eq(7L),
                any(LocalDate.class), eq(3));
        verify(store).countLearningBeyondStage(eq(ReciteSubject.HISTORY.recordTable()), eq(7L), eq(3));
    }

    @Test
    void recordsBeyondLadderCountAsGraduatedInStats() {
        ReciteStoreMapper store = mock(ReciteStoreMapper.class);
        when(store.countTotalPoints(anyString())).thenReturn(10);
        when(store.countLearning(anyString(), anyLong())).thenReturn(5);
        when(store.countGraduated(anyString(), anyLong())).thenReturn(2);
        when(store.countLearningBeyondStage(anyString(), anyLong(), anyInt())).thenReturn(1);
        when(store.countLearnedToday(anyString(), anyLong(), any(LocalDate.class))).thenReturn(0);
        when(store.countReviewedToday(anyString(), anyLong(), any(LocalDate.class))).thenReturn(0);

        SubjectReciteServiceImpl service = service(store);
        Map<String, Object> stats = service.getProgress(ReciteSubject.GEOGRAPHY, 9L);

        // 2 条正式毕业 + 1 条超轮数在途 → graduated=3；learning 剔除超轮数那条
        assertEquals(3, stats.get("graduated"));
        assertEquals(4, stats.get("learning"));
    }

    @Test
    void passingThirdReviewGraduatesRecord() {
        ReciteStoreMapper store = mock(ReciteStoreMapper.class);
        ReciteRecord record = recordAtStage(3);
        when(store.selectRecord(anyString(), anyLong(), anyLong())).thenReturn(record);
        stubEmptyToday(store);
        SubjectReciteServiceImpl service = service(store);

        Map<String, Object> result = service.complete(
                ReciteSubject.POLITICS, 7L, 1L, 100.0, 70.0, 100.0);

        assertEquals(true, result.get("graduated"));
        assertEquals(4, result.get("stage"));
        assertEquals("graduated", record.getStatus());
        verify(store).updateRecordById(anyString(), same(record));
    }

    @Test
    void completingBeyondStageRecordKeepsItReversible() {
        ReciteStoreMapper store = mock(ReciteStoreMapper.class);
        // 旧 6 轮阶梯下已到 stage 4 的在途记录，新阶梯 {3,8,20} 视其为等效毕业
        ReciteRecord record = recordAtStage(4);
        LocalDate dueDate = record.getDueDate();
        when(store.selectRecord(anyString(), anyLong(), anyLong())).thenReturn(record);
        stubEmptyToday(store);
        SubjectReciteServiceImpl service = service(store);

        Map<String, Object> result = service.complete(
                ReciteSubject.HISTORY, 7L, 1L, 100.0, 70.0, 100.0);

        // 重复通过只更新分数：不推进 stage、不写死 graduated、不动排期字段，
        // 轮数调回后记录才能凭 stage/due_date 自动回归复习池（等效毕业必须可逆）
        assertEquals(false, result.get("graduated"));
        assertEquals(4, result.get("stage"));
        assertEquals("learning", record.getStatus());
        assertEquals(4, record.getReviewCount());
        assertEquals(dueDate, record.getDueDate());
        verify(store).updateRecordById(anyString(), same(record));
    }

    @Test
    void listMarksBeyondStageRecordsAsGraduated() {
        ReciteStoreMapper store = mock(ReciteStoreMapper.class);
        RecitePoint point = new RecitePoint();
        point.setId(1L);
        when(store.selectPointsPage(anyString(), anyInt(), anyInt())).thenReturn(List.of(point));
        when(store.countTotalPoints(anyString())).thenReturn(1);
        when(store.selectRecord(anyString(), anyLong(), anyLong())).thenReturn(recordAtStage(5));

        SubjectReciteServiceImpl service = service(store);
        Map<String, Object> result = service.getPoints(ReciteSubject.BIOLOGY, 7L, 1, 20);

        Map<String, Object> item = (Map<String, Object>) ((List<?>) result.get("list")).get(0);
        assertEquals("graduated", item.get("status"));
        assertEquals(5, item.get("stage"));
    }

    // ---- helpers ----

    private SubjectReciteServiceImpl service(ReciteStoreMapper store) {
        CoinService coinService = mock(CoinService.class);
        when(coinService.hasReward(anyInt(), anyString(), anyString())).thenReturn(true);
        CoinSettingService settings = mock(CoinSettingService.class);
        when(settings.getValue(anyString(), anyInt()))
                .thenAnswer(invocation -> invocation.getArgument(1));
        return new SubjectReciteServiceImpl(store, coinService, settings);
    }

    private void stubProgressCounts(ReciteStoreMapper store) {
        when(store.selectDueRecords(anyString(), anyLong(), any(LocalDate.class), anyInt()))
                .thenReturn(List.of());
        when(store.countTotalPoints(anyString())).thenReturn(0);
        when(store.countLearning(anyString(), anyLong())).thenReturn(0);
        when(store.countGraduated(anyString(), anyLong())).thenReturn(0);
        when(store.countLearningBeyondStage(anyString(), anyLong(), anyInt())).thenReturn(0);
        when(store.countLearnedToday(anyString(), anyLong(), any(LocalDate.class))).thenReturn(0);
        when(store.countReviewedToday(anyString(), anyLong(), any(LocalDate.class))).thenReturn(0);
    }

    private void stubEmptyToday(ReciteStoreMapper store) {
        stubProgressCounts(store);
        when(store.selectUnfinishedNew(anyString(), anyString(), anyLong())).thenReturn(List.of());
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
