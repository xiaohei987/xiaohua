package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@TableName("exam_questions")
public class ExamQuestion {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String questionId;
    private String paperId;
    private Integer questionType;
    private Integer questionOrder;
    private String content;
    private String options;
    private String correctAnswer;
    private String explanation;
    private Integer score;
    private String knowledgePoint;
    private Integer hasImage;
    private String imageUrls;
    private String parentId;
    private String category;
    private String previousLine;
    private String figure;
    private String svgContent;
    private Integer isClassified;
    private LocalDateTime createdAt;

    /** 出题模型标记该题适合配图（不落库，仅生成流程内部使用） */
    @TableField(exist = false)
    @JsonIgnore
    private Boolean needsImage;

    /** 配图提示词（不落库，仅生成流程内部使用） */
    @TableField(exist = false)
    @JsonIgnore
    private String imagePrompt;

    /** 生成流程内部使用：图片类型（景观图/示意图，不落库） */
    @TableField(exist = false)
    @JsonIgnore
    private String imageType;

    @JsonProperty("typeLabel")
    public String getTypeLabel() {
        if (questionType == null) return "选择题";
        return switch (questionType) {
            case 2 -> "填空题";
            case 3 -> "简答题";
            case 4 -> "判断题";
            case 5 -> "计算题";
            case 6 -> "材料题";
            case 7 -> "连线题";
            case 8 -> "综合题";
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

    @JsonProperty("imageList")
    public List<String> getImageList() {
        if (imageUrls == null || imageUrls.isEmpty()) return null;
        try {
            return new ObjectMapper()
                    .readValue(imageUrls, new TypeReference<>() {});
        } catch (Exception e) {
            return null;
        }
    }
}
