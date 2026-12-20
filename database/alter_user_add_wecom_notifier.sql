-- ==========================================================
-- 用户表新增 wecom_notifier 字段
-- 通知人企业微信 UserID，用于指定谁接收该学生的任务完成报告
-- NULL = 使用全局 touser（wecom_accounts.json 配置）
-- ==========================================================

ALTER TABLE users
  ADD COLUMN wecom_notifier VARCHAR(128) DEFAULT NULL
  COMMENT '通知人企业微信 UserID（NULL 则发给全局 touser）'
  AFTER wecom_userid;
