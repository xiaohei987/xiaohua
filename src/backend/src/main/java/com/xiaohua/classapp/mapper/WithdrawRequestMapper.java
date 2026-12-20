package com.xiaohua.classapp.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.xiaohua.classapp.entity.WithdrawRequest;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface WithdrawRequestMapper extends BaseMapper<WithdrawRequest> {

    /**
     * CAS 标记成功：仅当当前状态为 pending 时才置为 paid，保证回调幂等且并发安全。
     * @return 影响行数，>0 表示本次标记生效
     */
    @Update("UPDATE withdraw_requests SET status = 'paid', paid_at = NOW() WHERE id = #{id} AND status = 'pending'")
    int casMarkPaid(@Param("id") Integer id);

    /**
     * CAS 从 pending 流转到其它状态（超时→failed / 用户取消→cancelled）。
     * @return 影响行数，>0 表示本次流转生效（只有一方能抢到）
     */
    @Update("UPDATE withdraw_requests SET status = #{newStatus}, fail_reason = #{reason} WHERE id = #{id} AND status = 'pending'")
    int casUpdatePending(@Param("id") Integer id, @Param("newStatus") String newStatus, @Param("reason") String reason);
}
