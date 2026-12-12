/**
 * 认证接口：注册、登录、退出、当前用户
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.ApiResponse;
import com.kaifeng.fengwu.common.BizException;
import com.kaifeng.fengwu.security.JwtService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final JdbcTemplate jdbcTemplate;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthController(
            JdbcTemplate jdbcTemplate,
            PasswordEncoder passwordEncoder,
            JwtService jwtService
    ) {
        this.jdbcTemplate = jdbcTemplate;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @PostMapping("/register")
    public ApiResponse<Map<String, Object>> register(
            @RequestBody RegisterRequest request
    ) {
        String username = request.username() == null
                ? ""
                : request.username().trim();

        if (!username.matches("^[a-zA-Z0-9_]{4,20}$")) {
            throw new BizException(
                    "用户名需为4到20位字母、数字或下划线"
            );
        }

        if (
                request.password() == null ||
                        request.password().length() < 6 ||
                        request.password().length() > 32
        ) {
            throw new BizException(
                    "密码长度需为6到32位"
            );
        }

        String nickname = request.nickname() == null
                ? ""
                : request.nickname().trim();

        if (nickname.isEmpty() || nickname.length() > 20) {
            throw new BizException(
                    "昵称不能为空且不能超过20个字"
            );
        }

        Integer count = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*)
                FROM users
                WHERE username = ?
                """,
                Integer.class,
                username
        );

        if (count != null && count > 0) {
            throw BizException.conflict("用户名已被使用");
        }

        KeyHolder keyHolder = new GeneratedKeyHolder();

        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    """
                    INSERT INTO users
                    (username, password_hash, nickname, phone,
                     role, status, avatar)
                    VALUES (?, ?, ?, ?, 'USER', 'ACTIVE', ?)
                    """,
                    Statement.RETURN_GENERATED_KEYS
            );

            statement.setString(1, username);
            statement.setString(
                    2,
                    passwordEncoder.encode(request.password())
            );
            statement.setString(3, nickname);
            statement.setString(4, request.phone());
            statement.setString(
                    5,
                    "/assets/avatars/user-new.svg"
            );

            return statement;
        }, keyHolder);

        Number generatedKey = keyHolder.getKey();

        if (generatedKey == null) {
            throw new BizException(
                    500,
                    "无法获取新用户编号"
            );
        }

        long userId = generatedKey.longValue();

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("id", userId);
        data.put("username", username);
        data.put("nickname", nickname);
        data.put("role", "USER");

        return ApiResponse.ok(data);
    }

    @PostMapping("/login")
    public ApiResponse<Map<String, Object>> login(
            @RequestBody LoginRequest request
    ) {
        if (
                request.username() == null ||
                        request.username().isBlank()
        ) {
            throw new BizException("请输入用户名");
        }

        if (
                request.password() == null ||
                        request.password().isBlank()
        ) {
            throw new BizException("请输入密码");
        }

        List<Map<String, Object>> rows =
                jdbcTemplate.queryForList(
                        """
                        SELECT id, username, password_hash,
                               nickname, role, status, avatar
                        FROM users
                        WHERE username = ?
                        """,
                        request.username().trim()
                );

        if (rows.isEmpty()) {
            throw BizException.unauthorized("用户名或密码错误");
        }

        Map<String, Object> row = rows.get(0);
        String passwordHash = String.valueOf(
                row.get("password_hash")
        );

        if (!passwordEncoder.matches(
                request.password(),
                passwordHash
        )) {
            throw BizException.unauthorized("用户名或密码错误");
        }

        if (!"ACTIVE".equals(String.valueOf(row.get("status")))) {
            throw BizException.forbidden(
                    "账号已被禁用，请联系管理员"
            );
        }

        long userId = ((Number) row.get("id")).longValue();
        String token = jwtService.createToken(userId);

        Map<String, Object> user = new LinkedHashMap<>();
        user.put("id", userId);
        user.put("username", row.get("username"));
        user.put("nickname", row.get("nickname"));
        user.put("role", row.get("role"));
        user.put("avatar", row.get("avatar"));

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("token", token);
        data.put("user", user);

        return ApiResponse.ok(data);
    }

    public record RegisterRequest(
            String username,
            String password,
            String nickname,
            String phone
    ) {
    }

    public record LoginRequest(
            String username,
            String password
    ) {
    }
}