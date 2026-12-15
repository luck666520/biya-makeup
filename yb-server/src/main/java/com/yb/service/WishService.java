package com.yb.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yb.entity.WishFeedback;

import java.util.List;
import java.util.Map;

public interface WishService extends IService<WishFeedback> {

    /** 提交心愿或反馈 */
    WishFeedback create(WishFeedback wish);

    /** 我提交过的 */
    List<Map<String, Object>> listMine();

    /** 心愿墙：所有人都能看 */
    List<Map<String, Object>> listWall(Integer type);

    /** 店员：全部，可按是否已回应筛 */
    List<Map<String, Object>> listAll(Integer status);

    /** 店员回应 */
    void reply(Long id, String reply);

    /** 本人撤回 */
    void removeMine(Long id);
}
