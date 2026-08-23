package com.xiaohua.classapp.service;

import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.ProtectedReciteCompletionRequest;
import com.xiaohua.classapp.entity.AntiCheatSession;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.*;

class ProtectedReciteCompletionServiceTest {
    private AntiCheatService antiCheatService;
    private HistoryReciteService historyService;
    private ProtectedReciteCompletionService service;

    @BeforeEach
    void setUp() {
        antiCheatService = mock(AntiCheatService.class);
        historyService = mock(HistoryReciteService.class);
        service = new ProtectedReciteCompletionService(
                antiCheatService,
                mock(ProtectedReciteGrader.class),
                historyService,
                mock(GeographyReciteService.class),
                mock(PoliticsReciteService.class),
                mock(BiologyReciteService.class));
    }

    @Test
    void terminatedSessionCannotAdvanceProgress() {
        AntiCheatSession session = session();
        ProtectedReciteCompletionRequest request = request();
        when(antiCheatService.ownedSession("s1", 1L, true)).thenReturn(session);
        doThrow(new BusinessException(409, "本次闯关已因违规终止"))
                .when(antiCheatService).ensureActive(session);

        assertThrows(BusinessException.class,
                () -> service.complete(1L, "history", request));
        verifyNoInteractions(historyService);
    }

    @Test
    void mismatchedPointCannotAdvanceProgress() {
        AntiCheatSession session = session();
        ProtectedReciteCompletionRequest request = request();
        request.setPointId(10L);
        when(antiCheatService.ownedSession("s1", 1L, true)).thenReturn(session);

        assertThrows(BusinessException.class,
                () -> service.complete(1L, "history", request));
        verifyNoInteractions(historyService);
    }

    private AntiCheatSession session() {
        AntiCheatSession session = new AntiCheatSession();
        session.setSessionId("s1");
        session.setUserId(1L);
        session.setSubject("history");
        session.setPointId(9L);
        session.setStatus("active");
        return session;
    }

    private ProtectedReciteCompletionRequest request() {
        ProtectedReciteCompletionRequest request = new ProtectedReciteCompletionRequest();
        request.setSessionId("s1");
        request.setPointId(9L);
        request.setSpeechResultId("speech-1");
        return request;
    }
}
