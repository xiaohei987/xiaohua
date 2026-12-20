package com.xiaohua.classapp.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.xiaohua.classapp.common.BusinessException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.Semaphore;
import java.util.concurrent.TimeUnit;

@Slf4j
@Service
public class SpeechRecognitionService {
    @Value("${xiaohua.file.upload-dir:uploads}") private String uploadDir;
    @Value("${xiaohua.speech.python-cmd:python3}") private String pythonCmd;
    @Value("${xiaohua.speech.script-path:/opt/xiaohua/scripts/speech_recognize.py}") private String scriptPath;
    @Value("${xiaohua.speech.model-dir:/opt/xiaohua/sensevoice}") private String modelDir;
    private final ObjectMapper objectMapper = new ObjectMapper();

    /** 识别进程并发上限：每个请求都会加载 ASR 模型（重 CPU/内存），不限并发会打满服务器 */
    private static final int MAX_CONCURRENT_RECOGNITIONS = 2;
    private final Semaphore recognitionSlots = new Semaphore(MAX_CONCURRENT_RECOGNITIONS);

    /** 允许的音频扩展名；扩展名取自客户端文件名，必须白名单校验，防止携带路径字符 */
    private static final Set<String> ALLOWED_AUDIO_EXTS =
            Set.of(".m4a", ".wav", ".mp3", ".aac", ".ogg", ".amr", ".webm");

    /** 从原始文件名提取白名单内的小写扩展名；缺失或非法时回退 .m4a。 */
    private static String sanitizeAudioExt(String originalFilename) {
        if (originalFilename != null && originalFilename.contains(".")) {
            String ext = originalFilename
                    .substring(originalFilename.lastIndexOf('.'))
                    .toLowerCase(Locale.ROOT);
            if (ALLOWED_AUDIO_EXTS.contains(ext)) {
                return ext;
            }
        }
        return ".m4a";
    }

    public Map<String, Object> recognize(MultipartFile audio) {
        Path audioFile = null;
        boolean acquired = false;
        try {
            acquired = recognitionSlots.tryAcquire();
            if (!acquired) {
                throw new BusinessException(429, "识别排队已满，请稍后重试");
            }
            Path uploadPath = Path.of(uploadDir, "speech").toAbsolutePath();
            Files.createDirectories(uploadPath);
            String originalFilename = audio.getOriginalFilename();
            String ext = sanitizeAudioExt(originalFilename);
            audioFile = uploadPath.resolve(UUID.randomUUID() + ext);
            audio.transferTo(audioFile.toFile());
            ProcessBuilder pb = new ProcessBuilder(pythonCmd, scriptPath, audioFile.toString());
            pb.environment().put("SENSEVOICE_MODEL_DIR", modelDir);
            pb.redirectErrorStream(false);
            Process process = pb.start();
            CompletableFuture<String> stdout = CompletableFuture.supplyAsync(() -> read(process.getInputStream()));
            CompletableFuture<String> stderr = CompletableFuture.supplyAsync(() -> read(process.getErrorStream()));
            // 无限等待的子进程会永久占用请求线程与并发槽，必须带超时强杀
            if (!process.waitFor(60, TimeUnit.SECONDS)) {
                process.destroyForcibly();
                throw new BusinessException(504, "语音识别超时，请重试");
            }
            int exitCode = process.exitValue();
            String output = stdout.join();
            String errorOutput = stderr.join();
            if (!errorOutput.isBlank()) log.debug("语音识别 stderr={}", truncate(errorOutput));
            log.info("语音识别: exitCode={}, stdout={}", exitCode, truncate(output));
            Map<String, Object> result = parse(output);
            if (Boolean.TRUE.equals(result.get("success"))) return result;
            throw new BusinessException(500, String.valueOf(result.getOrDefault("error", "识别失败")));
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("语音识别失败", e);
            throw new BusinessException(500, "语音识别失败: " + e.getMessage());
        } finally {
            if (acquired) recognitionSlots.release();
            if (audioFile != null) try { Files.deleteIfExists(audioFile); } catch (Exception ignored) {}
        }
    }

    private String read(InputStream input) {
        try (input) { return new String(input.readAllBytes(), StandardCharsets.UTF_8); }
        catch (IOException e) { return ""; }
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> parse(String stdout) throws IOException {
        String trimmed = stdout == null ? "" : stdout.trim();
        if (trimmed.isEmpty()) throw new IOException("语音脚本没有输出 JSON 结果");
        try { return objectMapper.readValue(trimmed, Map.class); }
        catch (IOException ignored) {
            String[] lines = trimmed.split("\\R");
            for (int i = lines.length - 1; i >= 0; i--) {
                String line = lines[i].trim();
                if (line.startsWith("{") && line.endsWith("}")) {
                    try { return objectMapper.readValue(line, Map.class); } catch (IOException ignoredLine) {}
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
