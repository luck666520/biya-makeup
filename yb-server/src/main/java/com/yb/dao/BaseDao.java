package com.yb.dao;

import com.yb.core.Db;

import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC 通用操作
 * <p>
 * 所有 Dao 继承它，负责三件重复劳动：
 * 1. 拿连接、设参数、执行 SQL、关资源
 * 2. 把结果集按「列名 → 驼峰属性名」映射成实体
 * 3. 插入后取回自增主键
 * <p>
 * 没有 ORM，SQL 全部手写在各个 Dao 里。
 */
public abstract class BaseDao {

    /** 查列表 */
    protected <T> List<T> queryList(String sql, Class<T> type, Object... params) {
        Connection conn = Db.get();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                List<T> list = new ArrayList<>();
                while (rs.next()) {
                    list.add(mapRow(rs, type));
                }
                return list;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("查询失败：" + e.getMessage() + " | SQL: " + sql, e);
        } finally {
            Db.release(conn);
        }
    }

    /** 查单条，没有返回 null */
    protected <T> T queryOne(String sql, Class<T> type, Object... params) {
        List<T> list = queryList(sql, type, params);
        return list.isEmpty() ? null : list.get(0);
    }

    /** 查一个数字（count、sum 这类） */
    protected long queryLong(String sql, Object... params) {
        Connection conn = Db.get();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : 0L;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("查询失败：" + e.getMessage() + " | SQL: " + sql, e);
        } finally {
            Db.release(conn);
        }
    }

    /** 查一列字符串 */
    protected List<Long> queryLongList(String sql, Object... params) {
        Connection conn = Db.get();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                List<Long> list = new ArrayList<>();
                while (rs.next()) {
                    list.add(rs.getLong(1));
                }
                return list;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("查询失败：" + e.getMessage() + " | SQL: " + sql, e);
        } finally {
            Db.release(conn);
        }
    }

    /** 增删改，返回影响行数 */
    protected int update(String sql, Object... params) {
        Connection conn = Db.get();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, params);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new IllegalStateException("执行失败：" + e.getMessage() + " | SQL: " + sql, e);
        } finally {
            Db.release(conn);
        }
    }

    /** 插入并返回自增主键 */
    protected long insert(String sql, Object... params) {
        Connection conn = Db.get();
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bind(ps, params);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                return keys.next() ? keys.getLong(1) : 0L;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("插入失败：" + e.getMessage() + " | SQL: " + sql, e);
        } finally {
            Db.release(conn);
        }
    }

    private void bind(PreparedStatement ps, Object... params) throws SQLException {
        if (params == null) {
            return;
        }
        for (int i = 0; i < params.length; i++) {
            Object p = params[i];
            int idx = i + 1;
            if (p == null) {
                ps.setObject(idx, null);
            } else if (p instanceof LocalDateTime t) {
                ps.setTimestamp(idx, Timestamp.valueOf(t));
            } else if (p instanceof LocalDate d) {
                ps.setDate(idx, Date.valueOf(d));
            } else if (p instanceof Enum<?> e) {
                ps.setString(idx, e.name());
            } else {
                ps.setObject(idx, p);
            }
        }
    }

    /** 结果集一行 → 实体：列名转驼峰后反射赋值 */
    private <T> T mapRow(ResultSet rs, Class<T> type) throws SQLException {
        try {
            T obj = type.getDeclaredConstructor().newInstance();
            ResultSetMetaData meta = rs.getMetaData();
            int count = meta.getColumnCount();
            for (int i = 1; i <= count; i++) {
                String column = meta.getColumnLabel(i);
                String prop = toCamel(column);
                Field f = findField(type, prop);
                if (f == null) {
                    continue;
                }
                Object value = readValue(rs, i, f.getType());
                if (value == null && rs.wasNull()) {
                    continue;
                }
                f.setAccessible(true);
                f.set(obj, value);
            }
            return obj;
        } catch (ReflectiveOperationException e) {
            throw new IllegalStateException("结果集映射 " + type.getSimpleName() + " 失败：" + e.getMessage(), e);
        }
    }

    private Object readValue(ResultSet rs, int i, Class<?> target) throws SQLException {
        if (target == String.class) {
            return rs.getString(i);
        }
        if (target == Long.class || target == long.class) {
            long v = rs.getLong(i);
            return rs.wasNull() ? null : v;
        }
        if (target == Integer.class || target == int.class) {
            int v = rs.getInt(i);
            return rs.wasNull() ? null : v;
        }
        if (target == BigDecimal.class) {
            return rs.getBigDecimal(i);
        }
        if (target == LocalDateTime.class) {
            Timestamp ts = rs.getTimestamp(i);
            return ts == null ? null : ts.toLocalDateTime();
        }
        if (target == LocalDate.class) {
            Date d = rs.getDate(i);
            return d == null ? null : d.toLocalDate();
        }
        if (target == Boolean.class || target == boolean.class) {
            return rs.getBoolean(i);
        }
        return rs.getObject(i);
    }

    private Field findField(Class<?> type, String name) {
        for (Class<?> c = type; c != null && c != Object.class; c = c.getSuperclass()) {
            for (Field f : c.getDeclaredFields()) {
                if (!Modifier.isStatic(f.getModifiers()) && f.getName().equals(name)) {
                    return f;
                }
            }
        }
        return null;
    }

    private String toCamel(String column) {
        StringBuilder sb = new StringBuilder();
        boolean upper = false;
        for (char ch : column.toCharArray()) {
            if (ch == '_') {
                upper = true;
                continue;
            }
            sb.append(upper ? Character.toUpperCase(ch) : ch);
            upper = false;
        }
        return sb.toString();
    }
}
