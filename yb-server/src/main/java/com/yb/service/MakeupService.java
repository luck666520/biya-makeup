package com.yb.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yb.entity.Makeup;
import com.yb.entity.MakeupCategory;

import java.util.List;

public interface MakeupService extends IService<Makeup> {

    List<Makeup> listForAdmin(Long categoryId);

    List<Makeup> listOnline(Long categoryId);

    Makeup create(Makeup makeup);

    void modify(Makeup makeup);

    void removeSafely(Long id);

    void changeOnline(Long id, Integer isOnline);

    List<MakeupCategory> listCategories();

    MakeupCategory createCategory(MakeupCategory category);

    void modifyCategory(MakeupCategory category);

    void removeCategory(Long id);
}
