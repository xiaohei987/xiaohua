package com.xiaohua.classapp.mapper;

import com.xiaohua.classapp.entity.RecitePoint;
import com.xiaohua.classapp.entity.ReciteRecord;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Options;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.time.LocalDate;
import java.util.List;

/**
 * 学科背诵统一数据访问：四学科（history/geography/politics/biology）的表结构
 * 字段级相同，只有表名不同，因此一份 SQL 按表名参数化。
 *
 * <p>${pointTable}/${recordTable} 一律由 {@link com.xiaohua.classapp.common.ReciteSubject}
 * 枚举提供（见调用方），不接收用户输入，无注入风险。
 */
@Mapper
public interface ReciteStoreMapper {

    // ── 知识点 ──

    @Select("SELECT * FROM ${pointTable} WHERE id = #{pointId}")
    RecitePoint selectPointById(@Param("pointTable") String pointTable,
                                @Param("pointId") Long pointId);

    /** 该用户无进度的知识点，按 seq 顺序取前 N 条作为新学列表 */
    @Select("SELECT * FROM ${pointTable} WHERE id NOT IN " +
            "(SELECT point_id FROM ${recordTable} WHERE user_id = #{userId}) " +
            "ORDER BY seq LIMIT #{limit}")
    List<RecitePoint> selectNewForUser(@Param("pointTable") String pointTable,
                                       @Param("recordTable") String recordTable,
                                       @Param("userId") Long userId,
                                       @Param("limit") int limit);

    /** 该用户「学了但还没掌握」的知识点（stage=0），继续留在今日新学，按 seq 升序 */
    @Select("SELECT p.* FROM ${pointTable} p " +
            "JOIN ${recordTable} r ON r.point_id = p.id AND r.user_id = #{userId} " +
            "WHERE r.status = 'learning' AND r.stage = 0 ORDER BY p.seq")
    List<RecitePoint> selectUnfinishedNew(@Param("pointTable") String pointTable,
                                          @Param("recordTable") String recordTable,
                                          @Param("userId") Long userId);

    @Select("SELECT COUNT(*) FROM ${pointTable}")
    int countTotalPoints(@Param("pointTable") String pointTable);

    @Select("SELECT * FROM ${pointTable} ORDER BY seq LIMIT #{offset}, #{size}")
    List<RecitePoint> selectPointsPage(@Param("pointTable") String pointTable,
                                       @Param("offset") int offset,
                                       @Param("size") int size);

    // ── 进度记录 ──

    /** 到期复习列表：已掌握(0 < stage <= maxStage)、learning 且 due_date <= 今天，按 due_date 升序。
     *  stage=0（新学未掌握）不进复习池，仍留在「今日新学」；
     *  stage 超过阶梯轮数的在途记录不进复习池（等效毕业，轮数恢复后自动回归）。 */
    @Select("SELECT * FROM ${recordTable} WHERE user_id = #{userId} " +
            "AND status = 'learning' AND stage > 0 AND stage <= #{maxStage} AND due_date <= #{today} " +
            "ORDER BY due_date, id")
    List<ReciteRecord> selectDueRecords(@Param("recordTable") String recordTable,
                                        @Param("userId") Long userId,
                                        @Param("today") LocalDate today,
                                        @Param("maxStage") int maxStage);

    /** status 仍为 learning 但 stage 已超过阶梯轮数的记录数：进度统计将其计为已毕业 */
    @Select("SELECT COUNT(*) FROM ${recordTable} WHERE user_id = #{userId} " +
            "AND status = 'learning' AND stage > #{maxStage}")
    int countLearningBeyondStage(@Param("recordTable") String recordTable,
                                 @Param("userId") Long userId,
                                 @Param("maxStage") int maxStage);

    @Select("SELECT * FROM ${recordTable} WHERE user_id = #{userId} AND point_id = #{pointId}")
    ReciteRecord selectRecord(@Param("recordTable") String recordTable,
                              @Param("userId") Long userId,
                              @Param("pointId") Long pointId);

    // 必须回填自增 id：complete() 首次建档后会立刻按 id 更新 stage/due_date，
    // 不回填时 UPDATE ... WHERE id = NULL 命中 0 行，首次通过会静默丢失
    @Insert("INSERT INTO ${recordTable} " +
            "(user_id, point_id, status, stage, first_learn_date, last_review_date, " +
            "due_date, review_count, last_accuracy, last_coin_date) VALUES " +
            "(#{record.userId}, #{record.pointId}, #{record.status}, #{record.stage}, " +
            "#{record.firstLearnDate}, #{record.lastReviewDate}, #{record.dueDate}, " +
            "#{record.reviewCount}, #{record.lastAccuracy}, #{record.lastCoinDate})")
    // keyProperty 必须带参数名前缀：本方法有多个 @Param 参数，裸 "id" 会让
    // MyBatis 无法定位回填目标并在运行时抛 ExecutorException
    @Options(useGeneratedKeys = true, keyProperty = "record.id")
    int insertRecord(@Param("recordTable") String recordTable,
                     @Param("record") ReciteRecord record);

    @Update("UPDATE ${recordTable} SET status = #{record.status}, stage = #{record.stage}, " +
            "first_learn_date = #{record.firstLearnDate}, last_review_date = #{record.lastReviewDate}, " +
            "due_date = #{record.dueDate}, review_count = #{record.reviewCount}, " +
            "last_accuracy = #{record.lastAccuracy}, last_coin_date = #{record.lastCoinDate} " +
            "WHERE id = #{record.id}")
    int updateRecordById(@Param("recordTable") String recordTable,
                         @Param("record") ReciteRecord record);

    @Select("SELECT COUNT(*) FROM ${recordTable} WHERE user_id = #{userId} AND status = 'graduated'")
    int countGraduated(@Param("recordTable") String recordTable,
                       @Param("userId") Long userId);

    @Select("SELECT COUNT(*) FROM ${recordTable} WHERE user_id = #{userId} AND status = 'learning'")
    int countLearning(@Param("recordTable") String recordTable,
                      @Param("userId") Long userId);

    @Select("SELECT COUNT(*) FROM ${recordTable} WHERE user_id = #{userId} AND first_learn_date = #{today}")
    int countLearnedToday(@Param("recordTable") String recordTable,
                          @Param("userId") Long userId,
                          @Param("today") LocalDate today);

    @Select("SELECT COUNT(*) FROM ${recordTable} WHERE user_id = #{userId} " +
            "AND first_learn_date <> #{today} AND last_review_date = #{today}")
    int countReviewedToday(@Param("recordTable") String recordTable,
                           @Param("userId") Long userId,
                           @Param("today") LocalDate today);
}
