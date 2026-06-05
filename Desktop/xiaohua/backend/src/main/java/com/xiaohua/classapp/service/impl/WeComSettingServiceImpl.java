package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.entity.WeComSetting;
import com.xiaohua.classapp.mapper.WeComSettingMapper;
import com.xiaohua.classapp.service.WeComSettingService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class WeComSettingServiceImpl implements WeComSettingService {

    private final WeComSettingMapper weComSettingMapper;

    @Override
    public Map<String, String> getAllSettings() {
        List<WeComSetting> list = weComSettingMapper.selectList(null);
        Map<String, String> map = new LinkedHashMap<>();
        for (WeComSetting s : list) {
            map.put(s.getSettingKey(), s.getSettingValue());
        }
        return map;
    }

    @Override
    public String getValue(String key, String defaultValue) {
        WeComSetting setting = weComSettingMapper.selectByKey(key);
        return setting != null && setting.getSettingValue() != null
            ? setting.getSettingValue() : defaultValue;
    }

    @Override
    public void updateSettings(Map<String, String> settings) {
        for (Map.Entry<String, String> entry : settings.entrySet()) {
            LambdaUpdateWrapper<WeComSetting> wrapper = new LambdaUpdateWrapper<>();
            wrapper.eq(WeComSetting::getSettingKey, entry.getKey())
                   .set(WeComSetting::getSettingValue, entry.getValue());
            int updated = weComSettingMapper.update(wrapper);
            if (updated == 0) {
                // 不存在则插入
                WeComSetting s = new WeComSetting();
                s.setSettingKey(entry.getKey());
                s.setSettingValue(entry.getValue());
                s.setUpdatedAt(java.time.LocalDateTime.now());
                weComSettingMapper.insert(s);
            }
        }
        log.info("企业微信配置已更新: {}", settings.keySet());
    }
}
