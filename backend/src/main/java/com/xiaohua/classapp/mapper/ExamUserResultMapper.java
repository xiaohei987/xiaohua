package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ExamUserResult;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ExamUserResultMapper extends BaseMapper<ExamUserResult> {

    @Select("SELECT * FROM exam_user_results WHERE user_id = #{userId} ORDER BY completed_at DESC")
    List<ExamUserResult> selectByUserId(Integer userId);

    @Select("SELECT * FROM exam_user_results WHERE user_id = #{userId} AND paper_id = #{paperId} ORDER BY completed_at DESC LIMIT 1")
    ExamUserResult selectLatestByUserAndPaper(Integer userId, String paperId);

    @Select("SELECT * FROM exam_user_results WHERE user_id = #{userId} AND status = 0 ORDER BY started_at DESC LIMIT 1")
    ExamUserResult selectOngoingByUserId(Integer userId);

    /**
     * 查询用户已完成考试的所有科目（去重）。
     * 同时覆盖常规试卷（exam_papers）和随机试卷（exam_random_papers）：
     * 随机试卷的 paper_id 形如 "rand-xxx"，与 exam_papers.paper_id 是两套不同 ID，
     * 此前只 JOIN exam_papers 会导致随机试卷作答记录被静默过滤，进而无法解锁每周任务。
     */
    @Select({
        "SELECT DISTINCT p.subject_id FROM exam_user_results r JOIN exam_papers p ON r.paper_id = p.paper_id WHERE r.user_id = #{userId}",
        "UNION",
        "SELECT DISTINCT rp.subject_id FROM exam_user_results r JOIN exam_random_papers rp ON r.paper_id = rp.random_paper_id WHERE r.user_id = #{userId}"
    })
    List<String> selectSubjectsByUserId(Integer userId);
}
