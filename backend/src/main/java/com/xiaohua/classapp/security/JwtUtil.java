package com.xiaohua.classapp.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

/**
 * JWT 工具：签发 / 解析 / 校验
 */
@Slf4j
@Component
public class JwtUtil {

    private final SecretKey key;
    private final long expireMillis;

    /** HMAC-SHA256 所需的最小密钥长度（256 位 = 32 字节） */
    private static final int MIN_KEY_LENGTH_BYTES = 32;

    public JwtUtil(@Value("${xiaohua.jwt.secret}") String secret,
                   @Value("${xiaohua.jwt.expire-days}") long expireDays) {
        byte[] keyBytes = secret.getBytes(StandardCharsets.UTF_8);
        if (keyBytes.length < MIN_KEY_LENGTH_BYTES) {
            log.warn("JWT 密钥长度仅 {} 字节，不足 {} 字节（256 位）的安全要求，请使用更长的密钥",
                    keyBytes.length, MIN_KEY_LENGTH_BYTES);
        }
        this.key = Keys.hmacShaKeyFor(keyBytes);
        // 使用毫秒级计算避免溢出
        this.expireMillis = expireDays * 86_400_000L;
    }

    public String generate(Long userId, String username, String role) {
        Date now = new Date();
        Date exp = new Date(now.getTime() + expireMillis);
        return Jwts.builder()
                .subject(String.valueOf(userId))
                .claim("username", username)
                .claim("role", role)
                .issuedAt(now)
                .expiration(exp)
                .signWith(key)
                .compact();
    }

    public Claims parse(String token) {
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
