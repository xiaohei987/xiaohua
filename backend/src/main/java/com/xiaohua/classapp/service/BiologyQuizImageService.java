package com.xiaohua.classapp.service;

/**
 * 生物考试题配图生成：基于 AI 输出的 imagePrompt 实时生图，
 * 按最终提示词哈希做文件级缓存，失败由调用方降级为纯文字题。
 */
public interface BiologyQuizImageService {

    /**
     * 生成或复用一张生物题配图。
     *
     * @param questionContent 题干内容（用于生图语境）
     * @param imagePrompt     AI 给出的画面描述
     * @return 图片下载相对路径，如 /api/file/download/biology_quiz_images/xxx.png
     */
    String getOrGenerate(String questionContent, String imagePrompt);
}
