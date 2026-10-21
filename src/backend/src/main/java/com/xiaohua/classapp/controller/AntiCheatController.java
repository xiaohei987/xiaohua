package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.dto.AntiCheatEventRequest;
import com.xiaohua.classapp.dto.AntiCheatSessionStartRequest;
import com.xiaohua.classapp.service.AntiCheatService;
import com.xiaohua.classapp.service.SpeechRecognitionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@RestController
@RequestMapping("/api/anti-cheat")
@RequiredArgsConstructor
public class AntiCheatController {
    private final AntiCheatService antiCheatService;
    private final SpeechRecognitionService speechRecognitionService;

    @PostMapping("/sessions")
    public ApiResponse<Map<String, Object>> start(@Valid @RequestBody AntiCheatSessionStartRequest request) {
        return ApiResponse.ok(antiCheatService.start(currentUserId(), request.getSubject(), request.getPointId()));
    }

    @PostMapping("/sessions/{sessionId}/events")
    public ApiResponse<Map<String, Object>> event(@PathVariable String sessionId,
                                                   @Valid @RequestBody AntiCheatEventRequest request) {
        return ApiResponse.ok(antiCheatService.recordEvent(currentUserId(), sessionId, request));
    }

    @PostMapping("/sessions/{sessionId}/speech/recognize")
    public ApiResponse<Map<String, Object>> speech(@PathVariable String sessionId,
                                                    @RequestParam("audio") MultipartFile audio) {
        Map<String, Object> recognized = speechRecognitionService.recognize(audio);
        String text = String.valueOf(recognized.getOrDefault("text", ""));
        return ApiResponse.ok(antiCheatService.storeSpeechResult(currentUserId(), sessionId, text));
    }

    @PostMapping("/sessions/{sessionId}/abandon")
    public ApiResponse<Void> abandon(@PathVariable String sessionId) {
        antiCheatService.abandon(currentUserId(), sessionId);
        return ApiResponse.ok(null);
    }

    private Long currentUserId() {
        return Long.valueOf(SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString());
    }
}
