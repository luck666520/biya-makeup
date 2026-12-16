package com.yb.service.impl;

import com.yb.common.BizException;
import com.yb.dao.ClothesCategoryDao;
import com.yb.dao.ClothesDao;
import com.yb.entity.Clothes;
import com.yb.entity.ClothesCategory;
import com.yb.service.ClothesService;

import java.math.BigDecimal;
import java.util.List;

/**
 * 服装业务（原来靠 Spring 注入，现在自己 new Dao）
 */
public class ClothesServiceImpl implements ClothesService {

    private final ClothesDao dao = new ClothesDao();
    private final ClothesCategoryDao categoryDao = new ClothesCategoryDao();

    @Override
    public List<Clothes> listForAdmin(Long categoryId) {
        return dao.list(categoryId);
    }

    @Override
    public List<Clothes> listOnline(Long categoryId) {
        return dao.listOnline(categoryId);
    }

    @Override
    public Clothes getById(Long id) {
        return id == null ? null : dao.findById(id);
    }

    @Override
    public List<Clothes> listByIds(List<Long> ids) {
        return dao.listByIds(ids);
    }

    @Override
    public Clothes create(Clothes clothes) {
        // 新建一律先下架，上架统一走 changeOnline，那里会校验封面
        clothes.setIsOnline(0);
        validate(clothes, true);
        dao.insert(clothes);
        return dao.findById(clothes.getId());
    }

    @Override
    public void modify(Clothes clothes) {
        if (clothes.getId() == null) {
            throw new BizException("缺少服装 id");
        }
        Clothes old = getById(clothes.getId());
        if (old == null) {
            throw new BizException("服装不存在");
        }
        // 前端只传要改的字段时，名称和分类沿用原来的，避免误报「名称不能为空」
        if (clothes.getClothesName() == null || clothes.getClothesName().isBlank()) {
            clothes.setClothesName(old.getClothesName());
        }
        if (clothes.getCategoryId() == null) {
            clothes.setCategoryId(old.getCategoryId());
        }
        // 上下架不在这里改，避免绕过封面校验
        clothes.setIsOnline(null);
        validate(clothes, false);
        dao.update(clothes);
    }

    @Override
    public void removeSafely(Long id) {
        if (getById(id) == null) {
            throw new BizException("服装不存在");
        }
        if (dao.countUnfinishedOrders(id) > 0) {
            throw new BizException("这件衣服还有未完成的订单，先下架吧，别直接删");
        }
        dao.logicDelete(id);
    }

    @Override
    public void changeOnline(Long id, Integer isOnline) {
        Clothes clothes = getById(id);
        if (clothes == null) {
            throw new BizException("服装不存在");
        }
        if (isOnline == null || (isOnline != 0 && isOnline != 1)) {
            throw new BizException("上下架状态只能是 0 或 1");
        }
        if (isOnline == 1 && !hasText(clothes.getCoverImg())) {
            throw new BizException("还没有封面图，传一张再上架");
        }
        if (isOnline == 1 && (clothes.getPrice() == null || clothes.getPrice().compareTo(BigDecimal.ZERO) <= 0)) {
            throw new BizException("还没填租用价，定价之后再上架");
        }
        Clothes patch = new Clothes();
        patch.setId(id);
        patch.setIsOnline(isOnline);
        dao.update(patch);
    }

    @Override
    public void changeStatus(Long id, Integer status) {
        Clothes clothes = getById(id);
        if (clothes == null) {
            throw new BizException("服装不存在");
        }
        if (status == null || status < 0 || status > 2) {
            throw new BizException("状态只能是 0 空闲、1 清洗中、2 维修中");
        }
        // 已经被订单订走的衣服，不能直接标记成清洗或维修
        if (status != 0 && dao.countUnfinishedOrders(id) > 0) {
            throw new BizException("这件衣服还有未完成的订单，先和客人沟通改期再改状态");
        }
        Clothes patch = new Clothes();
        patch.setId(id);
        patch.setStatus(status);
        dao.update(patch);
    }

    private void validate(Clothes clothes, boolean isCreate) {
        if (!hasText(clothes.getClothesName())) {
            throw new BizException("服装名称不能为空");
        }
        if (clothes.getStatus() == null) {
            clothes.setStatus(0);
        }
        if (clothes.getStatus() < 0 || clothes.getStatus() > 2) {
            throw new BizException("状态只能是 0 空闲、1 清洗中、2 维修中");
        }
        if (clothes.getPrice() != null && clothes.getPrice().compareTo(BigDecimal.ZERO) < 0) {
            throw new BizException("租用价不能填负数");
        }
        if (clothes.getIsOnline() != null && clothes.getIsOnline() != 0 && clothes.getIsOnline() != 1) {
            throw new BizException("上下架状态只能是 0 或 1");
        }
        if (clothes.getCategoryId() != null && categoryDao.findById(clothes.getCategoryId()) == null) {
            throw new BizException("所属分类不存在");
        }
        // 同一分类下不能有重名服装，否则顾客挑的时候会懵
        long same = dao.countSameName(clothes.getClothesName(), clothes.getCategoryId(),
                isCreate ? null : clothes.getId());
        if (same > 0) {
            throw new BizException("这个分类里已经有同名服装了");
        }
    }

    // ---------- 分类 ----------

    @Override
    public List<ClothesCategory> listCategories() {
        return categoryDao.listAll();
    }

    @Override
    public ClothesCategory createCategory(ClothesCategory category) {
        checkCategoryName(category, true);
        if (category.getSort() == null) {
            category.setSort(0);
        }
        categoryDao.insert(category);
        return category;
    }

    @Override
    public void modifyCategory(ClothesCategory category) {
        if (category.getId() == null || categoryDao.findById(category.getId()) == null) {
            throw new BizException("分类不存在");
        }
        checkCategoryName(category, false);
        categoryDao.update(category);
    }

    @Override
    public void removeCategory(Long id) {
        if (categoryDao.findById(id) == null) {
            throw new BizException("分类不存在");
        }
        if (dao.countByCategory(id) > 0) {
            throw new BizException("这个分类下还有服装，先把服装挪走再删分类");
        }
        categoryDao.logicDelete(id);
    }

    private void checkCategoryName(ClothesCategory category, boolean isCreate) {
        if (!hasText(category.getCategoryName())) {
            throw new BizException("分类名称不能为空");
        }
        long same = categoryDao.countSameName(category.getCategoryName(), isCreate ? null : category.getId());
        if (same > 0) {
            throw new BizException("这个分类名已经有了");
        }
    }

    private boolean hasText(String s) {
        return s != null && !s.isBlank();
    }
}
