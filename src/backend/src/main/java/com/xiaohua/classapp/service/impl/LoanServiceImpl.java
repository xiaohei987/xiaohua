package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.Loan;
import com.xiaohua.classapp.entity.LoanInstallment;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.entity.UserCreditLimit;
import com.xiaohua.classapp.entity.UserPayQrcode;
import com.xiaohua.classapp.entity.WithdrawRequest;
import com.xiaohua.classapp.mapper.LoanInstallmentMapper;
import com.xiaohua.classapp.mapper.LoanMapper;
import com.xiaohua.classapp.mapper.UserCreditLimitMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserPayQrcodeMapper;
import com.xiaohua.classapp.mapper.WithdrawRequestMapper;
import com.xiaohua.classapp.service.AppSettingService;
import com.xiaohua.classapp.service.CoinService;
import com.xiaohua.classapp.service.LoanService;
import com.xiaohua.classapp.service.VmqClient;
import com.xiaohua.classapp.service.WeComAppService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionStatus;
import org.springframework.transaction.support.DefaultTransactionDefinition;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.Collections;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class LoanServiceImpl implements LoanService {

    private final LoanMapper loanMapper;
    private final LoanInstallmentMapper installmentMapper;
    private final UserCreditLimitMapper creditLimitMapper;
    private final CoinService coinService;
    private final AppSettingService appSettingService;
    private final VmqClient vmqClient;
    private final WeComAppService weComAppService;
    private final UserMapper userMapper;
    private final UserPayQrcodeMapper qrcodeMapper;
    private final WithdrawRequestMapper withdrawMapper;
    private final PlatformTransactionManager transactionManager;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    private static final BigDecimal DEFAULT_WEEKLY_RATE = new BigDecimal("0.02");
    private static final BigDecimal DEFAULT_COIN_RATE = new BigDecimal("10");
    private static final BigDecimal DEFAULT_INITIAL_LIMIT = new BigDecimal("100");
    private static final BigDecimal DEFAULT_CREDIT_INCREASE_RATE = new BigDecimal("0.2");
    private static final BigDecimal DEFAULT_OVERDUE_PENALTY = new BigDecimal("30");
    private static final BigDecimal DEFAULT_PENALTY_DAILY_RATE = new BigDecimal("0.005");
    private static final BigDecimal DEFAULT_MAX_LIMIT = new BigDecimal("500");
    private static final BigDecimal DEFAULT_DISBURSE_TIMEOUT = new BigDecimal("24");
    private static final BigDecimal CENT = new BigDecimal("0.01");
    private static final int MAX_SUFFIX = 99;

    // ============================================================
    // 配置读取
    // ============================================================

    private BigDecimal getWeeklyRate() { return appSettingService.getDecimal("loan_weekly_rate", DEFAULT_WEEKLY_RATE); }
    private BigDecimal getCoinRate() { return appSettingService.getDecimal("withdraw_coin_rate", DEFAULT_COIN_RATE); }
    private BigDecimal getInitialLimit() { return appSettingService.getDecimal("loan_initial_credit_limit", DEFAULT_INITIAL_LIMIT); }
    private BigDecimal getCreditIncreaseRate() { return appSettingService.getDecimal("loan_credit_increase_rate", DEFAULT_CREDIT_INCREASE_RATE); }
    private BigDecimal getOverduePenalty() { return appSettingService.getDecimal("loan_overdue_credit_penalty", DEFAULT_OVERDUE_PENALTY); }
    private BigDecimal getPenaltyDailyRate() { return appSettingService.getDecimal("loan_penalty_daily_rate", DEFAULT_PENALTY_DAILY_RATE); }
    private BigDecimal getMaxLimit() { return appSettingService.getDecimal("loan_max_credit_limit", DEFAULT_MAX_LIMIT); }
    private long getDisburseTimeoutHours() { return appSettingService.getDecimal("loan_disburse_timeout_hours", DEFAULT_DISBURSE_TIMEOUT).longValue(); }
    private boolean isWithdrawBanEnabled() { return "1".equals(appSettingService.getString("loan_withdraw_ban_enabled", "1")); }
    private String getPublicBaseUrl() { return appSettingService.getString("app_public_base_url", ""); }

    private List<Integer> getTerms() {
        String s = appSettingService.getString("loan_terms", "7,14,30");
        List<Integer> list = new ArrayList<>();
        for (String p : s.split(",")) {
            try { list.add(Integer.parseInt(p.trim())); } catch (Exception ignored) {}
        }
        return list;
    }

    private UserCreditLimit getOrCreateCreditLimit(Integer userId) {
        UserCreditLimit cl = creditLimitMapper.selectOne(
                new LambdaQueryWrapper<UserCreditLimit>().eq(UserCreditLimit::getUserId, userId));
        if (cl == null) {
            BigDecimal init = cappedInitialLimit();
            cl = new UserCreditLimit();
            cl.setUserId(userId);
            cl.setCreditLimit(init);
            cl.setUsedLimit(BigDecimal.ZERO);
            cl.setBaseLimit(init);
            cl.setLevel(0);
            creditLimitMapper.insert(cl);
        } else {
            syncInitialLimitIfUntouched(cl);
        }
        return cl;
    }

    /** 初始额度不得超过配置的额度上限 */
    private BigDecimal cappedInitialLimit() {
        return getInitialLimit().min(getMaxLimit());
    }

    /**
     * 仍处于初始状态的用户（未提额 level=0、未被逾期降额 credit=base、无在途借款占用），
     * 初始额度跟随管理员最新配置；已产生信用记录（提额/降额/借款中）的用户不受影响。
     */
    private void syncInitialLimitIfUntouched(UserCreditLimit cl) {
        boolean untouched = cl.getLevel() != null && cl.getLevel() == 0
                && cl.getUsedLimit() != null && BigDecimal.ZERO.compareTo(cl.getUsedLimit()) == 0
                && cl.getCreditLimit() != null && cl.getBaseLimit() != null
                && cl.getCreditLimit().compareTo(cl.getBaseLimit()) == 0;
        if (!untouched) {
            return;
        }
        BigDecimal init = cappedInitialLimit();
        if (cl.getCreditLimit().compareTo(init) != 0) {
            cl.setCreditLimit(init);
            cl.setBaseLimit(init);
            creditLimitMapper.updateById(cl);
            log.info("同步初始信用额度: userId={}, 新额度={}", cl.getUserId(), init);
        }
    }

    // ============================================================
    // 利息 / 分期算法（等额本金，每期 7 天）
    // ============================================================

    /** 计算每期 [本金, 利息]（基于剩余本金计息），不依赖时间 */
    private List<BigDecimal[]> calcInstallmentPrincipalInterest(BigDecimal principal, BigDecimal rate, int termDays) {
        int n = (int) Math.ceil(termDays / 7.0);
        if (n < 1) n = 1;
        List<BigDecimal[]> result = new ArrayList<>();
        BigDecimal remaining = principal;
        BigDecimal sumPrincipal = BigDecimal.ZERO;
        for (int i = 1; i <= n; i++) {
            BigDecimal principalDue;
            if (i < n) {
                principalDue = principal.divide(BigDecimal.valueOf(n), 2, RoundingMode.HALF_UP);
                sumPrincipal = sumPrincipal.add(principalDue);
            } else {
                principalDue = principal.subtract(sumPrincipal); // 最后一期吸收尾差
            }
            BigDecimal interestDue = remaining.multiply(rate).setScale(2, RoundingMode.HALF_UP);
            result.add(new BigDecimal[]{principalDue, interestDue});
            remaining = remaining.subtract(principalDue);
        }
        return result;
    }

    private BigDecimal calcTotalInterest(BigDecimal principal, BigDecimal rate, int termDays) {
        BigDecimal sum = BigDecimal.ZERO;
        for (BigDecimal[] p : calcInstallmentPrincipalInterest(principal, rate, termDays)) {
            sum = sum.add(p[1]);
        }
        return sum.setScale(2, RoundingMode.HALF_UP);
    }

    /** 放款成功后生成分期计划（due_at：前 N-1 期各 +7 天，最后一期 = 到期日） */
    private void generateInstallments(Loan loan) {
        insertInstallments(loan, Collections.emptySet());
    }

    /** 补齐已放款贷款缺失的分期（重放安全：金额与到期日均由贷款字段确定性推导） */
    private void backfillMissingInstallments(Loan loan) {
        Set<Integer> existing = installmentMapper.selectList(new LambdaQueryWrapper<LoanInstallment>()
                        .eq(LoanInstallment::getLoanId, loan.getId())
                        .select(LoanInstallment::getInstallmentNo))
                .stream().map(LoanInstallment::getInstallmentNo).collect(Collectors.toSet());
        int inserted = insertInstallments(loan, existing);
        if (inserted > 0) {
            log.warn("贷款 {} 分期缺失，已补齐 {} 期", loan.getLoanNo(), inserted);
        }
    }

    /** 按计划插入分期，跳过已有编号，返回实际插入数 */
    private int insertInstallments(Loan loan, Set<Integer> existingNos) {
        List<BigDecimal[]> pi = calcInstallmentPrincipalInterest(loan.getPrincipal(), loan.getWeeklyRate(), loan.getTermDays());
        int n = pi.size();
        BigDecimal coinRate = getCoinRate();
        LocalDateTime disbursedAt = loan.getDisbursedAt();
        LocalDateTime dueDate = loan.getDueDate();
        int inserted = 0;
        for (int i = 0; i < n; i++) {
            if (existingNos.contains(i + 1)) continue;
            BigDecimal principalDue = pi.get(i)[0];
            BigDecimal interestDue = pi.get(i)[1];
            BigDecimal rmbTotal = principalDue.add(interestDue);
            int coin = rmbTotal.multiply(coinRate).setScale(0, RoundingMode.CEILING).intValue();
            LocalDateTime dueAt = (i == n - 1) ? dueDate : disbursedAt.plusDays((long) (i + 1) * 7);
            LoanInstallment inst = new LoanInstallment();
            inst.setLoanId(loan.getId());
            inst.setUserId(loan.getUserId());
            inst.setInstallmentNo(i + 1);
            inst.setDueAt(dueAt);
            inst.setPrincipalDue(principalDue);
            inst.setInterestDue(interestDue);
            inst.setPenaltyDue(BigDecimal.ZERO);
            inst.setRmbTotalDue(rmbTotal);
            inst.setCoinAmount(coin);
            inst.setPaidCoinAmount(0);
            inst.setStatus("pending");
            installmentMapper.insert(inst);
            inserted++;
        }
        if (inserted > 0) {
            log.info("贷款分期已生成: loanId={}, 期数={}", loan.getId(), inserted);
        }
        return inserted;
    }

    // ============================================================
    // 我的信息
    // ============================================================

    @Override
    public Map<String, Object> getMyLoanInfo(Integer userId) {
        UserCreditLimit cl = getOrCreateCreditLimit(userId);
        BigDecimal available = cl.getCreditLimit().subtract(cl.getUsedLimit());
        if (available.compareTo(BigDecimal.ZERO) < 0) available = BigDecimal.ZERO;

        List<Loan> active = loanMapper.selectList(
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getUserId, userId)
                        .in(Loan::getStatus, "pending", "active", "overdue")
                        .orderByDesc(Loan::getAppliedAt));

        boolean hasPending = active.stream().anyMatch(l -> "pending".equals(l.getStatus()));
        boolean hasOverdue = active.stream().anyMatch(l -> "overdue".equals(l.getStatus()));

        // 用户已上传的收款码（放款渠道依赖：未上传某渠道收款码则不能选该渠道借款）
        List<UserPayQrcode> qrcodes = qrcodeMapper.selectList(
                new LambdaQueryWrapper<UserPayQrcode>()
                        .eq(UserPayQrcode::getUserId, userId)
                        .orderByDesc(UserPayQrcode::getId));

        Map<String, Object> info = new LinkedHashMap<>();
        info.put("qrcodes", qrcodes);
        info.put("creditLimit", cl.getCreditLimit().setScale(2, RoundingMode.HALF_UP));
        info.put("usedLimit", cl.getUsedLimit().setScale(2, RoundingMode.HALF_UP));
        info.put("available", available.setScale(2, RoundingMode.HALF_UP));
        info.put("level", cl.getLevel());
        info.put("withdrawBanUntil", cl.getWithdrawBanUntil());
        info.put("coinRate", getCoinRate());
        info.put("weeklyRate", getWeeklyRate());
        info.put("terms", getTerms());
        info.put("activeLoans", active.stream().map(this::toLoanDetail).collect(Collectors.toList()));
        info.put("hasPending", hasPending);
        info.put("hasOverdue", hasOverdue);
        info.put("canApply", !hasPending && !hasOverdue && available.compareTo(BigDecimal.ZERO) > 0);
        return info;
    }

    // ============================================================
    // 申请借款
    // ============================================================

    @Override
    public Map<String, Object> apply(Integer userId, BigDecimal principal, int termDays, String channel) {
        if ("alipay".equals(channel)) {
            throw new BusinessException(400, "支付宝转账暂未开放");
        }
        if (!"alipay".equals(channel) && !"wechat".equals(channel)) {
            throw new BusinessException(400, "渠道错误，仅支持 alipay/wechat");
        }
        if (!getTerms().contains(termDays)) {
            throw new BusinessException(400, "期限选项错误");
        }
        if (principal == null || principal.compareTo(BigDecimal.ONE) < 0) {
            throw new BusinessException(400, "借款金额最低 1 元");
        }
        BigDecimal rate = getWeeklyRate();

        UserCreditLimit cl = getOrCreateCreditLimit(userId);
        BigDecimal available = cl.getCreditLimit().subtract(cl.getUsedLimit());
        if (principal.compareTo(available) > 0) {
            throw new BusinessException(400, "超出可用额度，最多可借 " + available.setScale(2, RoundingMode.HALF_UP).toPlainString() + " 元");
        }

        // 单用户串行：无 pending 贷款（防并发重复放款）
        Loan existingPending = loanMapper.selectOne(
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getUserId, userId)
                        .eq(Loan::getStatus, "pending")
                        .last("LIMIT 1"));
        if (existingPending != null) {
            throw new BusinessException(400, "您有一笔借款正在放款中，请先等待完成或取消");
        }
        // 风控：无逾期贷款
        Loan existingOverdue = loanMapper.selectOne(
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getUserId, userId)
                        .eq(Loan::getStatus, "overdue")
                        .last("LIMIT 1"));
        if (existingOverdue != null) {
            throw new BusinessException(400, "您有逾期贷款未还清，暂无法申请新借款");
        }

        // 收款码
        UserPayQrcode qrcode = qrcodeMapper.selectOne(
                new LambdaQueryWrapper<UserPayQrcode>()
                        .eq(UserPayQrcode::getUserId, userId)
                        .eq(UserPayQrcode::getChannel, channel));
        if (qrcode == null) {
            throw new BusinessException(400, "请先上传" + ("alipay".equals(channel) ? "支付宝" : "微信") + "收款码");
        }

        final Loan[] holder = new Loan[1];
        final User[] userHolder = new User[1];
        TransactionStatus txStatus = transactionManager.getTransaction(new DefaultTransactionDefinition());
        try {
            User user = userMapper.selectById(userId);
            if (user == null) throw new BusinessException(400, "用户不存在");
            String notifier = user.getWecomNotifier();
            if (notifier == null || notifier.isBlank()) {
                throw new BusinessException(400, "您尚未绑定企业微信通知人，无法申请借款");
            }
            userHolder[0] = user;

            // 锁定额度
            creditLimitMapper.addUsedLimit(userId, principal);

            BigDecimal totalInterest = calcTotalInterest(principal, rate, termDays);
            BigDecimal totalRepayable = principal.add(totalInterest).setScale(2, RoundingMode.HALF_UP);
            BigDecimal payAmount = allocateLoanPayAmount(principal);
            String loanNo = "LN" + userId + System.currentTimeMillis();

            Loan loan = new Loan();
            loan.setLoanNo(loanNo);
            loan.setUserId(userId);
            loan.setPrincipal(principal);
            loan.setWeeklyRate(rate);
            loan.setTermDays(termDays);
            loan.setTotalInterest(totalInterest);
            loan.setTotalRepayable(totalRepayable);
            loan.setPayAmount(payAmount);
            loan.setQrcodeUrl(qrcode.getImageUrl());
            loan.setChannel(channel);
            loan.setNotifierUserid(notifier);
            loan.setVmqOrderCreated(0);
            loan.setStatus("pending");
            LocalDateTime now = LocalDateTime.now();
            loan.setAppliedAt(now);
            loan.setDisburseExpireAt(now.plusHours(getDisburseTimeoutHours()));
            loanMapper.insert(loan);

            holder[0] = loan;
            transactionManager.commit(txStatus);
        } catch (Exception e) {
            transactionManager.rollback(txStatus);
            throw e;
        }

        // 事务外：Vmq 建单 + 通知通知人扫码放款
        afterLoanCreated(holder[0], userHolder[0]);
        return toLoanDetail(holder[0]);
    }

    private void afterLoanCreated(Loan loan, User user) {
        String notifyUrl = buildNotifyUrl();
        if (vmqClient.isConfigured() && notifyUrl != null) {
            VmqClient.VmqOrder order = vmqClient.createOrder(loan.getLoanNo(), loan.getChannel(),
                    loan.getPayAmount().setScale(2, RoundingMode.HALF_UP).toPlainString(), notifyUrl);
            if (order.success) {
                Loan upd = new Loan();
                upd.setId(loan.getId());
                upd.setVmqOrderCreated(1);
                if (order.vmqOrderId != null) {
                    upd.setVmqOrderId(order.vmqOrderId);
                    loan.setVmqOrderId(order.vmqOrderId);
                }
                if (order.reallyPrice != null) {
                    upd.setVmqReallyPrice(order.reallyPrice);
                    loan.setVmqReallyPrice(order.reallyPrice);
                }
                loanMapper.updateById(upd);
                loan.setVmqOrderCreated(1);
            }
        }
        // 通知中的放款金额必须用 Vmq 返回的 reallyPrice（金额被占用时云端会偏移几分），
        // 否则按请求金额放款会因金额不一致永远识别不到账
        sendLoanAppliedNotice(loan, user);
    }

    private String buildNotifyUrl() {
        String base = getPublicBaseUrl();
        if (base == null || base.isBlank()) return null;
        return base.replaceAll("/+$", "") + "/api/withdraw/notify";
    }

    private void sendLoanAppliedNotice(Loan loan, User user) {
        String notifier = loan.getNotifierUserid();
        if (notifier == null || notifier.isBlank()) return;
        String name = displayName(user, loan.getUserId());
        String channelName = "alipay".equals(loan.getChannel()) ? "支付宝" : "微信";
        String payStr = payableStr(loan);
        String text = "【借款申请】" + name + " 申请借款 " + loan.getPrincipal().setScale(2, RoundingMode.HALF_UP).toPlainString()
                + " 元，分 " + loan.getTermDays() + " 天按周偿还。请在 " + formatTime(loan.getDisburseExpireAt())
                + " 前，用" + channelName + "扫描下方收款码向 " + name + " 放款 " + payStr + " 元（放款后系统自动开始计息）。";
        weComAppService.sendTextToUserAsync(text, notifier);
        byte[] img = readQrcodeBytes(loan.getQrcodeUrl());
        if (img != null) weComAppService.sendImageToUserAsync(img, notifier);
    }

    /** 放款金额尾数唯一化（扫 loans + withdraw_requests 联合去重，避免与提现撞单） */
    private BigDecimal allocateLoanPayAmount(BigDecimal principal) {
        BigDecimal base = principal.setScale(2, RoundingMode.HALF_UP);
        // 内置 Android 到账监听与 Vmq 都按金额匹配，因此始终分配唯一尾数。
        Set<BigDecimal> used = new HashSet<>();
        List<Loan> pendingLoans = loanMapper.selectList(
                new LambdaQueryWrapper<Loan>().eq(Loan::getStatus, "pending").select(Loan::getPayAmount));
        for (Loan l : pendingLoans) if (l.getPayAmount() != null) used.add(l.getPayAmount());
        List<WithdrawRequest> pendingWd = withdrawMapper.selectList(
                new LambdaQueryWrapper<WithdrawRequest>().eq(WithdrawRequest::getStatus, "pending").select(WithdrawRequest::getPayAmount));
        for (WithdrawRequest w : pendingWd) if (w.getPayAmount() != null) used.add(w.getPayAmount());
        for (int k = 0; k <= MAX_SUFFIX; k++) {
            BigDecimal candidate = base.add(CENT.multiply(BigDecimal.valueOf(k)));
            if (!used.contains(candidate)) return candidate;
        }
        throw new BusinessException(409, "当前借款排队较多，请稍后重试");
    }

    // ============================================================
    // 放款回调 / 管理员补单
    // ============================================================

    @Override
    @Transactional
    public boolean markDisbursed(String loanNo, String payAmount) {
        Loan loan = loanMapper.selectOne(new LambdaQueryWrapper<Loan>().eq(Loan::getLoanNo, loanNo));
        if (loan == null) {
            log.warn("放款回调贷款不存在: loanNo={}", loanNo);
            return false;
        }
        if (!sameAmount(payable(loan), payAmount)) {
            log.warn("Vmq 贷款回调金额不匹配: loanNo={}, expected={}, actual={}",
                    loanNo, payable(loan), payAmount);
            return false;
        }
        return doDisburse(loan);
    }

    /** 实际放款金额：优先 Vmq 返回的 reallyPrice（可能被云端偏移），未建单/未返回时用请求金额 */
    private BigDecimal payable(Loan loan) {
        return loan.getVmqReallyPrice() != null ? loan.getVmqReallyPrice() : loan.getPayAmount();
    }

    private String payableStr(Loan loan) {
        return payable(loan).setScale(2, RoundingMode.HALF_UP).toPlainString();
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
    @Transactional
    public boolean adminMarkDisbursed(Integer loanId) {
        Loan loan = loanMapper.selectById(loanId);
        if (loan == null) throw new BusinessException(404, "贷款不存在");
        return doDisburse(loan);
    }

    private boolean doDisburse(Loan loan) {
        if ("active".equals(loan.getStatus())) {
            // 历史补偿：放款成功但分期部分插入失败时补齐缺失分期，
            // 否则贷款永远无法结清（还款/逾期扫描均依赖分期记录）
            backfillMissingInstallments(loan);
            log.info("贷款已放款，重复回调忽略: loanNo={}", loan.getLoanNo());
            return true;
        }
        if (!"pending".equals(loan.getStatus())) {
            log.warn("贷款 {} 已是终态 {}，但收到放款回调，需人工核查", loan.getLoanNo(), loan.getStatus());
            return false;
        }
        int rows = loanMapper.casDisburse(loan.getId());
        if (rows <= 0) return false;
        Loan fresh = loanMapper.selectById(loan.getId());
        generateInstallments(fresh);
        notifyDisbursed(fresh);
        log.info("贷款放款成功并生成分期: loanNo={}, userId={}", fresh.getLoanNo(), fresh.getUserId());
        return true;
    }

    private void notifyDisbursed(Loan loan) {
        User user = userMapper.selectById(loan.getUserId());
        if (user != null && user.getWecomUserid() != null && !user.getWecomUserid().isBlank()) {
            String text = "【借款已到账】您申请的 " + loan.getPrincipal().setScale(2, RoundingMode.HALF_UP).toPlainString()
                    + " 元借款已放款，分 " + loan.getTermDays() + " 天按周等额偿还。请按时还款，逾期将影响信用额度与提现。";
            weComAppService.sendTextToUserAsync(text, user.getWecomUserid());
        }
        notifyDisbursedToNotifier(loan, user);
    }

    /** 放款到账后提醒放款操作人：用户已收到款项，本单放款完成 */
    private void notifyDisbursedToNotifier(Loan loan, User user) {
        String notifier = loan.getNotifierUserid();
        if (notifier == null || notifier.isBlank()) return;
        String name = displayName(user, loan.getUserId());
        String payStr = payableStr(loan);
        String text = "【放款已到账】" + name + " 已收到您放款的 " + payStr + " 元，系统已开始计息，本单放款已完成。";
        weComAppService.sendTextToUserAsync(text, notifier);
    }

    // ============================================================
    // 我的贷款 / 详情
    // ============================================================

    @Override
    public Map<String, Object> getMyLoans(Integer userId, int page, int size) {
        Page<Loan> result = loanMapper.selectPage(new Page<>(page, size),
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getUserId, userId)
                        .orderByDesc(Loan::getAppliedAt));
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("list", result.getRecords().stream().map(this::toLoanDetail).collect(Collectors.toList()));
        map.put("total", result.getTotal());
        map.put("page", result.getCurrent());
        map.put("size", result.getSize());
        return map;
    }

    @Override
    public Map<String, Object> getLoanDetail(Integer userId, Integer loanId) {
        Loan loan = loanMapper.selectById(loanId);
        if (loan == null) throw new BusinessException(404, "贷款不存在");
        if (!loan.getUserId().equals(userId)) throw new BusinessException(403, "无权查看此贷款");
        List<LoanInstallment> installments = installmentMapper.selectList(
                new LambdaQueryWrapper<LoanInstallment>()
                        .eq(LoanInstallment::getLoanId, loanId)
                        .orderByAsc(LoanInstallment::getInstallmentNo));
        Map<String, Object> detail = toLoanDetail(loan);
        detail.put("installments", installments);
        return detail;
    }

    // ============================================================
    // 主动还款 / 结清
    // ============================================================

    @Override
    @Transactional
    public Map<String, Object> repayInstallment(Integer userId, Integer installmentId) {
        LoanInstallment inst = installmentMapper.selectById(installmentId);
        if (inst == null) throw new BusinessException(404, "分期不存在");
        if (!inst.getUserId().equals(userId)) throw new BusinessException(403, "无权操作此分期");
        if (!"pending".equals(inst.getStatus()) && !"overdue".equals(inst.getStatus())) {
            throw new BusinessException(400, "该期已还清");
        }
        Loan loan = loanMapper.selectById(inst.getLoanId());
        if (loan == null || (!"active".equals(loan.getStatus()) && !"overdue".equals(loan.getStatus()))) {
            throw new BusinessException(400, "当前贷款状态不可还款");
        }
        int coin = inst.getCoinAmount();
        // 先 CAS 认领本期还款、再扣金币：若自动扣款扫描并发抢先标记，CAS 返回 0 直接报错，
        // 金币分文不动。旧顺序（先扣币后 CAS）在 CAS 失败时金币凭空消失。
        // 扣币余额不足抛错时整个事务回滚，CAS 一并撤销。
        int rows = installmentMapper.casMarkPaid(inst.getId(), coin);
        if (rows == 0) {
            throw new BusinessException(400, "该期已还清");
        }
        coinService.deductCoins(userId, coin, "loan_repay", String.valueOf(inst.getId()),
                "第" + inst.getInstallmentNo() + "期还款 " + coin + " 金币");
        settleIfFullyPaid(loan);
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("paidCoins", coin);
        result.put("coinBalance", coinService.getBalance(userId));
        result.put("loanStatus", loanMapper.selectById(loan.getId()).getStatus());
        return result;
    }

    /** 结清判定：全部分期 paid → repaid + 释放额度 + 提额判定 + 提现惩罚期 */
    private void settleIfFullyPaid(Loan loan) {
        List<LoanInstallment> all = installmentMapper.selectList(
                new LambdaQueryWrapper<LoanInstallment>().eq(LoanInstallment::getLoanId, loan.getId()));
        boolean allPaid = all.stream().allMatch(i -> "paid".equals(i.getStatus()));
        if (!allPaid) return;
        int rows = loanMapper.casMarkRepaid(loan.getId());
        if (rows <= 0) return;

        // 释放额度（整笔本金）
        creditLimitMapper.addUsedLimit(loan.getUserId(), loan.getPrincipal().negate());

        // 提额判定：无任何一期曾产生罚息（penaltyDue>0 表示曾逾期）；
        // 按时结清按借款本金的固定比例提额，小数进一取整到元（如借 10 元提 20% 即 +2 元）
        boolean hasPenalty = all.stream().anyMatch(i -> i.getPenaltyDue() != null && i.getPenaltyDue().compareTo(BigDecimal.ZERO) > 0);
        BigDecimal step = loan.getPrincipal().multiply(getCreditIncreaseRate()).setScale(0, RoundingMode.CEILING);
        if (!hasPenalty && step.compareTo(BigDecimal.ZERO) > 0) {
            creditLimitMapper.increaseLimit(loan.getUserId(), step, getMaxLimit());
        }

        // 提现惩罚期：曾逾期（first_overdue_at 非空）则限制提现 逾期天数 天
        if (isWithdrawBanEnabled() && loan.getFirstOverdueAt() != null) {
            Loan fresh = loanMapper.selectById(loan.getId());
            long overdueDays = Math.max(1, ChronoUnit.DAYS.between(loan.getFirstOverdueAt(), fresh.getRepaidAt()));
            LocalDateTime banUntil = fresh.getRepaidAt().plusDays(overdueDays);
            creditLimitMapper.setWithdrawBanUntil(loan.getUserId(), banUntil);
            log.info("贷款结清并触发提现惩罚期: userId={}, 逾期{}天, 禁提现至{}", loan.getUserId(), overdueDays, banUntil);
        } else {
            log.info("贷款按时结清: userId={}, 提额={}", loan.getUserId(), !hasPenalty ? step.toPlainString() + "元" : "否(曾逾期)");
        }
        notifyRepaid(loanMapper.selectById(loan.getId()));
    }

    private void notifyRepaid(Loan loan) {
        User user = userMapper.selectById(loan.getUserId());
        if (user == null || user.getWecomUserid() == null || user.getWecomUserid().isBlank()) return;
        String text = "【借款已结清】您的 " + loan.getPrincipal().setScale(2, RoundingMode.HALF_UP).toPlainString()
                + " 元借款已全部还清，额度已释放。";
        weComAppService.sendTextToUserAsync(text, user.getWecomUserid());
    }

    // ============================================================
    // 取消待放款
    // ============================================================

    /**
     * markDisbursed 带 @Transactional，但本类内部经 this 调用会绕过 Spring 代理，
     * 导致 casDisburse 与 generateInstallments 不在同一事务（分期插一半失败会留下
     * 无分期的 active 贷款）。这里用编程式事务保证原子性。
     */
    private boolean markDisbursedInTx(String loanNo, String payAmount) {
        TransactionStatus status = transactionManager.getTransaction(new DefaultTransactionDefinition());
        try {
            boolean r = markDisbursed(loanNo, payAmount);
            transactionManager.commit(status);
            return r;
        } catch (Exception e) {
            transactionManager.rollback(status);
            log.warn("放款补偿处理失败并已回滚: loanNo={}, error={}", loanNo, e.getMessage());
            return false;
        }
    }

    @Override
    public void cancelPending(Integer userId, Integer loanId) {
        Loan loan = loanMapper.selectById(loanId);
        if (loan == null) throw new BusinessException(404, "贷款不存在");
        if (!loan.getUserId().equals(userId)) throw new BusinessException(403, "无权操作此贷款");
        if (!"pending".equals(loan.getStatus())) throw new BusinessException(400, "当前状态不可取消");
        // 取消前先对账：Vmq 可能已检测到放款但回调尚未送达，此时按放款处理而不是取消
        if (Boolean.TRUE.equals(vmqClient.queryOrderPaid(loan.getVmqOrderId()))) {
            if (markDisbursedInTx(loan.getLoanNo(), payableStr(loan))) {
                throw new BusinessException(400, "已检测到放款到账，借款已生效，无法取消");
            }
        }
        int rows = loanMapper.casCancelPending(loanId, "用户取消");
        if (rows > 0) {
            creditLimitMapper.addUsedLimit(userId, loan.getPrincipal().negate());
            // 关闭 Vmq 端订单释放金额占用，防止旧单抢先匹配后续同金额新单的到账
            closeVmqOrderQuietly(loan);
            notifyLoanCancelled(loan);
            log.info("用户取消借款: loanNo={}, 释放额度 {}", loan.getLoanNo(), loan.getPrincipal());
        }
    }

    private void notifyLoanCancelled(Loan loan) {
        String notifier = loan.getNotifierUserid();
        if (notifier == null || notifier.isBlank()) return;
        User user = userMapper.selectById(loan.getUserId());
        String name = displayName(user, loan.getUserId());
        String text = "【借款已取消】" + name + " 已取消借款申请（" + loan.getPrincipal().setScale(2, RoundingMode.HALF_UP).toPlainString()
                + " 元），您无需再为此单放款。";
        weComAppService.sendTextToUserAsync(text, notifier);
    }

    /** 尽力关闭 Vmq 端订单（失败仅记日志，不影响本地状态流转） */
    private void closeVmqOrderQuietly(Loan loan) {
        if (loan.getVmqOrderId() == null || loan.getVmqOrderId().isBlank()) {
            return;
        }
        try {
            boolean closed = vmqClient.closeOrder(loan.getVmqOrderId());
            log.info("关闭 Vmq 订单: loanNo={}, vmqOrderId={}, result={}",
                    loan.getLoanNo(), loan.getVmqOrderId(), closed);
        } catch (Exception e) {
            log.warn("关闭 Vmq 订单异常: loanNo={}, error={}", loan.getLoanNo(), e.getMessage());
        }
    }

    // ============================================================
    // 提现拦截（供 WithdrawService 调用）
    // ============================================================

    @Override
    public String checkWithdrawBlock(Integer userId) {
        Long overdueCount = loanMapper.selectCount(
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getUserId, userId)
                        .eq(Loan::getStatus, "overdue"));
        if (overdueCount != null && overdueCount > 0) {
            return "您有逾期贷款未还清，请先还清后再提现";
        }
        if (isWithdrawBanEnabled()) {
            UserCreditLimit cl = creditLimitMapper.selectOne(
                    new LambdaQueryWrapper<UserCreditLimit>().eq(UserCreditLimit::getUserId, userId));
            if (cl != null && cl.getWithdrawBanUntil() != null && cl.getWithdrawBanUntil().isAfter(LocalDateTime.now())) {
                return "因逾期记录，提现暂停至 " + formatTime(cl.getWithdrawBanUntil());
            }
        }
        return null;
    }

    // ============================================================
    // 定时任务
    // ============================================================

    @Override
    @Scheduled(cron = "0 */10 * * * ?")
    public void disburseTimeoutScan() {
        List<Loan> expired = loanMapper.selectList(
                new LambdaQueryWrapper<Loan>()
                        .eq(Loan::getStatus, "pending")
                        .le(Loan::getDisburseExpireAt, LocalDateTime.now()));
        if (expired.isEmpty()) return;
        log.info("借款放款超时扫描：发现 {} 笔", expired.size());
        for (Loan loan : expired) {
            try {
                // 判超时前先向 Vmq 对账：可能已放款但回调丢失（云端 state=2 不会重发回调）
                if (Boolean.TRUE.equals(vmqClient.queryOrderPaid(loan.getVmqOrderId()))) {
                    if (markDisbursedInTx(loan.getLoanNo(), payableStr(loan))) {
                        log.info("借款超时前对账补偿成功: loanNo={}", loan.getLoanNo());
                        continue;
                    }
                }
                int rows = loanMapper.casCancelPending(loan.getId(), "放款超时未付款，自动取消");
                if (rows > 0) {
                    creditLimitMapper.addUsedLimit(loan.getUserId(), loan.getPrincipal().negate());
                    notifyDisburseTimeout(loan);
                    // 关闭 Vmq 端订单释放金额占用，防止旧单继续抢先匹配后续新单的到账
                    closeVmqOrderQuietly(loan);
                    log.info("借款放款超时取消: loanNo={}, 释放额度 {}", loan.getLoanNo(), loan.getPrincipal());
                }
            } catch (Exception e) {
                log.error("借款放款超时处理异常: loanNo={}, error={}", loan.getLoanNo(), e.getMessage());
            }
        }
    }

    private void notifyDisburseTimeout(Loan loan) {
        String notifier = loan.getNotifierUserid();
        if (notifier != null && !notifier.isBlank()) {
            User user = userMapper.selectById(loan.getUserId());
            String name = displayName(user, loan.getUserId());
            String text = "【借款已取消】" + name + " 的借款申请（" + loan.getPrincipal().setScale(2, RoundingMode.HALF_UP).toPlainString()
                    + " 元）因 " + getDisburseTimeoutHours() + " 小时内未完成放款已取消，您无需再为此单付款。";
            weComAppService.sendTextToUserAsync(text, notifier);
        }
        User user = userMapper.selectById(loan.getUserId());
        if (user != null && user.getWecomUserid() != null && !user.getWecomUserid().isBlank()) {
            String text = "【借款已取消】您的借款申请因超时未放款已取消。如仍需借款请重新申请。";
            weComAppService.sendTextToUserAsync(text, user.getWecomUserid());
        }
    }

    @Override
    @Scheduled(cron = "0 0 3 * * ?")
    public void installmentChargeScan() {
        List<LoanInstallment> due = installmentMapper.selectList(
                new LambdaQueryWrapper<LoanInstallment>()
                        .in(LoanInstallment::getStatus, "pending", "overdue")
                        .le(LoanInstallment::getDueAt, LocalDateTime.now()));
        if (due.isEmpty()) return;
        log.info("借款分期扣款扫描：发现 {} 期到期", due.size());
        for (LoanInstallment inst : due) {
            // 每期独立事务：CAS 认领 + 扣币 + 结清判定必须原子，单期失败不影响其他期
            TransactionStatus status = transactionManager.getTransaction(new DefaultTransactionDefinition());
            try {
                Loan loan = loanMapper.selectById(inst.getLoanId());
                if (loan == null || (!"active".equals(loan.getStatus()) && !"overdue".equals(loan.getStatus()))) {
                    transactionManager.commit(status);
                    continue;
                }
                int coin = inst.getCoinAmount();
                if (coinService.getBalance(inst.getUserId()) >= coin) {
                    // 先 CAS 再扣币（与手动还款同序）：余额不足抛错回滚，CAS 撤销，分期保持待还
                    int rows = installmentMapper.casMarkPaid(inst.getId(), coin);
                    if (rows > 0) {
                        coinService.deductCoins(inst.getUserId(), coin, "loan_repay", String.valueOf(inst.getId()),
                                "第" + inst.getInstallmentNo() + "期自动还款 " + coin + " 金币");
                        settleIfFullyPaid(loan);
                        log.info("借款分期自动扣款成功: loanId={}, 期{}", loan.getId(), inst.getInstallmentNo());
                    }
                }
                // 余额不足则跳过，留给 overdueScan 标逾期/继续累罚息
                transactionManager.commit(status);
            } catch (Exception e) {
                transactionManager.rollback(status);
                log.error("借款分期扣款异常: installmentId={}, error={}", inst.getId(), e.getMessage());
            }
        }
    }

    @Override
    @Scheduled(cron = "0 0 4 * * ?")
    public void overdueScan() {
        LocalDateTime now = LocalDateTime.now();
        BigDecimal dailyRate = getPenaltyDailyRate();
        BigDecimal coinRate = getCoinRate();

        // 1. 新逾期：pending 且到期未还 → 标 overdue + 算罚息 + 贷款置 overdue + 首次降额
        List<LoanInstallment> newlyOverdue = installmentMapper.selectList(
                new LambdaQueryWrapper<LoanInstallment>()
                        .eq(LoanInstallment::getStatus, "pending")
                        .lt(LoanInstallment::getDueAt, now));
        for (LoanInstallment inst : newlyOverdue) {
            try {
                long days = Math.max(1, ChronoUnit.DAYS.between(inst.getDueAt(), now));
                BigDecimal penalty = inst.getPrincipalDue().multiply(dailyRate)
                        .multiply(BigDecimal.valueOf(days)).setScale(2, RoundingMode.HALF_UP);
                BigDecimal rmbTotal = inst.getPrincipalDue().add(inst.getInterestDue()).add(penalty);
                int coin = rmbTotal.multiply(coinRate).setScale(0, RoundingMode.CEILING).intValue();
                int rows = installmentMapper.casMarkOverdue(inst.getId());
                if (rows > 0) {
                    LoanInstallment upd = new LoanInstallment();
                    upd.setId(inst.getId());
                    upd.setPenaltyDue(penalty);
                    upd.setRmbTotalDue(rmbTotal);
                    upd.setCoinAmount(coin);
                    installmentMapper.updateById(upd);
                    markLoanOverdue(inst.getLoanId());
                }
            } catch (Exception e) {
                log.error("新逾期处理异常: installmentId={}, error={}", inst.getId(), e.getMessage());
            }
        }

        // 2. 已逾期：重算罚息（逾期天数逐日增加）
        List<LoanInstallment> alreadyOverdue = installmentMapper.selectList(
                new LambdaQueryWrapper<LoanInstallment>()
                        .eq(LoanInstallment::getStatus, "overdue")
                        .lt(LoanInstallment::getDueAt, now));
        for (LoanInstallment inst : alreadyOverdue) {
            try {
                long days = Math.max(1, ChronoUnit.DAYS.between(inst.getDueAt(), now));
                BigDecimal penalty = inst.getPrincipalDue().multiply(dailyRate)
                        .multiply(BigDecimal.valueOf(days)).setScale(2, RoundingMode.HALF_UP);
                BigDecimal rmbTotal = inst.getPrincipalDue().add(inst.getInterestDue()).add(penalty);
                int coin = rmbTotal.multiply(coinRate).setScale(0, RoundingMode.CEILING).intValue();
                LoanInstallment upd = new LoanInstallment();
                upd.setId(inst.getId());
                upd.setPenaltyDue(penalty);
                upd.setRmbTotalDue(rmbTotal);
                upd.setCoinAmount(coin);
                installmentMapper.updateById(upd);
            } catch (Exception e) {
                log.error("逾期罚息重算异常: installmentId={}, error={}", inst.getId(), e.getMessage());
            }
        }
    }

    /** 贷款置 overdue + 首次逾期写 first_overdue_at + 降额 + 通知（幂等） */
    private void markLoanOverdue(Integer loanId) {
        Loan loan = loanMapper.selectById(loanId);
        if (loan == null) return;
        boolean firstOverdue = loan.getFirstOverdueAt() == null;
        Loan upd = new Loan();
        upd.setId(loanId);
        upd.setFirstOverdueAt(firstOverdue ? LocalDateTime.now() : loan.getFirstOverdueAt());
        if (!"overdue".equals(loan.getStatus()) && !"repaid".equals(loan.getStatus())) {
            upd.setStatus("overdue");
        } else {
            upd.setStatus(loan.getStatus());
        }
        loanMapper.updateById(upd);
        if (firstOverdue) {
            creditLimitMapper.decreaseLimit(loan.getUserId(), getOverduePenalty());
            notifyOverdue(loan);
            log.info("贷款首次逾期降额: userId={}, loanId={}, -{}", loan.getUserId(), loanId, getOverduePenalty());
        }
    }

    private void notifyOverdue(Loan loan) {
        User user = userMapper.selectById(loan.getUserId());
        if (user == null || user.getWecomUserid() == null || user.getWecomUserid().isBlank()) return;
        String text = "【借款逾期】您的借款已逾期，信用额度已降低，且暂时无法提现。请尽快还款，逾期越久罚息越多。";
        weComAppService.sendTextToUserAsync(text, user.getWecomUserid());
    }

    // ============================================================
    // 管理员
    // ============================================================

    @Override
    public Map<String, Object> adminListLoans(int page, int size, String status) {
        LambdaQueryWrapper<Loan> w = new LambdaQueryWrapper<Loan>().orderByDesc(Loan::getAppliedAt);
        if (status != null && !status.isBlank()) w.eq(Loan::getStatus, status);
        Page<Loan> result = loanMapper.selectPage(new Page<>(page, size), w);
        List<Map<String, Object>> list = new ArrayList<>();
        for (Loan loan : result.getRecords()) {
            Map<String, Object> d = toLoanDetail(loan);
            User u = userMapper.selectById(loan.getUserId());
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

    private Map<String, Object> toLoanDetail(Loan l) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", l.getId());
        m.put("loanNo", l.getLoanNo());
        m.put("userId", l.getUserId());
        m.put("principal", l.getPrincipal() != null ? l.getPrincipal().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("weeklyRate", l.getWeeklyRate());
        m.put("termDays", l.getTermDays());
        m.put("totalInterest", l.getTotalInterest() != null ? l.getTotalInterest().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("totalRepayable", l.getTotalRepayable() != null ? l.getTotalRepayable().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("payAmount", l.getPayAmount() != null ? l.getPayAmount().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("vmqReallyPrice", l.getVmqReallyPrice() != null
                ? l.getVmqReallyPrice().setScale(2, RoundingMode.HALF_UP) : null);
        m.put("channel", l.getChannel());
        m.put("qrcodeUrl", l.getQrcodeUrl());
        m.put("status", l.getStatus());
        m.put("appliedAt", l.getAppliedAt());
        m.put("disburseExpireAt", l.getDisburseExpireAt());
        m.put("disbursedAt", l.getDisbursedAt());
        m.put("dueDate", l.getDueDate());
        m.put("firstOverdueAt", l.getFirstOverdueAt());
        m.put("repaidAt", l.getRepaidAt());
        m.put("cancelledAt", l.getCancelledAt());
        m.put("failReason", l.getFailReason());
        return m;
    }

    private String displayName(User user, Integer userId) {
        if (user != null && user.getRealName() != null && !user.getRealName().isBlank()) return user.getRealName();
        if (user != null && user.getUsername() != null && !user.getUsername().isBlank()) return user.getUsername();
        return "用户" + userId;
    }

    private String formatTime(LocalDateTime t) {
        if (t == null) return "";
        return t.getYear() + "-" + t.getMonthValue() + "-" + t.getDayOfMonth()
                + " " + t.getHour() + ":" + String.format("%02d", t.getMinute());
    }

    private byte[] readQrcodeBytes(String imageUrl) {
        try {
            String prefix = "/api/file/download/";
            String filename = imageUrl.startsWith(prefix) ? imageUrl.substring(prefix.length()) : imageUrl;
            Path root = Paths.get(uploadDir).toAbsolutePath().normalize();
            Path path = root.resolve(filename).normalize();
            if (!path.startsWith(root)) return null;
            return Files.readAllBytes(path);
        } catch (Exception e) {
            log.warn("读取收款码图片失败: {}, error={}", imageUrl, e.getMessage());
            return null;
        }
    }
}
