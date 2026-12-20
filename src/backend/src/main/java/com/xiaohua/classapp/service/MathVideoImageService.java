package com.xiaohua.classapp.service;

/** 数学视频闯关题图片生成与30天缓存。 */
public interface MathVideoImageService {
    String getOrGenerate(String videoId, String questionContent, String imagePrompt);
}
