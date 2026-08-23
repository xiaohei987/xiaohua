package com.xiaohua.classapp.service;

import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.AntiCheatEventRequest;
import com.xiaohua.classapp.entity.AntiCheatEvent;
import com.xiaohua.classapp.entity.AntiCheatSession;
import com.xiaohua.classapp.entity.HistoryRecitePoint;
import com.xiaohua.classapp.mapper.*;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDateTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AntiCheatServiceTest {
    @Mock AntiCheatSessionMapper sessionMapper;
    @Mock AntiCheatEventMapper eventMapper;
    @Mock AntiCheatProctorMapper proctorMapper;
    @Mock AntiCheatSpeechResultMapper speechResultMapper;
    @Mock AppSettingService appSettingService;
    @Mock UserMapper userMapper;
    @Mock HistoryRecitePointMapper historyPointMapper;
    @Mock GeographyRecitePointMapper geographyPointMapper;
    @Mock PoliticsRecitePointMapper politicsPointMapper;
    @Mock BiologyRecitePointMapper biologyPointMapper;
    @Mock AntiCheatNotificationService notificationService;

    private AntiCheatService service;

    @BeforeAll
    static void initializeMybatisMetadata() {
        TableInfoHelper.initTableInfo(
                new MapperBuilderAssistant(new MybatisConfiguration(), "anti-cheat-test"),
                AntiCheatSession.class);
    }

    @BeforeEach
    void setUp() {
        service = new AntiCheatService(sessionMapper, eventMapper, proctorMapper,
                speechResultMapper, appSettingService, userMapper,
                historyPointMapper, geographyPointMapper, politicsPointMapper,
                biologyPointMapper, notificationService);
    }

    @Test
    void startSnapshotsConfiguredLimitAndAbandonsPreviousSession() {
        HistoryRecitePoint point = new HistoryRecitePoint();
        point.setId(9L);
        when(historyPointMapper.selectById(9L)).thenReturn(point);
        when(appSettingService.getString("anti_cheat_max_violations", "3")).thenReturn("5");

        var result = service.start(1L, "history", 9L);

        assertEquals(5, result.get("maxViolations"));
        verify(sessionMapper).update(isNull(), any());
        verify(sessionMapper).insert(any(AntiCheatSession.class));
    }

    @Test
    void thirdUniqueEventTerminatesAndDuplicateDoesNotIncrement() {
        AntiCheatSession session = activeSession();
        when(sessionMapper.selectForUpdate("s1")).thenReturn(session);
        when(proctorMapper.selectByStudentUserId(1L)).thenReturn(List.of());
        when(eventMapper.selectByEventId(anyString())).thenReturn(null);
        when(eventMapper.insert(any(AntiCheatEvent.class))).thenAnswer(invocation -> {
            AntiCheatEvent event = invocation.getArgument(0);
            event.setId((long) session.getViolationCount());
            return 1;
        });

        service.recordEvent(1L, "s1", event("e1"));
        service.recordEvent(1L, "s1", event("e2"));
        var third = service.recordEvent(1L, "s1", event("e3"));

        assertEquals(true, third.get("terminated"));
        assertEquals(3, session.getViolationCount());
        assertEquals("terminated", session.getStatus());

        AntiCheatEvent duplicate = new AntiCheatEvent();
        duplicate.setEventId("e3");
        duplicate.setSessionId("s1");
        duplicate.setUserId(1L);
        duplicate.setActionTaken("terminated");
        when(eventMapper.selectByEventId("e3")).thenReturn(duplicate);
        var duplicateResult = service.recordEvent(1L, "s1", event("e3"));
        assertEquals(3, duplicateResult.get("violationCount"));
    }

    @Test
    void expiredSessionCannotAcceptEvents() {
        AntiCheatSession session = activeSession();
        session.setExpiresAt(LocalDateTime.now().minusMinutes(1));
        when(sessionMapper.selectForUpdate("s1")).thenReturn(session);
        when(eventMapper.selectByEventId("expired-event")).thenReturn(null);

        BusinessException error = assertThrows(BusinessException.class,
                () -> service.recordEvent(1L, "s1", event("expired-event")));
        assertEquals(409, error.getCode());
        assertEquals("expired", session.getStatus());
    }

    @Test
    void multiWindowEventCountsAsViolation() {
        AntiCheatSession session = activeSession();
        when(sessionMapper.selectForUpdate("s1")).thenReturn(session);
        when(proctorMapper.selectByStudentUserId(1L)).thenReturn(List.of());
        when(eventMapper.selectByEventId("split-event")).thenReturn(null);

        AntiCheatEventRequest request = event("split-event");
        request.setEventType("multi_window");
        service.recordEvent(1L, "s1", request);

        assertEquals(1, session.getViolationCount());
        verify(eventMapper).insert(argThat((AntiCheatEvent event) ->
                "multi_window".equals(event.getEventType())
                        && event.getViolationNumber() == 1));
    }

    private AntiCheatSession activeSession() {
        AntiCheatSession session = new AntiCheatSession();
        session.setSessionId("s1");
        session.setUserId(1L);
        session.setSubject("history");
        session.setPointId(9L);
        session.setMaxViolations(3);
        session.setViolationCount(0);
        session.setStatus("active");
        session.setExpiresAt(LocalDateTime.now().plusHours(1));
        return session;
    }

    private AntiCheatEventRequest event(String id) {
        AntiCheatEventRequest request = new AntiCheatEventRequest();
        request.setEventId(id);
        request.setEventType("app_switch");
        request.setClientOccurredAt(LocalDateTime.now().toString());
        return request;
    }
}
