package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.ExamQuestion;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Map;

@Mapper
public interface ExamQuestionMapper extends BaseMapper<ExamQuestion> {

    @Select("SELECT * FROM exam_questions WHERE paper_id = #{paperId} ORDER BY question_order")
    List<ExamQuestion> selectByPaperId(String paperId);

    @Select("""
        SELECT q.* FROM exam_questions q
        JOIN exam_papers p ON q.paper_id = p.paper_id
        WHERE q.category = #{category}
          AND p.subject_id = #{subjectId}
          AND p.grade_id = #{gradeId}
          AND p.semester = #{semester}
          AND q.is_classified = 1
        ORDER BY RAND()
        """)
    List<ExamQuestion> selectRandomByCategory(
            @Param("category") String category,
            @Param("subjectId") String subjectId,
            @Param("gradeId") String gradeId,
            @Param("semester") String semester
    );

    @Select("""
        SELECT q.category, COUNT(*) as cnt, SUM(q.score) as total_score
        FROM exam_questions q
        JOIN exam_papers p ON q.paper_id = p.paper_id
        WHERE p.subject_id = #{subjectId}
          AND p.grade_id = #{gradeId}
          AND p.semester = #{semester}
          AND q.is_classified = 1
          AND q.category IS NOT NULL
        GROUP BY q.category
        ORDER BY q.category
        """)
    List<Map<String, Object>> selectCategoryStats(
            @Param("subjectId") String subjectId,
            @Param("gradeId") String gradeId,
            @Param("semester") String semester
    );

    // 查重对照集：取AI题库该分类最新生成的N条。不能 ORDER BY RAND() 随机抽样——
    // 题库只增不减，随机样本无法稳定覆盖最新题目，查重会随题库变大而漏检
    @Select("SELECT * FROM exam_questions WHERE category = #{category} AND paper_id LIKE 'ai-%-bank' ORDER BY id DESC LIMIT #{limit}")
    List<ExamQuestion> selectRecentFromAiBank(
            @Param("category") String category,
            @Param("limit") int limit
    );

    // 从AI题库随机抽取某分类+题型的题目（AI实时生成失败/不足时的回填兜底）
    @Select("""
        SELECT * FROM exam_questions
        WHERE category = #{category}
          AND question_type = #{questionType}
          AND paper_id LIKE 'ai-%-bank'
        ORDER BY RAND()
        LIMIT #{limit}
        """)
    List<ExamQuestion> selectRandomFromAiBankByType(
            @Param("category") String category,
            @Param("questionType") int questionType,
            @Param("limit") int limit
    );

    // 查询某分类下已存在的AI生成题目数量
    @Select("SELECT COUNT(*) FROM exam_questions WHERE category = #{category} AND paper_id LIKE 'ai-%-bank'")
    long countAiQuestionsByCategory(@Param("category") String category);

    // 从PDF题库（非AI bank）按章节随机抽取题目
    @Select("""
        SELECT * FROM exam_questions
        WHERE category = #{category}
          AND paper_id NOT LIKE 'ai-%-bank'
        ORDER BY RAND()
        LIMIT #{limit}
        """)
    List<ExamQuestion> selectRandomPdfByCategory(
            @Param("category") String category,
            @Param("limit") int limit
    );

    // 按章节+题型从PDF题库随机抽取
    @Select("""
        SELECT * FROM exam_questions
        WHERE category = #{category}
          AND question_type = #{questionType}
          AND paper_id NOT LIKE 'ai-%-bank'
        ORDER BY RAND()
        LIMIT #{limit}
        """)
    List<ExamQuestion> selectRandomPdfByCategoryAndType(
            @Param("category") String category,
            @Param("questionType") int questionType,
            @Param("limit") int limit
    );

    // 统计某章节PDF题目数量
    @Select("SELECT COUNT(*) FROM exam_questions WHERE category = #{category} AND paper_id NOT LIKE 'ai-%-bank'")
    long countPdfQuestionsByCategory(@Param("category") String category);

    // 按章节中文名(knowledge_point)+题型从PDF题库随机抽取
    @Select("""
        SELECT * FROM exam_questions
        WHERE knowledge_point = #{knowledgePoint}
          AND question_type = #{questionType}
          AND paper_id NOT LIKE 'ai-%-bank'
        ORDER BY RAND()
        LIMIT #{limit}
        """)
    List<ExamQuestion> selectRandomPdfByKnowledgePointAndType(
            @Param("knowledgePoint") String knowledgePoint,
            @Param("questionType") int questionType,
            @Param("limit") int limit
    );

    // 按paper_id前缀+题型从PDF题库随机抽取
    @Select("""
        SELECT * FROM exam_questions
        WHERE paper_id LIKE #{paperIdPattern}
          AND question_type = #{questionType}
          AND paper_id NOT LIKE 'ai-%-bank'
        ORDER BY RAND()
        LIMIT #{limit}
        """)
    List<ExamQuestion> selectRandomPdfByPaperIdPatternAndType(
            @Param("paperIdPattern") String paperIdPattern,
            @Param("questionType") int questionType,
            @Param("limit") int limit
    );

    // 按paper_id前缀+题型随机抽取
    @Select("""
        SELECT * FROM exam_questions
        WHERE paper_id LIKE #{paperIdPattern}
          AND question_type = #{questionType}
        ORDER BY RAND()
        LIMIT #{limit}
        """)
    List<ExamQuestion> selectRandomByPaperPatternAndType(
            @Param("paperIdPattern") String paperIdPattern,
            @Param("questionType") int questionType,
            @Param("limit") int limit
    );

    // 统计某paper_id前缀+题型题目数量
    @Select("SELECT COUNT(*) FROM exam_questions WHERE paper_id LIKE #{paperIdPattern} AND question_type = #{questionType}")
    long countByPaperPatternAndType(
            @Param("paperIdPattern") String paperIdPattern,
            @Param("questionType") int questionType
    );

    // 按paper_id前缀+题型+是否有图片随机抽取
    @Select("""
        SELECT * FROM exam_questions
        WHERE paper_id LIKE #{paperIdPattern}
          AND question_type = #{questionType}
          AND has_image = #{hasImage}
        ORDER BY RAND()
        LIMIT #{limit}
        """)
    List<ExamQuestion> selectRandomByPaperPatternAndTypeAndHasImage(
            @Param("paperIdPattern") String paperIdPattern,
            @Param("questionType") int questionType,
            @Param("hasImage") int hasImage,
            @Param("limit") int limit
    );

    // 统计某paper_id前缀+题型+是否有图片题目数量
    @Select("SELECT COUNT(*) FROM exam_questions WHERE paper_id LIKE #{paperIdPattern} AND question_type = #{questionType} AND has_image = #{hasImage}")
    long countByPaperPatternAndTypeAndHasImage(
            @Param("paperIdPattern") String paperIdPattern,
            @Param("questionType") int questionType,
            @Param("hasImage") int hasImage
    );
}
