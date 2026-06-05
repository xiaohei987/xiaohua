package com.xiaohua.classapp.config;

import com.xiaohua.classapp.service.WeComSettingService;
import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Component;

/**
 * 企业微信配置提供器（数据库版，替代旧的 JSON 文件 WeComConfigLoader）。
 *
 * 从 wecom_settings 表读取，天然支持热更新（无需手动 reload）。
 * 使用 @Lazy 确保 DatabaseUpgradeRunner 建表完成后再首次查询。
 */
@Component
@Lazy
public class WeComConfigProvider {

    private static final Logger log = LoggerFactory.getLogger(WeComConfigProvider.class);

    private final WeComSettingService weComSettingService;

    public WeComConfigProvider(WeComSettingService weComSettingService) {
        this.weComSettingService = weComSettingService;
    }

    @PostConstruct
    public void init() {
        try {
            logStatus();
        } catch (Exception e) {
            log.warn("企业微信配置表尚未就绪（等待 DatabaseUpgradeRunner 建表）: {}", e.getMessage());
        }
    }

    /** 获取企业微信凭证配置 */
    public WeComConfig getConfig() {
        String corpId = weComSettingService.getValue("corp_id", "");
        String agentIdStr = weComSettingService.getValue("agent_id", "0");
        String secret = weComSettingService.getValue("secret", "");

        WeComConfig cfg = new WeComConfig();
        cfg.setCorpId(corpId.isEmpty() ? null : corpId);
        try {
            cfg.setAgentId(Integer.parseInt(agentIdStr));
        } catch (NumberFormatException e) {
            cfg.setAgentId(0);
        }
        cfg.setSecret(secret.isEmpty() ? null : secret);
        return cfg;
    }

    /** 获取全局 touser */
    public String getTouser() {
        return weComSettingService.getValue("touser", "");
    }

    /** 获取全局 adminNotifiers */
    public String getAdminNotifiers() {
        return weComSettingService.getValue("admin_notifiers", "");
    }

    /** 整体是否可用（有配置且有效） */
    public boolean isAvailable() {
        WeComConfig cfg = getConfig();
        return cfg != null && cfg.isValid();
    }

    /** 是否有全局 touser */
    public boolean hasTouser() {
        String touser = getTouser();
        return touser != null && !touser.isEmpty();
    }

    /** 是否有 adminNotifiers */
    public boolean hasAdminNotifiers() {
        String notifiers = getAdminNotifiers();
        return notifiers != null && !notifiers.isEmpty();
    }

    /** 是否有任意全局接收人 */
    public boolean hasAnyGlobalRecipients() {
        return hasTouser() || hasAdminNotifiers();
    }

    /** 打印当前配置状态（启动时调用） */
    public void logStatus() {
        if (isAvailable()) {
            WeComConfig cfg = getConfig();
            log.info("企业微信配置已就绪: corpId={}, agentId={}", cfg.getCorpId(), cfg.getAgentId());
        } else {
            log.warn("企业微信配置不完整（corpId/agentId/secret 缺失），通知功能将静默关闭");
        }
        if (hasTouser()) {
            log.info("企业微信全局 touser: {}", getTouser());
        }
        if (hasAdminNotifiers()) {
            log.info("企业微信 adminNotifiers: {}", getAdminNotifiers());
        }
    }
}
