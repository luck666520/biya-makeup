package com.yb.dao;

import com.yb.entity.CustomMessage;

import java.util.List;

/**
 * 定制沟通留言表 DAO
 */
public class CustomMessageDao extends BaseDao {

    private static final String COLUMNS =
            "id, custom_order_id, sender_id, sender_type, content, img_url, is_read, is_deleted, create_time";

    public CustomMessage findById(Long id) {
        return queryOne("SELECT " + COLUMNS + " FROM custom_message WHERE id = ? AND is_deleted = 0",
                CustomMessage.class, id);
    }

    public List<CustomMessage> listByOrder(Long customOrderId) {
        return queryList("SELECT " + COLUMNS + " FROM custom_message WHERE custom_order_id = ? AND is_deleted = 0"
                + " ORDER BY create_time ASC, id ASC", CustomMessage.class, customOrderId);
    }

    public long insert(CustomMessage m) {
        String sql = "INSERT INTO custom_message (custom_order_id, sender_id, sender_type, content, img_url,"
                + " is_read, is_deleted) VALUES (?,?,?,?,?,?,0)";
        long id = insert(sql, m.getCustomOrderId(), m.getSenderId(),
                m.getSenderType() == null ? 1 : m.getSenderType(), m.getContent(), m.getImgUrl(),
                m.getIsRead() == null ? 0 : m.getIsRead());
        m.setId(id);
        return id;
    }
}
