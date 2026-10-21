package com.xiaohua.classapp.util;

import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;

/**
 * 题目查重指纹与相似度工具（语文/数学/历史/政治/生物/地理 AI 出题共用）。
 *
 * 归一化必须保留数学与度量符号：若直接剔除 \p{P}\p{S}，
 * "+"、"-"、"×"、"÷"、"="、"%"、"." 等会全部消失，
 * "3x+5=11" 与 "3x-5=11"、"3.14" 与 "314" 的指纹将完全相同而被误判重复。
 * 因此先把符号替换为占位字母（占位字母不会被后续剔除），再去除其余空白/标点/符号。
 */
public final class QuestionDedupUtil {

    private QuestionDedupUtil() {
    }

    private static final Map<Character, Character> SYMBOL_PLACEHOLDERS = createSymbolPlaceholders();

    private static Map<Character, Character> createSymbolPlaceholders() {
        Map<Character, Character> map = new HashMap<>();
        char placeholder = 'A';
        for (String group : new String[]{
                "+＋",                    // 加
                "-‐‑‒–—―−－",              // 减（含各类连字符与破折号）
                "×✕✖∗",                   // 乘
                "÷",                      // 除
                "/／∕",                    // 分数线
                "=＝",                     // 等于
                "<＜≤",                    // 小于
                ">＞≥",                    // 大于
                "≠",                      // 不等于
                "±",                      // 正负号
                "≈≒",                     // 约等于
                "%％‰",                    // 百分比/千分比
                ".．",                     // 小数点（区分 3.14 与 314）
                ":：",                     // 比号/冒号（区分 3:4 与 34）
                "°",                      // 角度
                "℃℉",                     // 温度
                "√",                      // 根号
                "^＾"                     // 乘方
        }) {
            char ph = placeholder++;
            for (char c : group.toCharArray()) {
                map.put(c, ph);
            }
        }
        return map;
    }

    public static String normalize(String text) {
        if (text == null || text.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder(text.length());
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            Character placeholder = SYMBOL_PLACEHOLDERS.get(c);
            sb.append(placeholder != null ? placeholder : c);
        }
        return sb.toString()
                .replaceAll("[\\s\\p{P}\\p{S}]+", "")
                .toLowerCase();
    }

    /** 最长公共子串 ÷ 较短串长度；相等或短串包含于长串时直接判 1.0，省去 DP */
    public static double similarity(String s1, String s2) {
        if (s1 == null || s2 == null || s1.isEmpty() || s2.isEmpty()) {
            return 0.0;
        }
        if (s1.equals(s2)) {
            return 1.0;
        }
        String shorter = s1.length() <= s2.length() ? s1 : s2;
        String longer = shorter == s1 ? s2 : s1;
        if (longer.contains(shorter)) {
            return 1.0;
        }
        return (double) longestCommonSubstring(shorter, longer) / shorter.length();
    }

    private static int longestCommonSubstring(String s1, String s2) {
        int n = s2.length();
        int[] prev = new int[n + 1];
        int[] curr = new int[n + 1];
        int maxLen = 0;
        for (int i = 1; i <= s1.length(); i++) {
            for (int j = 1; j <= n; j++) {
                if (s1.charAt(i - 1) == s2.charAt(j - 1)) {
                    curr[j] = prev[j - 1] + 1;
                    if (curr[j] > maxLen) {
                        maxLen = curr[j];
                    }
                } else {
                    curr[j] = 0;
                }
            }
            int[] tmp = prev;
            prev = curr;
            curr = tmp;
            Arrays.fill(curr, 0);
        }
        return maxLen;
    }
}
