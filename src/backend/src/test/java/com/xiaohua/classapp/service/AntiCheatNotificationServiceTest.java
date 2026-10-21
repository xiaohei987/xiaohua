package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.AntiCheatEvent;
import com.xiaohua.classapp.mapper.AntiCheatEventMapper;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class AntiCheatNotificationServiceTest {
    @Test
    void failedWecomSendOnlyMarksAuditAndDoesNotThrow() {
        WeComAppService weComAppService = mock(WeComAppService.class);
        AntiCheatEventMapper eventMapper = mock(AntiCheatEventMapper.class);
        AntiCheatEvent event = new AntiCheatEvent();
        event.setId(7L);
        event.setNotificationStatus("pending");
        when(eventMapper.selectById(7L)).thenReturn(event);
        when(weComAppService.trySendTextToUser("message", "p1|p2")).thenReturn(false);

        new AntiCheatNotificationService(weComAppService, eventMapper)
                .send(7L, "message", "p1|p2");

        assertEquals("failed", event.getNotificationStatus());
        verify(eventMapper).updateById(event);
    }
}
