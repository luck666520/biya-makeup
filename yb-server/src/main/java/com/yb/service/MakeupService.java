package com.yb.service;

import com.yb.entity.Makeup;
import com.yb.entity.MakeupCategory;

import java.util.List;

public interface MakeupService {

    List<Makeup> listForAdmin(Long categoryId);

    List<Makeup> listOnline(Long categoryId);

    /** 按 id 查一个套餐，查不到返回 null */
    Makeup getById(Long id);

    Makeup create(Makeup makeup);

    void modify(Makeup makeup);

    void removeSafely(Long id);

    void changeOnline(Long id, Integer isOnline);

    List<MakeupCategory> listCategories();

    MakeupCategory createCategory(MakeupCategory category);

    void modifyCategory(MakeupCategory category);

    void removeCategory(Long id);
}
