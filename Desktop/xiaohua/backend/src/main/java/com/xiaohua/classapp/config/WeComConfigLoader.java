package com.xiaohua.classapp.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.io.File;
import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 企业微信 JSON 配置加载器。
 *
 * 从 config/wecom_config.json 和 config/wecom_accounts.json 读取配置。
 * 支持 ${ENV_VAR} 语法引用环境变量（用于 secret 等敏感字段）。
 * 支持 reload() 热重载，修改 JSON 后无需重启后端。
 */
@Component
public class WeComConfigLoader {

    private static final Logger log = LoggerFactory.getLogger(WeComConfigLoader.class);
    private static final Pattern ENV_PATTERN = Pattern.compile("\\$\\{([^}]+)\\}");

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Value("${xiaohua.wecom.config-path:config/wecom_config.json}")
    private String configPath;

    @Value("${xiaohua.wecom.accounts-path:config/wecom_accounts.json}")
    private String accountsPath;

    private volatile WeComConfig config;
    private volatile WeComAccounts accounts;
    private volatile boolean loaded = false;

    @PostConstruct
    public synchronized void init() {
        loadConfig();
        loadAccounts();
    }

    /** 重新加载所有配置（热重载） */
    public synchronized void reload() {
        log.info("重新加载企业微信配置...");
        loadConfig();
        loadAccounts();
    }

    /** 获取企业微信凭证配置 */
    public WeComConfig getConfig() {
        if (!loaded) init();
        return config;
    }

    /** 获取通知账号配置 */
    public WeComAccounts getAccounts() {
        if (!loaded) init();
        return accounts;
    }

    /** 整体是否可用（有配置且有效） */
    public boolean isAvailable() {
        WeComConfig cfg = getConfig();
        return cfg != null && cfg.isValid();
    }

    // ============================================================
    // 内部加载
    // ============================================================

    private void loadConfig() {
        File file = resolvePath(configPath);
        if (!file.exists()) {
            log.warn("企业微信配置文件不存在: {}（通知功能将静默关闭）", file.getAbsolutePath());
            config = null;
            return;
        }
        try {
            WeComConfig raw = objectMapper.readValue(file, WeComConfig.class);
            if (raw != null) {
                resolveEnvVars(raw);
            }
            config = raw;
            if (config != null && config.isValid()) {
                log.info("企业微信配置加载成功: corpId={}, agentId={}", config.getCorpId(), config.getAgentId());
            } else {
                log.warn("企业微信配置不完整（corpId/agentId/secret 缺失），通知功能将静默关闭");
            }
        } catch (IOException e) {
            log.error("企业微信配置文件解析失败: {}", e.getMessage());
            config = null;
        }
    }

    private void loadAccounts() {
        File file = resolvePath(accountsPath);
        if (!file.exists()) {
            log.warn("企业微信账号配置文件不存在: {}（通知功能将静默关闭）", file.getAbsolutePath());
            accounts = null;
            return;
        }
        try {
            accounts = objectMapper.readValue(file, WeComAccounts.class);
            if (accounts != null && accounts.hasTouser()) {
                log.info("企业微信账号配置加载成功: touser={}", accounts.getTouser());
            } else {
                log.warn("企业微信账号配置中 touser 为空");
                accounts = null;
            }
        } catch (IOException e) {
            log.error("企业微信账号配置文件解析失败: {}", e.getMessage());
            accounts = null;
        }
    }

    /** 解析 ${ENV_VAR} 语法为环境变量值 */
    private void resolveEnvVars(WeComConfig cfg) {
        if (cfg.getSecret() != null) {
            cfg.setSecret(resolveEnv(cfg.getSecret()));
        }
    }

    private String resolveEnv(String value) {
        if (value == null) return null;
        Matcher matcher = ENV_PATTERN.matcher(value);
        StringBuffer sb = new StringBuffer();
        while (matcher.find()) {
            String envKey = matcher.group(1);
            String envVal = System.getenv(envKey);
            if (envVal == null) {
                log.warn("环境变量 {} 未设置，请检查", envKey);
                matcher.appendReplacement(sb, "");
            } else {
                matcher.appendReplacement(sb, Matcher.quoteReplacement(envVal));
            }
        }
        matcher.appendTail(sb);
        return sb.toString();
    }

    private File resolvePath(String path) {
        Path p = Paths.get(path);
        if (p.isAbsolute()) {
            return p.toFile();
        }
        // 相对路径基于项目根目录（backend/）
        return new File(System.getProperty("user.dir"), path);
    }
}
