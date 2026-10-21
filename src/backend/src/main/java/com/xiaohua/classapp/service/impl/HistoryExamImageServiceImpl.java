package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.HistoryExamImageService;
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
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.HexFormat;
import java.util.Locale;
import java.util.stream.Stream;

@Slf4j
@Service
@RequiredArgsConstructor
public class HistoryExamImageServiceImpl implements HistoryExamImageService {

    private static final int CACHE_DAYS = 30;
    private static final String IMAGE_DIRECTORY = "history_exam_images";

    private final AiService aiService;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    private Path imageRoot;

    @PostConstruct
    public void init() {
        imageRoot = Paths.get(uploadDir).toAbsolutePath().normalize().resolve(IMAGE_DIRECTORY);
        try {
            Files.createDirectories(imageRoot);
        } catch (IOException e) {
            throw new IllegalStateException("无法创建历史题图片目录: " + imageRoot, e);
        }
    }

    @Override
    public String getOrGenerate(String questionContent, String imagePrompt) {
        if (questionContent == null || questionContent.isBlank()) {
            throw new IllegalArgumentException("题目内容不能为空");
        }
        if (imagePrompt == null || imagePrompt.isBlank()) {
            throw new IllegalArgumentException("图片提示词不能为空");
        }

        String prompt = buildPrompt(questionContent, imagePrompt);
        String cacheKey = sha256(prompt);

        Path existing = findExisting(cacheKey);
        if (existing != null) {
            log.info("历史题图片命中文件缓存: {}", existing.getFileName());
            return toDownloadPath(existing.getFileName().toString());
        }

        log.info("历史题图片未命中缓存，准备调用生图 API: promptHash={}", cacheKey);
        AiService.ImageResult result = aiService.generateImage(prompt);
        String filename = cacheKey + extensionFor(result.mimeType());
        Path target = imageRoot.resolve(filename).normalize();
        if (!target.startsWith(imageRoot)) {
            throw new IllegalStateException("图片路径非法");
        }
        try {
            Files.write(target, result.bytes());
        } catch (IOException e) {
            throw new RuntimeException("历史题图片保存失败", e);
        }

        String imagePath = toDownloadPath(filename);
        log.info("历史题图片生成并保存成功: path={}, bytes={}", imagePath, result.bytes().length);
        return imagePath;
    }

    private String buildPrompt(String questionContent, String imagePrompt) {
        return "请根据下面的初中历史考试题生成一幅配图。\n"
                + "题目内容：" + questionContent + "\n"
                + "画面要求：" + imagePrompt + "\n"
                + "风格要求：中国历史教科书插图风格，构图简洁、色彩淡雅、主体突出，白色或浅色背景；"
                + "文物与建筑符合对应朝代的形制特征，人物只求古代服饰与时代特征示意；"
                + "严禁出现任何文字、汉字、字母、数字、题名或印章（AI生成文字会乱码）；"
                + "若画面是地图，只画纯示意图（地形轮廓、河流、山脉、路线箭头、区域色块），"
                + "绝不出现地名标注，地点关系由题干文字描述；"
                + "图中不得直接出现题目答案或选项内容，不要自行补充题目没有提及的情节。图片仅作视觉辅助，帮助学生理解题意。";
    }

    private Path findExisting(String cacheKey) {
        for (String ext : new String[]{".png", ".jpg", ".jpeg", ".webp"}) {
            Path candidate = imageRoot.resolve(cacheKey + ext).normalize();
            if (!candidate.startsWith(imageRoot)) continue;
            if (Files.exists(candidate)) {
                return candidate;
            }
        }
        return null;
    }

    private String toDownloadPath(String filename) {
        return "/api/file/download/" + IMAGE_DIRECTORY + "/" + filename;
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

    /**
     * 每日清理超过30天的历史题配图（错开数学3:00、生物3:10任务）。
     * 注意：清理仅针对未再被引用的旧文件，题库中 image_urls 失效后前端会显示占位图。
     */
    @Scheduled(cron = "0 20 3 * * ?")
    public void cleanExpiredImages() {
        if (!Files.isDirectory(imageRoot)) return;
        Instant deadline = Instant.now().minus(CACHE_DAYS, ChronoUnit.DAYS);
        int deleted = 0;
        try (Stream<Path> files = Files.list(imageRoot)) {
            for (Path file : files.filter(Files::isRegularFile).toList()) {
                try {
                    Instant modified = Files.getLastModifiedTime(file).toInstant();
                    if (modified.isBefore(deadline) && Files.deleteIfExists(file)) {
                        deleted++;
                    }
                } catch (IOException e) {
                    log.warn("删除过期历史题图片失败: file={}, error={}", file.getFileName(), e.getMessage());
                }
            }
        } catch (IOException e) {
            log.warn("扫描历史题图片目录失败: {}", e.getMessage());
        }
        if (deleted > 0) {
            log.info("清理过期历史题图片: {}张", deleted);
        }
    }
}
