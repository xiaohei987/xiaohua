package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("knowledge_books")
public class KnowledgeBook {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String bookId;
    private String subjectId;
    private String gradeId;
    private String semester;
    private String title;
    private String sourcePdf;
    private Integer totalPoints;
}
