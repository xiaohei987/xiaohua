package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@TableName("user_practice_coin_records")
public class UserPracticeCoinRecord {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer userId;
    private String practiceType;
    private LocalDate practiceDate;
    private Integer earnedCoins;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
