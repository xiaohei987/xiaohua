package com.xiaohua.classapp.config;

/**
 * 企业微信自建应用配置 POJO — 对应 wecom_config.json
 */
public class WeComConfig {

    private String corpId;
    private Integer agentId;
    private String secret;

    public String getCorpId() { return corpId; }
    public void setCorpId(String corpId) { this.corpId = corpId; }

    public Integer getAgentId() { return agentId; }
    public void setAgentId(Integer agentId) { this.agentId = agentId; }

    public String getSecret() { return secret; }
    public void setSecret(String secret) { this.secret = secret; }

    /** 配置是否完整可用 */
    public boolean isValid() {
        return corpId != null && !corpId.isEmpty()
            && agentId != null && agentId > 0
            && secret != null && !secret.isEmpty();
    }
}
