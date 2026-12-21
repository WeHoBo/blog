package com.blog.front.config;

import com.blog.common.security.JwtAuthenticationFilter;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
@RequiredArgsConstructor
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthenticationFilter;

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .cors(cors -> {})
            .csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                // 管理端评论接口必须先于下面的 GET /api/comment/** permitAll 匹配，
                // 否则 admin 的 GET 会被放行（方法级 @PreAuthorize 虽然还在，但别依赖两层兜底）
                .requestMatchers("/api/comment/admin/**").hasRole("admin")
                .requestMatchers(HttpMethod.GET, "/api/article/**").permitAll()
                // 阅读数打点：页面 HTML 被 routeRules 缓存后，服务端渲染不再每次都打详情接口，
                // 改由浏览器在挂载后自己上报一次。它必须匿名可调，否则缓存命中页的阅读数就不涨了。
                .requestMatchers(HttpMethod.POST, "/api/article/*/view").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/category/**").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/tag/**").permitAll()
                .requestMatchers("/api/english/admin/**").hasRole("admin")
                .requestMatchers(HttpMethod.GET, "/api/english/tree", "/api/english/words").permitAll()
                // 实时在线人数：打开任意页面就带访客标识打心跳，未登录访客也要能记
                .requestMatchers(HttpMethod.GET, "/api/presence/online").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/presence/ping").permitAll()
                // 系列页（/series/<slug>）是公开页面，访客未登录也要能读
                .requestMatchers(HttpMethod.GET, "/api/series/**").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/comment/**").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/friend-link/list").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/site-config/public").permitAll()
                .requestMatchers("/api/auth/oauth/**").permitAll()
                // 账号体系里匿名必须可达的 5 个入口。
                // 🔴 少一行就是"登录永远 403"，而且路径看起来很像已经放行了（兜底是 permitAll），
                // 极难排查 —— 加/改这里的接口时请连同这组一起看。
                // 改密码与绑手机**不在此列**：它们要求已登录，走下面的 authenticated()。
                .requestMatchers(HttpMethod.POST, "/api/auth/sms/send").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/auth/register").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/auth/login").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/auth/login/sms").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/auth/password/reset").permitAll()
                .requestMatchers("/uploads/**").permitAll()
                .requestMatchers("/v3/api-docs/**", "/swagger-ui/**", "/swagger-ui.html", "/doc.html").permitAll()
                // RAG 服务没有 JWT，只能用共享令牌：这里放行，由 InternalAiController 自己校验 X-RAG-Token，
                // 且 Nginx 已对 /internal/ 做 deny all（公网不可达）。两层都不能少。
                .requestMatchers("/internal/**").permitAll()
                .requestMatchers("/api/**").authenticated()
                .anyRequest().permitAll()
            )
            .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }
}
