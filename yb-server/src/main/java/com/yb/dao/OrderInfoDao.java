package com.yb.dao;

import com.yb.entity.OrderInfo;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * 订单主表 DAO
 */
public class OrderInfoDao extends BaseDao {

    private static final String COLUMNS = "id, order_no, user_id, avatar_id, avatar_snapshot, makeup_id, artist_id,"
            + " order_date, time_slot, amount, status, remark, reject_reason, is_deleted, create_time, update_time";

    public OrderInfo findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM order_info WHERE id = ? AND is_deleted = 0",
                OrderInfo.class, id);
    }

    /** 我的订单，status 为空表示全部 */
    public List<OrderInfo> listByUser(Long userId, Integer status) {
        StringBuilder sql = new StringBuilder(
                "SELECT " + COLUMNS + " FROM order_info WHERE is_deleted = 0 AND user_id = ?");
        List<Object> params = new ArrayList<>();
        params.add(userId);
        if (status != null) {
            sql.append(" AND status = ?");
            params.add(status);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), OrderInfo.class, params.toArray());
    }

    /** 店里看全部订单 */
    public List<OrderInfo> listAll(Integer status) {
        StringBuilder sql = new StringBuilder("SELECT " + COLUMNS + " FROM order_info WHERE is_deleted = 0");
        List<Object> params = new ArrayList<>();
        if (status != null) {
            sql.append(" AND status = ?");
            params.add(status);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), OrderInfo.class, params.toArray());
    }

    public long insert(OrderInfo o) {
        String sql = "INSERT INTO order_info (order_no, user_id, avatar_id, avatar_snapshot, makeup_id, artist_id,"
                + " order_date, time_slot, amount, status, remark, is_deleted)"
                + " VALUES (?,?,?,?,?,?,?,?,?,?,?,0)";
        long id = insert(sql, o.getOrderNo(), o.getUserId(), o.getAvatarId(), o.getAvatarSnapshot(),
                o.getMakeupId(), o.getArtistId(), o.getOrderDate(), o.getTimeSlot(), o.getAmount(),
                o.getStatus() == null ? 0 : o.getStatus(), o.getRemark());
        o.setId(id);
        return id;
    }

    /** 只改状态，驳回时顺带写理由 */
    public int updateStatus(Long id, Integer status, String rejectReason) {
        if (rejectReason == null) {
            return update("UPDATE order_info SET status = ? WHERE id = ? AND is_deleted = 0", status, id);
        }
        return update("UPDATE order_info SET status = ?, reject_reason = ? WHERE id = ? AND is_deleted = 0",
                status, rejectReason, id);
    }

    /** 某一天还占着档期的订单（待审核、已确认、已改期） */
    public List<OrderInfo> listActiveByDate(LocalDate date) {
        return queryList("SELECT " + COLUMNS + " FROM order_info WHERE is_deleted = 0 AND order_date = ?"
                + " AND status IN (0,1,2) ORDER BY id", OrderInfo.class, date);
    }

    /** 某件衣服在同日同时段被几张还没结束的单占着 */
    public long countClothesConflict(Long clothesId, LocalDate date, String slot) {
        String sql = "SELECT COUNT(1) FROM order_clothes oc"
                + " JOIN order_info o ON o.id = oc.order_id"
                + " WHERE oc.is_deleted = 0 AND o.is_deleted = 0 AND oc.clothes_id = ?"
                + " AND o.order_date = ? AND o.time_slot = ? AND o.status IN (0,1,2)";
        return queryLong(sql, clothesId, date, slot);
    }
}
