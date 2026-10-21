package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("knowledge_points")
public class KnowledgePoint {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String pointId;
    private String bookId;
    private Integer lessonOrder;
    private String lessonTitle;
    private Integer pointOrder;
    private String title;
    private String content;
    private String keywords;
    private Integer keywordCount;
}
