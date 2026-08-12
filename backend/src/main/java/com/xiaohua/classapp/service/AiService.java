package com.xiaohua.classapp.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.annotation.PostConstruct;
import lombok.Data;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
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

    @Data
    private static class AiConfig {
        private String endpoint;
        private String apiKey;
        private String model;
    }

    @PostConstruct
    public void init() {
        Path configPath = findConfigFile();
        if (configPath == null) {
            log.warn("ai_teacher_config.json 未找到，AI 聊天功能将不可用。请在项目根目录放置 ai_teacher_config.json");
            this.endpoint = "https://api.deepseek.com";
            this.apiKey = "";
            this.model = "deepseek-chat";
            return;
        }

        try (InputStream is = Files.newInputStream(configPath)) {
            AiConfig config = objectMapper.readValue(is, AiConfig.class);
            this.endpoint = config.getEndpoint();
            this.apiKey = config.getApiKey();
            this.model = config.getModel();
            log.info("AI 配置加载成功: path={}, endpoint={}, model={}", configPath, endpoint, model);
        } catch (Exception e) {
            log.error("AI 配置加载失败: path={}", configPath, e);
            this.endpoint = "https://api.deepseek.com";
            this.apiKey = "";
            this.model = "deepseek-chat";
        }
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
                    .POST(HttpRequest.BodyPublishers.ofString(json))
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
}
