/**
 * 订单动作接口：支付、取消、确认收货、商家发货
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
@RequestMapping("/api/user/orders")
public class OrderActionController {
    private final JdbcTemplate jdbc;

    public OrderActionController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @PostMapping("/{id}/pay")
    @Transactional
    public ApiResponse<Void> pay(@PathVariable long id,
                                 HttpServletRequest request) {
        long userId = userId(request);
        Map<String, Object> order = requireOrder(id, userId);
        int changed = jdbc.update(
                "UPDATE orders SET status='PENDING_SHIPMENT',pay_time=NOW() WHERE id=? AND user_id=? AND status='PENDING_PAYMENT'",
                id, userId);
        if (changed == 0) throw BizException.conflict("订单当前不可支付");
        jdbc.update("INSERT INTO payment_records(order_id,trade_no,amount,status) VALUES(?,?,?,'SUCCESS')",
                id, "MOCK" + System.currentTimeMillis(), order.get("total_amount"));
        return ApiResponse.ok();
    }

    @PostMapping("/{id}/cancel")
    @Transactional
    public ApiResponse<Void> cancel(@PathVariable long id,
                                    HttpServletRequest request) {
        long userId = userId(request);
        requireOrder(id, userId);
        int changed = jdbc.update(
                "UPDATE orders SET status='CANCELLED',cancel_time=NOW() WHERE id=? AND user_id=? AND status IN('PENDING_PAYMENT','PENDING_SHIPMENT')",
                id, userId);
        if (changed == 0) throw BizException.conflict("订单当前不可取消");
        List<Map<String, Object>> items = jdbc.queryForList(
                "SELECT product_id,quantity FROM order_items WHERE order_id=?", id);
        for (Map<String, Object> item : items) {
            jdbc.update("UPDATE products SET stock=stock+?,sales=GREATEST(sales-?,0) WHERE id=?",
                    item.get("quantity"), item.get("quantity"), item.get("product_id"));
        }
        jdbc.update("UPDATE payment_records SET status='REFUNDED' WHERE order_id=?", id);
        return ApiResponse.ok();
    }

    @PostMapping("/{id}/confirm")
    public ApiResponse<Void> confirm(@PathVariable long id,
                                     HttpServletRequest request) {
        int changed = jdbc.update(
                "UPDATE orders SET status='COMPLETED',finish_time=NOW() WHERE id=? AND user_id=? AND status='PENDING_RECEIPT'",
                id, userId(request));
        if (changed == 0) throw BizException.conflict("订单不在待收货状态");
        return ApiResponse.ok();
    }

    private Map<String, Object> requireOrder(long id, long userId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT * FROM orders WHERE id=? AND user_id=?", id, userId);
        if (rows.isEmpty()) throw BizException.notFound("订单不存在");
        return rows.get(0);
    }

    private long userId(HttpServletRequest request) {
        Object value = request.getAttribute(AuthInterceptor.CURRENT_USER_ID);
        if (!(value instanceof Long id)) throw BizException.unauthorized("请先登录");
        return id;
    }
}