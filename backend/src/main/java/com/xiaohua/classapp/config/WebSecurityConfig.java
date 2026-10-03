package com.xiaohua.classapp.config;

import com.xiaohua.classapp.security.JwtAuthFilter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import java.util.Arrays;

@Configuration
public class WebSecurityConfig implements WebMvcConfigurer {

    private final JwtAuthFilter jwtAuthFilter;
    private final RateLimitInterceptor rateLimitInterceptor;

    public WebSecurityConfig(JwtAuthFilter jwtAuthFilter,
                             RateLimitInterceptor rateLimitInterceptor) {
        this.jwtAuthFilter = jwtAuthFilter;
        this.rateLimitInterceptor = rateLimitInterceptor;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(rateLimitInterceptor)
                .addPathPatterns("/api/**");
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder(12);
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        // 本服务是无 Cookie 的 Bearer-token API：不开 allowCredentials，
        // 避免"任意来源 + 携带凭证"组合把未来任何凭据型能力暴露给所有站点
        config.setAllowedOriginPatterns(Arrays.asList("*"));
        config.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(Arrays.asList("*"));
        config.setMaxAge(3600L);
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            // Stateless API 无需 CSRF
            .csrf(AbstractHttpConfigurer::disable)
            .cors(cors -> cors.configurationSource(corsConfigurationSource()))
            .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .formLogin(AbstractHttpConfigurer::disable)
            .httpBasic(AbstractHttpConfigurer::disable)
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/auth/login", "/api/auth/register", "/api/auth/reset-password").permitAll()
                .requestMatchers("/api/file/download/**").permitAll()
                .requestMatchers("/api/withdraw/notify").permitAll()
                .requestMatchers("/api/payment-monitor/report").permitAll()
                .requestMatchers("/chinese_pages/**").permitAll()
                .requestMatchers("/biology_pages/**").permitAll()
                .requestMatchers("/history_pages/**").permitAll()
                .requestMatchers("/geography_pages/**").permitAll()
                .requestMatchers("/politics_pages/**").permitAll()
                .requestMatchers("/biology_reference_pages/**").permitAll()
                .requestMatchers("/geography_reference_pages/**").permitAll()
                .requestMatchers("/politics_reference_pages/**").permitAll()
                .requestMatchers("/history_reference_pages/**").permitAll()
                .requestMatchers("/recite_question_images/**").permitAll()
                .requestMatchers("/api/config/**").permitAll()
                .requestMatchers("/api/app/**").permitAll()
                // /api/speech/** 需要登录：识别会派生重 CPU 的 ASR 进程，匿名放开等于免费 DoS 入口
                .requestMatchers("/error").permitAll()
                .anyRequest().authenticated()
            )
            .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }
}
