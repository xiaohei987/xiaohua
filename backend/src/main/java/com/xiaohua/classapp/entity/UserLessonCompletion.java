package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("user_lesson_completions")
public class UserLessonCompletion {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer userId;
    private String lessonId;
    private Double accuracy;
    private LocalDateTime completedAt;
}
