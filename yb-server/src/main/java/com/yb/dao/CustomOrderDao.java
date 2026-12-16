package com.yb.dao;

import com.yb.entity.CustomOrder;

import java.util.ArrayList;
import java.util.List;

/**
 * 定制单表 DAO
 */
public class CustomOrderDao extends BaseDao {

    private static final String COLUMNS = "id, custom_no, user_id, avatar_id, avatar_snapshot, custom_type, scene,"
            + " style_desc, ref_img, budget, expect_date, order_date, time_slot, plan_content, plan_img,"
            + " quote_price, status, is_deleted, create_time, update_time";

    public CustomOrder findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM custom_order WHERE id = ? AND is_deleted = 0",
                CustomOrder.class, id);
    }

    public List<CustomOrder> listByUser(Long userId, Integer status) {
        StringBuilder sql = new StringBuilder(
                "SELECT " + COLUMNS + " FROM custom_order WHERE is_deleted = 0 AND user_id = ?");
        List<Object> params = new ArrayList<>();
        params.add(userId);
        if (status != null) {
            sql.append(" AND status = ?");
            params.add(status);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), CustomOrder.class, params.toArray());
    }

    public List<CustomOrder> listAll(Integer status) {
        StringBuilder sql = new StringBuilder("SELECT " + COLUMNS + " FROM custom_order WHERE is_deleted = 0");
        List<Object> params = new ArrayList<>();
        if (status != null) {
            sql.append(" AND status = ?");
            params.add(status);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), CustomOrder.class, params.toArray());
    }

    public long insert(CustomOrder o) {
        String sql = "INSERT INTO custom_order (custom_no, user_id, avatar_id, avatar_snapshot, custom_type, scene,"
                + " style_desc, ref_img, budget, expect_date, order_date, time_slot, plan_content, plan_img,"
                + " quote_price, status, is_deleted) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,0)";
        long id = insert(sql, o.getCustomNo(), o.getUserId(), o.getAvatarId(), o.getAvatarSnapshot(),
                o.getCustomType() == null ? 2 : o.getCustomType(), o.getScene(), o.getStyleDesc(), o.getRefImg(),
                o.getBudget(), o.getExpectDate(), o.getOrderDate(), o.getTimeSlot(), o.getPlanContent(),
                o.getPlanImg(), o.getQuotePrice(), o.getStatus() == null ? 0 : o.getStatus());
        o.setId(id);
        return id;
    }

    /** 只更新有值的字段 */
    public int update(CustomOrder o) {
        StringBuilder sql = new StringBuilder("UPDATE custom_order SET ");
        List<Object> params = new ArrayList<>();
        if (o.getAvatarId() != null) {
            sql.append("avatar_id = ?, ");
            params.add(o.getAvatarId());
        }
        if (o.getCustomType() != null) {
            sql.append("custom_type = ?, ");
            params.add(o.getCustomType());
        }
        if (o.getScene() != null) {
            sql.append("scene = ?, ");
            params.add(o.getScene());
        }
        if (o.getStyleDesc() != null) {
            sql.append("style_desc = ?, ");
            params.add(o.getStyleDesc());
        }
        if (o.getRefImg() != null) {
            sql.append("ref_img = ?, ");
            params.add(o.getRefImg());
        }
        if (o.getBudget() != null) {
            sql.append("budget = ?, ");
            params.add(o.getBudget());
        }
        if (o.getExpectDate() != null) {
            sql.append("expect_date = ?, ");
            params.add(o.getExpectDate());
        }
        if (o.getOrderDate() != null) {
            sql.append("order_date = ?, ");
            params.add(o.getOrderDate());
        }
        if (o.getTimeSlot() != null) {
            sql.append("time_slot = ?, ");
            params.add(o.getTimeSlot());
        }
        if (o.getPlanContent() != null) {
            sql.append("plan_content = ?, ");
            params.add(o.getPlanContent());
        }
        if (o.getPlanImg() != null) {
            sql.append("plan_img = ?, ");
            params.add(o.getPlanImg());
        }
        if (o.getQuotePrice() != null) {
            sql.append("quote_price = ?, ");
            params.add(o.getQuotePrice());
        }
        if (o.getStatus() != null) {
            sql.append("status = ?, ");
            params.add(o.getStatus());
        }
        if (params.isEmpty()) {
            return 0;
        }
        sql.setLength(sql.length() - 2);
        sql.append(" WHERE id = ? AND is_deleted = 0");
        params.add(o.getId());
        return update(sql.toString(), params.toArray());
    }
}
