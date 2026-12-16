package com.yb.dao;

import com.yb.entity.Clothes;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * 服装表 DAO（手写 JDBC，SQL 都在这里）
 */
public class ClothesDao extends BaseDao {

    private static final String COLUMNS =
            "id, category_id, clothes_name, cover_img, img_list, size_info, style_tag, price, " +
            "description, status, is_online, is_deleted, create_time, update_time";

    /** 后台列表：可按分类过滤，含下架 */
    public List<Clothes> list(Long categoryId) {
        StringBuilder sql = new StringBuilder("SELECT " + COLUMNS + " FROM clothes WHERE is_deleted = 0");
        List<Object> params = new ArrayList<>();
        if (categoryId != null) {
            sql.append(" AND category_id = ?");
            params.add(categoryId);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), Clothes.class, params.toArray());
    }

    /** 顾客端：只要上架的 */
    public List<Clothes> listOnline(Long categoryId) {
        StringBuilder sql = new StringBuilder(
                "SELECT " + COLUMNS + " FROM clothes WHERE is_deleted = 0 AND is_online = 1");
        List<Object> params = new ArrayList<>();
        if (categoryId != null) {
            sql.append(" AND category_id = ?");
            params.add(categoryId);
        }
        sql.append(" ORDER BY create_time DESC, id DESC");
        return queryList(sql.toString(), Clothes.class, params.toArray());
    }

    public Clothes findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM clothes WHERE id = ? AND is_deleted = 0", Clothes.class, id);
    }

    public List<Clothes> listByIds(List<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return new ArrayList<>();
        }
        String marks = String.join(",", java.util.Collections.nCopies(ids.size(), "?"));
        return queryList("SELECT " + COLUMNS + " FROM clothes WHERE is_deleted = 0 AND id IN (" + marks + ")"
                + " ORDER BY id", Clothes.class, ids.toArray());
    }

    public long insert(Clothes c) {
        String sql = "INSERT INTO clothes (category_id, clothes_name, cover_img, img_list, size_info, style_tag,"
                + " price, description, status, is_online, is_deleted) VALUES (?,?,?,?,?,?,?,?,?,?,0)";
        long id = insert(sql, c.getCategoryId(), c.getClothesName(), c.getCoverImg(), c.getImgList(),
                c.getSizeInfo(), c.getStyleTag(), c.getPrice(), c.getDescription(),
                c.getStatus() == null ? 0 : c.getStatus(), c.getIsOnline() == null ? 0 : c.getIsOnline());
        c.setId(id);
        return id;
    }

    /** 只更新传了值的字段，跟原来 updateById 的行为一致 */
    public int update(Clothes c) {
        StringBuilder sql = new StringBuilder("UPDATE clothes SET ");
        List<Object> params = new ArrayList<>();
        if (c.getCategoryId() != null) {
            sql.append("category_id = ?, ");
            params.add(c.getCategoryId());
        }
        if (c.getClothesName() != null) {
            sql.append("clothes_name = ?, ");
            params.add(c.getClothesName());
        }
        if (c.getCoverImg() != null) {
            sql.append("cover_img = ?, ");
            params.add(c.getCoverImg());
        }
        if (c.getImgList() != null) {
            sql.append("img_list = ?, ");
            params.add(c.getImgList());
        }
        if (c.getSizeInfo() != null) {
            sql.append("size_info = ?, ");
            params.add(c.getSizeInfo());
        }
        if (c.getStyleTag() != null) {
            sql.append("style_tag = ?, ");
            params.add(c.getStyleTag());
        }
        if (c.getPrice() != null) {
            sql.append("price = ?, ");
            params.add(c.getPrice());
        }
        if (c.getDescription() != null) {
            sql.append("description = ?, ");
            params.add(c.getDescription());
        }
        if (c.getStatus() != null) {
            sql.append("status = ?, ");
            params.add(c.getStatus());
        }
        if (c.getIsOnline() != null) {
            sql.append("is_online = ?, ");
            params.add(c.getIsOnline());
        }
        if (params.isEmpty()) {
            return 0;
        }
        sql.setLength(sql.length() - 2);
        sql.append(" WHERE id = ? AND is_deleted = 0");
        params.add(c.getId());
        return update(sql.toString(), params.toArray());
    }

    /** 逻辑删除 */
    public int logicDelete(Long id) {
        return update("UPDATE clothes SET is_deleted = 1 WHERE id = ? AND is_deleted = 0", id);
    }

    /** 这件衣服上还没走完的订单数（普通单 + 定制单） */
    public long countUnfinishedOrders(Long clothesId) {
        String sql = "SELECT ("
                + "  SELECT COUNT(1) FROM order_clothes oc"
                + "  JOIN order_info oi ON oi.id = oc.order_id"
                + "  WHERE oc.clothes_id = ? AND oc.is_deleted = 0 AND oi.is_deleted = 0 AND oi.status IN (0,1,2)"
                + ") + ("
                + "  SELECT COUNT(1) FROM custom_order_clothes cc"
                + "  JOIN custom_order co ON co.id = cc.custom_order_id"
                + "  WHERE cc.clothes_id = ? AND cc.is_deleted = 0 AND co.is_deleted = 0 AND co.status IN (0,1,2,3)"
                + ")";
        return queryLong(sql, clothesId, clothesId);
    }

    /** 分类下还有多少件服装（逻辑删除的不算） */
    public long countByCategory(Long categoryId) {
        return queryLong("SELECT COUNT(1) FROM clothes WHERE category_id = ? AND is_deleted = 0", categoryId);
    }

    /** 同分类下同名服装数，改的时候排除自己 */
    public long countSameName(String name, Long categoryId, Long excludeId) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(1) FROM clothes WHERE is_deleted = 0 AND clothes_name = ?");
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

    /** 空价格判断用；这个项目里价格只在业务层比较，保留工具方法备用 */
    public long countZeroPrice() {
        return queryLong("SELECT COUNT(1) FROM clothes WHERE is_deleted = 0 AND (price IS NULL OR price <= ?)",
                BigDecimal.ZERO);
    }
}
