package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("anti_cheat_proctors")
public class AntiCheatProctor {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long studentUserId;
    private String proctorWecomUserid;
    private Long createdBy;
    private LocalDateTime createdAt;
}
