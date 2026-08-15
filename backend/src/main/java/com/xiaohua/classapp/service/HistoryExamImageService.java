package com.xiaohua.classapp.service;

/** 历史考试试炼题目配图生成：基于 AI 输出的 imagePrompt 实时生图，文件名哈希即缓存。 */
public interface HistoryExamImageService {

    /**
     * 生成或复用一张历史题配图。
     *
     * @param questionContent 题目内容（用于丰富提示词）
     * @param imagePrompt     AI 给出的画面描述
     * @return 图片下载路径（/api/file/download/history_exam_images/xxx.png）
     */
    String getOrGenerate(String questionContent, String imagePrompt);
}
