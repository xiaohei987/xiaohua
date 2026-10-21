package com.xiaohua.classapp.service;

import java.util.Map;

/**
 * 提现服务：金币→人民币，由绑定的企业微信通知人扫码付款，Vmq 监控到账后回调标记成功。
 */
public interface WithdrawService {

    /** 我的信息：收款码列表、当前进行中申请、兑换比例、金币余额 */
    Map<String, Object> getMyInfo(Integer userId);

    /** 上传/更新个人收款码 */
    void uploadQrcode(Integer userId, String channel, String imageUrl);

    /** 发起提现：扣金币、建申请、Vmq 建单、企业微信通知绑定人 */
    Map<String, Object> apply(Integer userId, int coinAmount, String channel);

    /** 我的提现记录（分页） */
    Map<String, Object> getMyRequests(Integer userId, int page, int size);

    /** 用户取消 pending 申请（退金币） */
    void cancel(Integer userId, Integer requestId);

    /** Vmq 到账回调：按 order_id 标记成功（幂等） */
    boolean markPaid(String orderId, String payAmount);

    /** 定时扫描超时申请：标记失败、退金币、通知绑定人 */
    void timeoutScan();

    /**
     * Vmq 对账扫描：主动查询云端订单状态（含提现与贷款放款），
     * 补偿「已支付但回调商户失败/回调丢失」场景，确保到账能被识别。
     */
    void vmqReconcileScan();

    /** 管理员：提现记录列表（可按状态过滤） */
    Map<String, Object> adminListRequests(int page, int size, String status);

    /** 管理员：手动补单标记成功 */
    boolean adminMarkPaid(Integer requestId);
}
