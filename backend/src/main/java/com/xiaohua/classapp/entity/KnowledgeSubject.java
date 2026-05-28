package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("knowledge_subjects")
public class KnowledgeSubject {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private String subjectId;
    private String subjectName;
    private String subjectColor;
    private Integer isAvailable;
    private Integer sortOrder;
}
