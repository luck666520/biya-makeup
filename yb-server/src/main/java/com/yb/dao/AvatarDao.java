package com.yb.dao;

import com.yb.entity.Avatar;

import java.util.ArrayList;
import java.util.List;

/**
 * 角色档案表 DAO
 */
public class AvatarDao extends BaseDao {

    private static final String COLUMNS = "id, user_id, avatar_name, avatar_img, style_tag, remark, measure_type,"
            + " height, head_cir, neck_cir, shoulder, bust, waist, hip, upper_arm, arm_length, back_length,"
            + " ext_json, is_deleted, create_time, update_time";

    public List<Avatar> listByUser(Long userId) {
        return queryList("SELECT " + COLUMNS + " FROM avatar WHERE user_id = ? AND is_deleted = 0"
                + " ORDER BY create_time DESC, id DESC", Avatar.class, userId);
    }

    public Avatar findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM avatar WHERE id = ? AND is_deleted = 0", Avatar.class, id);
    }

    public long insert(Avatar a) {
        String sql = "INSERT INTO avatar (user_id, avatar_name, avatar_img, style_tag, remark, measure_type,"
                + " height, head_cir, neck_cir, shoulder, bust, waist, hip, upper_arm, arm_length, back_length,"
                + " ext_json, is_deleted) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,0)";
        long id = insert(sql, a.getUserId(), a.getAvatarName(), a.getAvatarImg(), a.getStyleTag(), a.getRemark(),
                a.getMeasureType() == null ? 1 : a.getMeasureType(), a.getHeight(), a.getHeadCir(), a.getNeckCir(),
                a.getShoulder(), a.getBust(), a.getWaist(), a.getHip(), a.getUpperArm(), a.getArmLength(),
                a.getBackLength(), a.getExtJson());
        a.setId(id);
        return id;
    }

    /** 只更新有值的字段 */
    public int update(Avatar a) {
        StringBuilder sql = new StringBuilder("UPDATE avatar SET ");
        List<Object> params = new ArrayList<>();
        if (a.getUserId() != null) {
            sql.append("user_id = ?, ");
            params.add(a.getUserId());
        }
        if (a.getAvatarName() != null) {
            sql.append("avatar_name = ?, ");
            params.add(a.getAvatarName());
        }
        if (a.getAvatarImg() != null) {
            sql.append("avatar_img = ?, ");
            params.add(a.getAvatarImg());
        }
        if (a.getStyleTag() != null) {
            sql.append("style_tag = ?, ");
            params.add(a.getStyleTag());
        }
        if (a.getRemark() != null) {
            sql.append("remark = ?, ");
            params.add(a.getRemark());
        }
        if (a.getMeasureType() != null) {
            sql.append("measure_type = ?, ");
            params.add(a.getMeasureType());
        }
        if (a.getHeight() != null) {
            sql.append("height = ?, ");
            params.add(a.getHeight());
        }
        if (a.getHeadCir() != null) {
            sql.append("head_cir = ?, ");
            params.add(a.getHeadCir());
        }
        if (a.getNeckCir() != null) {
            sql.append("neck_cir = ?, ");
            params.add(a.getNeckCir());
        }
        if (a.getShoulder() != null) {
            sql.append("shoulder = ?, ");
            params.add(a.getShoulder());
        }
        if (a.getBust() != null) {
            sql.append("bust = ?, ");
            params.add(a.getBust());
        }
        if (a.getWaist() != null) {
            sql.append("waist = ?, ");
            params.add(a.getWaist());
        }
        if (a.getHip() != null) {
            sql.append("hip = ?, ");
            params.add(a.getHip());
        }
        if (a.getUpperArm() != null) {
            sql.append("upper_arm = ?, ");
            params.add(a.getUpperArm());
        }
        if (a.getArmLength() != null) {
            sql.append("arm_length = ?, ");
            params.add(a.getArmLength());
        }
        if (a.getBackLength() != null) {
            sql.append("back_length = ?, ");
            params.add(a.getBackLength());
        }
        if (a.getExtJson() != null) {
            sql.append("ext_json = ?, ");
            params.add(a.getExtJson());
        }
        if (params.isEmpty()) {
            return 0;
        }
        sql.setLength(sql.length() - 2);
        sql.append(" WHERE id = ? AND is_deleted = 0");
        params.add(a.getId());
        return update(sql.toString(), params.toArray());
    }

    public int logicDelete(Long id) {
        return update("UPDATE avatar SET is_deleted = 1 WHERE id = ? AND is_deleted = 0", id);
    }

    public long countSameName(Long userId, String name, Long excludeId) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(1) FROM avatar WHERE is_deleted = 0 AND user_id = ? AND avatar_name = ?");
        List<Object> params = new ArrayList<>();
        params.add(userId);
        params.add(name);
        if (excludeId != null) {
            sql.append(" AND id <> ?");
            params.add(excludeId);
        }
        return queryLong(sql.toString(), params.toArray());
    }

    /** 未完成的普通订单里绑了这份档案的数量 */
    public long countUnfinishedOrders(Long avatarId) {
        return queryLong("SELECT COUNT(1) FROM order_info WHERE avatar_id = ? AND is_deleted = 0"
                + " AND status IN (0,1,2)", avatarId);
    }

    /** 未完成的定制订单里绑了这份档案的数量 */
    public long countUnfinishedCustoms(Long avatarId) {
        return queryLong("SELECT COUNT(1) FROM custom_order WHERE avatar_id = ? AND is_deleted = 0"
                + " AND status IN (0,1,2,3)", avatarId);
    }
}
