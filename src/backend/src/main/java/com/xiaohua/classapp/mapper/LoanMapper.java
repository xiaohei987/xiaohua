package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.Loan;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface LoanMapper extends BaseMapper<Loan> {

    /** CAS 放款成功：pending→active，记录放款时间与到期日（开始计息）。返回 >0 表示本次生效。 */
    @Update("UPDATE loans SET status='active', disbursed_at=NOW(), due_date=DATE_ADD(NOW(), INTERVAL term_days DAY), updated_at=NOW() WHERE id=#{id} AND status='pending'")
    int casDisburse(@Param("id") Integer id);

    /** CAS 取消待放款：pending→cancelled。返回 >0 表示本次生效。 */
    @Update("UPDATE loans SET status='cancelled', cancelled_at=NOW(), fail_reason=#{reason}, updated_at=NOW() WHERE id=#{id} AND status='pending'")
    int casCancelPending(@Param("id") Integer id, @Param("reason") String reason);

    /** CAS 置为已结清：active/overdue→repaid。返回 >0 表示本次生效。 */
    @Update("UPDATE loans SET status='repaid', repaid_at=NOW(), updated_at=NOW() WHERE id=#{id} AND status IN ('active','overdue')")
    int casMarkRepaid(@Param("id") Integer id);
}
