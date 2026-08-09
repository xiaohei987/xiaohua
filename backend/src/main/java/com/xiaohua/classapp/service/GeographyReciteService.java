package com.xiaohua.classapp.service;

import java.util.Map;

public interface GeographyReciteService {
    Map<String, Object> getToday(Long userId);

    Map<String, Object> complete(Long userId, Long pointId,
                                 Double fillAccuracy, Double reciteAccuracy, Double dictationAccuracy);

    Map<String, Object> getProgress(Long userId);

    Map<String, Object> getPoints(Long userId, int page, int size);

    Map<String, Object> getSettings();
}
