package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.entity.MathVideoImageCache;
import com.xiaohua.classapp.mapper.MathVideoImageCacheMapper;
import com.xiaohua.classapp.service.AiService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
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
import java.util.Locale;

/**
 * 政治考试题配图生成：调生图 API 生成教材插图风格的情境图，
 * 落盘到 uploads/politics_exam_images，并复用 math_video_image_cache 表做30天缓存
 * （videoId 记为 politics-exam，由 MathVideoImageServiceImpl 的定时任务统一清理）。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PoliticsExamImageService {

    private static final int CACHE_DAYS = 30;
    private static final String IMAGE_MODEL = "gpt-image-2";
    private static final String IMAGE_DIRECTORY = "politics_exam_images";
    private static final String CACHE_OWNER = "politics-exam";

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
            throw new IllegalStateException("无法创建政治题图片目录: " + imageRoot, e);
        }
    }

    public String getOrGenerate(String questionId, String questionContent, String imagePrompt) {
        if (questionId == null || questionId.isBlank()) throw new IllegalArgumentException("questionId不能为空");
        if (questionContent == null || questionContent.isBlank()) throw new IllegalArgumentException("题目内容不能为空");
        if (imagePrompt == null || imagePrompt.isBlank()) throw new IllegalArgumentException("图片提示词不能为空");

        String prompt = buildPrompt(questionContent, imagePrompt);
        String cacheKey = sha256(questionId + "\n" + questionContent + "\n" + prompt + "\n"
                + IMAGE_MODEL + "\n1024x1024\nmedium");

        MathVideoImageCache cached = cacheMapper.selectValidByCacheKey(cacheKey);
        if (cached != null) {
            Path cachedPath = resolveSafePath(cached.getImagePath());
            if (Files.exists(cachedPath)) {
                log.info("政治题图片命中30天缓存: questionId={}, path={}", questionId, cached.getImagePath());
                return cached.getImagePath();
            }
            cacheMapper.deleteByIdValue(cached.getId());
        }

        log.info("政治题图片未命中缓存，准备调用生图 API: questionId={}", questionId);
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
            throw new RuntimeException("政治题图片保存失败", e);
        }

        String imagePath = "/api/file/download/" + IMAGE_DIRECTORY + "/" + filename;
        MathVideoImageCache cache = new MathVideoImageCache();
        cache.setCacheKey(cacheKey);
        cache.setVideoId(CACHE_OWNER);
        cache.setQuestionHash(sha256(questionContent));
        cache.setPromptHash(sha256(prompt));
        cache.setModel(IMAGE_MODEL);
        cache.setImagePath(imagePath);
        cache.setMimeType(result.mimeType());
        cache.setExpiresAt(LocalDateTime.now().plusDays(CACHE_DAYS));
        cache.setCreatedAt(LocalDateTime.now());
        try {
            cacheMapper.insert(cache);
        } catch (Exception e) {
            log.warn("政治题图片缓存写入失败，继续返回图片: {}", e.getMessage());
        }
        log.info("政治题图片生成并保存成功: questionId={}, path={}, bytes={}",
                questionId, imagePath, result.bytes().length);
        return imagePath;
    }

    private String buildPrompt(String questionContent, String imagePrompt) {
        return "请根据下面的初中道德与法治试题生成一张情境插图。\n"
                + "题目内容：" + questionContent + "\n"
                + "画面要求：" + imagePrompt + "\n"
                + "要求：人教版初中《道德与法治》教材插图风格，温和明亮的卡通插画，色彩温暖，"
                + "人物形象健康自然、积极向上，符合社会主义核心价值观；"
                + "禁止出现任何文字、字母、数字、对话气泡中的文字或答案信息；"
                + "图片仅作情境示意，题目关键信息以题干文字为准。";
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
}
