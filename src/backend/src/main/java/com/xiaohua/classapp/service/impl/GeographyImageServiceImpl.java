package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.GeographyImageService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class GeographyImageServiceImpl implements GeographyImageService {

    private static final String IMAGE_DIRECTORY = "geography_images";
    private static final String TYPE_LANDSCAPE = "景观图";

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
            throw new IllegalStateException("无法创建地理题图片目录: " + imageRoot, e);
        }
    }

    @Override
    public String generate(String questionContent, String imagePrompt, String imageType) {
        if (imagePrompt == null || imagePrompt.isBlank()) {
            return null;
        }
        boolean landscape = TYPE_LANDSCAPE.equals(imageType);
        String prompt = buildPrompt(questionContent, imagePrompt, landscape);
        // 示意图（等高线、地图、图表）用横版更贴近教材图幅，景观图保持方图
        String size = landscape ? "1024x1024" : "1536x1024";
        try {
            AiService.ImageResult result = aiService.generateImage(prompt, size);
            String extension = extensionFor(result.mimeType());
            String filename = UUID.randomUUID().toString().replace("-", "") + extension;
            Path target = imageRoot.resolve(filename).normalize();
            if (!target.startsWith(imageRoot)) {
                throw new IllegalStateException("图片路径非法");
            }
            Files.write(target, result.bytes());
            String imagePath = "/api/file/download/" + IMAGE_DIRECTORY + "/" + filename;
            log.info("地理题配图生成成功: type={}, path={}, bytes={}", imageType, imagePath, result.bytes().length);
            return imagePath;
        } catch (Exception e) {
            // 生图失败不阻塞出卷，题目保持纯文字
            log.warn("地理题配图生成失败（题目降级为纯文字）: type={}, error={}", imageType, e.getMessage());
            return null;
        }
    }

    private String buildPrompt(String questionContent, String imagePrompt, boolean landscape) {
        if (landscape) {
            return "请根据下面的初中地理题目生成一张配图。\n"
                    + "题目内容：" + questionContent + "\n"
                    + "图片内容要求：" + imagePrompt + "\n"
                    + "要求：初中地理教材插图风格，色彩自然、画面清晰；"
                    + "禁止出现任何文字、数字、字母、标注、水印和题干未提及的地理要素；"
                    + "图片仅作情境展示，关键信息以题干为准。";
        }
        return "请根据下面的初中地理题目生成一张教学示意图。\n"
                + "题目内容：" + questionContent + "\n"
                + "图片内容要求：" + imagePrompt + "\n"
                + "要求：初中地理教材示意图风格，简洁清晰、线条明确、配色朴素；"
                + "如需标注地名或数值，只标注题目中明确给出的内容，禁止虚构任何数据；"
                + "图中数值仅供辅助理解，可能与生成结果有偏差，题目关键信息以题干文字为准。";
    }

    private String extensionFor(String mimeType) {
        String normalized = mimeType == null ? "" : mimeType.toLowerCase(Locale.ROOT);
        if (normalized.contains("jpeg") || normalized.contains("jpg")) return ".jpg";
        if (normalized.contains("webp")) return ".webp";
        return ".png";
    }
}
