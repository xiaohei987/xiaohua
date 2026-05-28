package com.xiaohua.classapp.service;

import java.util.Map;

public interface CoinSettingService {
    /** 获取所有金币配置 */
    Map<String, Integer> getAllSettings();

    /** 获取单个配置值 */
    int getValue(String key, int defaultValue);

    /** 批量更新配置 */
    void updateSettings(Map<String, Integer> settings);
}
