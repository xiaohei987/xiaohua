package com.xiaohua.classapp.service;

import java.math.BigDecimal;
import java.util.Map;

public interface AppSettingService {

    /** 获取所有配置 */
    Map<String, String> getAllSettings();

    /** 获取单个配置值（字符串） */
    String getString(String key, String defaultValue);

    /** 获取单个配置值（Decimal） */
    BigDecimal getDecimal(String key, BigDecimal defaultValue);

    /** 批量更新配置 */
    void updateSettings(Map<String, String> settings);
}
