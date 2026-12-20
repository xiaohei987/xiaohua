package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.Loan;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserPayQrcode;
import com.xiaohua.classapp.entity.WithdrawRequest;
import com.xiaohua.classapp.mapper.LoanMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserPayQrcodeMapper;
import com.xiaohua.classapp.mapper.WithdrawRequestMapper;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.LoanService;
import com.xiaohua.classapp.service.VmqClient;
import com.xiaohua.classapp.service.WeComAppService;
import com.xiaohua.classapp.service.WithdrawService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionStatus;
import org.springframework.transaction.support.DefaultTransactionDefinition;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class WithdrawServiceImpl implements WithdrawService {

    private final WithdrawRequestMapper withdrawMapper;
    private final UserPayQrcodeMapper qrcodeMapper;
    private final CoinService coinService;
    private final AppSettingService appSettingService;
    private final WeComAppService weComAppService;
    private final VmqClient vmqClient;
    private final UserMapper userMapper;
    private final PlatformTransactionManager transactionManager;
    private final LoanService loanService;
    private final LoanMapper loanMapper;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    /** 兑换比例默认：10 金币 = 1 元 */
    private static final BigDecimal DEFAULT_COIN_RATE = new BigDecimal("10");
    /** 超时默认 12 小时 */
    private static final BigDecimal DEFAULT_TIMEOUT_HOURS = new BigDecimal("12");
    private static final BigDecimal CENT = new BigDecimal("0.01");
    /** 金额尾数上限（base + 0.01*k，k≤99），即同基础金额最多 100 个并发申请 */
    private static final int MAX_SUFFIX = 99;

    // ============================================================
    // 配置读取
    // ============================================================

    private BigDecimal getCoinRate() {
        return appSettingService.getDecimal("withdraw_coin_rate", DEFAULT_COIN_RATE);
    }

    private long getTimeoutHours() {
        return appSettingService.getDecimal("withdraw_timeout_hours", DEFAULT_TIMEOUT_HOURS).longValue();
    }

    private String getPublicBaseUrl() {
        return appSettingService.getString("app_public_base_url", "");
    }

    // ============================================================
    // 收款码
    // ============================================================

    @Override
    public void uploadQrcode(Integer userId, String channel, String imageUrl) {
        if ("alipay".equals(channel)) {
            throw new BusinessException(400, "支付宝转账暂未开放");
        }
        if (!"alipay".equals(channel) && !"wechat".equals(channel)) {
            throw new BusinessException(400, "渠道错误，仅支持 alipay/wechat");
        }
        if (imageUrl == null || imageUrl.isBlank()) {
            throw new BusinessException(400, "图片地址为空");
        }
        UserPayQrcode existing = qrcodeMapper.selectOne(
                new LambdaQueryWrapper<UserPayQrcode>()
                        .eq(UserPayQrcode::getUserId, userId)
                        .eq(UserPayQrcode::getChannel, channel));
        if (existing == null) {
            UserPayQrcode q = new UserPayQrcode();
            q.setUserId(userId);
            q.setChannel(channel);
            q.setImageUrl(imageUrl);
            qrcodeMapper.insert(q);
        } else {
            existing.setImageUrl(imageUrl);
            qrcodeMapper.updateById(existing);
        }
        log.info("用户上传/更新收款码: userId={}, channel={}", userId, channel);
    }

    // ============================================================
    // 我的信息
    // ============================================================

    @Override
    public Map<String, Object> getMyInfo(Integer userId) {
        List<UserPayQrcode> qrcodes = qrcodeMapper.selectList(
                new LambdaQueryWrapper<UserPayQrcode>()
                        .eq(UserPayQrcode::getUserId, userId)
                        .orderByDesc(UserPayQrcode::getId));

        WithdrawRequest pending = withdrawMapper.selectOne(
                new LambdaQueryWrapper<WithdrawRequest>()
                        .eq(WithdrawRequest::getUserId, userId)
                        .eq(WithdrawRequest::getStatus, "pending")
                        .orderByDesc(WithdrawRequest::getCreatedAt)
                        .last("LIMIT 1"));

        Map<String, Object> info = new LinkedHashMap<>();
        info.put("qrcodes", qrcodes);
        info.put("pendingRequest", pending != null ? toDetail(pending) : null);
        info.put("coinRate", getCoinRate());
        info.put("coinBalance", coinService.getBalance(userId));
        return info;
    }

    // ============================================================
    // 发起提现
    // ============================================================

    @Override
    public Map<String, Object> apply(Integer userId, int coinAmount, String channel) {
        if ("alipay".equals(channel)) {
            throw new BusinessException(400, "支付宝转账暂未开放");
        }
        // 贷款风控：有逾期贷款或处于提现惩罚期时禁止提现
        String block = loanService.checkWithdrawBlock(userId);
        if (block != null) {
            throw new BusinessException(400, block);
        }
        if (!"alipay".equals(channel) && !"wechat".equals(channel)) {
            throw new BusinessException(400, "渠道错误，仅支持 alipay/wechat");
        }
        BigDecimal rate = getCoinRate();
        if (rate.compareTo(BigDecimal.ZERO) <= 0) {
            throw new BusinessException(500, "兑换比例配置异常");
        }
        if (coinAmount <= 0) {
            throw new BusinessException(400, "提现金额必须大于0");
        }
        // 提现金币必须为兑换比例的整数倍，保证基础应付金额为整数元（尾数才能落在分位上精确匹配）
        BigDecimal amount = BigDecimal.valueOf(coinAmount);
        if (amount.remainder(rate).compareTo(BigDecimal.ZERO) != 0) {
            throw new BusinessException(400, "提现金币需为 " + rate.toPlainString() + " 的倍数");
        }

        // 收款码
        UserPayQrcode qrcode = qrcodeMapper.selectOne(
                new LambdaQueryWrapper<UserPayQrcode>()
                        .eq(UserPayQrcode::getUserId, userId)
                        .eq(UserPayQrcode::getChannel, channel));
        if (qrcode == null) {
            throw new BusinessException(400, "请先上传" + ("alipay".equals(channel) ? "支付宝" : "微信") + "收款码");
        }

        // 余额
        if (coinService.getBalance(userId) < coinAmount) {
            throw new BusinessException(400, "金币余额不足");
        }

        // 单用户串行：无进行中申请
        WithdrawRequest existingPending = withdrawMapper.selectOne(
                new LambdaQueryWrapper<WithdrawRequest>()
                        .eq(WithdrawRequest::getUserId, userId)
                        .eq(WithdrawRequest::getStatus, "pending")
                        .last("LIMIT 1"));
        if (existingPending != null) {
            throw new BusinessException(400, "您已有一个进行中的提现申请，请先等待完成或主动取消");
        }

        // 事务内：扣金币 + 建记录（保证原子）
        final WithdrawRequest[] reqHolder = new WithdrawRequest[1];
        final User[] userHolder = new User[1];
        TransactionStatus txStatus = transactionManager.getTransaction(new DefaultTransactionDefinition());
        try {
            User user = userMapper.selectById(userId);
            if (user == null) {
                throw new BusinessException(400, "用户不存在");
            }
            String notifier = user.getWecomNotifier();
            if (notifier == null || notifier.isBlank()) {
                throw new BusinessException(400, "您尚未绑定企业微信通知人，无法发起提现");
            }
            userHolder[0] = user;

            // 扣金币（余额不足时 deductCoins 会抛异常 → 回滚）
            coinService.deductCoins(userId, coinAmount, "withdraw_apply", null,
                    "提现申请冻结 " + coinAmount + " 金币");

            BigDecimal baseAmount = amount.divide(rate, 2, RoundingMode.DOWN); // 整数元 X.00
            BigDecimal payAmount = allocatePayAmount(baseAmount);
            String orderId = "WD" + userId + System.currentTimeMillis();

            WithdrawRequest req = new WithdrawRequest();
            req.setUserId(userId);
            req.setCoinAmount(coinAmount);
            req.setBaseAmount(baseAmount);
            req.setPayAmount(payAmount);
            req.setOrderId(orderId);
            req.setQrcodeUrl(qrcode.getImageUrl());
            req.setChannel(channel);
            req.setStatus("pending");
            req.setNotifierUserid(notifier);
            req.setVmqOrderCreated(0);
            LocalDateTime now = LocalDateTime.now();
            req.setCreatedAt(now);
            req.setExpireAt(now.plusHours(getTimeoutHours()));
            withdrawMapper.insert(req);

            reqHolder[0] = req;
            transactionManager.commit(txStatus);
        } catch (Exception e) {
            transactionManager.rollback(txStatus);
            throw e;
        }

        // 事务外：Vmq 建单 + 企业微信通知（外部调用，不进事务）
        afterRequestCreated(reqHolder[0], userHolder[0]);
        return toDetail(reqHolder[0]);
    }

    /**
     * 为新申请分配全局唯一的实际应付金额：base + 0.01*k，跳过已被其它 pending 订单占用的值。
     * 保证 Vmq 用金额精确匹配时不会撞单。
     */
    private BigDecimal allocatePayAmount(BigDecimal baseAmount) {
        // 内置 Android 到账监听与 Vmq 都按金额匹配，因此始终分配唯一尾数。
        List<WithdrawRequest> pending = withdrawMapper.selectList(
                new LambdaQueryWrapper<WithdrawRequest>()
                        .eq(WithdrawRequest::getStatus, "pending")
                        .select(WithdrawRequest::getPayAmount));
        Set<BigDecimal> used = new HashSet<>();
        for (WithdrawRequest r : pending) {
            if (r.getPayAmount() != null) {
                used.add(r.getPayAmount());
            }
        }
        // 贷款放款金额也参与去重，避免与借款撞金额导致 Vmq 金额匹配歧义
        List<Loan> pendingLoans = loanMapper.selectList(
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getStatus, "pending")
                        .select(Loan::getPayAmount));
        for (Loan l : pendingLoans) {
            if (l.getPayAmount() != null) {
                used.add(l.getPayAmount());
            }
        }
        // 优先使用基础金额（例如 10 金币兑换 1 元时支付 1.00 元），仅在金额已被占用时追加分尾数。
        for (int k = 0; k <= MAX_SUFFIX; k++) {
            BigDecimal candidate = baseAmount.add(CENT.multiply(BigDecimal.valueOf(k)));
            boolean taken = false;
            for (BigDecimal u : used) {
                if (u.compareTo(candidate) == 0) {
                    taken = true;
                    break;
                }
            }
            if (!taken) {
                return candidate;
            }
        }
        throw new BusinessException(409, "当前提现排队较多，请稍后重试");
    }

    /** 事务提交后：在 Vmq 建单 + 通知绑定人 */
    private void afterRequestCreated(WithdrawRequest req, User user) {
        String notifyUrl = buildNotifyUrl();
        if (vmqClient.isConfigured() && notifyUrl != null) {
            VmqClient.VmqOrder order = vmqClient.createOrder(req.getOrderId(), req.getChannel(),
                    req.getPayAmount().setScale(2, RoundingMode.HALF_UP).toPlainString(), notifyUrl);
            if (order.success) {
                WithdrawRequest update = new WithdrawRequest();
                update.setId(req.getId());
                update.setVmqOrderCreated(1);
                if (order.vmqOrderId != null) {
                    update.setVmqOrderId(order.vmqOrderId);
                    req.setVmqOrderId(order.vmqOrderId);
                }
                if (order.reallyPrice != null) {
                    update.setVmqReallyPrice(order.reallyPrice);
                    req.setVmqReallyPrice(order.reallyPrice);
                }
                withdrawMapper.updateById(update);
                req.setVmqOrderCreated(1);
            }
        }

        // 通知中的应付金额必须用 Vmq 返回的 reallyPrice：金额被其它未支付订单占用时
        // 云端会偏移几分钱，按请求金额付款会因金额不一致永远识别不到账
        sendNewRequestNotice(req, user);
    }

    private String buildNotifyUrl() {
        String base = getPublicBaseUrl();
        if (base == null || base.isBlank()) {
            return null;
        }
        return base.replaceAll("/+$", "") + "/api/withdraw/notify";
    }

    private void sendNewRequestNotice(WithdrawRequest req, User user) {
        String notifier = req.getNotifierUserid();
        if (notifier == null || notifier.isBlank()) {
            return;
        }
        String name = displayName(user, req.getUserId());
        String channelName = "alipay".equals(req.getChannel()) ? "支付宝" : "微信";
        String payStr = payableStr(req);
        String text = "【提现申请】" + name + " 申请提现 " + req.getCoinAmount() + " 金币，应付 " + payStr + " 元。\n"
                + "请在 " + formatTime(req.getExpireAt()) + " 前，用" + channelName + "扫描下方收款码向 " + name + " 支付 " + payStr + " 元。";
        weComAppService.sendTextToUserAsync(text, notifier);

        byte[] img = readQrcodeBytes(req.getQrcodeUrl());
        if (img != null) {
            weComAppService.sendImageToUserAsync(img, notifier);
        }
    }

    // ============================================================
    // 我的记录 / 取消
    // ============================================================

    @Override
    public Map<String, Object> getMyRequests(Integer userId, int page, int size) {
        Page<WithdrawRequest> result = withdrawMapper.selectPage(new Page<>(page, size),
                new LambdaQueryWrapper<WithdrawRequest>()
                        .eq(WithdrawRequest::getUserId, userId)
                        .orderByDesc(WithdrawRequest::getCreatedAt));
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("list", result.getRecords().stream().map(this::toDetail).collect(Collectors.toList()));
        map.put("total", result.getTotal());
        map.put("page", result.getCurrent());
        map.put("size", result.getSize());
        return map;
    }

    @Override
    public void cancel(Integer userId, Integer requestId) {
        WithdrawRequest req = withdrawMapper.selectById(requestId);
        if (req == null) {
            throw new BusinessException(404, "提现记录不存在");
        }
        if (!req.getUserId().equals(userId)) {
            throw new BusinessException(403, "无权操作此提现记录");
        }
        if (!"pending".equals(req.getStatus())) {
            throw new BusinessException(400, "当前状态不可取消");
        }
        // 取消前先对账：Vmq 可能已检测到付款但回调尚未送达（或回调失败），
        // 此时按到账处理而不是取消，避免「钱已付却又退金币」
        if (Boolean.TRUE.equals(vmqClient.queryOrderPaid(req.getVmqOrderId()))) {
            if (markPaid(req.getOrderId(), payableStr(req))) {
                throw new BusinessException(400, "已检测到付款到账，本单已自动确认，无需取消");
            }
        }
        int rows = withdrawMapper.casUpdatePending(requestId, "cancelled", "用户取消");
        if (rows > 0) {
            coinService.addCoins(userId, req.getCoinAmount(), "withdraw_refund", req.getOrderId(),
                    "提现取消，退回 " + req.getCoinAmount() + " 金币");
            // 关闭 Vmq 端订单，释放金额占用：否则旧单仍参与金额匹配，会抢先吃掉后续新单的到账
            closeVmqOrderQuietly(req);
            notifyCancellation(req);
            log.info("用户取消提现: order={}, 退回 {} 金币", req.getOrderId(), req.getCoinAmount());
        }
    }

    // ============================================================
    // Vmq 回调 / 管理员补单
    // ============================================================

    @Override
    public boolean markPaid(String orderId, String payAmount) {
        // 贷款放款回调：LN 前缀委托贷款服务（与提现 WD 前缀共用 /api/withdraw/notify 端点）
        if (orderId != null && orderId.startsWith("LN")) {
            Loan loan = loanMapper.selectOne(
                    new LambdaQueryWrapper<Loan>().eq(Loan::getLoanNo, orderId));
            if (loan == null) {
                log.warn("Vmq 回调贷款不存在: loanNo={}", orderId);
                return false;
            }
            if ("pending".equals(loan.getStatus()) || "active".equals(loan.getStatus())) {
                return loanService.markDisbursed(orderId, payAmount);
            }
            // 已取消的旧单却收到到账回调（Vmq 端旧单抢先匹配），按金额转投
            log.warn("贷款 {} 已是终态 {}，但收到放款回调，尝试按金额转投", orderId, loan.getStatus());
            return transferToPendingByAmount(orderId, payAmount);
        }
        WithdrawRequest req = withdrawMapper.selectOne(
                new LambdaQueryWrapper<WithdrawRequest>().eq(WithdrawRequest::getOrderId, orderId));
        if (req == null) {
            log.warn("Vmq 回调订单不存在: orderId={}", orderId);
            return false;
        }
        if ("paid".equals(req.getStatus())) {
            log.info("提现已成功，重复回调忽略: orderId={}", orderId);
            return true;
        }
        if (!"pending".equals(req.getStatus())) {
            // 已 failed/cancelled 却收到到账回调：多半是 Vmq 端未关闭的旧单抢先匹配了
            // 与其同金额的新单到账，按金额转投到真正 pending 的单，避免「钱到了却识别不出」
            log.warn("提现订单 {} 已是终态 {}，但收到到账回调，尝试按金额转投", orderId, req.getStatus());
            return transferToPendingByAmount(orderId, payAmount);
        }
        if (!sameAmount(payable(req), payAmount)) {
            log.warn("Vmq 提现回调金额不匹配: orderId={}, expected={}, actual={}",
                    orderId, payable(req), payAmount);
            return false;
        }
        return doMarkPaid(req);
    }

    /**
     * 旧单回调转投：Vmq 按「先建先得」匹配金额，本地已取消/超时但云端仍开着的旧单可能
     * 抢先吃到与新单同金额的到账。此时按到账金额在 pending 的提现/贷款单中找唯一匹配者补记。
     */
    private boolean transferToPendingByAmount(String staleOrderId, String payAmount) {
        BigDecimal amount = parseAmount(payAmount);
        if (amount == null) {
            return false;
        }
        List<WithdrawRequest> wdMatches = new ArrayList<>();
        for (WithdrawRequest r : withdrawMapper.selectList(
                new LambdaQueryWrapper<WithdrawRequest>().eq(WithdrawRequest::getStatus, "pending"))) {
            if (payable(r) != null && payable(r).compareTo(amount) == 0) {
                wdMatches.add(r);
            }
        }
        List<Loan> lnMatches = new ArrayList<>();
        for (Loan l : loanMapper.selectList(
                new LambdaQueryWrapper<Loan>().eq(Loan::getStatus, "pending"))) {
            if (payable(l) != null && payable(l).compareTo(amount) == 0) {
                lnMatches.add(l);
            }
        }
        if (wdMatches.size() == 1 && lnMatches.isEmpty()) {
            WithdrawRequest target = wdMatches.get(0);
            log.warn("Vmq 旧单 {} 回调按金额 {} 转投到 pending 提现单 {}",
                    staleOrderId, payAmount, target.getOrderId());
            return doMarkPaid(target);
        }
        if (lnMatches.size() == 1 && wdMatches.isEmpty()) {
            Loan target = lnMatches.get(0);
            log.warn("Vmq 旧单 {} 回调按金额 {} 转投到 pending 贷款单 {}",
                    staleOrderId, payAmount, target.getLoanNo());
            return loanService.markDisbursed(target.getLoanNo(), payAmount);
        }
        log.warn("Vmq 旧单 {} 回调金额 {} 无法唯一转投（提现 {} 笔 / 贷款 {} 笔），需人工核查",
                staleOrderId, payAmount, wdMatches.size(), lnMatches.size());
        return false;
    }

    /** 实际应付金额：优先 Vmq 返回的 reallyPrice（可能被云端偏移），未建单/未返回时用请求金额 */
    private BigDecimal payable(WithdrawRequest r) {
        return r.getVmqReallyPrice() != null ? r.getVmqReallyPrice() : r.getPayAmount();
    }

    private BigDecimal payable(Loan l) {
        return l.getVmqReallyPrice() != null ? l.getVmqReallyPrice() : l.getPayAmount();
    }

    private String payableStr(WithdrawRequest r) {
        return payable(r).setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    private String payableStr(Loan l) {
        return payable(l).setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    private BigDecimal parseAmount(String value) {
        if (value == null || value.isBlank()) return null;
        try {
            return new BigDecimal(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private boolean sameAmount(BigDecimal expected, String actual) {
        if (expected == null || actual == null || actual.isBlank()) return false;
        try {
            return expected.compareTo(new BigDecimal(actual.trim())) == 0;
        } catch (NumberFormatException e) {
            return false;
        }
    }

    @Override
    public boolean adminMarkPaid(Integer requestId) {
        WithdrawRequest req = withdrawMapper.selectById(requestId);
        if (req == null) {
            throw new BusinessException(404, "提现记录不存在");
        }
        if ("paid".equals(req.getStatus())) {
            return true;
        }
        if (!"pending".equals(req.getStatus())) {
            throw new BusinessException(400, "当前状态不可标记成功");
        }
        return doMarkPaid(req);
    }

    /** CAS 标记成功并通知用户本人（幂等：仅 pending → paid 生效） */
    private boolean doMarkPaid(WithdrawRequest req) {
        int rows = withdrawMapper.casMarkPaid(req.getId());
        if (rows <= 0) {
            log.info("casMarkPaid 未生效（已被并发处理）: orderId={}", req.getOrderId());
            return false;
        }
        log.info("提现成功: orderId={}, userId={}, payAmount={}",
                req.getOrderId(), req.getUserId(), payable(req));
        User user = userMapper.selectById(req.getUserId());
        if (user != null && user.getWecomUserid() != null && !user.getWecomUserid().isBlank()) {
            String payStr = payableStr(req);
            String text = "【提现成功】您的 " + req.getCoinAmount() + " 金币提现申请已完成，到账 " + payStr + " 元。";
            weComAppService.sendTextToUserAsync(text, user.getWecomUserid());
        }
        notifyPaidToNotifier(req, user);
        return true;
    }

    /** 到账后提醒付款操作人：用户已收到款项，本单完成 */
    private void notifyPaidToNotifier(WithdrawRequest req, User user) {
        String notifier = req.getNotifierUserid();
        if (notifier == null || notifier.isBlank()) {
            return;
        }
        String name = displayName(user, req.getUserId());
        String payStr = payableStr(req);
        String text = "【提现已到账】" + name + " 已收到您支付的 " + payStr + " 元（" + req.getCoinAmount()
                + " 金币提现），本单已完成。";
        weComAppService.sendTextToUserAsync(text, notifier);
    }

    // ============================================================
    // 超时扫描（定时任务）
    // ============================================================

    @Override
    @Scheduled(cron = "0 */10 * * * ?")
    public void timeoutScan() {
        List<WithdrawRequest> expired = withdrawMapper.selectList(
                new LambdaQueryWrapper<WithdrawRequest>()
                        .eq(WithdrawRequest::getStatus, "pending")
                        .le(WithdrawRequest::getExpireAt, LocalDateTime.now()));
        if (expired.isEmpty()) {
            return;
        }
        log.info("提现超时扫描：发现 {} 笔过期申请", expired.size());
        for (WithdrawRequest req : expired) {
            try {
                // 判超时前先向 Vmq 对账：可能已付款但回调丢失（云端 state=2 不会重发回调）
                if (Boolean.TRUE.equals(vmqClient.queryOrderPaid(req.getVmqOrderId()))) {
                    if (markPaid(req.getOrderId(), payableStr(req))) {
                        log.info("提现超时前对账补偿成功: orderId={}", req.getOrderId());
                        continue;
                    }
                }
                int rows = withdrawMapper.casUpdatePending(req.getId(), "failed", "12小时未付款，自动失败");
                if (rows > 0) {
                    coinService.addCoins(req.getUserId(), req.getCoinAmount(), "withdraw_refund", req.getOrderId(),
                            "提现超时未付款，退回 " + req.getCoinAmount() + " 金币");
                    notifyFailure(req);
                    // 关闭 Vmq 端订单释放金额占用，防止旧单继续抢先匹配后续新单的到账
                    closeVmqOrderQuietly(req);
                    log.info("提现超时失败: orderId={}, 退回 {} 金币", req.getOrderId(), req.getCoinAmount());
                }
            } catch (Exception e) {
                log.error("提现超时处理异常: orderId={}, error={}", req.getOrderId(), e.getMessage());
            }
        }
    }

    /**
     * Vmq 对账扫描（每 5 分钟）：主动查询云端订单状态，补偿「已支付但回调失败」
     * （Vmq state=2 云端不会重发回调）与回调网络丢失的场景，保证付款能被识别。
     */
    @Override
    @Scheduled(cron = "30 */5 * * * ?")
    public void vmqReconcileScan() {
        if (!vmqClient.isConfigured()) {
            return;
        }
        List<WithdrawRequest> pendings = withdrawMapper.selectList(
                new LambdaQueryWrapper<WithdrawRequest>()
                        .eq(WithdrawRequest::getStatus, "pending")
                        .eq(WithdrawRequest::getVmqOrderCreated, 1)
                        .isNotNull(WithdrawRequest::getVmqOrderId));
        for (WithdrawRequest req : pendings) {
            try {
                if (Boolean.TRUE.equals(vmqClient.queryOrderPaid(req.getVmqOrderId()))) {
                    if (markPaid(req.getOrderId(), payableStr(req))) {
                        log.info("Vmq 对账补偿：提现 {} 标记成功", req.getOrderId());
                    }
                }
            } catch (Exception e) {
                log.warn("提现 Vmq 对账异常: orderId={}, error={}", req.getOrderId(), e.getMessage());
            }
        }
        List<Loan> pendingLoans = loanMapper.selectList(
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getStatus, "pending")
                        .eq(Loan::getVmqOrderCreated, 1)
                        .isNotNull(Loan::getVmqOrderId));
        for (Loan loan : pendingLoans) {
            try {
                if (Boolean.TRUE.equals(vmqClient.queryOrderPaid(loan.getVmqOrderId()))) {
                    if (loanService.markDisbursed(loan.getLoanNo(), payableStr(loan))) {
                        log.info("Vmq 对账补偿：贷款 {} 标记放款", loan.getLoanNo());
                    }
                }
            } catch (Exception e) {
                log.warn("贷款 Vmq 对账异常: loanNo={}, error={}", loan.getLoanNo(), e.getMessage());
            }
        }
    }

    /** 尽力关闭 Vmq 端订单（失败仅记日志，不影响本地状态流转） */
    private void closeVmqOrderQuietly(WithdrawRequest req) {
        if (req.getVmqOrderId() == null || req.getVmqOrderId().isBlank()) {
            return;
        }
        try {
            boolean closed = vmqClient.closeOrder(req.getVmqOrderId());
            log.info("关闭 Vmq 订单: order={}, vmqOrderId={}, result={}",
                    req.getOrderId(), req.getVmqOrderId(), closed);
        } catch (Exception e) {
            log.warn("关闭 Vmq 订单异常: order={}, error={}", req.getOrderId(), e.getMessage());
        }
    }

    private void notifyFailure(WithdrawRequest req) {
        String notifier = req.getNotifierUserid();
        if (notifier == null || notifier.isBlank()) {
            return;
        }
        User user = userMapper.selectById(req.getUserId());
        String name = displayName(user, req.getUserId());
        String text = "【提现已失败】" + name + " 的提现申请（" + req.getCoinAmount() + " 金币）因12小时内未完成付款已失败，"
                + req.getCoinAmount() + " 金币已退回其账户。";
        weComAppService.sendTextToUserAsync(text, notifier);
    }

    /** 用户主动取消：通知绑定人无需再为此单付款 */
    private void notifyCancellation(WithdrawRequest req) {
        String notifier = req.getNotifierUserid();
        if (notifier == null || notifier.isBlank()) {
            return;
        }
        User user = userMapper.selectById(req.getUserId());
        String name = displayName(user, req.getUserId());
        String text = "【提现已取消】" + name + " 已取消提现申请（" + req.getCoinAmount() + " 金币），"
                + req.getCoinAmount() + " 金币已退回其账户，您无需再为此单付款。";
        weComAppService.sendTextToUserAsync(text, notifier);
    }

    // ============================================================
    // 管理员：记录列表
    // ============================================================

    @Override
    public Map<String, Object> adminListRequests(int page, int size, String status) {
        LambdaQueryWrapper<WithdrawRequest> w = new LambdaQueryWrapper<WithdrawRequest>()
                .orderByDesc(WithdrawRequest::getCreatedAt);
        if (status != null && !status.isBlank()) {
            w.eq(WithdrawRequest::getStatus, status);
        }
        Page<WithdrawRequest> result = withdrawMapper.selectPage(new Page<>(page, size), w);

        List<Map<String, Object>> list = new ArrayList<>();
        for (WithdrawRequest r : result.getRecords()) {
            Map<String, Object> d = toDetail(r);
            User u = userMapper.selectById(r.getUserId());
            d.put("username", u != null ? u.getUsername() : null);
            d.put("realName", u != null ? u.getRealName() : null);
            list.add(d);
        }
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("list", list);
        map.put("total", result.getTotal());
        map.put("page", result.getCurrent());
        map.put("size", result.getSize());
        return map;
    }

    // ============================================================
    // 工具
    // ============================================================

    private Map<String, Object> toDetail(WithdrawRequest r) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", r.getId());
        m.put("userId", r.getUserId());
        m.put("coinAmount", r.getCoinAmount());
        m.put("baseAmount", r.getBaseAmount() != null ? r.getBaseAmount().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("payAmount", r.getPayAmount() != null ? r.getPayAmount().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("orderId", r.getOrderId());
        m.put("qrcodeUrl", r.getQrcodeUrl());
        m.put("channel", r.getChannel());
        m.put("status", r.getStatus());
        m.put("vmqOrderCreated", r.getVmqOrderCreated());
        m.put("vmqReallyPrice", r.getVmqReallyPrice() != null
                ? r.getVmqReallyPrice().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("createdAt", r.getCreatedAt());
        m.put("expireAt", r.getExpireAt());
        m.put("paidAt", r.getPaidAt());
        m.put("failReason", r.getFailReason());
        return m;
    }

    private String displayName(User user, Integer userId) {
        if (user != null && user.getRealName() != null && !user.getRealName().isBlank()) {
            return user.getRealName();
        }
        if (user != null && user.getUsername() != null && !user.getUsername().isBlank()) {
            return user.getUsername();
        }
        return "用户" + userId;
    }

    private String formatTime(LocalDateTime t) {
        if (t == null) {
            return "";
        }
        return t.getYear() + "-" + t.getMonthValue() + "-" + t.getDayOfMonth()
                + " " + t.getHour() + ":" + String.format("%02d", t.getMinute());
    }

    /** 读取 uploads 目录下的收款码图片字节，用于企业微信图片消息 */
    private byte[] readQrcodeBytes(String imageUrl) {
        try {
            String prefix = "/api/file/download/";
            String filename = imageUrl.startsWith(prefix) ? imageUrl.substring(prefix.length()) : imageUrl;
            Path root = Paths.get(uploadDir).toAbsolutePath().normalize();
            Path path = root.resolve(filename).normalize();
            if (!path.startsWith(root)) {
                return null;
            }
            return Files.readAllBytes(path);
        } catch (Exception e) {
            log.warn("读取收款码图片失败: {}, error={}", imageUrl, e.getMessage());
            return null;
        }
    }
}
