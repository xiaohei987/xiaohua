package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.entity.MathVideoImageCache;
import com.xiaohua.classapp.mapper.MathVideoImageCacheMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.MathVideoImageService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.LocalDateTime;
import java.util.HexFormat;
import java.util.List;
import java.util.Locale;

@Slf4j
@Service
@RequiredArgsConstructor
public class MathVideoImageServiceImpl implements MathVideoImageService {

    private static final int CACHE_DAYS = 30;
    private static final String IMAGE_MODEL = "gpt-image-2";
    private static final String IMAGE_DIRECTORY = "math_quiz_images";

    private final AiService aiService;
    private final MathVideoImageCacheMapper cacheMapper;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    private Path imageRoot;

    @PostConstruct
    public void init() {
        imageRoot = Paths.get(uploadDir).toAbsolutePath().normalize().resolve(IMAGE_DIRECTORY);
        try {
            Files.createDirectories(imageRoot);
        } catch (IOException e) {
            throw new IllegalStateException("无法创建数学题图片目录: " + imageRoot, e);
        }
    }

    @Override
    public String getOrGenerate(String videoId, String questionContent, String imagePrompt) {
        if (videoId == null || videoId.isBlank()) throw new IllegalArgumentException("videoId不能为空");
        if (questionContent == null || questionContent.isBlank()) throw new IllegalArgumentException("题目内容不能为空");
        if (imagePrompt == null || imagePrompt.isBlank()) throw new IllegalArgumentException("图片提示词不能为空");

        String prompt = buildPrompt(questionContent, imagePrompt);
        String questionHash = sha256(questionContent);
        String promptHash = sha256(prompt);
        String cacheKey = sha256(videoId + "\n" + questionContent + "\n" + prompt + "\n"
                + IMAGE_MODEL + "\n1024x1024\nmedium");

        MathVideoImageCache cached = cacheMapper.selectValidByCacheKey(cacheKey);
        if (cached != null) {
            Path cachedPath = resolveSafePath(cached.getImagePath());
            if (Files.exists(cachedPath)) {
                log.info("数学题图片命中30天缓存: videoId={}, path={}", videoId, cached.getImagePath());
                return cached.getImagePath();
            }
            cacheMapper.deleteByIdValue(cached.getId());
        }

        log.info("数学题图片未命中缓存，准备调用生图 API: videoId={}, questionHash={}",
                videoId, questionHash);
        AiService.ImageResult result = aiService.generateImage(prompt);
        String extension = extensionFor(result.mimeType());
        String filename = cacheKey + extension;
        Path target = imageRoot.resolve(filename).normalize();
        if (!target.startsWith(imageRoot)) {
            throw new IllegalStateException("图片路径非法");
        }
        try {
            Files.write(target, result.bytes());
        } catch (IOException e) {
            throw new RuntimeException("数学题图片保存失败", e);
        }

        String imagePath = "/api/file/download/" + IMAGE_DIRECTORY + "/" + filename;
        MathVideoImageCache cache = new MathVideoImageCache();
        cache.setCacheKey(cacheKey);
        cache.setVideoId(videoId);
        cache.setQuestionHash(questionHash);
        cache.setPromptHash(promptHash);
        cache.setModel(IMAGE_MODEL);
        cache.setImagePath(imagePath);
        cache.setMimeType(result.mimeType());
        cache.setExpiresAt(LocalDateTime.now().plusDays(CACHE_DAYS));
        cache.setCreatedAt(LocalDateTime.now());
        try {
            cacheMapper.insert(cache);
        } catch (Exception e) {
            // 并发请求可能同时生成同一张图；保留已保存文件，后续请求仍可复用。
            log.warn("数学题图片缓存写入失败，继续返回图片: {}", e.getMessage());
        }
        log.info("数学题图片生成并保存成功: videoId={}, path={}, bytes={}",
                videoId, imagePath, result.bytes().length);
        return imagePath;
    }

    private String buildPrompt(String questionContent, String imagePrompt) {
        return "请根据下面的初中数学题生成一张简洁、清晰的数学示意图。\n"
                + "题目内容：" + questionContent + "\n"
                + "图形要求：" + imagePrompt + "\n"
                + "要求：白色背景、黑色或深色线条、教材风格；只表现图形结构和空间关系；"
                + "禁止出现任何数字、字母、角度、公式、文字、答案或刻度；"
                + "不要自行补充题目没有给出的关系。图片仅作视觉示意，题目中的关键数据以题干为准。";
    }

    private Path resolveSafePath(String imagePath) {
        String prefix = "/api/file/download/";
        String relative = imagePath != null && imagePath.startsWith(prefix)
                ? imagePath.substring(prefix.length()) : "";
        Path root = Paths.get(uploadDir).toAbsolutePath().normalize();
        Path resolved = root.resolve(relative).normalize();
        if (!resolved.startsWith(root)) throw new IllegalStateException("缓存图片路径非法");
        return resolved;
    }

    private String extensionFor(String mimeType) {
        String normalized = mimeType == null ? "" : mimeType.toLowerCase(Locale.ROOT);
        if (normalized.contains("jpeg") || normalized.contains("jpg")) return ".jpg";
        if (normalized.contains("webp")) return ".webp";
        return ".png";
    }

    private String sha256(String value) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(value.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256不可用", e);
        }
    }

    @Scheduled(cron = "0 0 3 * * ?")
    public void cleanExpiredImages() {
        List<MathVideoImageCache> expired = cacheMapper.selectExpired();
        for (MathVideoImageCache cache : expired) {
            try {
                Files.deleteIfExists(resolveSafePath(cache.getImagePath()));
            } catch (IOException | RuntimeException e) {
                log.warn("删除过期数学题图片失败: path={}, error={}", cache.getImagePath(), e.getMessage());
            }
            cacheMapper.deleteByIdValue(cache.getId());
        }
        if (!expired.isEmpty()) log.info("清理过期数学题图片: {}张", expired.size());
    }
}
