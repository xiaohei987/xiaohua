package com.xiaohua.classapp.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * 简易内存限流拦截器（无外部依赖）
 * - /api/auth/login: 每分钟最多 10 次
 * - /api/auth/register: 每分钟最多 5 次
 * - 其余接口: 每秒 50 次
 */
@Slf4j
@Component
public class RateLimitInterceptor implements HandlerInterceptor {

    private final ConcurrentHashMap<String, AtomicInteger> counters = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<String, Long> windowStart = new ConcurrentHashMap<>();
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final ScheduledExecutorService cleaner = Executors.newSingleThreadScheduledExecutor(r -> {
        Thread t = new Thread(r, "rate-limit-cleaner");
        t.setDaemon(true);
        return t;
    });

    public RateLimitInterceptor() {
        cleaner.scheduleWithFixedDelay(() -> {
            long now = System.currentTimeMillis();
            windowStart.entrySet().removeIf(e -> now - e.getValue() > 120_000);
            counters.keySet().removeIf(k -> !windowStart.containsKey(k));
        }, 2, 2, TimeUnit.MINUTES);
    }

    private record Limit(int maxRequests, long windowMs) {}

    private Limit getLimit(String path) {
        if (path.contains("/api/auth/login")) {
            return new Limit(10, 60_000);   // 10/min
        } else if (path.contains("/api/auth/register")) {
            return new Limit(5, 60_000);    // 5/min
        }
        return new Limit(50, 1_000);        // 50/s
    }

    @Override
    public boolean preHandle(HttpServletRequest request,
                             HttpServletResponse response,
                             Object handler) throws Exception {
        String ip = request.getRemoteAddr();
        String path = request.getRequestURI();
        String key = ip + ":" + path;
        Limit limit = getLimit(path);

        long now = System.currentTimeMillis();
        Long start = windowStart.putIfAbsent(key, now);
        if (start == null) {
            // 全新 key：初始化计数器为 1（当前请求已计入）
            counters.put(key, new AtomicInteger(1));
            return true;
        }

        // 窗口过期重置
        if (now - start > limit.windowMs) {
            windowStart.put(key, now);
            counters.put(key, new AtomicInteger(1));
            return true;
        }

        int count = counters.get(key).incrementAndGet();
        if (count <= limit.maxRequests) {
            return true;
        }

        log.warn("Rate limit exceeded: ip={} path={} count={}", ip, path, count);
        response.setStatus(HttpStatus.TOO_MANY_REQUESTS.value());
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write(objectMapper.writeValueAsString(
            Map.of("code", 429, "msg", "请求过于频繁，请稍后再试", "data", null)));
        return false;
    }
}
