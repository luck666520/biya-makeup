package com.yb.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yb.common.BizException;
import com.yb.entity.Makeup;
import com.yb.entity.MakeupCategory;
import com.yb.mapper.MakeupCategoryMapper;
import com.yb.mapper.MakeupMapper;
import com.yb.service.MakeupService;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.util.List;

@Service
public class MakeupServiceImpl extends ServiceImpl<MakeupMapper, Makeup> implements MakeupService {

    private final MakeupCategoryMapper categoryMapper;

    public MakeupServiceImpl(MakeupCategoryMapper categoryMapper) {
        this.categoryMapper = categoryMapper;
    }

    @Override
    public List<Makeup> listForAdmin(Long categoryId) {
        return lambdaQuery()
                .eq(categoryId != null, Makeup::getCategoryId, categoryId)
                .orderByDesc(Makeup::getCreateTime)
                .list();
    }

    @Override
    public List<Makeup> listOnline(Long categoryId) {
        return lambdaQuery()
                .eq(Makeup::getIsOnline, 1)
                .eq(categoryId != null, Makeup::getCategoryId, categoryId)
                .orderByDesc(Makeup::getCreateTime)
                .list();
    }

    @Override
    public Makeup create(Makeup makeup) {
        // 新建一律先下架，上架统一走 changeOnline，那里会校验封面与价格
        makeup.setIsOnline(0);
        validate(makeup, true);
        save(makeup);
        return getById(makeup.getId());
    }

    @Override
    public void modify(Makeup makeup) {
        if (makeup.getId() == null || getById(makeup.getId()) == null) {
            throw new BizException("套餐不存在");
        }
        // 上下架不在这里改，避免绕过封面与价格校验
        makeup.setIsOnline(null);
        validate(makeup, false);
        updateById(makeup);
    }

    @Override
    public void removeSafely(Long id) {
        if (getById(id) == null) {
            throw new BizException("套餐不存在");
        }
        if (baseMapper.countUnfinishedOrders(id) > 0) {
            throw new BizException("这个套餐还有未完成的订单，先下架吧，别直接删");
        }
        removeById(id);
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
            if (!StringUtils.hasText(makeup.getCoverImg())) {
                throw new BizException("还没有封面图，传一张再上架");
            }
            if (makeup.getPrice() == null || makeup.getPrice().compareTo(BigDecimal.ZERO) <= 0) {
                throw new BizException("价格还没填，填好了再上架");
            }
        }
        makeup.setIsOnline(isOnline);
        updateById(makeup);
    }

    private void validate(Makeup makeup, boolean isCreate) {
        if (!StringUtils.hasText(makeup.getMakeupName())) {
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
        if (makeup.getCategoryId() != null && categoryMapper.selectById(makeup.getCategoryId()) == null) {
            throw new BizException("所属分类不存在");
        }
        long same = baseMapper.selectCount(Wrappers.<Makeup>lambdaQuery()
                .eq(Makeup::getMakeupName, makeup.getMakeupName())
                .eq(makeup.getCategoryId() != null, Makeup::getCategoryId, makeup.getCategoryId())
                .ne(!isCreate && makeup.getId() != null, Makeup::getId, makeup.getId()));
        if (same > 0) {
            throw new BizException("这个分类里已经有同名套餐了");
        }
    }

    // ---------- 分类 ----------

    @Override
    public List<MakeupCategory> listCategories() {
        return categoryMapper.selectList(null);
    }

    @Override
    public MakeupCategory createCategory(MakeupCategory category) {
        checkCategoryName(category, true);
        if (category.getSort() == null) {
            category.setSort(0);
        }
        categoryMapper.insert(category);
        return category;
    }

    @Override
    public void modifyCategory(MakeupCategory category) {
        if (category.getId() == null || categoryMapper.selectById(category.getId()) == null) {
            throw new BizException("分类不存在");
        }
        checkCategoryName(category, false);
        categoryMapper.updateById(category);
    }

    @Override
    public void removeCategory(Long id) {
        if (categoryMapper.selectById(id) == null) {
            throw new BizException("分类不存在");
        }
        Long used = baseMapper.selectCount(Wrappers.<Makeup>lambdaQuery().eq(Makeup::getCategoryId, id));
        if (used > 0) {
            throw new BizException("这个分类下还有套餐，先把套餐挪走再删分类");
        }
        categoryMapper.deleteById(id);
    }

    private void checkCategoryName(MakeupCategory category, boolean isCreate) {
        if (!StringUtils.hasText(category.getCategoryName())) {
            throw new BizException("分类名称不能为空");
        }
        Long same = categoryMapper.selectCount(new LambdaQueryWrapper<MakeupCategory>()
                .eq(MakeupCategory::getCategoryName, category.getCategoryName())
                .ne(!isCreate && category.getId() != null, MakeupCategory::getId, category.getId()));
        if (same > 0) {
            throw new BizException("这个分类名已经有了");
        }
    }
}
