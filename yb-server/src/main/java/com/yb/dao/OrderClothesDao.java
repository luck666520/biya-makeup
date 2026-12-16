package com.yb.dao;

import java.util.List;

/**
 * 订单-服装关联表 DAO
 */
public class OrderClothesDao extends BaseDao {

    public long insert(Long orderId, Long clothesId) {
        return insert("INSERT INTO order_clothes (order_id, clothes_id, is_deleted) VALUES (?,?,0)",
                orderId, clothesId);
    }

    /** 某个订单带了哪些衣服 id */
    public List<Long> listClothesIds(Long orderId) {
        return queryLongList("SELECT clothes_id FROM order_clothes WHERE is_deleted = 0 AND order_id = ?", orderId);
    }
}
