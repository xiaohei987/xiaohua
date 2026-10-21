package com.xiaohua.classapp.util;

import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 进程内"近期已生成题目指纹"缓存，弥补查重发生在生成期、题目入库在组卷完成后之间的时间差：
 * 1. 同一张卷的各模块并行生成，后开始的比对能看到先完成模块的题目，减少同卷跨模块重复；
 * 2. 多人同时出卷时，后完成方能避开先完成方的题目，减少并发窗口内两张卷出现同题。
 * 仅保留最近 TTL 内、最多 MAX_SIZE 条指纹，进程重启即失效；只作数据库查重的补充。
 */
public final class RecentQuestionFingerprints {

    private RecentQuestionFingerprints() {
    }

    /** 需覆盖"生成→入库"的完整窗口（出卷最长约3分钟），并留足并发出卷的余量 */
    private static final long TTL_MILLIS = 30 * 60 * 1000L;
    private static final int MAX_SIZE = 2000;

    private static final Map<String, Long> FINGERPRINTS = new LinkedHashMap<>();

    /** 指纹与近期任一条的相似度达到阈值即视为重复 */
    public static synchronized boolean isNearDuplicate(String fingerprint, double threshold) {
        if (fingerprint == null || fingerprint.isEmpty()) {
            return false;
        }
        evictExpired();
        for (String recent : FINGERPRINTS.keySet()) {
            if (QuestionDedupUtil.similarity(fingerprint, recent) >= threshold) {
                return true;
            }
        }
        return false;
    }

    /** 题目查重通过（确认保留）或从题库回填复用时登记指纹 */
    public static synchronized void add(String fingerprint) {
        if (fingerprint == null || fingerprint.isEmpty()) {
            return;
        }
        evictExpired();
        if (FINGERPRINTS.size() >= MAX_SIZE) {
            Iterator<String> it = FINGERPRINTS.keySet().iterator();
            for (int i = 0; i < MAX_SIZE / 2 && it.hasNext(); i++) {
                it.next();
                it.remove();
            }
        }
        FINGERPRINTS.put(fingerprint, System.currentTimeMillis());
    }

    private static void evictExpired() {
        long deadline = System.currentTimeMillis() - TTL_MILLIS;
        Iterator<Map.Entry<String, Long>> it = FINGERPRINTS.entrySet().iterator();
        while (it.hasNext()) {
            if (it.next().getValue() < deadline) {
                it.remove();
            } else {
                break;
            }
        }
    }
}
