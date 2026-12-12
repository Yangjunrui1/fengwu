/**
 * 分页结果 {records, total, page, size}
 */
package com.kaifeng.fengwu.common;

import java.util.List;

public record PageResult<T>(
        List<T> records,
        long total,
        int page,
        int size
) {
}