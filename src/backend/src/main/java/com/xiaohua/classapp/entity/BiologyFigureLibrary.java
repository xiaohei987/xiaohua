package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("biology_figure_library")
public class BiologyFigureLibrary {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String name;
    private String knowledgePoint;
    /** 适用学期（上册/下册，空表示通用） */
    private String semester;
    /** 文件下载相对路径，如 /api/file/download/biology_figure_library/xxx.png */
    private String imagePath;
    /** 图中标号与结构的对应描述，供出题 AI 生成识图题使用 */
    private String figureDesc;
    /** 0=待审核 1=启用 */
    private Integer status;
    private LocalDateTime createdAt;
}
