package com.xiaohua.classapp.service;

import java.util.Map;

/** AI 文本和图片模型配置，密钥只在后端内部解密使用。 */
public interface AiSettingService {

    String getValue(String key, String defaultValue);

    void updateSettings(Map<String, String> settings);
}
