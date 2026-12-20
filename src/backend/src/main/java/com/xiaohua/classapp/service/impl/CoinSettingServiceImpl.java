package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.xiaohua.classapp.entity.CoinSetting;
import com.xiaohua.classapp.mapper.CoinSettingMapper;
import com.xiaohua.classapp.service.CoinSettingService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class CoinSettingServiceImpl implements CoinSettingService {

    private final CoinSettingMapper coinSettingMapper;

    @Override
    public Map<String, Integer> getAllSettings() {
        List<CoinSetting> list = coinSettingMapper.selectList(null);
        Map<String, Integer> map = new LinkedHashMap<>();
        for (CoinSetting s : list) {
            map.put(s.getSettingKey(), s.getSettingValue());
        }
        return map;
    }

    @Override
    public int getValue(String key, int defaultValue) {
        CoinSetting setting = coinSettingMapper.selectByKey(key);
        return setting != null ? setting.getSettingValue() : defaultValue;
    }

    @Override
    public void updateSettings(Map<String, Integer> settings) {
        if (settings == null || settings.isEmpty()) {
            return;
        }
        for (Map.Entry<String, Integer> entry : settings.entrySet()) {
            CoinSetting existing = coinSettingMapper.selectByKey(entry.getKey());
            if (existing == null) {
                CoinSetting created = new CoinSetting();
                created.setSettingKey(entry.getKey());
                created.setSettingValue(entry.getValue());
                created.setDescription("管理后台配置项: " + entry.getKey());
                coinSettingMapper.insert(created);
            } else {
                LambdaUpdateWrapper<CoinSetting> wrapper = new LambdaUpdateWrapper<>();
                wrapper.eq(CoinSetting::getSettingKey, entry.getKey())
                       .set(CoinSetting::getSettingValue, entry.getValue());
                coinSettingMapper.update(wrapper);
            }
        }
        log.info("金币配置已更新: {}", settings);
    }
}
