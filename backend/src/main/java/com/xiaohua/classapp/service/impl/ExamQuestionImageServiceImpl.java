package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.entity.ExamQuestionImageCache;
import com.xiaohua.classapp.mapper.ExamQuestionImageCacheMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.ExamQuestionImageService;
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
public class ExamQuestionImageServiceImpl implements ExamQuestionImageService {

    private static final int CACHE_DAYS = 30;
    private static final String IMAGE_MODEL = "gpt-image-2";
    private static final String IMAGE_DIRECTORY = "exam_question_images";

    private final AiService aiService;
    private final ExamQuestionImageCacheMapper cacheMapper;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    private Path imageRoot;

    @PostConstruct
    public void init() {
        imageRoot = Paths.get(uploadDir).toAbsolutePath().normalize().resolve(IMAGE_DIRECTORY);
        try {
            Files.createDirectories(imageRoot);
        } catch (IOException e) {
            throw new IllegalStateException("无法创建考试题图片目录: " + imageRoot, e);
        }
    }

    @Override
    public String getOrGenerate(String questionId, String questionContent, String imagePrompt, String imageType) {
        if (questionId == null || questionId.isBlank()) throw new IllegalArgumentException("questionId不能为空");
        if (questionContent == null || questionContent.isBlank()) throw new IllegalArgumentException("题目内容不能为空");
        if (imagePrompt == null || imagePrompt.isBlank()) throw new IllegalArgumentException("图片提示词不能为空");

        boolean scene = TYPE_SCENE.equals(imageType);
        String prompt = buildPrompt(questionContent, imagePrompt, scene);
        String questionHash = sha256(questionContent);
        String promptHash = sha256(prompt);
        // 随机卷题目的 questionId 每次都是新 UUID，缓存键只用题干+提示词，
        // 这样 AI 重复生成相同题目时可以复用历史图片
        String cacheKey = sha256(questionContent + "\n" + prompt + "\n"
                + IMAGE_MODEL + "\n1024x1024\nmedium");

        ExamQuestionImageCache cached = cacheMapper.selectValidByCacheKey(cacheKey);
        if (cached != null) {
            Path cachedPath = resolveSafePath(cached.getImagePath());
            if (Files.exists(cachedPath)) {
                log.info("考试题图片命中30天缓存: questionId={}, path={}", questionId, cached.getImagePath());
                return cached.getImagePath();
            }
            cacheMapper.deleteByIdValue(cached.getId());
        }

        log.info("考试题图片未命中缓存，准备调用生图 API: questionId={}, imageType={}",
                questionId, scene ? TYPE_SCENE : TYPE_GEOMETRY);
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
            throw new RuntimeException("考试题图片保存失败", e);
        }

        String imagePath = "/api/file/download/" + IMAGE_DIRECTORY + "/" + filename;
        ExamQuestionImageCache cache = new ExamQuestionImageCache();
        cache.setCacheKey(cacheKey);
        cache.setQuestionId(questionId);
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
            // 并发生成同一张图时可能冲突；保留已保存文件，后续请求仍可复用。
            log.warn("考试题图片缓存写入失败，继续返回图片: {}", e.getMessage());
        }
        log.info("考试题图片生成并保存成功: questionId={}, path={}, bytes={}",
                questionId, imagePath, result.bytes().length);
        return imagePath;
    }

    private String buildPrompt(String questionContent, String imagePrompt, boolean scene) {
        if (scene) {
            return "请根据下面的初中数学应用题为题目生成一张情境插图。\n"
                    + "题目内容：" + questionContent + "\n"
                    + "画面要求：" + imagePrompt + "\n"
                    + "要求：简洁明快的儿童插画风格、色彩柔和；只表现题目描述的场景和人物/物品，"
                    + "帮助初中生理解题意；禁止出现任何数字、算式、字母、文字、答案或刻度；"
                    + "不要自行补充题目没有给出的信息。图片仅作情境示意，关键数据以题干为准。";
        }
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

    @Scheduled(cron = "0 5 3 * * ?")
    public void cleanExpiredImages() {
        List<ExamQuestionImageCache> expired = cacheMapper.selectExpired();
        for (ExamQuestionImageCache cache : expired) {
            try {
                Files.deleteIfExists(resolveSafePath(cache.getImagePath()));
            } catch (IOException | RuntimeException e) {
                log.warn("删除过期考试题图片失败: path={}, error={}", cache.getImagePath(), e.getMessage());
            }
            cacheMapper.deleteByIdValue(cache.getId());
        }
        if (!expired.isEmpty()) log.info("清理过期考试题图片: {}张", expired.size());
    }
}
