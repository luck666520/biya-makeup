package com.yb.listener;

import com.yb.core.Db;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * 应用启动/停止时的钩子
 * <p>
 * 启动：把数据库连接池建起来（Db.init 里读 db.properties 并预先开好几个连接）
 * 停止：把连接全关掉，别让 MySQL 那边挂着僵尸连接
 * <p>
 * 原来这一步由 Spring 的 HikariCP 自动完成，现在自己写一个监听器。
 */
@WebListener
public class DbInitListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        Db.init();
        System.out.println("[yb] 数据库连接池已初始化");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        Db.destroy();
        System.out.println("[yb] 数据库连接池已关闭");
    }
}
