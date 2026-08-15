package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.BiologyFigureLibrary;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface BiologyFigureLibraryMapper extends BaseMapper<BiologyFigureLibrary> {

    @Select("SELECT * FROM biology_figure_library WHERE status = 1 " +
            "AND (semester IS NULL OR semester = '' OR semester = #{semester}) " +
            "ORDER BY RAND() LIMIT #{limit}")
    List<BiologyFigureLibrary> selectEnabledRandom(String semester, int limit);
}
