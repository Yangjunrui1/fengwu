/**
 * 个人资料接口：查看与修改资料、修改密码
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.ApiResponse;
import com.kaifeng.fengwu.common.BizException;
import com.kaifeng.fengwu.security.AuthInterceptor;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/user")
public class UserController {

    private final JdbcTemplate jdbcTemplate;

    public UserController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/me")
    public ApiResponse<Map<String, Object>> currentUser(
            HttpServletRequest request
    ) {
        Object attribute = request.getAttribute(
                AuthInterceptor.CURRENT_USER_ID
        );

        if (!(attribute instanceof Long userId)) {
            throw BizException.unauthorized("无法获取当前用户");
        }

        List<Map<String, Object>> rows =
                jdbcTemplate.queryForList(
                        """
                        SELECT id, username, nickname, phone,
                               role, status, avatar, created_at
                        FROM users
                        WHERE id = ?
                        """,
                        userId
                );

        if (rows.isEmpty()) {
            throw BizException.notFound("用户不存在");
        }

        Map<String, Object> row = rows.get(0);

        if (!"ACTIVE".equals(String.valueOf(row.get("status")))) {
            throw BizException.forbidden("账号已被禁用");
        }

        Map<String, Object> user = new LinkedHashMap<>();
        user.put("id", row.get("id"));
        user.put("username", row.get("username"));
        user.put("nickname", row.get("nickname"));
        user.put("phone", row.get("phone"));
        user.put("role", row.get("role"));
        user.put("status", row.get("status"));
        user.put("avatar", row.get("avatar"));
        user.put("createdAt", row.get("created_at"));

        return ApiResponse.ok(user);
    }
}