package com.blog.front.presence;

import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import java.util.concurrent.atomic.AtomicLong;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

/**
 * 实时在线人数（2026-12-21）：只锁「90 秒窗口」「同一访客算一人」「非法标识 400」「容量上限不挤掉老访客」。
 */
class PresenceServiceTest {

    @Test
    void 同一访客重复心跳只算一人() {
        PresenceService service = new PresenceService(System::currentTimeMillis, 10);
        assertEquals(1, service.touch("visitor-0001"));
        assertEquals(1, service.touch("visitor-0001"));
        assertEquals(2, service.touch("visitor-0002"));
        assertEquals(2, service.online());
    }

    @Test
    void 超过九十秒没有心跳就不算在线_再打一次心跳重新计入() {
        AtomicLong now = new AtomicLong(1_000_000L);
        PresenceService service = new PresenceService(now::get, 10);
        service.touch("visitor-0001");
        now.addAndGet(89_000);
        assertEquals(1, service.online(), "窗口内仍算在线");
        now.addAndGet(2_000);
        assertEquals(0, service.online(), "超过 90 秒清掉");
        assertEquals(1, service.touch("visitor-0001"), "心跳回来重新计入");
    }

    @Test
    void 访客标识不合法报400() {
        PresenceService service = new PresenceService(System::currentTimeMillis, 10);
        for (String bad : new String[]{"短", "has space 123", "visitor-0001;drop", null}) {
            ResponseStatusException e = assertThrows(ResponseStatusException.class, () -> service.touch(bad));
            assertEquals(400, e.getStatusCode().value());
        }
        assertEquals(0, service.online(), "非法心跳不计入人数");
    }

    @Test
    void 达到容量上限只拒绝新访客_已有访客照常续期() {
        PresenceService service = new PresenceService(System::currentTimeMillis, 2);
        service.touch("visitor-0001");
        service.touch("visitor-0002");
        assertEquals(2, service.touch("visitor-0003"), "满了不再收新访客");
        assertEquals(2, service.touch("visitor-0001"), "已有访客仍能续期");
    }
}
