package com.xiaohua.classapp.config;

/**
 * 企业微信通知接收账号配置 POJO — 对应 wecom_accounts.json
 */
public class WeComAccounts {

    /** 接收通知的成员 UserID，多个用 | 分隔 */
    private String touser;

    public String getTouser() { return touser; }
    public void setTouser(String touser) { this.touser = touser; }

    /** touser 是否已配置 */
    public boolean hasTouser() {
        return touser != null && !touser.isEmpty();
    }
}
