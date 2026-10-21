package com.xiaohua.classapp.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.common.ReciteSubject;
import com.xiaohua.classapp.dto.AntiCheatEventRequest;
import com.xiaohua.classapp.entity.*;
import com.xiaohua.classapp.mapper.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Service
@RequiredArgsConstructor
public class AntiCheatService {
    public static final Set<String> SUBJECTS = Set.of("history", "geography", "politics", "biology");
    public static final Set<String> EVENT_TYPES = Set.of("app_switch", "multi_window");

    private final AntiCheatSessionMapper sessionMapper;
    private final AntiCheatEventMapper eventMapper;
    private final AntiCheatProctorMapper proctorMapper;
    private final AntiCheatSpeechResultMapper speechResultMapper;
    private final AppSettingService appSettingService;
    private final UserMapper userMapper;
    private final ReciteStoreMapper reciteStoreMapper;
    private final AntiCheatNotificationService notificationService;

    @Transactional
    public Map<String, Object> start(Long userId, String subject, Long pointId) {
        validateSubjectAndPoint(subject, pointId);
        sessionMapper.update(null, new LambdaUpdateWrapper<AntiCheatSession>()
                .eq(AntiCheatSession::getUserId, userId)
                .eq(AntiCheatSession::getStatus, "active")
                .set(AntiCheatSession::getStatus, "abandoned")
                .set(AntiCheatSession::getCompletedAt, LocalDateTime.now()));

        int limit = parseLimit(appSettingService.getString("anti_cheat_max_violations", "3"));
        AntiCheatSession session = new AntiCheatSession();
        session.setSessionId(UUID.randomUUID().toString());
        session.setUserId(userId);
        session.setSubject(subject);
        session.setPointId(pointId);
        session.setMaxViolations(limit);
        session.setViolationCount(0);
        session.setStatus("active");
        session.setStartedAt(LocalDateTime.now());
        session.setExpiresAt(LocalDateTime.now().plusHours(24));
        sessionMapper.insert(session);
        return sessionView(session);
    }

    @Transactional
    public Map<String, Object> recordEvent(Long userId, String sessionId, AntiCheatEventRequest request) {
        if (!EVENT_TYPES.contains(request.getEventType())) {
            throw new BusinessException(400, "不支持的违规类型");
        }
        AntiCheatSession session = ownedSession(sessionId, userId, true);
        AntiCheatEvent duplicate = eventMapper.selectByEventId(request.getEventId());
        if (duplicate != null) {
            if (!Objects.equals(duplicate.getSessionId(), sessionId)
                    || !Objects.equals(duplicate.getUserId(), userId)) {
                throw new BusinessException(409, "事件ID已被其他监考会话使用");
            }
            return eventView(session, duplicate);
        }

        ensureActive(session);
        int count = session.getViolationCount() + 1;
        boolean terminated = count >= session.getMaxViolations();
        session.setViolationCount(count);
        if (terminated) {
            session.setStatus("terminated");
            session.setCompletedAt(LocalDateTime.now());
        }
        sessionMapper.updateById(session);

        String recipients = proctorMapper.selectByStudentUserId(userId).stream()
                .map(AntiCheatProctor::getProctorWecomUserid)
                .filter(value -> value != null && !value.isBlank())
                .distinct()
                .reduce((a, b) -> a + "|" + b).orElse("");

        AntiCheatEvent event = new AntiCheatEvent();
        event.setEventId(request.getEventId());
        event.setSessionId(sessionId);
        event.setUserId(userId);
        event.setEventType(request.getEventType());
        event.setClientOccurredAt(parseClientTime(request.getClientOccurredAt()));
        event.setReceivedAt(LocalDateTime.now());
        event.setViolationNumber(count);
        event.setActionTaken(terminated ? "terminated" : "warned");
        event.setProctorSnapshot(recipients);
        event.setNotificationStatus(recipients.isBlank() ? "skipped" : "pending");
        eventMapper.insert(event);

        if (!recipients.isBlank()) {
            String message = buildNotification(session, event);
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    notificationService.send(event.getId(), message, recipients);
                }
            });
        }
        return eventView(session, event);
    }

    @Transactional
    public void abandon(Long userId, String sessionId) {
        AntiCheatSession session = ownedSession(sessionId, userId, true);
        if ("active".equals(session.getStatus())) {
            session.setStatus("abandoned");
            session.setCompletedAt(LocalDateTime.now());
            sessionMapper.updateById(session);
        }
    }

    @Transactional
    public Map<String, Object> storeSpeechResult(Long userId, String sessionId, String transcript) {
        AntiCheatSession session = ownedSession(sessionId, userId, true);
        ensureActive(session);
        AntiCheatSpeechResult result = new AntiCheatSpeechResult();
        result.setSpeechResultId(UUID.randomUUID().toString());
        result.setSessionId(sessionId);
        result.setUserId(userId);
        result.setTranscript(transcript == null ? "" : transcript);
        result.setCreatedAt(LocalDateTime.now());
        speechResultMapper.insert(result);
        return Map.of("speechResultId", result.getSpeechResultId(), "text", result.getTranscript());
    }

    public AntiCheatSession ownedSession(String sessionId, Long userId, boolean lock) {
        AntiCheatSession session = lock
                ? sessionMapper.selectForUpdate(sessionId)
                : sessionMapper.selectById(sessionId);
        if (session == null || !Objects.equals(session.getUserId(), userId)) {
            throw new BusinessException(404, "监考会话不存在");
        }
        return session;
    }

    public void ensureActive(AntiCheatSession session) {
        if (session.getExpiresAt() != null && session.getExpiresAt().isBefore(LocalDateTime.now())) {
            session.setStatus("expired");
            session.setCompletedAt(LocalDateTime.now());
            sessionMapper.updateById(session);
            throw new BusinessException(409, "监考会话已过期，请重新开始");
        }
        if (!"active".equals(session.getStatus())) {
            throw new BusinessException(409,
                    "terminated".equals(session.getStatus()) ? "本次闯关已因违规终止" : "监考会话已结束");
        }
        if (session.getViolationCount() >= session.getMaxViolations()) {
            throw new BusinessException(409, "本次闯关已因违规终止");
        }
    }

    public AntiCheatSpeechResult requireSpeechResult(String id, AntiCheatSession session) {
        if (id == null || id.isBlank()) throw new BusinessException(400, "缺少受保护的语音识别结果");
        AntiCheatSpeechResult result = speechResultMapper.selectByResultId(id);
        if (result == null || !Objects.equals(result.getUserId(), session.getUserId())
                || !Objects.equals(result.getSessionId(), session.getSessionId())) {
            throw new BusinessException(400, "语音识别结果无效");
        }
        return result;
    }

    public void completeSession(AntiCheatSession session) {
        session.setStatus("completed");
        session.setCompletedAt(LocalDateTime.now());
        sessionMapper.updateById(session);
    }

    public String pointContent(String subject, Long pointId) {
        return point(subject, pointId).getContent();
    }

    public boolean pointIsTable(String subject, Long pointId) {
        Integer value = point(subject, pointId).getIsTable();
        return value != null && value == 1;
    }

    private void validateSubjectAndPoint(String subject, Long pointId) {
        if (!SUBJECTS.contains(subject)) throw new BusinessException(400, "仅支持历史、地理、政治、生物闯关");
        if (point(subject, pointId) == null) throw new BusinessException(404, "知识点不存在");
    }

    private RecitePoint point(String subject, Long pointId) {
        ReciteSubject reciteSubject = ReciteSubject.byId(subject);
        if (reciteSubject == null) throw new BusinessException(400, "不支持的科目");
        return reciteStoreMapper.selectPointById(reciteSubject.pointTable(), pointId);
    }

    private String pointTitle(String subject, Long pointId) {
        ReciteSubject reciteSubject = ReciteSubject.byId(subject);
        if (reciteSubject == null) return "未知知识点";
        RecitePoint point = reciteStoreMapper.selectPointById(reciteSubject.pointTable(), pointId);
        return point == null ? "未知知识点" : point.getTitle();
    }

    private Map<String, Object> sessionView(AntiCheatSession session) {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("sessionId", session.getSessionId());
        result.put("subject", session.getSubject());
        result.put("pointId", session.getPointId());
        result.put("maxViolations", session.getMaxViolations());
        result.put("violationCount", session.getViolationCount());
        result.put("status", session.getStatus());
        result.put("expiresAt", session.getExpiresAt().toString());
        return result;
    }

    private Map<String, Object> eventView(AntiCheatSession session, AntiCheatEvent event) {
        Map<String, Object> result = new LinkedHashMap<>(sessionView(session));
        result.put("eventId", event.getEventId());
        result.put("action", event.getActionTaken());
        result.put("terminated", "terminated".equals(session.getStatus()));
        return result;
    }

    private String buildNotification(AntiCheatSession session, AntiCheatEvent event) {
        User user = userMapper.selectById(session.getUserId());
        String name = user != null && user.getRealName() != null && !user.getRealName().isBlank()
                ? user.getRealName() : (user != null ? user.getUsername() : "用户" + session.getUserId());
        String accountLabel = user != null && "admin".equals(user.getRole()) ? "管理员测试账号" : "学生";
        String subjectName = Map.of("history", "历史", "geography", "地理",
                "politics", "政治", "biology", "生物").get(session.getSubject());
        String type = "multi_window".equals(event.getEventType()) ? "进入分屏模式" : "切换到其他应用";
        return "防作弊监考提醒\n"
                + accountLabel + "：" + name + "\n"
                + "科目：" + subjectName + "\n"
                + "知识点：" + pointTitle(session.getSubject(), session.getPointId()) + "\n"
                + "违规：" + type + "\n"
                + "次数：" + event.getViolationNumber() + "/" + session.getMaxViolations() + "\n"
                + "时间：" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss")) + "\n"
                + "处理：" + ("terminated".equals(event.getActionTaken()) ? "已终止本次闯关" : "已警告学生");
    }

    private int parseLimit(String value) {
        try {
            return Math.max(1, Math.min(10, Integer.parseInt(value)));
        } catch (Exception ignored) {
            return 3;
        }
    }

    private LocalDateTime parseClientTime(String value) {
        if (value == null || value.isBlank()) return null;
        try {
            return LocalDateTime.parse(value);
        } catch (Exception ignored) {
            return null;
        }
    }
}
