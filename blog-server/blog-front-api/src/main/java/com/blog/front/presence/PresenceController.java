package com.blog.front.presence;

import com.blog.common.dto.Result;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 实时在线人数（2026-12-21）：匿名可调（打开网页就记），响应禁止缓存。
 * 首页 HTML 有 routeRules 缓存，所以人数必须由浏览器挂载后自己来取，不能 SSR 渲染。
 */
@RestController
@RequestMapping("/api/presence")
@RequiredArgsConstructor
public class PresenceController {

    private final PresenceService presence;

    public record Ping(String id) {}

    @GetMapping("/online")
    public Result<Map<String, Integer>> online(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store");
        return Result.ok(Map.of("online", presence.online()));
    }

    @PostMapping("/ping")
    public Result<Map<String, Integer>> ping(@RequestBody(required = false) Ping input, HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store");
        return Result.ok(Map.of("online", presence.touch(input == null ? null : input.id())));
    }
}
