package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("exam_random_papers")
public class ExamRandomPaper {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String randomPaperId;
    private Integer userId;
    private String subjectId;
    private String gradeId;
    private String semester;
    private String title;
    private Integer totalQuestions;
    private Integer totalScore;
    private String sectionsJson;
    private LocalDateTime createdAt;
    private LocalDateTime expiresAt;
}
