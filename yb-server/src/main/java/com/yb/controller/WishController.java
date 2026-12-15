package com.yb.controller;

import com.yb.common.R;
import com.yb.entity.WishFeedback;
import com.yb.service.WishService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 心愿墙与意见反馈
 */
@RestController
@RequestMapping("/api/wish")
public class WishController {

    private final WishService wishService;

    public WishController(WishService wishService) {
        this.wishService = wishService;
    }

    /** 心愿墙：所有人可见 */
    @GetMapping("/wall")
    public R<List<Map<String, Object>>> wall(@RequestParam(required = false) Integer type) {
        return R.ok(wishService.listWall(type));
    }

    /** 我发过的 */
    @GetMapping("/mine")
    public R<List<Map<String, Object>>> mine() {
        return R.ok(wishService.listMine());
    }

    /** 店员：全部，可按是否已回应筛 */
    @GetMapping("/all")
    public R<List<Map<String, Object>>> all(@RequestParam(required = false) Integer status) {
        return R.ok(wishService.listAll(status));
    }

    /** 提交 */
    @PostMapping
    public R<WishFeedback> create(@RequestBody WishFeedback wish) {
        return R.ok(wishService.create(wish));
    }

    /** 店员回应 */
    @PutMapping("/{id}/reply")
    public R<Void> reply(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        String reply = body.get("reply") == null ? null : body.get("reply").toString();
        wishService.reply(id, reply);
        return R.ok();
    }

    /** 本人撤回 */
    @DeleteMapping("/{id}")
    public R<Void> remove(@PathVariable Long id) {
        wishService.removeMine(id);
        return R.ok();
    }
}
