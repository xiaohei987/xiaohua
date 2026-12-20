package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.AntiCheatEvent;
import com.xiaohua.classapp.mapper.AntiCheatEventMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AntiCheatNotificationService {
    private final WeComAppService weComAppService;
    private final AntiCheatEventMapper eventMapper;

    @Async
    public void send(Long eventId, String message, String recipients) {
        AntiCheatEvent event = eventMapper.selectById(eventId);
        if (event == null || recipients == null || recipients.isBlank()) return;
        boolean sent = weComAppService.trySendTextToUser(message, recipients);
        event.setNotificationStatus(sent ? "sent" : "failed");
        eventMapper.updateById(event);
    }
}
