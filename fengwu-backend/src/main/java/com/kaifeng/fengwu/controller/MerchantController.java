/**
 * 商家接口：经营概览、店铺信息、商品增改与提交审核、发货、评价回复
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.*;
import com.kaifeng.fengwu.security.AuthInterceptor;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.sql.*;
import java.util.*;

@RestController
@RequestMapping("/api/merchant")
public class MerchantController {
    private final JdbcTemplate jdbc;
    public MerchantController(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    @GetMapping("/dashboard")
    public ApiResponse<Map<String,Object>> dashboard(HttpServletRequest r) {
        long shopId = shopId(r);
        Map<String,Object> data = new LinkedHashMap<>();
        data.put("orders", count("SELECT COUNT(*) FROM orders WHERE shop_id=?", shopId));
        data.put("sales", count("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE shop_id=? AND status IN('PENDING_SHIPMENT','PENDING_RECEIPT','COMPLETED')", shopId));
        data.put("pendingShipment", count("SELECT COUNT(*) FROM orders WHERE shop_id=? AND status='PENDING_SHIPMENT'", shopId));
        data.put("products", count("SELECT COUNT(*) FROM products WHERE shop_id=?", shopId));
        data.put("lowStock", count("SELECT COUNT(*) FROM products WHERE shop_id=? AND status='ON_SALE' AND stock<20", shopId));
        data.put("recentOrders", jdbc.queryForList("SELECT id,order_no AS orderNo,total_amount AS totalAmount,status,created_at AS createdAt FROM orders WHERE shop_id=? ORDER BY created_at DESC LIMIT 5", shopId));
        return ApiResponse.ok(data);
    }

    @GetMapping("/shop")
    public ApiResponse<Map<String,Object>> shop(HttpServletRequest r) {
        return ApiResponse.ok(jdbc.queryForMap("SELECT id,name,intro,cover,address,culture,status,rating FROM shops WHERE id=?", shopId(r)));
    }

    @GetMapping("/products")
    public ApiResponse<List<Map<String,Object>>> products(HttpServletRequest r) {
        return ApiResponse.ok(jdbc.queryForList("SELECT p.id,p.category_id AS categoryId,p.name,p.subtitle,p.price,p.stock,p.sales,p.cover,p.tags,p.origin,p.story,p.craft,p.shipping_note AS shippingNote,p.status,p.reject_reason AS rejectReason FROM products p WHERE shop_id=? ORDER BY updated_at DESC", shopId(r)));
    }

    @PostMapping("/products")
    public ApiResponse<Long> createProduct(@RequestBody ProductRequest b, HttpServletRequest r) {
        validateProduct(b);
        KeyHolder key = new GeneratedKeyHolder();
        jdbc.update(c -> {
            PreparedStatement ps = c.prepareStatement("INSERT INTO products(shop_id,category_id,name,subtitle,price,stock,cover,images,tags,origin,story,craft,shipping_note,status) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,'DRAFT')", Statement.RETURN_GENERATED_KEYS);
            bind(ps,b,shopId(r)); return ps;
        }, key);
        return ApiResponse.ok(key.getKey().longValue());
    }

    @PutMapping("/products/{id}")
    public ApiResponse<Void> updateProduct(@PathVariable long id, @RequestBody ProductRequest b, HttpServletRequest r) {
        validateProduct(b);
        int changed = jdbc.update("UPDATE products SET category_id=?,name=?,subtitle=?,price=?,stock=?,cover=?,images=?,tags=?,origin=?,story=?,craft=?,shipping_note=?,status=CASE WHEN status='ON_SALE' THEN 'DRAFT' ELSE status END,reject_reason=NULL,updated_at=NOW() WHERE id=? AND shop_id=?", b.categoryId(),b.name(),b.subtitle(),b.price(),b.stock(),b.cover(),b.images(),b.tags(),b.origin(),b.story(),b.craft(),b.shippingNote(),id,shopId(r));
        if (changed == 0) throw BizException.notFound("商品不存在");
        return ApiResponse.ok();
    }

    @PostMapping("/products/{id}/submit")
    public ApiResponse<Void> submit(@PathVariable long id, HttpServletRequest r) {
        int changed = jdbc.update("UPDATE products SET status='PENDING_REVIEW',reject_reason=NULL,updated_at=NOW() WHERE id=? AND shop_id=? AND status IN('DRAFT','REJECTED','OFFLINE')", id, shopId(r));
        if (changed == 0) throw BizException.conflict("商品当前不可提交审核");
        return ApiResponse.ok();
    }

    @GetMapping("/orders")
    public ApiResponse<List<Map<String,Object>>> orders(HttpServletRequest r) {
        List<Map<String,Object>> list = jdbc.queryForList("SELECT id,order_no AS orderNo,address_snapshot AS addressSnapshot,total_amount AS totalAmount,status,logistics_no AS logisticsNo,created_at AS createdAt FROM orders WHERE shop_id=? ORDER BY created_at DESC", shopId(r));
        for (Map<String,Object> o : list) o.put("items", jdbc.queryForList("SELECT product_name AS productName,product_cover AS productCover,price,quantity FROM order_items WHERE order_id=?", o.get("id")));
        return ApiResponse.ok(list);
    }

    @PostMapping("/orders/{id}/ship")
    public ApiResponse<Void> ship(@PathVariable long id, @RequestBody ShipRequest b, HttpServletRequest r) {
        if (b.logisticsNo()==null || b.logisticsNo().trim().length()<6) throw new BizException("请填写至少6位物流单号");
        int changed = jdbc.update("UPDATE orders SET status='PENDING_RECEIPT',ship_time=NOW(),logistics_no=? WHERE id=? AND shop_id=? AND status='PENDING_SHIPMENT'", b.logisticsNo().trim(),id,shopId(r));
        if (changed == 0) throw BizException.conflict("订单不可发货");
        return ApiResponse.ok();
    }

    @GetMapping("/reviews")
    public ApiResponse<List<Map<String,Object>>> reviews(HttpServletRequest r) {
        return ApiResponse.ok(jdbc.queryForList("SELECT r.id,r.rating,r.content,r.reply,r.created_at AS createdAt,u.nickname AS userName,p.name AS productName FROM reviews r JOIN users u ON u.id=r.user_id JOIN products p ON p.id=r.product_id WHERE r.shop_id=? ORDER BY r.created_at DESC", shopId(r)));
    }

    @PostMapping("/reviews/{id}/reply")
    public ApiResponse<Void> reply(@PathVariable long id, @RequestBody ReplyRequest b, HttpServletRequest r) {
        if (b.reply()==null || b.reply().trim().isBlank()) throw new BizException("回复不能为空");
        int changed = jdbc.update("UPDATE reviews SET reply=?,reply_at=NOW() WHERE id=? AND shop_id=?", b.reply().trim(),id,shopId(r));
        if (changed == 0) throw BizException.notFound("评价不存在");
        return ApiResponse.ok();
    }

    private long shopId(HttpServletRequest r) {
        Object v = r.getAttribute(AuthInterceptor.CURRENT_USER_ID);
        if (!(v instanceof Long uid)) throw BizException.unauthorized("请先登录");
        List<Long> ids = jdbc.query("SELECT id FROM shops WHERE owner_id=?", (rs,n)->rs.getLong(1), uid);
        if (ids.isEmpty()) throw BizException.forbidden("当前账号没有商家店铺");
        return ids.get(0);
    }

    private long count(String sql, long shopId) {
        Long n = jdbc.queryForObject(sql,Long.class,shopId); return n==null?0:n;
    }

    private void validateProduct(ProductRequest b) {
        if (b.name()==null || b.name().isBlank()) throw new BizException("商品名称不能为空");
        if (b.price()==null || b.price().compareTo(BigDecimal.ZERO)<=0) throw new BizException("价格不正确");
        if (b.stock()==null || b.stock()<0) throw new BizException("库存不正确");
        if (b.cover()==null || b.cover().isBlank()) throw new BizException("请填写商品封面");
    }

    private void bind(PreparedStatement p, ProductRequest b, long shopId) throws SQLException {
        p.setLong(1,shopId);p.setLong(2,b.categoryId());p.setString(3,b.name());p.setString(4,b.subtitle());p.setBigDecimal(5,b.price());p.setInt(6,b.stock());p.setString(7,b.cover());p.setString(8,b.images());p.setString(9,b.tags());p.setString(10,b.origin());p.setString(11,b.story());p.setString(12,b.craft());p.setString(13,b.shippingNote());
    }

    public record ProductRequest(Long categoryId,String name,String subtitle,BigDecimal price,Integer stock,String cover,String images,String tags,String origin,String story,String craft,String shippingNote){}
    public record ShipRequest(String logisticsNo){}
    public record ReplyRequest(String reply){}
}
