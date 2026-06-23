package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;

@Data
@TableName("lessons")
public class Lesson {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String lessonId;
    private String title;
    private String author;
    private Integer lessonType;
    private String unitId;
    private String bookId;
    private String description;
    private String content;

    @JsonProperty("typeLabel")
    public String getTypeLabel() {
        if (lessonType == null) return "现代文";
        return switch (lessonType) {
            case 2 -> "古诗文";
            case 3 -> "数学";
            case 4 -> "历史";
            case 5 -> "政治";
            case 6 -> "生物";
            case 7 -> "地理";
            default -> "现代文";
        };
    }
}
