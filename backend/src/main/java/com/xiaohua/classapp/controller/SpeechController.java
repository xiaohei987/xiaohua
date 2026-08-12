package com.xiaohua.classapp.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.ApiResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;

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

            ProcessBuilder pb = new ProcessBuilder(
                pythonCmd,
                scriptPath,
                audioFile.toAbsolutePath().toString()
            );
            pb.environment().put("SENSEVOICE_MODEL_DIR", modelDir);
            // stderr 用于模型/依赖日志，不能混入脚本 stdout 的 JSON 结果。
            pb.redirectErrorStream(false);
            Process process = pb.start();

            // 并行读取两个流，避免 Python/onnx 日志较多时造成进程阻塞。
            CompletableFuture<String> stdoutFuture = CompletableFuture.supplyAsync(
                () -> readProcessStream(process.getInputStream()));
            CompletableFuture<String> stderrFuture = CompletableFuture.supplyAsync(
                () -> readProcessStream(process.getErrorStream()));

            int exitCode = process.waitFor();
            String stdout = stdoutFuture.join();
            String stderr = stderrFuture.join();
            log.info("语音识别: 脚本退出码={}, stdout={}", exitCode, truncate(stdout));
            if (!stderr.isBlank()) {
                log.debug("语音识别: stderr={}", truncate(stderr));
            }

            Map<String, Object> result = parseJsonResult(stdout);
            if (Boolean.TRUE.equals(result.get("success"))) {
                log.info("语音识别: 成功 -> {}", result.get("text"));
                return ApiResponse.ok(result);
            }

            String error = String.valueOf(result.getOrDefault("error", "识别失败"));
            log.warn("语音识别: 失败 -> {}", error);
            return ApiResponse.fail(500, error);
        } catch (Exception e) {
            log.error("语音识别: 异常 -> {}", e.getMessage(), e);
            return ApiResponse.fail(500, "语音识别失败: " + e.getMessage());
        } finally {
            if (audioFile != null) {
                try { Files.deleteIfExists(audioFile); } catch (Exception ignored) {}
            }
        }
    }

    private String readProcessStream(InputStream input) {
        try (input) {
            return new String(input.readAllBytes(), StandardCharsets.UTF_8);
        } catch (IOException e) {
            return "";
        }
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> parseJsonResult(String stdout) throws IOException {
        String trimmed = stdout == null ? "" : stdout.trim();
        if (trimmed.isEmpty()) {
            throw new IOException("语音脚本没有输出 JSON 结果");
        }
        try {
            return objectMapper.readValue(trimmed, Map.class);
        } catch (IOException ignored) {
            // 兼容旧云端脚本或依赖向 stdout 输出诊断信息的情况，取最后一行 JSON。
            String[] lines = trimmed.split("\\R");
            for (int i = lines.length - 1; i >= 0; i--) {
                String line = lines[i].trim();
                if (line.startsWith("{") && line.endsWith("}")) {
                    try {
                        return objectMapper.readValue(line, Map.class);
                    } catch (IOException ignoredLine) {
                        // 继续向前寻找脚本结果。
                    }
                }
            }
            throw new IOException("语音脚本输出不是有效 JSON: " + truncate(trimmed));
        }
    }

    private String truncate(String value) {
        if (value == null) return "";
        String normalized = value.replaceAll("\\s+", " ").trim();
        return normalized.length() <= 2000 ? normalized : normalized.substring(0, 2000) + "...";
    }
}
