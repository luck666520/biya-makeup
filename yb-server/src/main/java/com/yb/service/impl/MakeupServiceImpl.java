package com.yb.service.impl;

import com.yb.common.BizException;
import com.yb.dao.MakeupCategoryDao;
import com.yb.dao.MakeupDao;
import com.yb.entity.Makeup;
import com.yb.entity.MakeupCategory;
import com.yb.service.MakeupService;

import java.math.BigDecimal;
import java.util.List;

/**
 * 妆面套餐业务
 */
public class MakeupServiceImpl implements MakeupService {

    private final MakeupDao dao = new MakeupDao();
    private final MakeupCategoryDao categoryDao = new MakeupCategoryDao();

    @Override
    public List<Makeup> listForAdmin(Long categoryId) {
        return dao.list(categoryId);
    }

    @Override
    public List<Makeup> listOnline(Long categoryId) {
        return dao.listOnline(categoryId);
    }

    @Override
    public Makeup getById(Long id) {
        return id == null ? null : dao.findById(id);
    }

    @Override
    public Makeup create(Makeup makeup) {
        // 新建一律先下架，上架统一走 changeOnline，那里会校验封面与价格
        makeup.setIsOnline(0);
        validate(makeup, true);
        dao.insert(makeup);
        return dao.findById(makeup.getId());
    }

    @Override
    public void modify(Makeup makeup) {
        if (makeup.getId() == null) {
            throw new BizException("套餐不存在");
        }
        Makeup old = getById(makeup.getId());
        if (old == null) {
            throw new BizException("套餐不存在");
        }
        // 前端只传要改的字段时，名称和分类沿用原来的
        if (makeup.getMakeupName() == null || makeup.getMakeupName().isBlank()) {
            makeup.setMakeupName(old.getMakeupName());
        }
        if (makeup.getCategoryId() == null) {
            makeup.setCategoryId(old.getCategoryId());
        }
        // 上下架不在这里改，避免绕过封面与价格校验
        makeup.setIsOnline(null);
        validate(makeup, false);
        dao.update(makeup);
    }

    @Override
    public void removeSafely(Long id) {
        if (getById(id) == null) {
            throw new BizException("套餐不存在");
        }
        if (dao.countUnfinishedOrders(id) > 0) {
            throw new BizException("这个套餐还有未完成的订单，先下架吧，别直接删");
        }
        dao.logicDelete(id);
    }

    @Override
    public void changeOnline(Long id, Integer isOnline) {
        Makeup makeup = getById(id);
        if (makeup == null) {
            throw new BizException("套餐不存在");
        }
        if (isOnline == null || (isOnline != 0 && isOnline != 1)) {
            throw new BizException("上下架状态只能是 0 或 1");
        }
        if (isOnline == 1) {
            if (!hasText(makeup.getCoverImg())) {
                throw new BizException("还没有封面图，传一张再上架");
            }
            if (makeup.getPrice() == null || makeup.getPrice().compareTo(BigDecimal.ZERO) <= 0) {
                throw new BizException("价格还没填，填好了再上架");
            }
        }
        Makeup patch = new Makeup();
        patch.setId(id);
        patch.setIsOnline(isOnline);
        dao.update(patch);
    }

    private void validate(Makeup makeup, boolean isCreate) {
        if (!hasText(makeup.getMakeupName())) {
            throw new BizException("套餐名称不能为空");
        }
        if (makeup.getIsOnline() != null && makeup.getIsOnline() != 0 && makeup.getIsOnline() != 1) {
            throw new BizException("上下架状态只能是 0 或 1");
        }
        if (makeup.getPrice() == null) {
            makeup.setPrice(BigDecimal.ZERO);
        }
        if (makeup.getPrice().compareTo(BigDecimal.ZERO) < 0) {
            throw new BizException("价格不能是负数");
        }
        if (makeup.getDuration() != null && makeup.getDuration() <= 0) {
            throw new BizException("时长要填大于 0 的分钟数");
        }
        if (makeup.getCategoryId() != null && categoryDao.findById(makeup.getCategoryId()) == null) {
            throw new BizException("所属分类不存在");
        }
        long same = dao.countSameName(makeup.getMakeupName(), makeup.getCategoryId(),
                isCreate ? null : makeup.getId());
        if (same > 0) {
            throw new BizException("这个分类里已经有同名套餐了");
        }
    }

    // ---------- 分类 ----------

    @Override
    public List<MakeupCategory> listCategories() {
        return categoryDao.listAll();
    }

    @Override
    public MakeupCategory createCategory(MakeupCategory category) {
        checkCategoryName(category, true);
        if (category.getSort() == null) {
            category.setSort(0);
        }
        categoryDao.insert(category);
        return category;
    }

    @Override
    public void modifyCategory(MakeupCategory category) {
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
            throw new BizException("这个分类下还有套餐，先把套餐挪走再删分类");
        }
        categoryDao.logicDelete(id);
    }

    private void checkCategoryName(MakeupCategory category, boolean isCreate) {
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
