package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@TableName("textbooks")
public class Textbook {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String bookId;
    private String name;
    private String gradeId;
    private String subjectId;
    private String publisher;
    private String semester;
    private LocalDateTime createdAt;

    @TableField(exist = false)
    private Integer lessonCount;

    @TableField(exist = false)
    private List<Unit> units;
}
