/**
 * 管理接口：看板、商家审核、商品审核、用户启停、评价隐藏、分类管理
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.*;
import com.kaifeng.fengwu.security.AuthInterceptor;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.sql.*;
import java.util.*;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    private final JdbcTemplate jdbc;
    public AdminController(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    @GetMapping("/dashboard")
    public ApiResponse<Map<String,Object>> dashboard(HttpServletRequest r) {
        admin(r);
        Map<String,Object> d = new LinkedHashMap<>();
        d.put("users", count("SELECT COUNT(*) FROM users WHERE role IN('USER','MERCHANT')"));
        d.put("merchants", count("SELECT COUNT(*) FROM shops"));
        d.put("products", count("SELECT COUNT(*) FROM products WHERE status='ON_SALE'"));
        d.put("orders", count("SELECT COUNT(*) FROM orders"));
        d.put("pendingApplies", count("SELECT COUNT(*) FROM merchant_applies WHERE status='PENDING'"));
        d.put("pendingProducts", count("SELECT COUNT(*) FROM products WHERE status='PENDING_REVIEW'"));
        d.put("turnover", count("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE status IN('PENDING_SHIPMENT','PENDING_RECEIPT','COMPLETED')"));
        return ApiResponse.ok(d);
    }

    @GetMapping("/merchant-applies")
    public ApiResponse<List<Map<String,Object>>> applies(HttpServletRequest r) {
        admin(r);
        return ApiResponse.ok(jdbc.queryForList("SELECT a.id,a.user_id AS userId,u.username,a.shop_name AS shopName,a.contact_name AS contactName,a.phone,a.address,a.business_scope AS businessScope,a.intro,a.status,a.reject_reason AS rejectReason,a.created_at AS createdAt FROM merchant_applies a JOIN users u ON u.id=a.user_id ORDER BY a.created_at DESC"));
    }

    @PostMapping("/merchant-applies/{id}/approve")
    @Transactional
    public ApiResponse<Void> approveApply(@PathVariable long id,HttpServletRequest r){
        admin(r);
        Map<String,Object> a=jdbc.queryForMap("SELECT * FROM merchant_applies WHERE id=?",id);
        int changed=jdbc.update("UPDATE merchant_applies SET status='APPROVED',reviewed_at=NOW() WHERE id=? AND status='PENDING'",id);
        if(changed==0)throw BizException.conflict("申请已处理");
        jdbc.update("UPDATE users SET role='MERCHANT' WHERE id=?",a.get("user_id"));
        jdbc.update("INSERT INTO shops(owner_id,name,intro,cover,contact_phone,address,culture,status) VALUES(?,?,?,?,?,?,?,'OPEN') ON DUPLICATE KEY UPDATE name=VALUES(name),intro=VALUES(intro)",a.get("user_id"),a.get("shop_name"),a.get("intro"),"/assets/shops/shop-new.svg",a.get("phone"),a.get("address"),a.get("business_scope"));
        return ApiResponse.ok();
    }

    @PostMapping("/merchant-applies/{id}/reject")
    public ApiResponse<Void> rejectApply(@PathVariable long id,@RequestBody ReasonRequest b,HttpServletRequest r){
        admin(r);
        if(b.reason()==null||b.reason().trim().length()<3)throw new BizException("请填写驳回原因");
        int changed=jdbc.update("UPDATE merchant_applies SET status='REJECTED',reject_reason=?,reviewed_at=NOW() WHERE id=? AND status='PENDING'",b.reason().trim(),id);
        if(changed==0)throw BizException.conflict("申请已处理");
        return ApiResponse.ok();
    }

    @GetMapping("/products")
    public ApiResponse<List<Map<String,Object>>> products(HttpServletRequest r){
        admin(r);
        return ApiResponse.ok(jdbc.queryForList("SELECT p.id,p.name,p.price,p.stock,p.cover,p.status,p.reject_reason AS rejectReason,s.name AS shopName,c.name AS categoryName,p.created_at AS createdAt FROM products p JOIN shops s ON s.id=p.shop_id JOIN categories c ON c.id=p.category_id ORDER BY p.created_at DESC"));
    }

    @PostMapping("/products/{id}/approve")
    public ApiResponse<Void> approveProduct(@PathVariable long id,HttpServletRequest r){
        admin(r);
        int n=jdbc.update("UPDATE products SET status='ON_SALE',reject_reason=NULL,updated_at=NOW() WHERE id=? AND status='PENDING_REVIEW'",id);
        if(n==0)throw BizException.conflict("商品不在待审核状态");
        return ApiResponse.ok();
    }

    @PostMapping("/products/{id}/reject")
    public ApiResponse<Void> rejectProduct(@PathVariable long id,@RequestBody ReasonRequest b,HttpServletRequest r){
        admin(r);
        if(b.reason()==null||b.reason().trim().length()<3)throw new BizException("请填写驳回原因");
        int n=jdbc.update("UPDATE products SET status='REJECTED',reject_reason=?,updated_at=NOW() WHERE id=? AND status='PENDING_REVIEW'",b.reason().trim(),id);
        if(n==0)throw BizException.conflict("商品不在待审核状态");
        return ApiResponse.ok();
    }

    @GetMapping("/users")
    public ApiResponse<List<Map<String,Object>>> users(HttpServletRequest r){
        admin(r);
        return ApiResponse.ok(jdbc.queryForList("SELECT id,username,nickname,phone,role,status,created_at AS createdAt FROM users ORDER BY created_at DESC"));
    }

    @PutMapping("/users/{id}/status")
    public ApiResponse<Void> userStatus(@PathVariable long id,@RequestBody StatusRequest b,HttpServletRequest r){
        admin(r);
        if(id==userId(r))throw new BizException("不能禁用当前管理员");
        jdbc.update("UPDATE users SET status=? WHERE id=?", "ACTIVE".equals(b.status())?"ACTIVE":"DISABLED",id);
        return ApiResponse.ok();
    }

    @GetMapping("/reviews")
    public ApiResponse<List<Map<String,Object>>> reviews(HttpServletRequest r){
        admin(r);
        return ApiResponse.ok(jdbc.queryForList("SELECT r.id,r.rating,r.content,r.status,r.created_at AS createdAt,u.nickname AS userName,p.name AS productName,s.name AS shopName FROM reviews r JOIN users u ON u.id=r.user_id JOIN products p ON p.id=r.product_id JOIN shops s ON s.id=r.shop_id ORDER BY r.created_at DESC"));
    }

    @PutMapping("/reviews/{id}/status")
    public ApiResponse<Void> reviewStatus(@PathVariable long id,@RequestBody StatusRequest b,HttpServletRequest r){
        admin(r);
        jdbc.update("UPDATE reviews SET status=? WHERE id=?","VISIBLE".equals(b.status())?"VISIBLE":"HIDDEN",id);
        return ApiResponse.ok();
    }

    @GetMapping("/categories")
    public ApiResponse<List<Map<String,Object>>> categories(HttpServletRequest r){
        admin(r);
        return ApiResponse.ok(jdbc.queryForList("SELECT id,name,icon,description,sort_order AS sortOrder,enabled FROM categories ORDER BY sort_order,id"));
    }

    @PostMapping("/categories")
    public ApiResponse<Long> createCategory(@RequestBody CategoryRequest b,HttpServletRequest r){
        admin(r);
        if(b.name()==null||b.name().isBlank())throw new BizException("分类名称不能为空");
        KeyHolder key=new GeneratedKeyHolder();
        jdbc.update(c->{PreparedStatement p=c.prepareStatement("INSERT INTO categories(name,icon,description,sort_order,enabled) VALUES(?,?,?,?,?)",Statement.RETURN_GENERATED_KEYS);p.setString(1,b.name().trim());p.setString(2,b.icon()==null||b.icon().isBlank()?"物":b.icon());p.setString(3,b.description());p.setInt(4,b.sortOrder()==null?99:b.sortOrder());p.setInt(5,Boolean.FALSE.equals(b.enabled())?0:1);return p;},key);
        return ApiResponse.ok(key.getKey().longValue());
    }

    private void admin(HttpServletRequest r){if(!"ADMIN".equals(jdbc.queryForObject("SELECT role FROM users WHERE id=?",String.class,userId(r))))throw BizException.forbidden("需要管理员权限");}
    private long userId(HttpServletRequest r){Object v=r.getAttribute(AuthInterceptor.CURRENT_USER_ID);if(!(v instanceof Long id))throw BizException.unauthorized("请先登录");return id;}
    private long count(String sql){Long n=jdbc.queryForObject(sql,Long.class);return n==null?0:n;}
    public record ReasonRequest(String reason){}
    public record StatusRequest(String status){}
    public record CategoryRequest(String name,String icon,String description,Integer sortOrder,Boolean enabled){}
}
