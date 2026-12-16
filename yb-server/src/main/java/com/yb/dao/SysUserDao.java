package com.yb.dao;

import com.yb.entity.SysUser;

/**
 * 用户表 DAO
 */
public class SysUserDao extends BaseDao {

    private static final String COLUMNS =
            "id, openid, username, password, phone, role, avatar_url, is_deleted, create_time, update_time";

    public SysUser findByUsername(String username) {
        return queryOne("SELECT " + COLUMNS + " FROM sys_user WHERE username = ? AND is_deleted = 0",
                SysUser.class, username);
    }

    public SysUser findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM sys_user WHERE id = ? AND is_deleted = 0",
                SysUser.class, id);
    }

    public long insert(SysUser u) {
        String sql = "INSERT INTO sys_user (username, password, phone, role, avatar_url, is_deleted)"
                + " VALUES (?,?,?,?,?,0)";
        long id = insert(sql, u.getUsername(), u.getPassword(), u.getPhone(),
                u.getRole() == null ? 1 : u.getRole(), u.getAvatarUrl());
        u.setId(id);
        return id;
    }

    public int update(SysUser u) {
        return update("UPDATE sys_user SET phone = ?, role = ?, avatar_url = ? WHERE id = ? AND is_deleted = 0",
                u.getPhone(), u.getRole(), u.getAvatarUrl(), u.getId());
    }

    public long countByUsername(String username) {
        return queryLong("SELECT COUNT(1) FROM sys_user WHERE username = ? AND is_deleted = 0", username);
    }

    public long countByPhone(String phone) {
        return queryLong("SELECT COUNT(1) FROM sys_user WHERE phone = ? AND is_deleted = 0", phone);
    }
}
