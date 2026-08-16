package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.entity.ExamQuestionImageCache;
import com.xiaohua.classapp.mapper.ExamQuestionImageCacheMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.ExamQuestionImageService;
import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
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
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

@Slf4j
@Service
@RequiredArgsConstructor
public class ExamQuestionImageServiceImpl implements ExamQuestionImageService {

    private static final int CACHE_DAYS = 30;
    private static final String IMAGE_MODEL = "gpt-image-2";
    private static final String IMAGE_DIRECTORY = "exam_question_images";
    /** 兼容 AiService 生图接口最长两次重试（每次HTTP超时180秒） */
    private static final long IN_FLIGHT_WAIT_SECONDS = 400;

    private final AiService aiService;
    private final ExamQuestionImageCacheMapper cacheMapper;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    private Path imageRoot;

    /** 同 cacheKey 在途任务表：并发生成同一张图时只允许一个真正调 API，其余复用结果 */
    private final ConcurrentHashMap<String, CompletableFuture<String>> inFlight = new ConcurrentHashMap<>();

    /** 后台预热线程池：warmAsync 专用，不与出卷生图线程互相占用 */
    private final ExecutorService warmExecutor = Executors.newFixedThreadPool(2, r -> {
        Thread t = new Thread(r, "exam-img-warm");
        t.setDaemon(true);
        return t;
    });

    @PostConstruct
    public void init() {
        imageRoot = Paths.get(uploadDir).toAbsolutePath().normalize().resolve(IMAGE_DIRECTORY);
        try {
            Files.createDirectories(imageRoot);
        } catch (IOException e) {
            throw new IllegalStateException("无法创建考试题图片目录: " + imageRoot, e);
        }
    }

    @PreDestroy
    public void shutdown() {
        warmExecutor.shutdownNow();
    }

    @Override
    public String getOrGenerate(String questionId, String questionContent, String imagePrompt, String imageType) {
        GenerationContext ctx = prepare(questionId, questionContent, imagePrompt, imageType);
        String cached = readValidCache(ctx.cacheKey());
        if (cached != null) {
            log.info("考试题图片命中30天缓存: questionId={}, path={}", questionId, cached);
            return cached;
        }

        // 抢占在途任务：抢到的线程负责真正生图，其余线程等待复用同一结果
        boolean[] owner = {false};
        CompletableFuture<String> future = inFlight.computeIfAbsent(ctx.cacheKey(), k -> {
            owner[0] = true;
            return new CompletableFuture<>();
        });
        if (owner[0]) {
            try {
                String imagePath = generateAndCache(ctx);
                future.complete(imagePath);
                return imagePath;
            } catch (RuntimeException e) {
                future.completeExceptionally(e);
                throw e;
            } finally {
                inFlight.remove(ctx.cacheKey(), future);
                // 兜底释放：complete 系列对已完成的 future 是空操作，防止 Error 场景下等待者悬挂
                future.completeExceptionally(new RuntimeException("生图任务已结束"));
            }
        }
        log.info("考试题图片生成已在途，等待复用结果: questionId={}", questionId);
        try {
            return future.get(IN_FLIGHT_WAIT_SECONDS, TimeUnit.SECONDS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new RuntimeException("等待在途生图结果被中断", e);
        } catch (Exception e) {
            Throwable cause = e.getCause() != null ? e.getCause() : e;
            throw new RuntimeException("等待在途生图结果失败: " + cause.getMessage(), cause);
        }
    }

    @Override
    public String findCached(String questionId, String questionContent, String imagePrompt, String imageType) {
        if (questionContent == null || questionContent.isBlank() || imagePrompt == null || imagePrompt.isBlank()) {
            return null;
        }
        GenerationContext ctx = prepare(questionId, questionContent, imagePrompt, imageType);
        return readValidCache(ctx.cacheKey());
    }

    @Override
    public void warmAsync(String questionId, String questionContent, String imagePrompt, String imageType) {
        if (questionId == null || questionId.isBlank()
                || questionContent == null || questionContent.isBlank()
                || imagePrompt == null || imagePrompt.isBlank()) {
            return;
        }
        GenerationContext ctx = prepare(questionId, questionContent, imagePrompt, imageType);
        if (readValidCache(ctx.cacheKey()) != null || inFlight.containsKey(ctx.cacheKey())) {
            return;
        }
        CompletableFuture<String> future = new CompletableFuture<>();
        if (inFlight.putIfAbsent(ctx.cacheKey(), future) != null) {
            return;
        }
        log.info("考试题图片后台预热开始: questionId={}", questionId);
        warmExecutor.submit(() -> {
            try {
                future.complete(generateAndCache(ctx));
            } catch (Throwable t) {
                future.completeExceptionally(t);
                log.warn("考试题图片后台预热失败: questionId={}, error={}", questionId, t.getMessage());
            } finally {
                inFlight.remove(ctx.cacheKey(), future);
            }
        });
    }

    /** 校验入参并统一计算提示词与各级缓存键 */
    private GenerationContext prepare(String questionId, String questionContent, String imagePrompt, String imageType) {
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
        return new GenerationContext(questionId, prompt, questionHash, promptHash, cacheKey);
    }

    /** 读有效缓存：记录存在且图片文件仍在才返回路径，否则清掉失效记录 */
    private String readValidCache(String cacheKey) {
        ExamQuestionImageCache cached = cacheMapper.selectValidByCacheKey(cacheKey);
        if (cached == null) {
            return null;
        }
        Path cachedPath = resolveSafePath(cached.getImagePath());
        if (Files.exists(cachedPath)) {
            return cached.getImagePath();
        }
        cacheMapper.deleteByIdValue(cached.getId());
        return null;
    }

    /** 调生图 API 并写入文件与缓存表，返回图片下载路径 */
    private String generateAndCache(GenerationContext ctx) {
        log.info("考试题图片未命中缓存，准备调用生图 API: questionId={}", ctx.questionId());
        AiService.ImageResult result = aiService.generateImage(ctx.prompt());
        String extension = extensionFor(result.mimeType());
        String filename = ctx.cacheKey() + extension;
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
        cache.setCacheKey(ctx.cacheKey());
        cache.setQuestionId(ctx.questionId());
        cache.setQuestionHash(ctx.questionHash());
        cache.setPromptHash(ctx.promptHash());
        cache.setModel(IMAGE_MODEL);
        cache.setImagePath(imagePath);
        cache.setMimeType(result.mimeType());
        cache.setExpiresAt(LocalDateTime.now().plusDays(CACHE_DAYS));
        cache.setCreatedAt(LocalDateTime.now());
        try {
            cacheMapper.upsert(cache);
        } catch (Exception e) {
            // upsert 仍失败时保留已保存文件，后续请求依旧可用
            log.warn("考试题图片缓存写入失败，继续返回图片: {}", e.getMessage());
        }
        log.info("考试题图片生成并保存成功: questionId={}, path={}, bytes={}",
                ctx.questionId(), imagePath, result.bytes().length);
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
                + "要求：白色背景、黑色或深色线条、教材风格；准确表现图形结构和空间关系。\n"
                + "图上必须标注题目给出的关键数据（点名称、角度值、线段长度等），"
                + "标注值必须与题目内容完全一致，逐字核对，不得虚构、遗漏或改变；\n"
                + "标注只能使用数字、大写英文字母和°符号，笔画清晰、规整的印刷体，"
                + "标注放在对应图形元素旁边；禁止出现汉字、词语、句子、算式和坐标刻度。\n"
                + "除标注外不要自行补充题目没有给出的图形关系，题目关键数据仍以题干为准。";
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

    /** 一次生图所需的提示词与缓存键集合 */
    private record GenerationContext(String questionId, String prompt,
                                     String questionHash, String promptHash, String cacheKey) {
    }
}
