package com.xiaohua.classapp.service;

import com.xiaohua.classapp.common.BusinessException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class PaymentMonitorService {
    private static final long MAX_EVENT_AGE_MS = 10 * 60 * 1000L;
    private final JdbcTemplate jdbcTemplate;
    private final WithdrawService withdrawService;

    public Map<String, Object> enroll(Integer userId, String deviceId, String deviceName) {
        if (deviceId == null || deviceId.isBlank() || deviceId.length() > 128) {
            throw new BusinessException(400, "设备标识无效");
        }
        byte[] secretBytes = new byte[32];
        new SecureRandom().nextBytes(secretBytes);
        String secret = Base64.getUrlEncoder().withoutPadding().encodeToString(secretBytes);
        List<Integer> owners = jdbcTemplate.queryForList(
                "SELECT user_id FROM payment_monitor_devices WHERE device_id=?", Integer.class, deviceId);
        if (!owners.isEmpty() && !owners.get(0).equals(userId)) {
            throw new BusinessException(409, "该监听设备已绑定其他账号，请先由原账号解除绑定");
        }
        jdbcTemplate.update("""
            INSERT INTO payment_monitor_devices(device_id,user_id,device_name,secret_hash,enabled,last_seen_at)
            VALUES(?,?,?,?,1,NOW())
            ON DUPLICATE KEY UPDATE user_id=VALUES(user_id),device_name=VALUES(device_name),
              secret_hash=VALUES(secret_hash),enabled=1,last_seen_at=NOW()
            """, deviceId, userId, trim(deviceName, 128), sha256(secret));
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("deviceId", deviceId);
        result.put("deviceSecret", secret);
        return result;
    }

    public Map<String, Object> report(Map<String, Object> body) {
        String deviceId = string(body.get("deviceId"));
        String secret = string(body.get("deviceSecret"));
        String eventId = string(body.get("eventId"));
        String channel = string(body.get("channel"));
        long notificationTime = number(body.get("notificationTime")).longValue();
        BigDecimal amount;
        try {
            amount = new BigDecimal(string(body.get("amount"))).setScale(2);
        } catch (Exception e) {
            throw new BusinessException(400, "到账金额无效");
        }
        if (deviceId.isBlank() || secret.isBlank() || eventId.isBlank() || eventId.length() > 128) {
            throw new BusinessException(400, "监听事件参数不完整");
        }
        if (!"wechat".equals(channel) && !"alipay".equals(channel)) {
            throw new BusinessException(400, "到账渠道无效");
        }
        long now = Instant.now().toEpochMilli();
        if (notificationTime <= 0 || Math.abs(now - notificationTime) > MAX_EVENT_AGE_MS) {
            throw new BusinessException(400, "到账通知已过期");
        }
        List<Map<String, Object>> devices = jdbcTemplate.queryForList(
                "SELECT user_id,secret_hash FROM payment_monitor_devices WHERE device_id=? AND enabled=1", deviceId);
        if (devices.size() != 1 || !constantEquals(string(devices.get(0).get("secret_hash")), sha256(secret))) {
            throw new BusinessException(401, "监听设备认证失败，请重新绑定");
        }
        int userId = ((Number) devices.get(0).get("user_id")).intValue();
        jdbcTemplate.update("UPDATE payment_monitor_devices SET last_seen_at=NOW() WHERE device_id=?", deviceId);

        try {
            jdbcTemplate.update("""
                INSERT INTO payment_monitor_events(event_id,device_id,user_id,channel,amount,notification_time,status)
                VALUES(?,?,?,?,?,?,'received')
                """, eventId, deviceId, userId, channel, amount, notificationTime);
        } catch (DuplicateKeyException e) {
            return Map.of("matched", false, "duplicate", true);
        }

        List<String> withdraws = jdbcTemplate.queryForList("""
            SELECT order_id FROM withdraw_requests
            WHERE user_id=? AND channel=? AND status='pending' AND expire_at>NOW() AND pay_amount=?
            """, String.class, userId, channel, amount);
        List<String> loans = jdbcTemplate.queryForList("""
            SELECT loan_no FROM loans
            WHERE user_id=? AND channel=? AND status='pending' AND disburse_expire_at>NOW() AND pay_amount=?
            """, String.class, userId, channel, amount);
        if (withdraws.size() + loans.size() != 1) {
            String status = withdraws.isEmpty() && loans.isEmpty() ? "unmatched" : "ambiguous";
            jdbcTemplate.update("UPDATE payment_monitor_events SET status=? WHERE event_id=?", status, eventId);
            log.warn("到账通知未唯一匹配: userId={}, channel={}, amount={}, status={}", userId, channel, amount, status);
            return Map.of("matched", false, "status", status);
        }
        String orderId = withdraws.isEmpty() ? loans.get(0) : withdraws.get(0);
        boolean matched = withdrawService.markPaid(orderId, amount.toPlainString());
        jdbcTemplate.update("UPDATE payment_monitor_events SET status=?,matched_order_id=? WHERE event_id=?",
                matched ? "matched" : "rejected", orderId, eventId);
        return Map.of("matched", matched, "orderId", orderId);
    }

    private String string(Object value) { return value == null ? "" : value.toString().trim(); }
    private Number number(Object value) {
        if (value instanceof Number n) return n;
        try { return Long.parseLong(string(value)); } catch (Exception e) { return 0L; }
    }
    private String trim(String value, int max) {
        if (value == null) return null;
        return value.length() <= max ? value : value.substring(0, max);
    }
    private String sha256(String value) {
        try {
            byte[] bytes = MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
            StringBuilder out = new StringBuilder(64);
            for (byte b : bytes) out.append(String.format("%02x", b));
            return out.toString();
        } catch (Exception e) { throw new IllegalStateException(e); }
    }
    private boolean constantEquals(String a, String b) {
        return MessageDigest.isEqual(a.getBytes(StandardCharsets.UTF_8), b.getBytes(StandardCharsets.UTF_8));
    }
}
