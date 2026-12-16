package com.yb.dao;

import com.yb.entity.WishFeedback;

import java.util.ArrayList;
import java.util.List;

/**
 * 心愿反馈表 DAO
 */
public class WishFeedbackDao extends BaseDao {

    private static final String COLUMNS =
            "id, user_id, type, title, content, img_url, status, reply, is_deleted, create_time, update_time";

    public WishFeedback findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM wish_feedback WHERE id = ? AND is_deleted = 0",
                WishFeedback.class, id);
    }

    public List<WishFeedback> listByUser(Long userId) {
        return queryList("SELECT " + COLUMNS + " FROM wish_feedback WHERE user_id = ? AND is_deleted = 0"
                + " ORDER BY create_time DESC, id DESC", WishFeedback.class, userId);
    }

    /** 心愿墙，type 为空查全部 */
    public List<WishFeedback> listWall(Integer type) {
        return listBy(null, type, null);
    }

    /** 店员列表，可按回应状态筛 */
    public List<WishFeedback> listAll(Integer status) {
        return listBy(status, null, null);
    }

    private List<WishFeedback> listBy(Integer status, Integer type, Long userId) {
        StringBuilder sql = new StringBuilder("SELECT " + COLUMNS + " FROM wish_feedback WHERE is_deleted = 0");
        List<Object> params = new ArrayList<>();
        if (status != null) {
            sql.append(" AND status = ?");
            params.add(status);
        }
        if (type != null) {
            sql.append(" AND type = ?");
            params.add(type);
        }
        if (userId != null) {
            sql.append(" AND user_id = ?");
            params.add(userId);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), WishFeedback.class, params.toArray());
    }

    public long insert(WishFeedback w) {
        String sql = "INSERT INTO wish_feedback (user_id, type, title, content, img_url, status, is_deleted)"
                + " VALUES (?,?,?,?,?,?,0)";
        long id = insert(sql, w.getUserId(), w.getType() == null ? 1 : w.getType(), w.getTitle(), w.getContent(),
                w.getImgUrl(), w.getStatus() == null ? 0 : w.getStatus());
        w.setId(id);
        return id;
    }

    /** 店员回应 */
    public int reply(Long id, String reply) {
        return update("UPDATE wish_feedback SET reply = ?, status = 1 WHERE id = ? AND is_deleted = 0", reply, id);
    }

    public int logicDelete(Long id) {
        return update("UPDATE wish_feedback SET is_deleted = 1 WHERE id = ? AND is_deleted = 0", id);
    }
}
