/**
 * 公共查询接口：分类、轮播、概览、商品列表与详情、店铺、商品评价
 */
package com.kaifeng.fengwu.controller;

import com.kaifeng.fengwu.common.ApiResponse;
import com.kaifeng.fengwu.common.BizException;
import com.kaifeng.fengwu.common.PageResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@RestController
@RequestMapping("/api/public")
public class CatalogController {

    private final JdbcTemplate jdbcTemplate;

    public CatalogController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/categories")
    public ApiResponse<List<Map<String, Object>>> categories() {
        return ApiResponse.ok(jdbcTemplate.queryForList(
                """
                SELECT id, name, icon, description,
                       sort_order AS sortOrder
                FROM categories
                WHERE enabled = 1
                ORDER BY sort_order, id
                """
        ));
    }

    @GetMapping("/banners")
    public ApiResponse<List<Map<String, Object>>> banners() {
        return ApiResponse.ok(jdbcTemplate.queryForList(
                """
                SELECT id, title, subtitle, image, link,
                       sort_order AS sortOrder
                FROM banners
                WHERE enabled = 1
                ORDER BY sort_order, id
                """
        ));
    }

    @GetMapping("/overview")
    public ApiResponse<Map<String, Object>> overview() {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("products", count(
                "SELECT COUNT(*) FROM products WHERE status = 'ON_SALE'"
        ));
        data.put("shops", count(
                "SELECT COUNT(*) FROM shops WHERE status = 'OPEN'"
        ));
        data.put("reviews", count(
                "SELECT COUNT(*) FROM reviews WHERE status = 'VISIBLE'"
        ));
        data.put("categories", count(
                "SELECT COUNT(*) FROM categories WHERE enabled = 1"
        ));
        return ApiResponse.ok(data);
    }

    @GetMapping("/products")
    public ApiResponse<PageResult<Map<String, Object>>> products(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(defaultValue = "recommended") String sort
    ) {
        page = Math.max(page, 1);
        size = Math.min(Math.max(size, 1), 48);

        List<Object> args = new ArrayList<>();
        StringBuilder where = new StringBuilder(
                " WHERE p.status = 'ON_SALE' "
        );

        if (keyword != null && !keyword.isBlank()) {
            where.append(
                    " AND (p.name LIKE ? OR p.subtitle LIKE ? " +
                            "OR p.tags LIKE ? OR p.origin LIKE ?) "
            );
            String like = "%" + keyword.trim() + "%";
            args.add(like);
            args.add(like);
            args.add(like);
            args.add(like);
        }

        if (categoryId != null) {
            where.append(" AND p.category_id = ? ");
            args.add(categoryId);
        }

        Long total = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM products p " + where,
                Long.class,
                args.toArray()
        );

        String orderBy = switch (sort.toLowerCase(Locale.ROOT)) {
            case "sales" -> "p.sales DESC";
            case "newest" -> "p.created_at DESC";
            case "price-asc" -> "p.price ASC";
            case "price-desc" -> "p.price DESC";
            default -> "p.sales DESC, p.id DESC";
        };

        args.add(size);
        args.add((page - 1) * size);

        String sql = """
                SELECT p.id, p.shop_id AS shopId,
                       p.category_id AS categoryId,
                       p.name, p.subtitle, p.price, p.stock,
                       p.sales, p.cover, p.tags, p.origin,
                       s.name AS shopName,
                       c.name AS categoryName,
                       COALESCE((
                           SELECT ROUND(AVG(r.rating), 1)
                           FROM reviews r
                           WHERE r.product_id = p.id
                             AND r.status = 'VISIBLE'
                       ), 5.0) AS rating,
                       (
                           SELECT COUNT(*)
                           FROM reviews r
                           WHERE r.product_id = p.id
                             AND r.status = 'VISIBLE'
                       ) AS reviewCount
                FROM products p
                JOIN shops s ON s.id = p.shop_id
                JOIN categories c ON c.id = p.category_id
                """ + where +
                " ORDER BY " + orderBy +
                " LIMIT ? OFFSET ?";

        List<Map<String, Object>> records = jdbcTemplate.query(
                sql,
                productMapper(false),
                args.toArray()
        );

        return ApiResponse.ok(new PageResult<>(
                records,
                total == null ? 0 : total,
                page,
                size
        ));
    }

    @GetMapping("/products/{id}")
    public ApiResponse<Map<String, Object>> product(
            @PathVariable long id
    ) {
        List<Map<String, Object>> rows = jdbcTemplate.query(
                """
                SELECT p.id, p.shop_id AS shopId,
                       p.category_id AS categoryId,
                       p.name, p.subtitle, p.price, p.stock,
                       p.sales, p.cover, p.images, p.tags,
                       p.origin, p.story, p.craft,
                       p.shipping_note AS shippingNote,
                       s.name AS shopName,
                       s.intro AS shopIntro,
                       s.culture AS shopCulture,
                       c.name AS categoryName,
                       COALESCE((
                           SELECT ROUND(AVG(r.rating), 1)
                           FROM reviews r
                           WHERE r.product_id = p.id
                             AND r.status = 'VISIBLE'
                       ), 5.0) AS rating,
                       (
                           SELECT COUNT(*)
                           FROM reviews r
                           WHERE r.product_id = p.id
                             AND r.status = 'VISIBLE'
                       ) AS reviewCount
                FROM products p
                JOIN shops s ON s.id = p.shop_id
                JOIN categories c ON c.id = p.category_id
                WHERE p.id = ? AND p.status = 'ON_SALE'
                """,
                productMapper(true),
                id
        );

        if (rows.isEmpty()) {
            throw BizException.notFound("商品不存在或已下架");
        }

        Map<String, Object> data = new LinkedHashMap<>(rows.get(0));
        data.put("reviews", queryReviews(id));

        return ApiResponse.ok(data);
    }

    @GetMapping("/products/{id}/reviews")
    public ApiResponse<List<Map<String, Object>>> reviews(
            @PathVariable long id
    ) {
        return ApiResponse.ok(queryReviews(id));
    }

    @GetMapping("/shops/{id}")
    public ApiResponse<Map<String, Object>> shop(
            @PathVariable long id
    ) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                """
                SELECT id, name, intro, cover,
                       contact_phone AS contactPhone,
                       address, culture, status, rating,
                       created_at AS createdAt
                FROM shops
                WHERE id = ?
                """,
                id
        );

        if (rows.isEmpty()) {
            throw BizException.notFound("店铺不存在");
        }

        Map<String, Object> data = new LinkedHashMap<>(rows.get(0));

        data.put("products", jdbcTemplate.query(
                """
                SELECT p.id, p.shop_id AS shopId,
                       p.category_id AS categoryId,
                       p.name, p.subtitle, p.price,
                       p.stock, p.sales, p.cover, p.tags,
                       p.origin, s.name AS shopName,
                       c.name AS categoryName,
                       5.0 AS rating, 0 AS reviewCount
                FROM products p
                JOIN shops s ON s.id = p.shop_id
                JOIN categories c ON c.id = p.category_id
                WHERE p.shop_id = ? AND p.status = 'ON_SALE'
                ORDER BY p.sales DESC
                """,
                productMapper(false),
                id
        ));

        return ApiResponse.ok(data);
    }

    private List<Map<String, Object>> queryReviews(long productId) {
        return jdbcTemplate.query(
                """
                SELECT r.id, r.rating, r.content, r.reply,
                       r.reply_at AS replyAt,
                       r.created_at AS createdAt,
                       u.nickname AS userName,
                       u.avatar
                FROM reviews r
                JOIN users u ON u.id = r.user_id
                WHERE r.product_id = ?
                  AND r.status = 'VISIBLE'
                ORDER BY r.created_at DESC
                """,
                (rs, rowNum) -> {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("id", rs.getLong("id"));
                    row.put("rating", rs.getInt("rating"));
                    row.put("content", rs.getString("content"));
                    row.put("reply", rs.getString("reply"));
                    row.put("replyAt", rs.getTimestamp("replyAt"));
                    row.put("createdAt", rs.getTimestamp("createdAt"));
                    row.put("userName", rs.getString("userName"));
                    row.put("avatar", rs.getString("avatar"));
                    return row;
                },
                productId
        );
    }

    private RowMapper<Map<String, Object>> productMapper(
            boolean detail
    ) {
        return (rs, rowNum) -> {
            Map<String, Object> row = new LinkedHashMap<>();

            row.put("id", rs.getLong("id"));
            row.put("shopId", rs.getLong("shopId"));
            row.put("categoryId", rs.getLong("categoryId"));
            row.put("name", rs.getString("name"));
            row.put("subtitle", rs.getString("subtitle"));
            row.put("price", rs.getBigDecimal("price"));
            row.put("stock", rs.getInt("stock"));
            row.put("sales", rs.getInt("sales"));
            row.put("cover", rs.getString("cover"));
            row.put("tags", rs.getString("tags"));
            row.put("origin", rs.getString("origin"));
            row.put("shopName", rs.getString("shopName"));
            row.put("categoryName", rs.getString("categoryName"));
            row.put("rating", rs.getBigDecimal("rating"));
            row.put("reviewCount", rs.getLong("reviewCount"));

            if (detail) {
                String images = rs.getString("images");
                row.put(
                        "images",
                        images == null || images.isBlank()
                                ? List.of()
                                : List.of(images.split(","))
                );
                row.put("story", rs.getString("story"));
                row.put("craft", rs.getString("craft"));
                row.put("shippingNote", rs.getString("shippingNote"));
                row.put("shopIntro", rs.getString("shopIntro"));
                row.put("shopCulture", rs.getString("shopCulture"));
            }

            return row;
        };
    }

    private long count(String sql) {
        Long value = jdbcTemplate.queryForObject(sql, Long.class);
        return value == null ? 0 : value;
    }
}