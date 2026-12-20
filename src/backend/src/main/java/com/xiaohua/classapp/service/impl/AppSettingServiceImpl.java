package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.entity.AppSetting;
import com.xiaohua.classapp.mapper.AppSettingMapper;
import com.xiaohua.classapp.service.AppSettingService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class AppSettingServiceImpl implements AppSettingService {

    private final AppSettingMapper appSettingMapper;

    @Override
    public Map<String, String> getAllSettings() {
        List<AppSetting> list = appSettingMapper.selectList(null);
        Map<String, String> map = new LinkedHashMap<>();
        for (AppSetting s : list) {
            map.put(s.getSettingKey(), s.getSettingValue());
        }
        return map;
    }

    @Override
    public String getString(String key, String defaultValue) {
        String value = appSettingMapper.selectValueByKey(key);
        return value != null ? value : defaultValue;
    }

    @Override
    public BigDecimal getDecimal(String key, BigDecimal defaultValue) {
        String value = appSettingMapper.selectValueByKey(key);
        if (value == null || value.isBlank()) {
            return defaultValue;
        }
        try {
            return new BigDecimal(value);
        } catch (NumberFormatException e) {
            log.warn("配置值格式错误: key={}, value={}, 使用默认值", key, value);
            return defaultValue;
        }
    }

    @Override
    public void updateSettings(Map<String, String> settings) {
        if (settings == null || settings.isEmpty()) {
            return;
        }
        for (Map.Entry<String, String> entry : settings.entrySet()) {
            AppSetting existing = appSettingMapper.selectOne(
                new LambdaQueryWrapper<AppSetting>()
                    .eq(AppSetting::getSettingKey, entry.getKey())
                    .last("LIMIT 1")
            );
            if (existing == null) {
                AppSetting created = new AppSetting();
                created.setSettingKey(entry.getKey());
                created.setSettingValue(entry.getValue());
                created.setDescription("管理后台配置项: " + entry.getKey());
                appSettingMapper.insert(created);
            } else {
                LambdaUpdateWrapper<AppSetting> wrapper = new LambdaUpdateWrapper<>();
                wrapper.eq(AppSetting::getSettingKey, entry.getKey())
                       .set(AppSetting::getSettingValue, entry.getValue());
                appSettingMapper.update(wrapper);
            }
        }
        log.info("应用配置已更新: {}", settings);
    }
}
