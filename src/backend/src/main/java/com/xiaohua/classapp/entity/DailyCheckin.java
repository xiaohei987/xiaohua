package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@TableName("daily_checkins")
public class DailyCheckin {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    private String checkinType;

    private String screenshotUrl;

    private LocalDate checkinDate;

    private Integer rewardCoins;

    private LocalDateTime createdAt;
}
