package com.xiaohua.classapp.service;

import com.xiaohua.classapp.config.WeComAccounts;
import com.xiaohua.classapp.config.WeComConfig;
import com.xiaohua.classapp.config.WeComConfigLoader;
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

import java.time.Instant;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 企业微信自建应用消息推送服务。
 *
 * 封装 access_token 获取/缓存 + Text/Image 消息发送。
 * 所有异常被捕获并 log.warn，不中断调用方业务流程。
 */
@Service
public class WeComAppService {

    private static final Logger log = LoggerFactory.getLogger(WeComAppService.class);
    private static final String TOKEN_URL = "https://qyapi.weixin.qq.com/cgi-bin/gettoken?corpid=%s&corpsecret=%s";
    private static final String SEND_URL = "https://qyapi.weixin.qq.com/cgi-bin/message/send?access_token=%s";
    private static final String UPLOAD_URL = "https://qyapi.weixin.qq.com/cgi-bin/media/upload?access_token=%s&type=image";

    private final RestTemplate restTemplate;
    private final WeComConfigLoader configLoader;

    /** access_token 缓存 */
    private volatile String cachedToken;
    private volatile long tokenExpireAt; // epoch seconds

    public WeComAppService(RestTemplate restTemplate, WeComConfigLoader configLoader) {
        this.restTemplate = restTemplate;
        this.configLoader = configLoader;
    }

    // ============================================================
    // 对外 API
    // ============================================================

    /** 发送文本消息给指定用户（同步） */
    public void sendTextToUser(String content, String touser) {
        sendTextToUser(content, touser, false);
    }

    /** 发送文本消息给指定用户（同步，可 @所有人） */
    public void sendTextToUser(String content, String touser, boolean mentionAll) {
        if (!checkAvailable()) return;
        try {
            String token = getAccessToken();
            if (token == null) return;

            Map<String, Object> textBody = Map.of(
                "content", content
            );
            Map<String, Object> body = new ConcurrentHashMap<>();
            body.put("touser", touser);
            body.put("msgtype", "text");
            body.put("agentid", configLoader.getConfig().getAgentId());
            body.put("text", textBody);
            if (mentionAll) {
                body.put("safe", 0);
            }

            postAndHandle(token, body);
        } catch (Exception e) {
            log.warn("发送企业微信文本消息失败: {}", e.getMessage());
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
            Map<String, Object> imageBody = new ConcurrentHashMap<>();
            imageBody.put("media_id", mediaId);

            Map<String, Object> body = new ConcurrentHashMap<>();
            body.put("touser", touser);
            body.put("msgtype", "image");
            body.put("agentid", configLoader.getConfig().getAgentId());
            body.put("image", imageBody);

            postAndHandle(token, body);
        } catch (Exception e) {
            log.warn("发送企业微信图片消息失败: {}", e.getMessage());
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
            log.warn("图片上传异常: {}", e.getMessage());
        }
        return null;
    }

    /** 发送文本消息给 touser 配置中的所有账号 */
    public void sendTextToAccounts(String content) {
        WeComAccounts accounts = configLoader.getAccounts();
        if (accounts == null || !accounts.hasTouser()) {
            log.debug("未配置 touser，跳过通知");
            return;
        }
        sendTextToUser(content, accounts.getTouser());
    }

    /** 发送文本消息给 touser 配置中的所有账号（可 @所有人） */
    public void sendTextToAccounts(String content, boolean mentionAll) {
        WeComAccounts accounts = configLoader.getAccounts();
        if (accounts == null || !accounts.hasTouser()) {
            log.debug("未配置 touser，跳过通知");
            return;
        }
        sendTextToUser(content, accounts.getTouser(), mentionAll);
    }

    /** 发送图片给 touser 配置中的所有账号 */
    public void sendImageToAccounts(byte[] imageBytes) {
        WeComAccounts accounts = configLoader.getAccounts();
        if (accounts == null || !accounts.hasTouser()) {
            log.debug("未配置 touser，跳过通知");
            return;
        }
        sendImageToUser(imageBytes, accounts.getTouser());
    }

    /** 发送文本消息给 adminNotifiers 配置中的所有管理员账号 */
    public void sendTextToAdminNotifiers(String content) {
        WeComAccounts accounts = configLoader.getAccounts();
        if (accounts == null || !accounts.hasAdminNotifiers()) {
            log.debug("未配置 adminNotifiers，跳过管理员通知");
            return;
        }
        sendTextToUser(content, accounts.getAdminNotifiers());
    }

    /** 发送文本消息给 touser + adminNotifiers（叠加发送） */
    public void sendTextToAll(String content) {
        sendTextToAccounts(content);
        sendTextToAdminNotifiers(content);
    }

    // ============================================================
    // 异步发送（非关键通知使用）
    // ============================================================

    @Async
    public void sendTextToUserAsync(String content, String touser) {
        sendTextToUser(content, touser);
    }

    @Async
    public void sendTextToAccountsAsync(String content) {
        sendTextToAccounts(content);
    }

    @Async
    public void sendTextToAdminNotifiersAsync(String content) {
        sendTextToAdminNotifiers(content);
    }

    @Async
    public void sendTextToAllAsync(String content) {
        sendTextToAll(content);
    }

    @Async
    public void sendImageToUserAsync(byte[] imageBytes, String touser) {
        sendImageToUser(imageBytes, touser);
    }

    @Async
    public void sendImageToAccountsAsync(byte[] imageBytes) {
        sendImageToAccounts(imageBytes);
    }

    // ============================================================
    // 内部方法
    // ============================================================

    /** 检查企业微信是否已正确配置（外部可通过此方法判断） */
    public boolean isAvailable() {
        if (!configLoader.isAvailable()) {
            return false;
        }
        return true;
    }

    /** 检查是否配置了至少一个通知接收人（touser 或 adminNotifiers） */
    public boolean hasAnyRecipients() {
        WeComAccounts accounts = configLoader.getAccounts();
        if (accounts == null) return false;
        return accounts.hasTouser() || accounts.hasAdminNotifiers();
    }

    private boolean checkAvailable() {
        if (!configLoader.isAvailable()) {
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

            WeComConfig cfg = configLoader.getConfig();
            if (cfg == null) return null;

            String url = String.format(TOKEN_URL, cfg.getCorpId(), cfg.getSecret());
            try {
                Map<?, ?> resp = restTemplate.getForObject(url, Map.class);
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
                Integer expiresIn = (Integer) resp.get("expires_in"); // 默认 7200 秒
                if (token == null) return null;

                // 提前 5 分钟刷新
                int expires = expiresIn != null ? expiresIn : 7200;
                this.cachedToken = token;
                this.tokenExpireAt = Instant.now().getEpochSecond() + expires - 300;
                log.debug("access_token 获取成功，有效期 {} 秒", expires);
                return token;
            } catch (Exception e) {
                log.warn("获取 access_token 异常: {}", e.getMessage());
                return null;
            }
        }
    }

    /** 发送 POST 请求并处理返回码（支持自动重试 token 过期） */
    @SuppressWarnings("unchecked")
    private void postAndHandle(String token, Map<String, Object> body) {
        String url = String.format(SEND_URL, token);
        try {
            Map<String, Object> resp = restTemplate.postForObject(url, body, Map.class);
            if (resp == null) {
                log.warn("发送消息响应为空");
                return;
            }
            Number errCode = (Number) resp.get("errcode");
            int code = errCode != null ? errCode.intValue() : -1;
            if (code == 0) {
                log.debug("消息发送成功");
                return;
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
                        if (retryCode != null && retryCode.intValue() != 0) {
                            log.warn("重发仍然失败: errcode={}, errmsg={}", retryCode, retryResp.get("errmsg"));
                        }
                    }
                }
                return;
            }
            log.warn("发送消息失败: errcode={}, errmsg={}", code, resp.get("errmsg"));
        } catch (Exception e) {
            log.warn("发送消息 HTTP 异常: {}", e.getMessage());
        }
    }

}
