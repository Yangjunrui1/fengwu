/**
 * 启动时初始化 18 个演示账号（BCrypt 加密，已存在则跳过）
 */
package com.kaifeng.fengwu;

import org.springframework.boot.CommandLineRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class DemoDataInitializer implements CommandLineRunner {

    private final JdbcTemplate jdbcTemplate;
    private final PasswordEncoder passwordEncoder;

    public DemoDataInitializer(
            JdbcTemplate jdbcTemplate,
            PasswordEncoder passwordEncoder
    ) {
        this.jdbcTemplate = jdbcTemplate;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(String... args) {
        List<DemoUser> users = List.of(
                new DemoUser(
                        1,
                        "admin",
                        "admin123",
                        "平台管理员",
                        "ADMIN"
                ),
                new DemoUser(
                        2,
                        "merchant1",
                        "merchant123",
                        "汴绣山房",
                        "MERCHANT"
                ),
                new DemoUser(
                        3,
                        "merchant2",
                        "merchant123",
                        "年画铺掌柜",
                        "MERCHANT"
                ),
                new DemoUser(
                        4,
                        "merchant3",
                        "merchant123",
                        "食礼局掌柜",
                        "MERCHANT"
                ),
                new DemoUser(
                        5,
                        "user1",
                        "user123",
                        "宋小满",
                        "USER"
                ),
                new DemoUser(
                        6,
                        "user2",
                        "user123",
                        "林小满",
                        "USER"
                ),
                new DemoUser(
                        7,
                        "guanci",
                        "merchant123",
                        "官瓷坊主",
                        "MERCHANT"
                ),
                new DemoUser(
                        8,
                        "dianxin",
                        "merchant123",
                        "点心铺掌柜",
                        "MERCHANT"
                ),
                new DemoUser(9, "user3", "user123", "顾青禾", "USER"),
                new DemoUser(10, "user4", "user123", "周予安", "USER"),
                new DemoUser(11, "user5", "user123", "沈听澜", "USER"),
                new DemoUser(12, "user6", "user123", "陆时雨", "USER"),
                new DemoUser(13, "user7", "user123", "许南枝", "USER"),
                new DemoUser(14, "user8", "user123", "程未晚", "USER"),
                new DemoUser(15, "user9", "user123", "叶知秋", "USER"),
                new DemoUser(16, "user10", "user123", "唐小满", "USER"),
                new DemoUser(17, "user11", "user123", "孟照野", "USER"),
                new DemoUser(18, "user12", "user123", "白露生", "USER")
        );

        for (DemoUser user : users) {
            Integer count = jdbcTemplate.queryForObject(
                    """
                    SELECT COUNT(*)
                    FROM users
                    WHERE username = ?
                    """,
                    Integer.class,
                    user.username()
            );

            if (count != null && count > 0) {
                continue;
            }

            jdbcTemplate.update(
                    """
                    INSERT INTO users
                    (id, username, password_hash, nickname, phone,
                     role, status, avatar)
                    VALUES (?, ?, ?, ?, ?, ?, 'ACTIVE', ?)
                    """,
                    user.id(),
                    user.username(),
                    passwordEncoder.encode(user.password()),
                    user.nickname(),
                    "1380000" + String.format("%04d", user.id()),
                    user.role(),
                    "/assets/avatars/user-" + user.id() + ".svg"
            );
        }
    }

    private record DemoUser(
            long id,
            String username,
            String password,
            String nickname,
            String role
    ) {
    }
}
