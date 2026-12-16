package com.yb.dao;

import com.yb.entity.ClothesCategory;

import java.util.List;

/**
 * 服装分类表 DAO
 */
public class ClothesCategoryDao extends BaseDao {

    private static final String COLUMNS = "id, category_name, sort, is_deleted, create_time";

    public List<ClothesCategory> listAll() {
        return queryList("SELECT " + COLUMNS + " FROM clothes_category WHERE is_deleted = 0"
                + " ORDER BY sort ASC, id ASC", ClothesCategory.class);
    }

    public ClothesCategory findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM clothes_category WHERE id = ? AND is_deleted = 0",
                ClothesCategory.class, id);
    }

    public long insert(ClothesCategory c) {
        long id = insert("INSERT INTO clothes_category (category_name, sort, is_deleted) VALUES (?,?,0)",
                c.getCategoryName(), c.getSort() == null ? 0 : c.getSort());
        c.setId(id);
        return id;
    }

    public int update(ClothesCategory c) {
        return update("UPDATE clothes_category SET category_name = ?, sort = ? WHERE id = ? AND is_deleted = 0",
                c.getCategoryName(), c.getSort() == null ? 0 : c.getSort(), c.getId());
    }

    public int logicDelete(Long id) {
        return update("UPDATE clothes_category SET is_deleted = 1 WHERE id = ? AND is_deleted = 0", id);
    }

    public long countSameName(String name, Long excludeId) {
        if (excludeId == null) {
            return queryLong("SELECT COUNT(1) FROM clothes_category WHERE is_deleted = 0 AND category_name = ?", name);
        }
        return queryLong("SELECT COUNT(1) FROM clothes_category WHERE is_deleted = 0 AND category_name = ?"
                + " AND id <> ?", name, excludeId);
    }
}
