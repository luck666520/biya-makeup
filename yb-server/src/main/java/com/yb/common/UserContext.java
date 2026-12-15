package com.yb.common;

/**
 * 当前请求的登录用户，由拦截器写入、请求结束时清掉
 */
public final class UserContext {

    private static final ThreadLocal<Long> USER_ID = new ThreadLocal<>();
    private static final ThreadLocal<Integer> ROLE = new ThreadLocal<>();

    private UserContext() {
    }

    public static void set(long userId, int role) {
        USER_ID.set(userId);
        ROLE.set(role);
    }

    public static Long userId() {
        return USER_ID.get();
    }

    public static Integer role() {
        return ROLE.get();
    }

    /** 业务里取当前用户，没登录直接拒绝 */
    public static Long requireUserId() {
        Long id = USER_ID.get();
        if (id == null) {
            throw new BizException("请先登录");
        }
        return id;
    }

    /** 店长和化妆师才能做的操作 */
    public static void requireStaff() {
        Integer r = ROLE.get();
        if (r == null) {
            throw new BizException("请先登录");
        }
        if (r != 2 && r != 3) {
            throw new BizException("这个操作只有店员能做");
        }
    }

    public static void clear() {
        USER_ID.remove();
        ROLE.remove();
    }
}
