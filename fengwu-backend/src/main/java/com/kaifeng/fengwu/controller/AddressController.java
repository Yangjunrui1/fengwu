/**
 * 收货地址接口：增删改查与设为默认
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.ApiResponse;
import com.kaifeng.fengwu.common.BizException;
import com.kaifeng.fengwu.security.AuthInterceptor;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/user/addresses")
public class AddressController {

    private final JdbcTemplate jdbcTemplate;

    public AddressController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping
    public ApiResponse<List<Map<String, Object>>> list(
            HttpServletRequest request
    ) {
        return ApiResponse.ok(jdbcTemplate.queryForList(
                """
                SELECT id, receiver, phone, region, detail,
                       is_default AS isDefault,
                       created_at AS createdAt
                FROM addresses
                WHERE user_id = ?
                ORDER BY is_default DESC, id DESC
                """,
                userId(request)
        ));
    }

    @PostMapping
    @Transactional
    public ApiResponse<Long> create(
            @RequestBody AddressRequest body,
            HttpServletRequest request
    ) {
        validate(body);

        Long userId = userId(request);
        boolean makeDefault = Boolean.TRUE.equals(body.isDefault());

        Integer count = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM addresses WHERE user_id = ?",
                Integer.class,
                userId
        );

        if (count == null || count == 0) {
            makeDefault = true;
        }

        if (makeDefault) {
            jdbcTemplate.update(
                    "UPDATE addresses SET is_default = 0 WHERE user_id = ?",
                    userId
            );
        }

        KeyHolder keyHolder = new GeneratedKeyHolder();
        boolean finalDefault = makeDefault;

        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    """
                    INSERT INTO addresses
                    (user_id, receiver, phone, region, detail, is_default)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
                    Statement.RETURN_GENERATED_KEYS
            );

            statement.setLong(1, userId);
            statement.setString(2, body.receiver().trim());
            statement.setString(3, body.phone().trim());
            statement.setString(4, body.region().trim());
            statement.setString(5, body.detail().trim());
            statement.setInt(6, finalDefault ? 1 : 0);

            return statement;
        }, keyHolder);

        Number key = keyHolder.getKey();

        if (key == null) {
            throw new BizException(500, "无法获取地址编号");
        }

        return ApiResponse.ok(key.longValue());
    }

    @PutMapping("/{id}")
    @Transactional
    public ApiResponse<Void> update(
            @PathVariable long id,
            @RequestBody AddressRequest body,
            HttpServletRequest request
    ) {
        validate(body);

        Long userId = userId(request);
        boolean makeDefault = Boolean.TRUE.equals(body.isDefault());

        if (makeDefault) {
            jdbcTemplate.update(
                    "UPDATE addresses SET is_default = 0 WHERE user_id = ?",
                    userId
            );
        }

        int changed = jdbcTemplate.update(
                """
                UPDATE addresses
                SET receiver = ?, phone = ?, region = ?,
                    detail = ?, is_default = ?
                WHERE id = ? AND user_id = ?
                """,
                body.receiver().trim(),
                body.phone().trim(),
                body.region().trim(),
                body.detail().trim(),
                makeDefault ? 1 : 0,
                id,
                userId
        );

        if (changed == 0) {
            throw BizException.notFound("收货地址不存在");
        }

        return ApiResponse.ok();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(
            @PathVariable long id,
            HttpServletRequest request
    ) {
        int changed = jdbcTemplate.update(
                "DELETE FROM addresses WHERE id = ? AND user_id = ?",
                id,
                userId(request)
        );

        if (changed == 0) {
            throw BizException.notFound("收货地址不存在");
        }

        return ApiResponse.ok();
    }

    private void validate(AddressRequest body) {
        if (body.receiver() == null || body.receiver().trim().isEmpty()) {
            throw new BizException("请填写收货人");
        }

        if (body.phone() == null ||
                !body.phone().matches("^1\\d{10}$")) {
            throw new BizException("请填写正确的手机号码");
        }

        if (body.region() == null || body.region().trim().isEmpty() ||
                body.detail() == null || body.detail().trim().isEmpty()) {
            throw new BizException("请填写完整收货地址");
        }
    }

    private Long userId(HttpServletRequest request) {
        Object value = request.getAttribute(
                AuthInterceptor.CURRENT_USER_ID
        );

        if (!(value instanceof Long userId)) {
            throw BizException.unauthorized("请先登录");
        }

        return userId;
    }

    public record AddressRequest(
            String receiver,
            String phone,
            String region,
            String detail,
            Boolean isDefault
    ) {
    }
}
