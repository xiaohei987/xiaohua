package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.TaskDefinition;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface TaskDefinitionMapper extends BaseMapper<TaskDefinition> {

    @Select("SELECT * FROM task_definitions WHERE category = #{category} AND is_active = 1 ORDER BY sort_order")
    List<TaskDefinition> selectByCategory(Integer category);
}
