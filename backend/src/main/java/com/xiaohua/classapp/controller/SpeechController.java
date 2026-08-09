package com.xiaohua.classapp.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.ApiResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.*;
import java.nio.file.*;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/speech")
public class SpeechController {

    private static final Logger log = LoggerFactory.getLogger(SpeechController.class);

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    @Value("${xiaohua.speech.python-cmd:python3}")
    private String pythonCmd;

    @Value("${xiaohua.speech.script-path:/opt/xiaohua/scripts/speech_recognize.py}")
    private String scriptPath;

    @Value("${xiaohua.speech.model-dir:/opt/xiaohua/sensevoice}")
    private String modelDir;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @PostMapping("/recognize")
    public ApiResponse<Map<String, Object>> recognize(@RequestParam("audio") MultipartFile audio) {
        Path audioFile = null;
        try {
            // 保存上传的音频
            Path uploadPath = Path.of(uploadDir, "speech").toAbsolutePath();
            Files.createDirectories(uploadPath);
            String originalFilename = audio.getOriginalFilename();
            String ext = (originalFilename != null && originalFilename.contains("."))
                ? originalFilename.substring(originalFilename.lastIndexOf("."))
                : ".m4a";
            String filename = UUID.randomUUID() + ext;
            audioFile = uploadPath.resolve(filename);
            audio.transferTo(audioFile.toFile());
            log.info("语音识别: 收到文件 {} ({} bytes)", originalFilename, audio.getSize());

            // 调用 Python 脚本识别
            ProcessBuilder pb = new ProcessBuilder(
                pythonCmd,
                scriptPath,
                audioFile.toAbsolutePath().toString()
            );
            // 通过环境变量传模型目录，保持脚本 argv[1]=音频路径 的约定不变（云端旧脚本兼容）
            pb.environment().put("SENSEVOICE_MODEL_DIR", modelDir);
            pb.redirectErrorStream(true);
            Process process = pb.start();

            // 读取输出
            StringBuilder output = new StringBuilder();
            try (BufferedReader reader = new BufferedReader(
                    new InputStreamReader(process.getInputStream()))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    output.append(line);
                }
            }

            int exitCode = process.waitFor();
            log.info("语音识别: 脚本退出码={}, 输出={}", exitCode, output.toString());

            @SuppressWarnings("unchecked")
            Map<String, Object> result = objectMapper.readValue(
                output.toString(), Map.class);

            if (Boolean.TRUE.equals(result.get("success"))) {
                log.info("语音识别: 成功 -> {}", result.get("text"));
                return ApiResponse.ok(result);
            } else {
                String error = (String) result.getOrDefault("error", "识别失败");
                log.warn("语音识别: 失败 -> {}", error);
                return ApiResponse.fail(500, error);
            }
        } catch (Exception e) {
            log.error("语音识别: 异常 -> {}", e.getMessage(), e);
            return ApiResponse.fail(500, "语音识别失败: " + e.getMessage());
        } finally {
            // 清理音频文件
            if (audioFile != null) {
                try { Files.deleteIfExists(audioFile); } catch (Exception ignored) {}
            }
        }
    }
}
