package com.yb.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yb.dto.OrderCreateDTO;
import com.yb.entity.OrderInfo;
import com.yb.vo.OrderVO;

import java.util.List;

public interface OrderService extends IService<OrderInfo> {

    /** 顾客下单 */
    OrderVO create(OrderCreateDTO dto);

    /** 我的订单，status 为空查全部 */
    List<OrderVO> listMine(Integer status);

    /** 订单详情，本人或店员可看 */
    OrderVO detail(Long id);

    /** 顾客取消 */
    void cancel(Long id);

    /** 店员：全部订单 */
    List<OrderVO> listAll(Integer status);

    /** 店员：确认 */
    void confirm(Long id);

    /** 店员：驳回，必须写理由 */
    void reject(Long id, String reason);

    /** 店员：完成 */
    void finish(Long id);

    /** 按日期查档期占用情况，供下单页做时段可视化 */
    java.util.Map<String, Object> slots(java.time.LocalDate date);
}
