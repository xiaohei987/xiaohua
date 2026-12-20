package com.xiaohua.classapp.service;

import com.xiaohua.classapp.common.ReciteSubject;

import java.util.Map;

/**
 * 学科背诵统一接口：四学科共用同一套流程（今日任务/完成判分/进度/列表/设置），
 * 差异全部由 {@link ReciteSubject}（表名、学科名）承载。
 */
public interface SubjectReciteService {

    Map<String, Object> getToday(ReciteSubject subject, Long userId);

    Map<String, Object> complete(ReciteSubject subject, Long userId, Long pointId,
                                 Double fillAccuracy, Double reciteAccuracy, Double dictationAccuracy);

    Map<String, Object> getProgress(ReciteSubject subject, Long userId);

    Map<String, Object> getPoints(ReciteSubject subject, Long userId, int page, int size);

    /** 四科共用 knowledge_recite_* 一套配置，与学科无关 */
    Map<String, Object> getSettings();
}
