/**
 * 订单查询接口：我的订单列表与详情（按状态筛选）
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.ApiResponse;
import com.kaifeng.fengwu.common.BizException;
import com.kaifeng.fengwu.security.AuthInterceptor;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/user/orders")
public class OrderQueryController {

    private final JdbcTemplate jdbc;

    public OrderQueryController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping
    public ApiResponse<List<Map<String, Object>>> list(
            @RequestParam(required = false) String status,
            HttpServletRequest request
    ) {
        long userId = userId(request);
        String sql = """
                SELECT o.id, o.order_no AS orderNo,
                       o.shop_id AS shopId, s.name AS shopName,
                       o.address_snapshot AS addressSnapshot,
                       o.total_amount AS totalAmount, o.status,
                       o.pay_time AS payTime, o.ship_time AS shipTime,
                       o.finish_time AS finishTime,
                       o.cancel_time AS cancelTime,
                       o.logistics_no AS logisticsNo,
                       o.created_at AS createdAt
                FROM orders o
                JOIN shops s ON s.id = o.shop_id
                WHERE o.user_id = ?
                """;

        List<Object> args = new ArrayList<>();
        args.add(userId);

        if (status != null && !status.isBlank()) {
            sql += " AND o.status = ?";
            args.add(status);
        }

        sql += " ORDER BY o.created_at DESC";

        List<Map<String, Object>> orders = jdbc.query(
                sql,
                (rs, rowNum) -> {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("id", rs.getLong("id"));
                    row.put("orderNo", rs.getString("orderNo"));
                    row.put("shopId", rs.getLong("shopId"));
                    row.put("shopName", rs.getString("shopName"));
                    row.put("addressSnapshot", rs.getString("addressSnapshot"));
                    row.put("totalAmount", rs.getBigDecimal("totalAmount"));
                    row.put("status", rs.getString("status"));
                    row.put("payTime", rs.getTimestamp("payTime"));
                    row.put("shipTime", rs.getTimestamp("shipTime"));
                    row.put("finishTime", rs.getTimestamp("finishTime"));
                    row.put("cancelTime", rs.getTimestamp("cancelTime"));
                    row.put("logisticsNo", rs.getString("logisticsNo"));
                    row.put("createdAt", rs.getTimestamp("createdAt"));
                    return row;
                },
                args.toArray()
        );

        for (Map<String, Object> order : orders) {
            order.put("items", items(
                    ((Number) order.get("id")).longValue()
            ));
        }

        return ApiResponse.ok(orders);
    }

    @GetMapping("/{id}")
    public ApiResponse<Map<String, Object>> detail(
            @PathVariable long id,
            HttpServletRequest request
    ) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                """
                SELECT o.id, o.order_no AS orderNo,
                       o.shop_id AS shopId, s.name AS shopName,
                       o.address_snapshot AS addressSnapshot,
                       o.total_amount AS totalAmount, o.status,
                       o.pay_time AS payTime, o.ship_time AS shipTime,
                       o.finish_time AS finishTime,
                       o.cancel_time AS cancelTime,
                       o.logistics_no AS logisticsNo,
                       o.created_at AS createdAt
                FROM orders o
                JOIN shops s ON s.id = o.shop_id
                WHERE o.id = ? AND o.user_id = ?
                """,
                id,
                userId(request)
        );

        if (rows.isEmpty()) {
            throw BizException.notFound("订单不存在");
        }

        Map<String, Object> data = new LinkedHashMap<>(rows.get(0));
        data.put("items", items(id));
        return ApiResponse.ok(data);
    }

    private List<Map<String, Object>> items(long orderId) {
        return jdbc.queryForList(
                """
                SELECT id, product_id AS productId,
                       product_name AS productName,
                       product_cover AS productCover,
                       price, quantity, reviewed
                FROM order_items
                WHERE order_id = ?
                ORDER BY id
                """,
                orderId
        );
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
}
