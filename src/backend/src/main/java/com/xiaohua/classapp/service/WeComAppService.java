package com.xiaohua.classapp.service;

import com.xiaohua.classapp.config.WeComConfig;
import com.xiaohua.classapp.config.WeComConfigProvider;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 企业微信自建应用消息推送服务。
 *
 * 封装 access_token 获取/缓存 + Text/Image 消息发送。
 * 所有异常被捕获并 log.warn，不中断调用方业务流程。
 */
@Service
public class WeComAppService {

    private static final Logger log = LoggerFactory.getLogger(WeComAppService.class);
    private static final String TOKEN_URL = "https://qyapi.weixin.qq.com/cgi-bin/gettoken?corpid={corpId}&corpsecret={secret}";
    private static final String SEND_URL = "https://qyapi.weixin.qq.com/cgi-bin/message/send?access_token=%s";
    private static final String UPLOAD_URL = "https://qyapi.weixin.qq.com/cgi-bin/media/upload?access_token=%s&type=image";

    /** 企业微信文本消息 content 上限 2048 字节（UTF-8） */
    private static final int TEXT_MAX_BYTES = 2048;

    private final RestTemplate restTemplate;
    private final WeComConfigProvider configProvider;

    /** access_token 缓存 */
    private volatile String cachedToken;
    private volatile long tokenExpireAt; // epoch seconds

    public WeComAppService(RestTemplate restTemplate, WeComConfigProvider configProvider) {
        this.restTemplate = restTemplate;
        this.configProvider = configProvider;
    }

    // ============================================================
    // 对外 API
    // ============================================================

    /** 发送文本消息给指定用户（同步） */
    public void sendTextToUser(String content, String touser) {
        trySendTextToUser(content, touser);
    }

    /** 发送文本消息给指定用户（同步，可 @所有人） */
    public void sendTextToUser(String content, String touser, boolean mentionAll) {
        trySendTextToUser(content, touser, mentionAll);
    }

    /**
     * 发送文本并返回企业微信是否确认成功。防作弊审计用该返回值记录通知状态；
     * 其他既有调用仍可使用 void 版本，行为不变。
     */
    public boolean trySendTextToUser(String content, String touser) {
        return trySendTextToUser(content, touser, false);
    }

    private boolean trySendTextToUser(String content, String touser, boolean mentionAll) {
        if (!checkAvailable()) return false;
        try {
            String token = getAccessToken();
            if (token == null) return false;

            content = truncateUtf8(content);
            Map<String, Object> textBody = new HashMap<>();
            textBody.put("content", content);
            if (mentionAll) {
                // @所有人 走 text.mentioned_list；safe 是消息加密标志，与 @ 无关
                textBody.put("mentioned_list", List.of("@all"));
            }
            Map<String, Object> body = new HashMap<>();
            body.put("touser", touser);
            body.put("msgtype", "text");
            body.put("agentid", configProvider.getConfig().getAgentId());
            body.put("text", textBody);

            return postAndHandle(token, body);
        } catch (Exception e) {
            // 与 getAccessToken 一致：不打 e.getMessage()，防异常信息携带带 token 的 URL 进日志
            log.warn("发送企业微信文本消息失败: {}", e.getClass().getSimpleName());
            return false;
        }
    }

    /** 发送图片消息给指定用户（同步） */
    public void sendImageToUser(byte[] imageBytes, String touser) {
        if (!checkAvailable()) return;
        try {
            if (imageBytes == null || imageBytes.length == 0) {
                log.warn("图片内容为空，跳过发送");
                return;
            }
            if (imageBytes.length > 2 * 1024 * 1024) {
                log.warn("图片超过 2MB 限制（实际 {} bytes），跳过图片发送", imageBytes.length);
                return;
            }

            String token = getAccessToken();
            if (token == null) return;

            // 1. 上传图片获取 media_id
            String mediaId = uploadImage(token, imageBytes);
            if (mediaId == null) {
                log.warn("图片上传失败，跳过发送");
                return;
            }

            // 2. 发送图片消息（使用 media_id）
            Map<String, Object> imageBody = new HashMap<>();
            imageBody.put("media_id", mediaId);

            Map<String, Object> body = new HashMap<>();
            body.put("touser", touser);
            body.put("msgtype", "image");
            body.put("agentid", configProvider.getConfig().getAgentId());
            body.put("image", imageBody);

            postAndHandle(token, body);
        } catch (Exception e) {
            // 与 getAccessToken 一致：不打 e.getMessage()，防异常信息携带带 token 的 URL 进日志
            log.warn("发送企业微信图片消息失败: {}", e.getClass().getSimpleName());
        }
    }

    /**
     * 上传图片到企业微信素材库，获取 media_id。
     * 应用消息的图片只能通过 media/upload 上传后发送。
     */
    @SuppressWarnings("unchecked")
    private String uploadImage(String token, byte[] imageBytes) {
        try {
            String url = String.format(UPLOAD_URL, token);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.MULTIPART_FORM_DATA);

            MultiValueMap<String, Object> body = new LinkedMultiValueMap<>();
            ByteArrayResource resource = new ByteArrayResource(imageBytes) {
                @Override
                public String getFilename() {
                    return "checkin.png";
                }
            };
            body.add("media", resource);

            HttpEntity<MultiValueMap<String, Object>> requestEntity = new HttpEntity<>(body, headers);
            Map<String, Object> resp = restTemplate.postForObject(url, requestEntity, Map.class);

            if (resp != null) {
                Number errCode = (Number) resp.get("errcode");
                if (errCode != null && errCode.intValue() == 0) {
                    String mediaId = (String) resp.get("media_id");
                    log.debug("图片上传成功，media_id={}", mediaId);
                    return mediaId;
                } else {
                    log.warn("图片上传失败: errcode={}, errmsg={}", errCode, resp.get("errmsg"));
                }
            }
        } catch (Exception e) {
            // 不打 e.getMessage()：HTTP 异常信息带完整请求 URL，会把 access_token 写进日志
            log.warn("图片上传异常: {}", e.getClass().getSimpleName());
        }
        return null;
    }

    // 全局 touser / adminNotifiers 已废弃，通知接收人统一走用户表的 wecomNotifier 字段。
    // sendTextToUser() 是所有发送的统一入口，调用方负责传入具体的接收人。

    // ============================================================
    // 异步发送（非关键通知使用）
    // ============================================================

    @Async
    public void sendTextToUserAsync(String content, String touser) {
        sendTextToUser(content, touser);
    }

    @Async
    public void sendImageToUserAsync(byte[] imageBytes, String touser) {
        sendImageToUser(imageBytes, touser);
    }

    // ============================================================
    // 内部方法
    // ============================================================

    /** 检查企业微信是否已正确配置（外部可通过此方法判断） */
    public boolean isAvailable() {
        return configProvider.isAvailable();
    }

    /**
     * 超过企业微信文本 2048 字节上限时按 UTF-8 字符边界截断并追加提示，
     * 避免整条消息被企业微信拒绝导致通知丢失。
     */
    private static String truncateUtf8(String content) {
        if (content == null) return null;
        byte[] bytes = content.getBytes(StandardCharsets.UTF_8);
        if (bytes.length <= TEXT_MAX_BYTES) return content;
        String suffix = "\n…(内容过长已截断)";
        int limit = TEXT_MAX_BYTES - suffix.getBytes(StandardCharsets.UTF_8).length;
        int end = Math.min(limit, bytes.length);
        while (end > 0 && (bytes[end] & 0xC0) == 0x80) end--; // 回退到 UTF-8 字符边界
        return new String(bytes, 0, end, StandardCharsets.UTF_8) + suffix;
    }

    private boolean checkAvailable() {
        if (!configProvider.isAvailable()) {
            log.debug("企业微信未配置，跳过消息发送");
            return false;
        }
        return true;
    }

    /** 获取 access_token（带缓存） */
    private String getAccessToken() {
        // 缓存有效，直接返回
        if (cachedToken != null && Instant.now().getEpochSecond() < tokenExpireAt) {
            return cachedToken;
        }

        // 需要重新获取
        synchronized (this) {
            // 双重检查
            if (cachedToken != null && Instant.now().getEpochSecond() < tokenExpireAt) {
                return cachedToken;
            }

            WeComConfig cfg = configProvider.getConfig();
            if (cfg == null) return null;

            try {
                // uriVariables 形式会自动做 URL 编码，且异常信息不会暴露完整请求 URL
                Map<?, ?> resp = restTemplate.getForObject(TOKEN_URL, Map.class, cfg.getCorpId(), cfg.getSecret());
                if (resp == null) {
                    log.warn("获取 access_token 响应为空");
                    return null;
                }
                Object errCode = resp.get("errcode");
                if (errCode != null && errCode instanceof Number && ((Number) errCode).intValue() != 0) {
                    log.warn("获取 access_token 失败: errcode={}, errmsg={}", errCode, resp.get("errmsg"));
                    return null;
                }
                String token = (String) resp.get("access_token");
                Number expiresIn = (Number) resp.get("expires_in"); // 默认 7200 秒
                if (token == null) return null;

                // 提前 5 分钟刷新；同时对极小 expires_in 做下限保护，
                // 避免算出过期时间为过去时间导致缓存立即失效、每次发送都重新获取 token（可能触发企业微信频控）
                int expires = expiresIn != null ? expiresIn.intValue() : 7200;
                long nowSec = Instant.now().getEpochSecond();
                long expireAt = nowSec + expires - 300;
                expireAt = Math.max(expireAt, nowSec + 60);
                this.cachedToken = token;
                this.tokenExpireAt = expireAt;
                log.debug("access_token 获取成功，有效期 {} 秒", expires);
                return token;
            } catch (Exception e) {
                // 不能打印 e.getMessage()：HTTP 异常信息里带完整请求 URL，会把 corpsecret 写进日志
                log.warn("获取 access_token 异常: {}", e.getClass().getSimpleName());
                return null;
            }
        }
    }

    /** 发送 POST 请求并处理返回码（支持自动重试 token 过期） */
    @SuppressWarnings("unchecked")
    private boolean postAndHandle(String token, Map<String, Object> body) {
        String url = String.format(SEND_URL, token);
        try {
            Map<String, Object> resp = restTemplate.postForObject(url, body, Map.class);
            if (resp == null) {
                log.warn("发送消息响应为空");
                return false;
            }
            Number errCode = (Number) resp.get("errcode");
            int code = errCode != null ? errCode.intValue() : -1;
            if (code == 0) {
                log.debug("消息发送成功");
                return true;
            }
            // token 过期，清空缓存重试一次
            if (code == 40014 || code == 42001) {
                log.warn("access_token 已失效，尝试重新获取并重发");
                this.cachedToken = null;
                this.tokenExpireAt = 0;
                String newToken = getAccessToken();
                if (newToken != null) {
                    String retryUrl = String.format(SEND_URL, newToken);
                    Map<String, Object> retryResp = restTemplate.postForObject(retryUrl, body, Map.class);
                    if (retryResp != null) {
                        Number retryCode = (Number) retryResp.get("errcode");
                        if (retryCode != null && retryCode.intValue() == 0) {
                            return true;
                        }
                        if (retryCode != null) {
                            log.warn("重发仍然失败: errcode={}, errmsg={}", retryCode, retryResp.get("errmsg"));
                        }
                    }
                }
                return false;
            }
            log.warn("发送消息失败: errcode={}, errmsg={}", code, resp.get("errmsg"));
        } catch (Exception e) {
            // 不打 e.getMessage()：HTTP 异常信息带完整请求 URL，会把 access_token 写进日志
            log.warn("发送消息 HTTP 异常: {}", e.getClass().getSimpleName());
        }
        return false;
    }

}
