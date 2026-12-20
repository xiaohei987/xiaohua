package com.xiaohua.classapp.service;

/** 地理试炼题配图生成。图片路径持久化在 exam_questions.image_urls，无独立缓存表。 */
public interface GeographyImageService {

    /**
     * 为地理题目生成一张配图。
     *
     * @param questionContent 题目内容（供生图提示词参考情境）
     * @param imagePrompt     出题 LLM 给出的配图描述
     * @param imageType       图片类型：景观图 / 示意图
     * @return 下载路径（/api/file/download/geography_images/xxx.png），失败返回 null
     */
    String generate(String questionContent, String imagePrompt, String imageType);
}
