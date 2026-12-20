package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("exam_papers")
public class ExamPaper {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String paperId;
    private String subjectId;
    private String gradeId;
    private String semester;
    private Integer paperType;
    private String title;
    private String sourcePdf;
    private String sourcePath;
    private String description;
    private Integer totalQuestions;
    private Integer totalScore;
    private Integer timeLimit;
    private Integer difficulty;
    private Integer status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
