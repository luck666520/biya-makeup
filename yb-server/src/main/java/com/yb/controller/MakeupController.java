package com.yb.controller;

import com.yb.common.R;
import com.yb.common.UserContext;
import com.yb.entity.Makeup;
import com.yb.entity.MakeupCategory;
import com.yb.service.MakeupService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 妆面套餐接口
 */
@RestController
@RequestMapping("/api/makeup")
public class MakeupController {

    private final MakeupService makeupService;

    public MakeupController(MakeupService makeupService) {
        this.makeupService = makeupService;
    }

    @GetMapping("/list")
    public R<List<Makeup>> list(@RequestParam(required = false) Long categoryId) {
        return R.ok(makeupService.listForAdmin(categoryId));
    }

    @GetMapping("/online")
    public R<List<Makeup>> online(@RequestParam(required = false) Long categoryId) {
        return R.ok(makeupService.listOnline(categoryId));
    }

    @GetMapping("/{id}")
    public R<Makeup> detail(@PathVariable Long id) {
        return R.ok(makeupService.getById(id));
    }

    @PostMapping
    public R<Makeup> create(@RequestBody Makeup makeup) {
        UserContext.requireStaff();
        return R.ok(makeupService.create(makeup));
    }

    @PutMapping
    public R<Void> modify(@RequestBody Makeup makeup) {
        UserContext.requireStaff();
        makeupService.modify(makeup);
        return R.ok();
    }

    @DeleteMapping("/{id}")
    public R<Void> remove(@PathVariable Long id) {
        UserContext.requireStaff();
        makeupService.removeSafely(id);
        return R.ok();
    }

    @PutMapping("/{id}/online")
    public R<Void> changeOnline(@PathVariable Long id, @RequestParam Integer isOnline) {
        UserContext.requireStaff();
        makeupService.changeOnline(id, isOnline);
        return R.ok();
    }

    // ---------- 分类 ----------

    @GetMapping("/category/list")
    public R<List<MakeupCategory>> categories() {
        return R.ok(makeupService.listCategories());
    }

    @PostMapping("/category")
    public R<MakeupCategory> createCategory(@RequestBody MakeupCategory category) {
        UserContext.requireStaff();
        return R.ok(makeupService.createCategory(category));
    }

    @PutMapping("/category")
    public R<Void> modifyCategory(@RequestBody MakeupCategory category) {
        UserContext.requireStaff();
        makeupService.modifyCategory(category);
        return R.ok();
    }

    @DeleteMapping("/category/{id}")
    public R<Void> removeCategory(@PathVariable Long id) {
        UserContext.requireStaff();
        makeupService.removeCategory(id);
        return R.ok();
    }
}
