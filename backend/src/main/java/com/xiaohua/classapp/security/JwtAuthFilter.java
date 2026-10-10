package com.xiaohua.classapp.security;

import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.mapper.UserMapper;
import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.lang.NonNull;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

/**
 * 解析 Authorization 头中的 JWT，把 (userId, role) 写入 SecurityContext。
 */
@Slf4j
@Component
public class JwtAuthFilter extends OncePerRequestFilter {

    private final JwtUtil jwtUtil;
    private final UserMapper userMapper;

    public JwtAuthFilter(JwtUtil jwtUtil, UserMapper userMapper) {
        this.jwtUtil = jwtUtil;
        this.userMapper = userMapper;
    }

    @Override
    protected void doFilterInternal(@NonNull HttpServletRequest request,
                                    @NonNull HttpServletResponse response,
                                    @NonNull FilterChain chain)
            throws ServletException, IOException {

        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            String token = header.substring(7);
            try {
                Claims claims = jwtUtil.parse(token);
                String userId = claims.getSubject();
                // token 有效期最长 2 天，期间账号可能被禁用或降权；
                // 按库内最新状态鉴权（主键查询，与 Admin*Controller 的
                // checkAdmin 同口径），禁用账号的存量 token 立即失效。
                User user = userMapper.selectById(Long.valueOf(userId));
                if (user == null || (user.getStatus() != null && user.getStatus() == 0)) {
                    log.debug("JWT 用户不存在或已禁用: {}", userId);
                    SecurityContextHolder.clearContext();
                } else {
                    String role = user.getRole() == null ? "student" : user.getRole();
                    UsernamePasswordAuthenticationToken auth =
                            new UsernamePasswordAuthenticationToken(
                                    userId,
                                    null,
                                    List.of(new SimpleGrantedAuthority("ROLE_" + role.toUpperCase())));
                    auth.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
                    SecurityContextHolder.getContext().setAuthentication(auth);
                }
            } catch (Exception e) {
                log.debug("JWT 校验失败: {}", e.getMessage());
                // 不抛异常，让后续 Security 链返回 401/403
            }
        }
        chain.doFilter(request, response);
    }
}
