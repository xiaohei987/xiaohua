package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.BiologyFigureLibrary;

import java.util.List;

/**
 * 生物识图题图库管理：预生成结构图，人工审核启用后供生物试卷出识图题引用。
 */
public interface BiologyFigureLibraryService {

    /**
     * 生成一张图库结构图（status=0 待审核）。
     *
     * @param name           图名（出题引用的唯一标识）
     * @param knowledgePoint 所属知识点
     * @param semester       适用学期（上册/下册，可空表示通用）
     * @param prompt         画面描述（含标号与结构的对应位置描述）
     * @param figureDesc     出题用的结构对应描述（可空，缺省用 prompt）
     */
    BiologyFigureLibrary generate(String name, String knowledgePoint, String semester,
                                  String prompt, String figureDesc);

    List<BiologyFigureLibrary> listAll();

    /** 启用/停用（审核动作），仅启用状态的图参与出题 */
    void updateStatus(Long id, int status);

    /** 删除图库条目并删除对应图片文件 */
    void delete(Long id);
}
