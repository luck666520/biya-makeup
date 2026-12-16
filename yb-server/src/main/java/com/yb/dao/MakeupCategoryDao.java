package com.yb.dao;

import com.yb.entity.MakeupCategory;

import java.util.List;

/**
 * 妆面分类表 DAO
 */
public class MakeupCategoryDao extends BaseDao {

    private static final String COLUMNS = "id, category_name, sort, is_deleted, create_time";

    public List<MakeupCategory> listAll() {
        return queryList("SELECT " + COLUMNS + " FROM makeup_category WHERE is_deleted = 0"
                + " ORDER BY sort ASC, id ASC", MakeupCategory.class);
    }

    public MakeupCategory findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM makeup_category WHERE id = ? AND is_deleted = 0",
                MakeupCategory.class, id);
    }

    public long insert(MakeupCategory c) {
        long id = insert("INSERT INTO makeup_category (category_name, sort, is_deleted) VALUES (?,?,0)",
                c.getCategoryName(), c.getSort() == null ? 0 : c.getSort());
        c.setId(id);
        return id;
    }

    public int update(MakeupCategory c) {
        return update("UPDATE makeup_category SET category_name = ?, sort = ? WHERE id = ? AND is_deleted = 0",
                c.getCategoryName(), c.getSort() == null ? 0 : c.getSort(), c.getId());
    }

    public int logicDelete(Long id) {
        return update("UPDATE makeup_category SET is_deleted = 1 WHERE id = ? AND is_deleted = 0", id);
    }

    public long countSameName(String name, Long excludeId) {
        if (excludeId == null) {
            return queryLong("SELECT COUNT(1) FROM makeup_category WHERE is_deleted = 0 AND category_name = ?", name);
        }
        return queryLong("SELECT COUNT(1) FROM makeup_category WHERE is_deleted = 0 AND category_name = ?"
                + " AND id <> ?", name, excludeId);
    }
}
