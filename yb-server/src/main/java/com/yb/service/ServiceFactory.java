package com.yb.service;

import com.yb.service.impl.AvatarServiceImpl;
import com.yb.service.impl.ClothesServiceImpl;
import com.yb.service.impl.CustomServiceImpl;
import com.yb.service.impl.MakeupServiceImpl;
import com.yb.service.impl.OrderServiceImpl;
import com.yb.service.impl.SysUserServiceImpl;
import com.yb.service.impl.WishServiceImpl;

/**
 * 服务工厂
 * <p>
 * 原来 Spring 用 @Service + @Autowired 帮你把对象装配好，
 * 现在没有容器了，就自己在一个地方把单例 new 出来，谁要用谁来这里取。
 * 这些 Service 都是无状态的（数据都在数据库里），所以单例是安全的。
 */
public final class ServiceFactory {

    private static final SysUserService SYS_USER = new SysUserServiceImpl();
    private static final ClothesService CLOTHES = new ClothesServiceImpl();
    private static final MakeupService MAKEUP = new MakeupServiceImpl();
    private static final AvatarService AVATAR = new AvatarServiceImpl();
    private static final OrderService ORDER = new OrderServiceImpl();
    private static final CustomService CUSTOM = new CustomServiceImpl();
    private static final WishService WISH = new WishServiceImpl();

    private ServiceFactory() {
    }

    public static SysUserService sysUser() {
        return SYS_USER;
    }

    public static ClothesService clothes() {
        return CLOTHES;
    }

    public static MakeupService makeup() {
        return MAKEUP;
    }

    public static AvatarService avatar() {
        return AVATAR;
    }

    public static OrderService order() {
        return ORDER;
    }

    public static CustomService custom() {
        return CUSTOM;
    }

    public static WishService wish() {
        return WISH;
    }
}
