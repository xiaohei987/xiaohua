package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.LoanInstallment;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface LoanInstallmentMapper extends BaseMapper<LoanInstallment> {

    /** CAS 标记单期已还（pending/overdue→paid，幂等）。返回 >0 表示本次生效。 */
    @Update("UPDATE loan_installments SET status='paid', paid_coin_amount=#{paidCoins}, paid_at=NOW(), updated_at=NOW() WHERE id=#{id} AND status IN ('pending','overdue')")
    int casMarkPaid(@Param("id") Integer id, @Param("paidCoins") int paidCoins);

    /** CAS 标记单期逾期（pending→overdue）。返回 >0 表示本次生效（首次逾期，用于写 first_overdue_at）。 */
    @Update("UPDATE loan_installments SET status='overdue', updated_at=NOW() WHERE id=#{id} AND status='pending'")
    int casMarkOverdue(@Param("id") Integer id);
}
