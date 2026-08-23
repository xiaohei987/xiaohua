package com.xiaohua.classapp.service;

import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.ProtectedReciteCompletionRequest;
import com.xiaohua.classapp.entity.AntiCheatSession;
import com.xiaohua.classapp.entity.AntiCheatSpeechResult;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Objects;

@Service
@RequiredArgsConstructor
public class ProtectedReciteCompletionService {
    private final AntiCheatService antiCheatService;
    private final ProtectedReciteGrader grader;
    private final HistoryReciteService historyReciteService;
    private final GeographyReciteService geographyReciteService;
    private final PoliticsReciteService politicsReciteService;
    private final BiologyReciteService biologyReciteService;

    @Transactional
    public Map<String, Object> complete(Long userId, String subject, ProtectedReciteCompletionRequest request) {
        AntiCheatSession session = antiCheatService.ownedSession(request.getSessionId(), userId, true);
        antiCheatService.ensureActive(session);
        if (!Objects.equals(subject, session.getSubject()) || !Objects.equals(request.getPointId(), session.getPointId())) {
            throw new BusinessException(400, "监考会话与当前知识点不匹配");
        }
        boolean table = antiCheatService.pointIsTable(subject, request.getPointId());
        String transcript = "";
        if (!table) {
            AntiCheatSpeechResult speech = antiCheatService.requireSpeechResult(request.getSpeechResultId(), session);
            transcript = speech.getTranscript();
        }
        ProtectedReciteGrader.Scores scores = grader.grade(
                antiCheatService.pointContent(subject, request.getPointId()), table,
                request.getFillAnswers(), transcript, request.getDictationAnswers());
        Map<String, Object> progress = switch (subject) {
            case "history" -> historyReciteService.complete(userId, request.getPointId(), scores.fillAccuracy(), scores.reciteAccuracy(), scores.dictationAccuracy());
            case "geography" -> geographyReciteService.complete(userId, request.getPointId(), scores.fillAccuracy(), scores.reciteAccuracy(), scores.dictationAccuracy());
            case "politics" -> politicsReciteService.complete(userId, request.getPointId(), scores.fillAccuracy(), scores.reciteAccuracy(), scores.dictationAccuracy());
            case "biology" -> biologyReciteService.complete(userId, request.getPointId(), scores.fillAccuracy(), scores.reciteAccuracy(), scores.dictationAccuracy());
            default -> throw new BusinessException(400, "不支持的科目");
        };
        antiCheatService.completeSession(session);
        Map<String, Object> result = new LinkedHashMap<>(progress);
        result.put("fillAccuracy", scores.fillAccuracy());
        result.put("reciteAccuracy", scores.reciteAccuracy());
        result.put("dictationAccuracy", scores.dictationAccuracy());
        result.put("antiCheatStatus", "completed");
        return result;
    }
}
