package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.UserLessonCompletion;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface UserLessonCompletionMapper extends BaseMapper<UserLessonCompletion> {

    @Select("SELECT COUNT(*) FROM user_lesson_completions WHERE user_id = #{userId} AND lesson_id = #{lessonId}")
    int countByUserAndLesson(@Param("userId") Integer userId, @Param("lessonId") String lessonId);

    @Select("SELECT COUNT(DISTINCT lesson_id) FROM user_lesson_completions WHERE user_id = #{userId}")
    int countDistinctByUser(@Param("userId") Integer userId);

    @Select("SELECT * FROM user_lesson_completions WHERE user_id = #{userId}")
    List<UserLessonCompletion> selectByUserId(@Param("userId") Integer userId);

    @Select("SELECT * FROM user_lesson_completions WHERE user_id = #{userId} AND lesson_id = #{lessonId} LIMIT 1")
    UserLessonCompletion selectByUserAndLesson(@Param("userId") Integer userId, @Param("lessonId") String lessonId);

    /**
     * 查询用户已通关的科目（去重）。通关 = 该 book 的所有 lesson 都被该用户完成。
     * book_id 规则：'7a'/'7b' = 语文(chinese)，'7a-{subject}'(如 7a-biology) = {subject}。
     * 用于周任务解锁：闯关通关某科目某年级某学期即解锁该科目周任务。
     */
    @Select({
        "SELECT DISTINCT",
        "  CASE WHEN l.book_id IN ('7a','7b') THEN 'chinese'",
        "       ELSE SUBSTRING_INDEX(l.book_id, '-', -1) END AS subject_id",
        "FROM lessons l",
        "LEFT JOIN user_lesson_completions uc ON uc.lesson_id = l.lesson_id AND uc.user_id = #{userId}",
        "GROUP BY l.book_id",
        "HAVING COUNT(*) = COUNT(uc.lesson_id)"
    })
    List<String> selectCompletedSubjectsByUserId(@Param("userId") Integer userId);
}
