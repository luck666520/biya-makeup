package com.yb.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yb.entity.CustomMessage;
import com.yb.entity.CustomOrder;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

public interface CustomService extends IService<CustomOrder> {

    /** 顾客提交定制需求 */
    CustomOrder create(CustomOrder order);

    /** 我的定制单 */
    List<Map<String, Object>> listMine(Integer status);

    /** 店员：全部定制单 */
    List<Map<String, Object>> listAll(Integer status);

    /** 详情，本人或店员可看 */
    Map<String, Object> detail(Long id);

    /** 店员：受理，进入沟通 */
    void accept(Long id);

    /** 店员：给方案与报价 */
    void quote(Long id, BigDecimal price, String plan, LocalDate orderDate, String timeSlot);

    /** 店员：标记完成 */
    void finish(Long id);

    /** 顾客：取消 */
    void cancel(Long id);

    /** 追加一条留言 */
    CustomMessage addMessage(Long customOrderId, String content, String imgUrl);

    /** 看这个单的留言 */
    List<Map<String, Object>> listMessages(Long customOrderId);
}
