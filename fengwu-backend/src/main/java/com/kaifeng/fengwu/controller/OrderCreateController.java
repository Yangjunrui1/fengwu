/**
 * 下单接口：校验地址与库存、按店铺拆单、事务内扣库存并清购物车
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

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

@RestController
@RequestMapping("/api/user/orders")
public class OrderCreateController {

    private final JdbcTemplate jdbc;
    public OrderCreateController(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    @PostMapping
    @Transactional
    public ApiResponse<List<Map<String,Object>>> create(
            @RequestBody CreateRequest req, HttpServletRequest request) {
        Long userId = userId(request);
        if (req.items() == null || req.items().isEmpty())
            throw new BizException("请选择商品");
        Map<String,Object> address = jdbc.queryForMap(
                "SELECT * FROM addresses WHERE id=? AND user_id=?",
                req.addressId(), userId);
        String snapshot = address.get("receiver")+" / "+address.get("phone")
                +" / "+address.get("region")+address.get("detail");
        Map<Long,List<Map<String,Object>>> groups = new LinkedHashMap<>();
        for (Item item : req.items()) {
            if (item.quantity() < 1 || item.quantity() > 99)
                throw new BizException("购买数量不正确");
            Map<String,Object> p = jdbc.queryForMap(
                    "SELECT * FROM products WHERE id=? AND status='ON_SALE'",
                    item.productId());
            int stock = ((Number)p.get("stock")).intValue();
            if (stock < item.quantity())
                throw new BizException(p.get("name")+" 库存不足");
            long shopId = ((Number)p.get("shop_id")).longValue();
            groups.computeIfAbsent(shopId, k -> new ArrayList<>())
                    .add(Map.of("product",p,"quantity",item.quantity()));
        }
        List<Map<String,Object>> result = new ArrayList<>();
        for (var entry : groups.entrySet()) {
            BigDecimal total = BigDecimal.ZERO;
            for (Map<String,Object> line : entry.getValue()) {
                Map<String,Object> p = (Map<String,Object>)line.get("product");
                int qty = (Integer)line.get("quantity");
                total = total.add(((BigDecimal)p.get("price"))
                        .multiply(BigDecimal.valueOf(qty)));
            }
            String orderNo = "FW" + LocalDateTime.now()
                    .format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"))
                    + ThreadLocalRandom.current().nextInt(1000,9999);
            KeyHolder key = new GeneratedKeyHolder();
            BigDecimal amount = total;
            jdbc.update(c -> {
                PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO orders(order_no,user_id,shop_id,address_snapshot,total_amount,status) VALUES(?,?,?,?,?,'PENDING_PAYMENT')",
                        Statement.RETURN_GENERATED_KEYS);
                ps.setString(1,orderNo); ps.setLong(2,userId);
                ps.setLong(3,entry.getKey()); ps.setString(4,snapshot);
                ps.setBigDecimal(5,amount); return ps;
            }, key);
            long orderId = key.getKey().longValue();
            for (Map<String,Object> line : entry.getValue()) {
                Map<String,Object> p = (Map<String,Object>)line.get("product");
                int qty = (Integer)line.get("quantity");
                int changed = jdbc.update(
                        "UPDATE products SET stock=stock-?,sales=sales+? WHERE id=? AND stock>=? AND status='ON_SALE'",
                        qty,qty,p.get("id"),qty);
                if (changed == 0) throw BizException.conflict("库存已变化，请重试");
                jdbc.update("INSERT INTO order_items(order_id,product_id,product_name,product_cover,price,quantity) VALUES(?,?,?,?,?,?)",
                        orderId,p.get("id"),p.get("name"),p.get("cover"),p.get("price"),qty);
                jdbc.update("DELETE FROM cart_items WHERE user_id=? AND product_id=?",
                        userId,p.get("id"));
            }
            result.add(Map.of("id",orderId,"orderNo",orderNo,
                    "totalAmount",amount,"status","PENDING_PAYMENT"));
        }
        return ApiResponse.ok(result);
    }

    private Long userId(HttpServletRequest r) {
        Object v = r.getAttribute(AuthInterceptor.CURRENT_USER_ID);
        if (!(v instanceof Long id)) throw BizException.unauthorized("请先登录");
        return id;
    }

    public record CreateRequest(long addressId, List<Item> items) {}
    public record Item(Long productId, int quantity) {}
}