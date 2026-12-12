/**
 * JWT 签发与解析（HS256，含用户 id 与角色，12 小时有效）
 */
package com.kaifeng.fengwu.security;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.Base64;

@Service
public class JwtService {

    private static final Base64.Encoder URL_ENCODER =
            Base64.getUrlEncoder().withoutPadding();

    private static final Base64.Decoder URL_DECODER =
            Base64.getUrlDecoder();

    private static final String HEADER =
            URL_ENCODER.encodeToString(
                    "{\"alg\":\"HS256\",\"typ\":\"JWT\"}"
                            .getBytes(StandardCharsets.UTF_8)
            );

    private final byte[] secret;
    private final long expireHours;

    public JwtService(
            @Value("${app.jwt.secret}") String secret,
            @Value("${app.jwt.expire-hours}") long expireHours
    ) {
        if (secret == null || secret.length() < 32) {
            throw new IllegalStateException(
                    "JWT 密钥长度不能少于32个字符"
            );
        }

        if (expireHours <= 0) {
            throw new IllegalStateException(
                    "JWT 有效期必须大于0"
            );
        }

        this.secret = secret.getBytes(StandardCharsets.UTF_8);
        this.expireHours = expireHours;
    }

    public String createToken(long userId) {
        long issuedAt = Instant.now().getEpochSecond();
        long expiresAt = Instant.now()
                .plusSeconds(expireHours * 3600)
                .getEpochSecond();

        String payloadJson = """
                {"sub":"%d","iat":%d,"exp":%d}
                """.formatted(userId, issuedAt, expiresAt).trim();

        String payload = URL_ENCODER.encodeToString(
                payloadJson.getBytes(StandardCharsets.UTF_8)
        );

        String unsignedToken = HEADER + "." + payload;

        return unsignedToken + "." + sign(unsignedToken);
    }

    public long verifyAndGetUserId(String token) {
        try {
            String[] parts = token.split("\\.", -1);

            if (parts.length != 3) {
                throw new JwtValidationException(
                        "登录凭证格式错误"
                );
            }

            String unsignedToken = parts[0] + "." + parts[1];

            if (!constantTimeEquals(
                    sign(unsignedToken),
                    parts[2]
            )) {
                throw new JwtValidationException(
                        "登录凭证签名无效"
                );
            }

            String payloadJson = new String(
                    URL_DECODER.decode(parts[1]),
                    StandardCharsets.UTF_8
            );

            long expiresAt = extractNumber(payloadJson, "exp");

            if (expiresAt < Instant.now().getEpochSecond()) {
                throw new JwtValidationException(
                        "登录已过期，请重新登录"
                );
            }

            return Long.parseLong(
                    extractString(payloadJson, "sub")
            );
        } catch (JwtValidationException exception) {
            throw exception;
        } catch (Exception exception) {
            throw new JwtValidationException(
                    "登录凭证无效"
            );
        }
    }

    private String sign(String value) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            SecretKeySpec key = new SecretKeySpec(
                    secret,
                    "HmacSHA256"
            );

            mac.init(key);

            return URL_ENCODER.encodeToString(
                    mac.doFinal(
                            value.getBytes(StandardCharsets.UTF_8)
                    )
            );
        } catch (Exception exception) {
            throw new IllegalStateException(
                    "无法生成 JWT 签名",
                    exception
            );
        }
    }

    private boolean constantTimeEquals(
            String left,
            String right
    ) {
        return MessageDigest.isEqual(
                left.getBytes(StandardCharsets.UTF_8),
                right.getBytes(StandardCharsets.UTF_8)
        );
    }

    private long extractNumber(String json, String key) {
        String marker = "\"" + key + "\":";
        int start = json.indexOf(marker);

        if (start < 0) {
            throw new JwtValidationException(
                    "登录凭证缺少必要字段"
            );
        }

        start += marker.length();
        int end = start;

        while (end < json.length()) {
            char current = json.charAt(end);

            if (
                    !Character.isDigit(current) &&
                            current != '-'
            ) {
                break;
            }

            end++;
        }

        if (end == start) {
            throw new JwtValidationException(
                    "登录凭证字段格式错误"
            );
        }

        return Long.parseLong(json.substring(start, end));
    }

    private String extractString(String json, String key) {
        String marker = "\"" + key + "\":\"";
        int start = json.indexOf(marker);

        if (start < 0) {
            throw new JwtValidationException(
                    "登录凭证缺少必要字段"
            );
        }

        start += marker.length();
        int end = json.indexOf('"', start);

        if (end < 0) {
            throw new JwtValidationException(
                    "登录凭证字段格式错误"
            );
        }

        return json.substring(start, end);
    }

    public static class JwtValidationException
            extends RuntimeException {

        private static final long serialVersionUID = 1L;

        public JwtValidationException(String message) {
            super(message);
        }
    }
}