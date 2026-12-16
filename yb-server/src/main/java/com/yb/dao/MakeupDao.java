package com.yb.dao;

import com.yb.entity.Makeup;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * 妆面套餐表 DAO
 */
public class MakeupDao extends BaseDao {

    private static final String COLUMNS = "id, category_id, makeup_name, cover_img, img_list, style_tag, duration,"
            + " price, description, is_online, is_deleted, create_time, update_time";

    public List<Makeup> list(Long categoryId) {
        StringBuilder sql = new StringBuilder("SELECT " + COLUMNS + " FROM makeup WHERE is_deleted = 0");
        List<Object> params = new ArrayList<>();
        if (categoryId != null) {
            sql.append(" AND category_id = ?");
            params.add(categoryId);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), Makeup.class, params.toArray());
    }

    public List<Makeup> listOnline(Long categoryId) {
        StringBuilder sql = new StringBuilder(
                "SELECT " + COLUMNS + " FROM makeup WHERE is_deleted = 0 AND is_online = 1");
        List<Object> params = new ArrayList<>();
        if (categoryId != null) {
            sql.append(" AND category_id = ?");
            params.add(categoryId);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), Makeup.class, params.toArray());
    }

    public Makeup findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM makeup WHERE id = ? AND is_deleted = 0", Makeup.class, id);
    }

    public List<Makeup> listByIds(List<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return new ArrayList<>();
        }
        String marks = String.join(",", Collections.nCopies(ids.size(), "?"));
        return queryList("SELECT " + COLUMNS + " FROM makeup WHERE is_deleted = 0 AND id IN (" + marks + ")"
                + " ORDER BY id", Makeup.class, ids.toArray());
    }

    public long insert(Makeup m) {
        String sql = "INSERT INTO makeup (category_id, makeup_name, cover_img, img_list, style_tag, duration,"
                + " price, description, is_online, is_deleted) VALUES (?,?,?,?,?,?,?,?,?,0)";
        long id = insert(sql, m.getCategoryId(), m.getMakeupName(), m.getCoverImg(), m.getImgList(),
                m.getStyleTag(), m.getDuration(), m.getPrice() == null ? java.math.BigDecimal.ZERO : m.getPrice(),
                m.getDescription(), m.getIsOnline() == null ? 0 : m.getIsOnline());
        m.setId(id);
        return id;
    }

    public int update(Makeup m) {
        StringBuilder sql = new StringBuilder("UPDATE makeup SET ");
        List<Object> params = new ArrayList<>();
        if (m.getCategoryId() != null) {
            sql.append("category_id = ?, ");
            params.add(m.getCategoryId());
        }
        if (m.getMakeupName() != null) {
            sql.append("makeup_name = ?, ");
            params.add(m.getMakeupName());
        }
        if (m.getCoverImg() != null) {
            sql.append("cover_img = ?, ");
            params.add(m.getCoverImg());
        }
        if (m.getImgList() != null) {
            sql.append("img_list = ?, ");
            params.add(m.getImgList());
        }
        if (m.getStyleTag() != null) {
            sql.append("style_tag = ?, ");
            params.add(m.getStyleTag());
        }
        if (m.getDuration() != null) {
            sql.append("duration = ?, ");
            params.add(m.getDuration());
        }
        if (m.getPrice() != null) {
            sql.append("price = ?, ");
            params.add(m.getPrice());
        }
        if (m.getDescription() != null) {
            sql.append("description = ?, ");
            params.add(m.getDescription());
        }
        if (m.getIsOnline() != null) {
            sql.append("is_online = ?, ");
            params.add(m.getIsOnline());
        }
        if (params.isEmpty()) {
            return 0;
        }
        sql.setLength(sql.length() - 2);
        sql.append(" WHERE id = ? AND is_deleted = 0");
        params.add(m.getId());
        return update(sql.toString(), params.toArray());
    }

    public int logicDelete(Long id) {
        return update("UPDATE makeup SET is_deleted = 1 WHERE id = ? AND is_deleted = 0", id);
    }

    /** 这个套餐上还没走完的订单数 */
    public long countUnfinishedOrders(Long makeupId) {
        String sql = "SELECT ("
                + "  SELECT COUNT(1) FROM order_info"
                + "  WHERE makeup_id = ? AND is_deleted = 0 AND status IN (0,1,2)"
                + ") + ("
                + "  SELECT COUNT(1) FROM custom_order"
                + "  WHERE makeup_id = ? AND is_deleted = 0 AND status IN (0,1,2,3)"
                + ")";
        return queryLong(sql, makeupId, makeupId);
    }

    public long countByCategory(Long categoryId) {
        return queryLong("SELECT COUNT(1) FROM makeup WHERE category_id = ? AND is_deleted = 0", categoryId);
    }

    public long countSameName(String name, Long categoryId, Long excludeId) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(1) FROM makeup WHERE is_deleted = 0 AND makeup_name = ?");
        List<Object> params = new ArrayList<>();
        params.add(name);
        if (categoryId != null) {
            sql.append(" AND category_id = ?");
            params.add(categoryId);
        }
        if (excludeId != null) {
            sql.append(" AND id <> ?");
            params.add(excludeId);
        }
        return queryLong(sql.toString(), params.toArray());
    }
}
