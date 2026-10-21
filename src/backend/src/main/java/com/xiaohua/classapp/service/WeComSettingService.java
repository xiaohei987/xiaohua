package com.xiaohua.classapp.service;

import java.util.Map;

/**
 * 企业微信数据库配置服务
 */
public interface WeComSettingService {

    /** 获取所有 WeCom 配置 */
    Map<String, String> getAllSettings();

    /** 获取单个配置值 */
    String getValue(String key, String defaultValue);

    /** 批量更新配置 */
    void updateSettings(Map<String, String> settings);
}
