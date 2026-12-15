package com.yb.controller;

import com.yb.common.R;
import com.yb.entity.CustomMessage;
import com.yb.entity.CustomOrder;
import com.yb.service.CustomService;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * 定制需求单
 */
@RestController
@RequestMapping("/api/custom")
public class CustomController {

    private final CustomService customService;

    public CustomController(CustomService customService) {
        this.customService = customService;
    }

    /** 顾客：我的定制单 */
    @GetMapping("/list")
    public R<List<Map<String, Object>>> list(@RequestParam(required = false) Integer status) {
        return R.ok(customService.listMine(status));
    }

    /** 店员：全部定制单 */
    @GetMapping("/all")
    public R<List<Map<String, Object>>> all(@RequestParam(required = false) Integer status) {
        return R.ok(customService.listAll(status));
    }

    @GetMapping("/{id}")
    public R<Map<String, Object>> detail(@PathVariable Long id) {
        return R.ok(customService.detail(id));
    }

    /** 顾客：提交定制需求 */
    @PostMapping
    public R<CustomOrder> create(@RequestBody CustomOrder order) {
        return R.ok(customService.create(order));
    }

    /** 顾客：取消 */
    @PutMapping("/{id}/cancel")
    public R<Void> cancel(@PathVariable Long id) {
        customService.cancel(id);
        return R.ok();
    }

    /** 店员：受理 */
    @PutMapping("/{id}/accept")
    public R<Void> accept(@PathVariable Long id) {
        customService.accept(id);
        return R.ok();
    }

    /** 店员：给方案与报价 */
    @PutMapping("/{id}/quote")
    public R<Void> quote(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        BigDecimal price = null;
        if (body.get("price") != null && !body.get("price").toString().isBlank()) {
            price = new BigDecimal(body.get("price").toString());
        }
        String plan = body.get("plan") == null ? null : body.get("plan").toString();
        LocalDate orderDate = null;
        if (body.get("orderDate") != null && !body.get("orderDate").toString().isBlank()) {
            orderDate = LocalDate.parse(body.get("orderDate").toString());
        }
        String timeSlot = body.get("timeSlot") == null ? null : body.get("timeSlot").toString();
        customService.quote(id, price, plan, orderDate, timeSlot);
        return R.ok();
    }

    /** 店员：完成 */
    @PutMapping("/{id}/finish")
    public R<Void> finish(@PathVariable Long id) {
        customService.finish(id);
        return R.ok();
    }

    /** 看留言 */
    @GetMapping("/{id}/messages")
    public R<List<Map<String, Object>>> messages(@PathVariable Long id) {
        return R.ok(customService.listMessages(id));
    }

    /** 发一条留言 */
    @PostMapping("/{id}/messages")
    public R<CustomMessage> addMessage(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        String content = body.get("content") == null ? null : body.get("content").toString();
        String imgUrl = body.get("imgUrl") == null ? null : body.get("imgUrl").toString();
        return R.ok(customService.addMessage(id, content, imgUrl));
    }
}
