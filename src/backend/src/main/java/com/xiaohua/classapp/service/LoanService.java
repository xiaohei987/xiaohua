package com.xiaohua.classapp.service;

import java.math.BigDecimal;
import java.util.Map;

/**
 * 贷款服务：反向提现式借款——平台先打人民币给用户（复用提现通道），用户用金币分期偿还。
 * 放款到账(Vmq 回调)后 pending→active，生成分期计划并计息；按周分期，到期自动扣金币。
 */
public interface LoanService {

    /** 贷款首页：额度信息、进行中贷款、可选期限/利率、是否可申请新借款 */
    Map<String, Object> getMyLoanInfo(Integer userId);

    /** 申请借款：校验额度/风控→锁定额度→建 pending 贷款→复用提现放款通道 */
    Map<String, Object> apply(Integer userId, BigDecimal principal, int termDays, String channel);

    /** 我的贷款列表（分页） */
    Map<String, Object> getMyLoans(Integer userId, int page, int size);

    /** 单笔贷款详情（含分期计划） */
    Map<String, Object> getLoanDetail(Integer userId, Integer loanId);

    /** 主动还款一期：扣金币、标记该期 paid、检查结清→释放额度/提额 */
    Map<String, Object> repayInstallment(Integer userId, Integer installmentId);

    /** 用户取消待放款贷款（释放额度） */
    void cancelPending(Integer userId, Integer loanId);

    /** 放款到账回调：loanNo→CAS pending→active→生成分期计划（幂等） */
    boolean markDisbursed(String loanNo, String payAmount);

    /** 提现拦截检查：返回拒绝提示文案，null 表示不拦截（有逾期未还 / 处于提现惩罚期） */
    String checkWithdrawBlock(Integer userId);

    /** 定时扫描：放款超时的 pending 贷款→cancelled→释放额度 */
    void disburseTimeoutScan();

    /** 定时扫描：active/overdue 贷款里到期分期，余额够则自动扣金币 */
    void installmentChargeScan();

    /** 定时扫描：到期未还分期→标 overdue、累罚息、贷款置 overdue、首次逾期降额 */
    void overdueScan();

    /** 管理员：贷款列表（可按状态过滤） */
    Map<String, Object> adminListLoans(int page, int size, String status);

    /** 管理员：手动补单放款（监控端失效时） */
    boolean adminMarkDisbursed(Integer loanId);
}
