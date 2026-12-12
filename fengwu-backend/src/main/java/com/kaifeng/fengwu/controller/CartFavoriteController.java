/**
 * 购物车与收藏接口：加购、改数量、删除、收藏列表
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.ApiResponse;
import com.kaifeng.fengwu.common.BizException;
import com.kaifeng.fengwu.security.AuthInterceptor;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/user")
public class CartFavoriteController {

    private final JdbcTemplate jdbcTemplate;

    public CartFavoriteController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/favorites")
    public ApiResponse<List<Map<String, Object>>> favorites(
            HttpServletRequest request
    ) {
        return ApiResponse.ok(jdbcTemplate.queryForList(
                """
                SELECT p.id, p.name, p.subtitle, p.price, p.cover,
                       p.stock, p.sales, s.name AS shopName,
                       c.name AS categoryName
                FROM favorites f
                JOIN products p ON p.id = f.product_id
                JOIN shops s ON s.id = p.shop_id
                JOIN categories c ON c.id = p.category_id
                WHERE f.user_id = ?
                  AND p.status = 'ON_SALE'
                ORDER BY f.created_at DESC
                """,
                userId(request)
        ));
    }

    @PostMapping("/favorites/{productId}")
    public ApiResponse<Void> addFavorite(
            @PathVariable long productId,
            HttpServletRequest request
    ) {
        Long userId = userId(request);
        ensureProductOnSale(productId);

        jdbcTemplate.update(
                """
                INSERT IGNORE INTO favorites (user_id, product_id)
                VALUES (?, ?)
                """,
                userId,
                productId
        );

        return ApiResponse.ok();
    }

    @DeleteMapping("/favorites/{productId}")
    public ApiResponse<Void> removeFavorite(
            @PathVariable long productId,
            HttpServletRequest request
    ) {
        jdbcTemplate.update(
                """
                DELETE FROM favorites
                WHERE user_id = ? AND product_id = ?
                """,
                userId(request),
                productId
        );

        return ApiResponse.ok();
    }

    @GetMapping("/favorites/{productId}")
    public ApiResponse<Boolean> isFavorite(
            @PathVariable long productId,
            HttpServletRequest request
    ) {
        Integer count = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*) FROM favorites
                WHERE user_id = ? AND product_id = ?
                """,
                Integer.class,
                userId(request),
                productId
        );

        return ApiResponse.ok(count != null && count > 0);
    }

    @GetMapping("/cart")
    public ApiResponse<List<Map<String, Object>>> cart(
            HttpServletRequest request
    ) {
        return ApiResponse.ok(jdbcTemplate.queryForList(
                """
                SELECT ci.id, ci.product_id AS productId,
                       ci.quantity, ci.selected,
                       p.name, p.subtitle, p.price, p.stock,
                       p.cover, p.status, s.name AS shopName
                FROM cart_items ci
                JOIN products p ON p.id = ci.product_id
                JOIN shops s ON s.id = p.shop_id
                WHERE ci.user_id = ?
                ORDER BY ci.created_at DESC
                """,
                userId(request)
        ));
    }

    @PostMapping("/cart")
    @Transactional
    public ApiResponse<Void> addToCart(
            @RequestBody CartAddRequest body,
            HttpServletRequest request
    ) {
        if (body.productId() == null) {
            throw new BizException("请选择商品");
        }

        int quantity = body.quantity() == null
                ? 1
                : body.quantity();

        if (quantity < 1 || quantity > 99) {
            throw new BizException("购买数量需为1到99");
        }

        Map<String, Object> product = ensureProductOnSale(
                body.productId()
        );

        int stock = ((Number) product.get("stock")).intValue();

        if (quantity > stock) {
            throw new BizException("库存不足");
        }

        jdbcTemplate.update(
                """
                INSERT INTO cart_items
                (user_id, product_id, quantity, selected)
                VALUES (?, ?, ?, 1)
                ON DUPLICATE KEY UPDATE
                    quantity = LEAST(quantity + ?, ?),
                    selected = 1
                """,
                userId(request),
                body.productId(),
                quantity,
                quantity,
                stock
        );

        return ApiResponse.ok();
    }

    @PutMapping("/cart/{id}")
    public ApiResponse<Void> updateCart(
            @PathVariable long id,
            @RequestBody CartUpdateRequest body,
            HttpServletRequest request
    ) {
        Map<String, Object> item = jdbcTemplate.queryForMap(
                """
                SELECT ci.quantity, ci.selected, p.stock
                FROM cart_items ci
                JOIN products p ON p.id = ci.product_id
                WHERE ci.id = ? AND ci.user_id = ?
                """,
                id,
                userId(request)
        );

        int quantity = body.quantity() == null
                ? ((Number) item.get("quantity")).intValue()
                : body.quantity();

        int stock = ((Number) item.get("stock")).intValue();

        if (quantity < 1 || quantity > Math.min(stock, 99)) {
            throw new BizException("购买数量不合法或库存不足");
        }

        boolean selected = body.selected() == null
                ? ((Number) item.get("selected")).intValue() == 1
                : body.selected();

        jdbcTemplate.update(
                """
                UPDATE cart_items
                SET quantity = ?, selected = ?
                WHERE id = ? AND user_id = ?
                """,
                quantity,
                selected ? 1 : 0,
                id,
                userId(request)
        );

        return ApiResponse.ok();
    }

    @DeleteMapping("/cart/{id}")
    public ApiResponse<Void> deleteCart(
            @PathVariable long id,
            HttpServletRequest request
    ) {
        int changed = jdbcTemplate.update(
                """
                DELETE FROM cart_items
                WHERE id = ? AND user_id = ?
                """,
                id,
                userId(request)
        );

        if (changed == 0) {
            throw BizException.notFound("购物篮商品不存在");
        }

        return ApiResponse.ok();
    }

    private Map<String, Object> ensureProductOnSale(long productId) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                """
                SELECT id, stock
                FROM products
                WHERE id = ? AND status = 'ON_SALE'
                """,
                productId
        );

        if (rows.isEmpty()) {
            throw BizException.notFound("商品不存在或已下架");
        }

        return rows.get(0);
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

    public record CartAddRequest(
            Long productId,
            Integer quantity
    ) {
    }

    public record CartUpdateRequest(
            Integer quantity,
            Boolean selected
    ) {
    }
}
