package com.xiaohua.classapp.config;

/**
 * 企业微信通知接收账号配置 POJO — 对应 wecom_accounts.json
 */
public class WeComAccounts {

    /** 接收通知的成员 UserID，多个用 | 分隔 */
    private String touser;

    /** 管理员通知接收人 UserID（所有学生的通知同时发给这些人），多个用 | 分隔 */
    private String adminNotifiers;

    public String getTouser() { return touser; }
    public void setTouser(String touser) { this.touser = touser; }

    public String getAdminNotifiers() { return adminNotifiers; }
    public void setAdminNotifiers(String adminNotifiers) { this.adminNotifiers = adminNotifiers; }

    /** touser 是否已配置 */
    public boolean hasTouser() {
        return touser != null && !touser.isEmpty();
    }

    /** adminNotifiers 是否已配置 */
    public boolean hasAdminNotifiers() {
        return adminNotifiers != null && !adminNotifiers.isEmpty();
    }
}
