package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("math_calc_problems")
public class MathCalcProblem {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String problemId;
    private String gradeSemester;
    private String problemType;
    private String content;
    private String figure;
    private String correctAnswer;
    private String explanation;
    private Integer difficulty;
    private String source;
    private LocalDateTime createdAt;
}
