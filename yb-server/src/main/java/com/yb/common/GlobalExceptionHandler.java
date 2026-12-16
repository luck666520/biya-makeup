package com.yb.common;

import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.util.Objects;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(BizException.class)
    public R<Void> handleBiz(BizException e) {
        return R.fail(e.getMessage());
    }

    /** 必填项 / 格式校验没通过，直接把第一条中文提示返回去 */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public R<Void> handleValid(MethodArgumentNotValidException e) {
        String msg = e.getBindingResult().getFieldErrors().stream()
                .map(FieldError::getDefaultMessage)
                .filter(Objects::nonNull)
                .findFirst()
                .orElse("填写的字段不符合要求");
        return R.fail(400, msg);
    }

    /** 请求体不是合法 JSON，或者字段类型对不上 */
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public R<Void> handleUnreadable(HttpMessageNotReadableException e) {
        return R.fail(400, "请求内容格式不对，请检查提交的字段");
    }

    /** 少了必传的查询参数 */
    @ExceptionHandler(MissingServletRequestParameterException.class)
    public R<Void> handleMissingParam(MissingServletRequestParameterException e) {
        return R.fail(400, "缺少必要参数：" + e.getParameterName());
    }

    /**
     * 路径参数类型对不上，比如 /api/order/abc 里的 abc 应该是数字。
     * 这类是调用方路径写错，不该报"系统开小差"。
     */
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public R<Void> handleTypeMismatch(MethodArgumentTypeMismatchException e) {
        return R.fail(400, "路径参数格式不对：" + e.getName() + " 应该是数字");
    }

    @ExceptionHandler(Exception.class)
    public R<Void> handleOther(Exception e) {
        e.printStackTrace();
        String detail = e.getMessage();
        return R.fail(detail == null || detail.isBlank()
                ? "系统开小差了，稍后再试（详细报错看后端控制台）"
                : "系统开小差了：" + detail);
    }
}
