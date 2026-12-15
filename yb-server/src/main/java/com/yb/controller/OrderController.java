package com.yb.controller;

import com.yb.common.R;
import com.yb.dto.OrderCreateDTO;
import com.yb.service.OrderService;
import com.yb.vo.OrderVO;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 预约订单
 */
@RestController
@RequestMapping("/api/order")
public class OrderController {

    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    /** 顾客下单 */
    @PostMapping
    public R<OrderVO> create(@Valid @RequestBody OrderCreateDTO dto) {
        return R.ok(orderService.create(dto));
    }

    /** 我的订单 */
    @GetMapping("/my")
    public R<List<OrderVO>> my(@RequestParam(required = false) Integer status) {
        return R.ok(orderService.listMine(status));
    }

    /** 订单详情 */
    @GetMapping("/{id}")
    public R<OrderVO> detail(@PathVariable Long id) {
        return R.ok(orderService.detail(id));
    }

    /** 顾客取消 */
    @PutMapping("/{id}/cancel")
    public R<Void> cancel(@PathVariable Long id) {
        orderService.cancel(id);
        return R.ok();
    }

    // ---------- 以下店员用 ----------

    /** 全部订单 */
    @GetMapping("/list")
    public R<List<OrderVO>> list(@RequestParam(required = false) Integer status) {
        return R.ok(orderService.listAll(status));
    }

    /** 确认接单 */
    @PutMapping("/{id}/confirm")
    public R<Void> confirm(@PathVariable Long id) {
        orderService.confirm(id);
        return R.ok();
    }

    /** 驳回，必须带理由 */
    @PutMapping("/{id}/reject")
    public R<Void> reject(@PathVariable Long id, @RequestParam(required = false) String reason) {
        orderService.reject(id, reason);
        return R.ok();
    }

    /** 标记完成 */
    @PutMapping("/{id}/finish")
    public R<Void> finish(@PathVariable Long id) {
        orderService.finish(id);
        return R.ok();
    }

    /** 按日期查档期占用，下单页用来把被占的时段标出来 */
    @GetMapping("/slots")
    public R<java.util.Map<String, Object>> slots(@RequestParam String date) {
        return R.ok(orderService.slots(java.time.LocalDate.parse(date)));
    }
}
