package com.xiaohua.classapp.service;

/** 数学考试题配图生成与30天缓存。 */
public interface ExamQuestionImageService {

    /** 几何/函数图象类示意图：教材线条风格，不含任何标注。 */
    String TYPE_GEOMETRY = "geometry";
    /** 应用题情境插画：儿童友好彩色插画风，不含数学信息。 */
    String TYPE_SCENE = "scene";

    /**
     * 获取配图：命中缓存直接返回，未命中同步生成（同 key 在途请求复用同一结果）。
     * 生成耗时可达数十秒，仅供出卷等异步链路调用，禁止在 HTTP 同步下发链路使用。
     */
    String getOrGenerate(String questionId, String questionContent, String imagePrompt, String imageType);

    /**
     * 只读缓存：命中返回图片路径，未命中返回 null，不触发任何生图。
     * 供试卷下发等对耗时敏感的同步链路使用。
     */
    String findCached(String questionId, String questionContent, String imagePrompt, String imageType);

    /**
     * 后台异步生成并写入缓存，立即返回不阻塞调用方；已在生成中或已有缓存时为空操作。
     */
    void warmAsync(String questionId, String questionContent, String imagePrompt, String imageType);
}
