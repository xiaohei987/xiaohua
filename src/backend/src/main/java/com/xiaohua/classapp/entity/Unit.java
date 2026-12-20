package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
@TableName("units")
public class Unit {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String unitId;
    private String bookId;
    private String name;
    private Integer unitOrder;

    @TableField(exist = false)
    private List<Lesson> lessons = new ArrayList<>();
}
