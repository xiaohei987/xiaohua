package com.xiaohua.classapp.service;

/**
 * 数学视频闯关图片题白名单。
 * 范围对应当前题库中确实需要几何图、函数图象或统计图的视频。
 */
public final class MathVideoImagePolicy {

    private MathVideoImagePolicy() {
    }

    public static boolean supports(String videoId) {
        if (videoId == null) return false;
        if (videoId.startsWith("mv8_")) {
            String number = videoId.substring(4);
            return inRange(number, 3, 3)
                    || inRange(number, 5, 63)
                    || inRange(number, 127, 165)
                    || inRange(number, 168, 168)
                    || inRange(number, 170, 170)
                    || inRange(number, 172, 177);
        }
        if (videoId.startsWith("mv9_")) {
            String number = videoId.substring(4);
            return inRange(number, 23, 78) || inRange(number, 87, 131);
        }
        if (videoId.startsWith("mv")) {
            String number = videoId.substring(2);
            return inRange(number, 4, 4)
                    || inRange(number, 23, 23)
                    || inRange(number, 35, 36)
                    || inRange(number, 57, 70)
                    || inRange(number, 72, 72)
                    || inRange(number, 76, 100)
                    || inRange(number, 109, 112)
                    || inRange(number, 116, 117);
        }
        return false;
    }

    private static boolean inRange(String numberText, int min, int max) {
        try {
            int number = Integer.parseInt(numberText);
            return number >= min && number <= max;
        } catch (NumberFormatException e) {
            return false;
        }
    }
}
