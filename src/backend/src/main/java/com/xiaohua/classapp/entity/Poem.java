package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("poems")
public class Poem {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String poemId;
    private String title;
    private String author;
    private String dynasty;
    private String semester;
    private String content;
    private String gradeId;
}
