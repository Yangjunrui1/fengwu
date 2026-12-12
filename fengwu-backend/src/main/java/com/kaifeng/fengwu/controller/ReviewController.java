/**
 * 评价接口：对已完成订单的订单项发表评价（一单一评）
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.ApiResponse;
import com.kaifeng.fengwu.common.BizException;
import com.kaifeng.fengwu.security.AuthInterceptor;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/user/order-items")
public class ReviewController {

    private final JdbcTemplate jdbc;

    public ReviewController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @PostMapping("/{id}/review")
    @Transactional
    public ApiResponse<Void> create(
            @PathVariable long id,
            @RequestBody ReviewRequest body,
            HttpServletRequest request
    ) {
        if (body.rating() == null ||
                body.rating() < 1 ||
                body.rating() > 5) {
            throw new BizException("评分需为1到5星");
        }

        if (body.content() == null ||
                body.content().trim().length() < 5 ||
                body.content().trim().length() > 500) {
            throw new BizException("评价内容需为5到500字");
        }

        long userId = userId(request);

        List<Map<String, Object>> rows = jdbc.queryForList(
                """
                SELECT oi.id, oi.product_id, oi.reviewed,
                       o.user_id, o.shop_id, o.status
                FROM order_items oi
                JOIN orders o ON o.id = oi.order_id
                WHERE oi.id = ?
                """,
                id
        );

        if (rows.isEmpty()) {
            throw BizException.notFound("订单商品不存在");
        }

        Map<String, Object> row = rows.get(0);

        if (((Number) row.get("user_id")).longValue() != userId) {
            throw BizException.forbidden("只能评价自己的订单");
        }

        if (!"COMPLETED".equals(String.valueOf(row.get("status")))) {
            throw BizException.conflict("订单完成后才能评价");
        }

        if (((Number) row.get("reviewed")).intValue() == 1) {
            throw BizException.conflict("该商品已经评价");
        }

        int changed = jdbc.update(
                """
                UPDATE order_items
                SET reviewed = 1
                WHERE id = ? AND reviewed = 0
                """,
                id
        );

        if (changed == 0) {
            throw BizException.conflict("该商品已经评价");
        }

        jdbc.update(
                """
                INSERT INTO reviews
                (order_item_id, user_id, product_id, shop_id,
                 rating, content, status)
                VALUES (?, ?, ?, ?, ?, ?, 'VISIBLE')
                """,
                id,
                userId,
                row.get("product_id"),
                row.get("shop_id"),
                body.rating(),
                body.content().trim()
        );

        return ApiResponse.ok();
    }

    private long userId(HttpServletRequest request) {
        Object value = request.getAttribute(
                AuthInterceptor.CURRENT_USER_ID
        );

        if (!(value instanceof Long userId)) {
            throw BizException.unauthorized("请先登录");
        }

        return userId;
    }

    public record ReviewRequest(
            Integer rating,
            String content
    ) {
    }
}