/**
 * 业务异常（带错误码与提示语），用于库存不足、未授权等场景
 */
package com.kaifeng.fengwu.common;

import org.springframework.http.HttpStatus;

public class BizException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    private final int code;

    public BizException(String message) {
        this(HttpStatus.BAD_REQUEST.value(), message);
    }

    public BizException(int code, String message) {
        super(message);
        this.code = code;
    }

    public int getCode() {
        return code;
    }

    public static BizException notFound(String message) {
        return new BizException(404, message);
    }

    public static BizException forbidden(String message) {
        return new BizException(403, message);
    }

    public static BizException unauthorized(String message) {
        return new BizException(401, message);
    }

    public static BizException conflict(String message) {
        return new BizException(409, message);
    }
}
