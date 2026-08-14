package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.entity.AiSetting;
import com.xiaohua.classapp.mapper.AiSettingMapper;
import com.xiaohua.classapp.service.AiSettingService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiSettingServiceImpl implements AiSettingService {

    private static final String ENCRYPTED_PREFIX = "enc:v1:";
    private static final int GCM_TAG_LENGTH = 128;
    private static final int IV_LENGTH = 12;
    private static final SecureRandom RANDOM = new SecureRandom();

    private static final String TEXT_API_KEY = "text_api_key";
    private static final String IMAGE_API_KEY = "image_api_key";

    private final AiSettingMapper aiSettingMapper;

    @Value("${xiaohua.ai-settings.encryption-key:${xiaohua.jwt.secret}}")
    private String encryptionKey;

    private SecretKeySpec secretKey;

    @PostConstruct
    void initKey() {
        if (encryptionKey == null || encryptionKey.isBlank()) {
            throw new IllegalStateException("AI 配置加密密钥未配置，请设置 AI_SETTINGS_ENCRYPTION_KEY 或 JWT_SECRET");
        }
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(encryptionKey.getBytes(StandardCharsets.UTF_8));
            secretKey = new SecretKeySpec(digest, "AES");
        } catch (Exception e) {
            throw new IllegalStateException("AI 配置加密密钥初始化失败", e);
        }
    }

    @Override
    public String getValue(String key, String defaultValue) {
        String value = aiSettingMapper.selectValueByKey(key);
        if (value == null || value.isBlank()) {
            return defaultValue;
        }
        if (isSecretKey(key)) {
            try {
                return decrypt(value);
            } catch (Exception e) {
                log.error("AI 配置解密失败: key={}", key, e);
                return defaultValue;
            }
        }
        return value;
    }

    @Override
    public void updateSettings(Map<String, String> settings) {
        if (settings == null || settings.isEmpty()) {
            return;
        }
        for (Map.Entry<String, String> entry : settings.entrySet()) {
            String key = entry.getKey();
            String value = entry.getValue() == null ? "" : entry.getValue().trim();
            String storedValue = isSecretKey(key) ? encrypt(value) : value;
            AiSetting existing = aiSettingMapper.selectOne(
                    new LambdaQueryWrapper<AiSetting>()
                            .eq(AiSetting::getSettingKey, key)
                            .last("LIMIT 1")
            );
            if (existing == null) {
                AiSetting created = new AiSetting();
                created.setSettingKey(key);
                created.setSettingValue(storedValue);
                aiSettingMapper.insert(created);
            } else {
                aiSettingMapper.update(
                        new LambdaUpdateWrapper<AiSetting>()
                                .eq(AiSetting::getSettingKey, key)
                                .set(AiSetting::getSettingValue, storedValue)
                                .set(AiSetting::getUpdatedAt, java.time.LocalDateTime.now())
                );
            }
        }
        log.info("AI 配置已更新: {}", settings.keySet());
    }

    private boolean isSecretKey(String key) {
        return TEXT_API_KEY.equals(key) || IMAGE_API_KEY.equals(key);
    }

    private String encrypt(String value) {
        try {
            byte[] iv = new byte[IV_LENGTH];
            RANDOM.nextBytes(iv);
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.ENCRYPT_MODE, secretKey, new GCMParameterSpec(GCM_TAG_LENGTH, iv));
            byte[] encrypted = cipher.doFinal(value.getBytes(StandardCharsets.UTF_8));
            return ENCRYPTED_PREFIX
                    + Base64.getUrlEncoder().withoutPadding().encodeToString(iv)
                    + ":"
                    + Base64.getUrlEncoder().withoutPadding().encodeToString(encrypted);
        } catch (Exception e) {
            throw new IllegalStateException("AI 配置加密失败", e);
        }
    }

    private String decrypt(String value) throws Exception {
        if (!value.startsWith(ENCRYPTED_PREFIX)) {
            // 兼容早期手工写入的配置，后续管理员保存时会自动转为密文。
            return value;
        }
        String[] parts = value.substring(ENCRYPTED_PREFIX.length()).split(":", 2);
        if (parts.length != 2) {
            throw new IllegalArgumentException("密文格式错误");
        }
        byte[] iv = Base64.getUrlDecoder().decode(parts[0]);
        byte[] encrypted = Base64.getUrlDecoder().decode(parts[1]);
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.DECRYPT_MODE, secretKey, new GCMParameterSpec(GCM_TAG_LENGTH, iv));
        return new String(cipher.doFinal(encrypted), StandardCharsets.UTF_8);
    }
}
