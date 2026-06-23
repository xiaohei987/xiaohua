package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.Data;

import java.util.List;

@Data
@TableName("questions")
public class Question {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String questionId;
    private String lessonId;
    private Integer questionType;
    private String content;
    private String options;
    private String correctAnswer;
    private String hint;
    private Integer score;
    private String explanation;
    private String previousLine;
    private String nextLine;

    @JsonProperty("typeLabel")
    public String getTypeLabel() {
        if (questionType == null) return "选择题";
        return switch (questionType) {
            case 2 -> "填空题";
            case 3 -> "简答题";
            case 4 -> "默写题";
            case 5 -> "计算题";
            case 6 -> "判断题";
            default -> "选择题";
        };
    }

    @JsonProperty("optionsList")
    public List<String> getOptionsList() {
        if (options == null || options.isEmpty()) return null;
        try {
            List<String> list = new ObjectMapper()
                    .readValue(options, new TypeReference<>() {});
            if (list != null) {
                list = list.stream()
                        .filter(o -> o != null && !o.trim().isEmpty())
                        .toList();
                if (list.isEmpty()) return null;
            }
            return list;
        } catch (Exception e) {
            return null;
        }
    }
}
