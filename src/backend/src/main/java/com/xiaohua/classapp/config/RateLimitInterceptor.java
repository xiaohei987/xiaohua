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
 * - /api/auth/reset-password: 每分钟最多 5 次（可改任意账号密码，需防暴力尝试）
 * - 其余接口: 每秒 50 次
 *
 * <p>窗口的创建、过期重置、计数自增都在 {@code compute()} 内完成，
 * 避免"两个线程同时重置窗口导致计数被清零"以及清理线程在
 * putIfAbsent 与 get 之间移除 key 导致的 NPE。</p>
 */
@Slf4j
@Component
public class RateLimitInterceptor implements HandlerInterceptor {

    /** 单个 key 的计数窗口：起始时间 + 计数器 */
    private static final class Window {
        final long start = System.currentTimeMillis();
        final AtomicInteger count = new AtomicInteger(0);
    }

    private final ConcurrentHashMap<String, Window> windows = new ConcurrentHashMap<>();
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final ScheduledExecutorService cleaner = Executors.newSingleThreadScheduledExecutor(r -> {
        Thread t = new Thread(r, "rate-limit-cleaner");
        t.setDaemon(true);
        return t;
    });

    public RateLimitInterceptor() {
        cleaner.scheduleWithFixedDelay(() ->
                windows.entrySet().removeIf(e ->
                        System.currentTimeMillis() - e.getValue().start > 120_000),
                2, 2, TimeUnit.MINUTES);
    }

    private record Limit(int maxRequests, long windowMs) {}

    private Limit getLimit(String path) {
        if (path.contains("/api/auth/login")) {
            return new Limit(10, 60_000);   // 10/min
        } else if (path.contains("/api/auth/register")) {
            return new Limit(5, 60_000);    // 5/min
        } else if (path.contains("/api/auth/reset-password")) {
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

        // compute 对同一 key 串行执行：新窗口创建、过期重置、自增三者原子可见
        Window window = windows.compute(key, (k, existing) -> {
            if (existing == null
                    || System.currentTimeMillis() - existing.start > limit.windowMs()) {
                Window fresh = new Window();
                fresh.count.incrementAndGet();
                return fresh;
            }
            existing.count.incrementAndGet();
            return existing;
        });

        int count = window.count.get();
        if (count <= limit.maxRequests()) {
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
