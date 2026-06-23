package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("coin_transactions")
public class CoinTransaction {
    @TableId(type = IdType.AUTO)
    private Integer id;
    private Integer userId;
    private Integer changeAmount;
    private Integer balanceAfter;
    private String sourceType;
    private String sourceId;
    private String description;
    private LocalDateTime createdAt;
}
