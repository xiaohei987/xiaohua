package com.xiaohua.classapp.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.annotation.PostConstruct;
import lombok.Data;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.io.InputStream;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.Base64;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
public class AiService {

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(30))
            .build();

    private final ObjectMapper objectMapper = new ObjectMapper();

    private String endpoint;
    private String apiKey;
    private String model;
    private String imageEndpoint;
    private String imageApiKey;
    private String imageModel;

    public record ImageResult(byte[] bytes, String mimeType) {
    }

    @Data
    private static class AiConfig {
        private String endpoint;
        private String apiKey;
        private String model;
        private String imageEndpoint;
        private String imageApiKey;
        private String imageModel;
    }

    @PostConstruct
    public void init() {
        Path configPath = findConfigFile();
        if (configPath == null) {
            log.warn("ai_teacher_config.json 未找到，AI 聊天功能将不可用。请在项目根目录放置 ai_teacher_config.json");
            this.endpoint = "https://api.deepseek.com";
            this.apiKey = "";
            this.model = "deepseek-chat";
            this.imageEndpoint = "https://yujianwudi.top/v1";
            this.imageApiKey = "";
            this.imageModel = "gpt-image-2";
            return;
        }

        try (InputStream is = Files.newInputStream(configPath)) {
            AiConfig config = objectMapper.readValue(is, AiConfig.class);
            this.endpoint = config.getEndpoint();
            this.apiKey = config.getApiKey();
            this.model = config.getModel();
            this.imageEndpoint = defaultIfBlank(config.getImageEndpoint(), "https://yujianwudi.top/v1");
            this.imageApiKey = defaultIfBlank(config.getImageApiKey(), "");
            this.imageModel = defaultIfBlank(config.getImageModel(), "gpt-image-2");
            log.info("AI 配置加载成功: path={}, endpoint={}, model={}", configPath, endpoint, model);
        } catch (Exception e) {
            log.error("AI 配置加载失败: path={}", configPath, e);
            this.endpoint = "https://api.deepseek.com";
            this.apiKey = "";
            this.model = "deepseek-chat";
            this.imageEndpoint = "https://yujianwudi.top/v1";
            this.imageApiKey = "";
            this.imageModel = "gpt-image-2";
        }
    }

    private String defaultIfBlank(String value, String defaultValue) {
        return value == null || value.isBlank() ? defaultValue : value;
    }

    /** 在多个位置查找 ai_teacher_config.json */
    private Path findConfigFile() {
        String[] candidates = {
            "config/ai_teacher_config.json",
            "ai_teacher_config.json",                     // 项目根目录（mvn spring-boot:run 时）
            "../ai_teacher_config.json",                  // backend/ 子目录运行时
            System.getProperty("user.home") + "/ai_teacher_config.json", // 用户目录兜底
        };
        for (String candidate : candidates) {
            Path path = Paths.get(candidate);
            if (Files.exists(path)) {
                return path;
            }
        }
        return null;
    }

    /**
     * 调用 OpenAI 兼容 API 获取 AI 回复（用于 AI 老师聊天，异常时返回友好提示）
     */
    public String chat(List<Map<String, String>> messages) {
        try {
            return chatWithException(messages);
        } catch (Exception e) {
            log.error("AI API 调用异常", e);
            return "老师这边遇到了一点网络问题，请稍后再试试吧。";
        }
    }

    /**
     * 调用 OpenAI 兼容 API 获取 AI 回复（用于试卷生成，异常时直接抛出）
     *
     * @param messages 消息列表，每项包含 role 和 content
     * @return AI 回复文本
     * @throws RuntimeException API 调用失败或返回错误时抛出
     */
    public String chatWithException(List<Map<String, String>> messages) {
        return chatWithException(messages, 8000);
    }

    /**
     * 调用 OpenAI 兼容 API 获取 AI 回复（可指定 max_tokens，供大批量生成使用）
     *
     * @param messages 消息列表，每项包含 role 和 content
     * @param maxTokens 输出 token 上限（10 题含解析等大输出需更大值，防止 JSON 被截断）
     * @return AI 回复文本
     * @throws RuntimeException API 调用失败或返回错误时抛出
     */
    public String chatWithException(List<Map<String, String>> messages, int maxTokens) {
        if (apiKey == null || apiKey.isBlank()) {
            throw new RuntimeException("AI API Key 未配置，请检查 ai_teacher_config.json");
        }
        if (endpoint == null || endpoint.isBlank()) {
            throw new RuntimeException("AI API Endpoint 未配置，请检查 ai_teacher_config.json");
        }
        try {
            Map<String, Object> requestBody = new LinkedHashMap<>();
            requestBody.put("model", model);
            requestBody.put("messages", messages);
            requestBody.put("temperature", 0.7);
            requestBody.put("max_tokens", maxTokens);

            String json = objectMapper.writeValueAsString(requestBody);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(endpoint + "/chat/completions"))
                    .header("Content-Type", "application/json")
                    .header("Authorization", "Bearer " + apiKey)
                    .POST(BodyPublishers.ofString(json))
                    .timeout(Duration.ofSeconds(120))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

            if (response.statusCode() == 200) {
                JsonNode root = objectMapper.readTree(response.body());
                JsonNode choice = root.path("choices").get(0);
                if (choice != null) {
                    return choice.path("message").path("content").asText();
                }
                throw new RuntimeException("AI 返回了空响应: " + response.body());
            } else {
                throw new RuntimeException("AI API 错误: status=" + response.statusCode() + ", body=" + response.body());
            }
        } catch (RuntimeException e) {
            throw e;
        } catch (Exception e) {
            throw new RuntimeException("AI API 调用异常: " + e.getMessage(), e);
        }
    }

    /**
     * 调用 OpenAI Images API 生成图片。目标网关返回标准 data[0].b64_json，
     * 同时兼容部分 OpenAI 兼容网关返回的 data[0].url。
     */
    public ImageResult generateImage(String prompt) {
        if (imageApiKey == null || imageApiKey.isBlank()) {
            throw new RuntimeException("图片 API Key 未配置，请检查 ai_teacher_config.json");
        }
        if (imageEndpoint == null || imageEndpoint.isBlank()) {
            throw new RuntimeException("图片 API Endpoint 未配置，请检查 ai_teacher_config.json");
        }
        if (prompt == null || prompt.isBlank()) {
            throw new RuntimeException("图片提示词不能为空");
        }

        RuntimeException lastError = null;
        for (int attempt = 1; attempt <= 2; attempt++) {
            try {
                return doGenerateImage(prompt);
            } catch (RuntimeException e) {
                lastError = e;
                log.warn("图片 API 调用失败，第{}次/2次: {}", attempt, e.getMessage());
                if (attempt < 2) {
                    try {
                        Thread.sleep(500L);
                    } catch (InterruptedException interrupted) {
                        Thread.currentThread().interrupt();
                        throw new RuntimeException("图片 API 重试被中断", interrupted);
                    }
                }
            }
        }
        throw lastError == null ? new RuntimeException("图片 API 调用失败") : lastError;
    }

    private ImageResult doGenerateImage(String prompt) {
        try {
            Map<String, Object> requestBody = new LinkedHashMap<>();
            requestBody.put("model", imageModel);
            requestBody.put("prompt", prompt);
            requestBody.put("size", "1024x1024");
            requestBody.put("quality", "medium");
            requestBody.put("n", 1);

            String json = objectMapper.writeValueAsString(requestBody);
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(stripTrailingSlash(imageEndpoint) + "/images/generations"))
                    .header("Content-Type", "application/json")
                    .header("Authorization", "Bearer " + imageApiKey)
                    .POST(BodyPublishers.ofString(json))
                    .timeout(Duration.ofSeconds(180))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() < 200 || response.statusCode() >= 300) {
                throw new RuntimeException("图片 API 错误: status=" + response.statusCode() + ", body=" + response.body());
            }

            JsonNode data = objectMapper.readTree(response.body()).path("data");
            if (!data.isArray() || data.isEmpty()) {
                throw new RuntimeException("图片 API 返回了空图片: " + response.body());
            }

            JsonNode first = data.get(0);
            String base64 = first.path("b64_json").asText(null);
            if (base64 != null && !base64.isBlank()) {
                return new ImageResult(Base64.getDecoder().decode(base64), "image/png");
            }

            String url = first.path("url").asText(null);
            if (url != null && !url.isBlank()) {
                return downloadImage(url);
            }
            throw new RuntimeException("图片 API 未返回 b64_json 或 url: " + response.body());
        } catch (RuntimeException e) {
            throw e;
        } catch (Exception e) {
            throw new RuntimeException("图片 API 调用异常: " + e.getMessage(), e);
        }
    }

    private ImageResult downloadImage(String url) throws Exception {
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(url))
                .GET()
                .timeout(Duration.ofSeconds(60))
                .build();
        HttpResponse<byte[]> response = httpClient.send(request, HttpResponse.BodyHandlers.ofByteArray());
        if (response.statusCode() < 200 || response.statusCode() >= 300) {
            throw new RuntimeException("图片下载失败: status=" + response.statusCode());
        }
        String contentType = response.headers().firstValue("Content-Type").orElse("image/png");
        return new ImageResult(response.body(), contentType.split(";", 2)[0]);
    }

    private String stripTrailingSlash(String value) {
        return value.endsWith("/") ? value.substring(0, value.length() - 1) : value;
    }
}
