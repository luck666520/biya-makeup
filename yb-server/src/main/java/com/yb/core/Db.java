package com.yb.core;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * 数据库连接与事务
 * <p>
 * 自己写的极简连接池，不依赖任何连接池组件：
 * 启动时按 db.poolSize 预建连接放进空闲队列，取连接从队列拿，用完放回。
 * <p>
 * 事务：调用 begin() 后，当前线程的后续 connection() 都返回同一条连接；
 * commit()/rollback() 结束后再放回池里。Service 里跨表写操作按这个模板包一层。
 */
public final class Db {

    private static final int MAX_SIZE = Config.getInt("db.poolSize", 10);
    private static final int WAIT_SECONDS = 10;

    private static final BlockingQueue<Connection> IDLE = new ArrayBlockingQueue<>(MAX_SIZE);
    private static final AtomicInteger TOTAL = new AtomicInteger(0);
    private static final ThreadLocal<Connection> TX = new ThreadLocal<>();

    private Db() {
    }

    /** 容器启动时调一次：加载驱动、预热连接 */
    public static synchronized void init() {
        if (TOTAL.get() > 0) {
            return;
        }
        String url = Config.get("db.url");
        String user = Config.get("db.username");
        String password = Config.get("db.password");
        if (url == null || url.isBlank()) {
            throw new IllegalStateException("db.properties 里没有配置 db.url");
        }
        try {
            Class.forName(Config.get("db.driver", "com.mysql.cj.jdbc.Driver"));
            for (int i = 0; i < MAX_SIZE; i++) {
                IDLE.offer(open(url, user, password));
                TOTAL.incrementAndGet();
            }
        } catch (Exception e) {
            throw new IllegalStateException("数据库连接池初始化失败：" + e.getMessage(), e);
        }
        System.out.println("[Db] 连接池就绪，连接数 " + MAX_SIZE + "，库 " + url);
    }

    /** 关闭所有空闲连接，容器停止时调 */
    public static synchronized void destroy() {
        Connection c;
        while ((c = IDLE.poll()) != null) {
            closeQuietly(c);
            TOTAL.decrementAndGet();
        }
    }

    /**
     * 取连接：事务进行中返回事务连接（不要手动 close），否则从池里取（用完必须 close，会归还）
     */
    public static Connection get() {
        Connection tx = TX.get();
        if (tx != null) {
            return tx;
        }
        String url = Config.get("db.url");
        String user = Config.get("db.username");
        String password = Config.get("db.password");
        try {
            Connection c = IDLE.poll(WAIT_SECONDS, TimeUnit.SECONDS);
            if (c == null) {
                // 池空了，临时开一条应急连接，用完直接关掉
                return open(url, user, password);
            }
            if (c.isClosed()) {
                return open(url, user, password);
            }
            return c;
        } catch (Exception e) {
            throw new IllegalStateException("取数据库连接失败：" + e.getMessage(), e);
        }
    }

    /** 归还连接（事务中的连接不归还） */
    public static void release(Connection c) {
        if (c == null || TX.get() == c) {
            return;
        }
        try {
            if (!c.isClosed()) {
                if (!c.getAutoCommit()) {
                    c.rollback();
                    c.setAutoCommit(true);
                }
                if (!IDLE.offer(c)) {
                    closeQuietly(c);
                    TOTAL.decrementAndGet();
                }
            }
        } catch (SQLException e) {
            closeQuietly(c);
            TOTAL.decrementAndGet();
        }
    }

    // ---------- 事务 ----------

    /** 开启事务，同一线程后续 connection() 用同一条连接 */
    public static void begin() {
        if (TX.get() != null) {
            return;
        }
        Connection c = get();
        try {
            c.setAutoCommit(false);
            TX.set(c);
        } catch (SQLException e) {
            throw new IllegalStateException("开启事务失败：" + e.getMessage(), e);
        }
    }

    public static void commit() {
        Connection c = TX.get();
        if (c == null) {
            return;
        }
        try {
            c.commit();
        } catch (SQLException e) {
            throw new IllegalStateException("提交事务失败：" + e.getMessage(), e);
        } finally {
            end();
        }
    }

    public static void rollback() {
        Connection c = TX.get();
        if (c == null) {
            return;
        }
        try {
            c.rollback();
        } catch (SQLException ignored) {
            // 回滚失败也没别的办法，交给上层记日志
        } finally {
            end();
        }
    }

    private static void end() {
        Connection c = TX.get();
        TX.remove();
        if (c != null) {
            try {
                c.setAutoCommit(true);
            } catch (SQLException ignored) {
            }
            release(c);
        }
    }

    public static boolean inTransaction() {
        return TX.get() != null;
    }

    private static Connection open(String url, String user, String password) throws SQLException {
        return DriverManager.getConnection(url, user, password);
    }

    private static void closeQuietly(Connection c) {
        try {
            c.close();
        } catch (SQLException ignored) {
        }
    }
}
