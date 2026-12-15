package com.yb.common;

/**
 * 业务校验失败时抛出，由全局处理器统一转成 R.fail
 */
public class BizException extends RuntimeException {

    public BizException(String message) {
        super(message);
    }
}
