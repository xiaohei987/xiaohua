package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.Poem;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface PoemMapper extends BaseMapper<Poem> {

    @Select("SELECT * FROM poems WHERE grade_id = #{gradeId} AND semester = #{semester} ORDER BY RAND() LIMIT #{limit}")
    List<Poem> selectRandomBySemester(
            @Param("gradeId") String gradeId,
            @Param("semester") String semester,
            @Param("limit") int limit
    );

    @Select("SELECT * FROM poems WHERE grade_id = #{gradeId} ORDER BY RAND() LIMIT #{limit}")
    List<Poem> selectRandomByGrade(
            @Param("gradeId") String gradeId,
            @Param("limit") int limit
    );
}
