package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.service.SpeechRecognitionService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@RestController
@RequestMapping("/api/speech")
@RequiredArgsConstructor
public class SpeechController {
    private final SpeechRecognitionService speechRecognitionService;

    @PostMapping("/recognize")
    public ApiResponse<Map<String, Object>> recognize(@RequestParam("audio") MultipartFile audio) {
        return ApiResponse.ok(speechRecognitionService.recognize(audio));
    }
}
