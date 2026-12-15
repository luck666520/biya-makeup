package com.yb.controller;

import com.yb.common.R;
import com.yb.common.UserContext;
import com.yb.entity.Clothes;
import com.yb.entity.ClothesCategory;
import com.yb.service.ClothesService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 服装接口
 */
@RestController
@RequestMapping("/api/clothes")
public class ClothesController {

    private final ClothesService clothesService;

    public ClothesController(ClothesService clothesService) {
        this.clothesService = clothesService;
    }

    /** 后台看全部（含下架） */
    @GetMapping("/list")
    public R<List<Clothes>> list(@RequestParam(required = false) Long categoryId) {
        return R.ok(clothesService.listForAdmin(categoryId));
    }

    /** 顾客端只看上架的 */
    @GetMapping("/online")
    public R<List<Clothes>> online(@RequestParam(required = false) Long categoryId) {
        return R.ok(clothesService.listOnline(categoryId));
    }

    @GetMapping("/{id}")
    public R<Clothes> detail(@PathVariable Long id) {
        return R.ok(clothesService.getById(id));
    }

    @PostMapping
    public R<Clothes> create(@RequestBody Clothes clothes) {
        UserContext.requireStaff();
        return R.ok(clothesService.create(clothes));
    }

    @PutMapping
    public R<Void> modify(@RequestBody Clothes clothes) {
        UserContext.requireStaff();
        clothesService.modify(clothes);
        return R.ok();
    }

    @DeleteMapping("/{id}")
    public R<Void> remove(@PathVariable Long id) {
        UserContext.requireStaff();
        clothesService.removeSafely(id);
        return R.ok();
    }

    /** 上下架 */
    @PutMapping("/{id}/online")
    public R<Void> changeOnline(@PathVariable Long id, @RequestParam Integer isOnline) {
        UserContext.requireStaff();
        clothesService.changeOnline(id, isOnline);
        return R.ok();
    }

    /** 改状态：0 空闲 1 清洗中 2 维修中 */
    @PutMapping("/{id}/status")
    public R<Void> changeStatus(@PathVariable Long id, @RequestParam Integer status) {
        UserContext.requireStaff();
        clothesService.changeStatus(id, status);
        return R.ok();
    }

    // ---------- 分类 ----------

    @GetMapping("/category/list")
    public R<List<ClothesCategory>> categories() {
        return R.ok(clothesService.listCategories());
    }

    @PostMapping("/category")
    public R<ClothesCategory> createCategory(@RequestBody ClothesCategory category) {
        UserContext.requireStaff();
        return R.ok(clothesService.createCategory(category));
    }

    @PutMapping("/category")
    public R<Void> modifyCategory(@RequestBody ClothesCategory category) {
        UserContext.requireStaff();
        clothesService.modifyCategory(category);
        return R.ok();
    }

    @DeleteMapping("/category/{id}")
    public R<Void> removeCategory(@PathVariable Long id) {
        UserContext.requireStaff();
        clothesService.removeCategory(id);
        return R.ok();
    }
}
