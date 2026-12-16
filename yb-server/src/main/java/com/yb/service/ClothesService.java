package com.yb.service;

import com.yb.entity.Clothes;
import com.yb.entity.ClothesCategory;

import java.util.List;

public interface ClothesService {

    /** 后台：按分类查全部（含下架） */
    List<Clothes> listForAdmin(Long categoryId);

    /** 顾客端：只查上架的 */
    List<Clothes> listOnline(Long categoryId);

    /** 按 id 查一件，查不到返回 null */
    Clothes getById(Long id);

    /** 批量按 id 查 */
    List<Clothes> listByIds(List<Long> ids);

    Clothes create(Clothes clothes);

    void modify(Clothes clothes);

    void removeSafely(Long id);

    /** 上下架 */
    void changeOnline(Long id, Integer isOnline);

    /** 改状态：0 空闲 1 清洗中 2 维修中 */
    void changeStatus(Long id, Integer status);

    // ---------- 分类 ----------

    List<ClothesCategory> listCategories();

    ClothesCategory createCategory(ClothesCategory category);

    void modifyCategory(ClothesCategory category);

    void removeCategory(Long id);
}
