package com.xiaohua.classapp.service;

/** 数学考试题配图生成与30天缓存。 */
public interface ExamQuestionImageService {

    /** 几何/函数图象类示意图：教材线条风格，不含任何标注。 */
    String TYPE_GEOMETRY = "geometry";
    /** 应用题情境插画：儿童友好彩色插画风，不含数学信息。 */
    String TYPE_SCENE = "scene";

    String getOrGenerate(String questionId, String questionContent, String imagePrompt, String imageType);
}
