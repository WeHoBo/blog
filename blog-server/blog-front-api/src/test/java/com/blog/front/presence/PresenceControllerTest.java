package com.blog.front.presence;

import com.blog.common.dto.Result;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletResponse;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;

/** 在线人数接口：返回在线数，且响应必须禁止缓存（否则代理/CDN 会把人数冻住）。 */
class PresenceControllerTest {

    private final PresenceService service = new PresenceService(System::currentTimeMillis, 10);
    private final PresenceController controller = new PresenceController(service);

    @Test
    void 心跳返回当前在线人数并禁止缓存() {
        MockHttpServletResponse response = new MockHttpServletResponse();
        Result<Map<String, Integer>> res = controller.ping(new PresenceController.Ping("visitor-0001"), response);
        assertEquals(200, res.getCode());
        assertEquals(1, res.getData().get("online"));
        assertEquals("no-store", response.getHeader("Cache-Control"));
    }

    @Test
    void 查询在线人数同样禁止缓存() {
        service.touch("visitor-0001");
        service.touch("visitor-0002");
        MockHttpServletResponse response = new MockHttpServletResponse();
        Result<Map<String, Integer>> res = controller.online(response);
        assertEquals(200, res.getCode());
        assertEquals(2, res.getData().get("online"));
        assertEquals("no-store", response.getHeader("Cache-Control"));
    }
}
