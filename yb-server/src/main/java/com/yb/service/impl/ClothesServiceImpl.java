package com.yb.service.impl;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yb.common.BizException;
import com.yb.entity.Clothes;
import com.yb.entity.ClothesCategory;
import com.yb.mapper.ClothesCategoryMapper;
import com.yb.mapper.ClothesMapper;
import com.yb.service.ClothesService;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.util.List;

@Service
public class ClothesServiceImpl extends ServiceImpl<ClothesMapper, Clothes> implements ClothesService {

    private final ClothesCategoryMapper categoryMapper;

    public ClothesServiceImpl(ClothesCategoryMapper categoryMapper) {
        this.categoryMapper = categoryMapper;
    }

    @Override
    public List<Clothes> listForAdmin(Long categoryId) {
        return lambdaQuery()
                .eq(categoryId != null, Clothes::getCategoryId, categoryId)
                .orderByDesc(Clothes::getCreateTime)
                .list();
    }

    @Override
    public List<Clothes> listOnline(Long categoryId) {
        return lambdaQuery()
                .eq(Clothes::getIsOnline, 1)
                .eq(categoryId != null, Clothes::getCategoryId, categoryId)
                .orderByDesc(Clothes::getCreateTime)
                .list();
    }

    @Override
    public Clothes create(Clothes clothes) {
        // 新建一律先下架，上架统一走 changeOnline，那里会校验封面
        clothes.setIsOnline(0);
        validate(clothes, true);
        save(clothes);
        return getById(clothes.getId());
    }

    @Override
    public void modify(Clothes clothes) {
        if (clothes.getId() == null) {
            throw new BizException("缺少服装 id");
        }
        if (getById(clothes.getId()) == null) {
            throw new BizException("服装不存在");
        }
        // 上下架不在这里改，避免绕过封面校验
        clothes.setIsOnline(null);
        validate(clothes, false);
        updateById(clothes);
    }

    @Override
    public void removeSafely(Long id) {
        if (getById(id) == null) {
            throw new BizException("服装不存在");
        }
        if (baseMapper.countUnfinishedOrders(id) > 0) {
            throw new BizException("这件衣服还有未完成的订单，先下架吧，别直接删");
        }
        removeById(id);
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
        if (isOnline == 1 && !StringUtils.hasText(clothes.getCoverImg())) {
            throw new BizException("还没有封面图，传一张再上架");
        }
        if (isOnline == 1 && (clothes.getPrice() == null || clothes.getPrice().compareTo(BigDecimal.ZERO) <= 0)) {
            throw new BizException("还没填租用价，定价之后再上架");
        }
        clothes.setIsOnline(isOnline);
        updateById(clothes);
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
        // 已经被未来订单订走的衣服，不能直接标记成清洗或维修
        if (status != 0 && baseMapper.countUnfinishedOrders(id) > 0) {
            throw new BizException("这件衣服还有未完成的订单，先和客人沟通改期再改状态");
        }
        clothes.setStatus(status);
        updateById(clothes);
    }

    private void validate(Clothes clothes, boolean isCreate) {
        if (!StringUtils.hasText(clothes.getClothesName())) {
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
        if (clothes.getCategoryId() != null && categoryMapper.selectById(clothes.getCategoryId()) == null) {
            throw new BizException("所属分类不存在");
        }
        // 同一分类下不能有重名服装，否则顾客挑的时候会懵
        long same = baseMapper.selectCount(Wrappers.<Clothes>lambdaQuery()
                .eq(Clothes::getClothesName, clothes.getClothesName())
                .eq(clothes.getCategoryId() != null, Clothes::getCategoryId, clothes.getCategoryId())
                .ne(!isCreate && clothes.getId() != null, Clothes::getId, clothes.getId()));
        if (same > 0) {
            throw new BizException("这个分类里已经有同名服装了");
        }
    }

    // ---------- 分类 ----------

    @Override
    public List<ClothesCategory> listCategories() {
        return categoryMapper.selectList(null);
    }

    @Override
    public ClothesCategory createCategory(ClothesCategory category) {
        checkCategoryName(category, true);
        if (category.getSort() == null) {
            category.setSort(0);
        }
        categoryMapper.insert(category);
        return category;
    }

    @Override
    public void modifyCategory(ClothesCategory category) {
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
        Long used = baseMapper.selectCount(Wrappers.<Clothes>lambdaQuery().eq(Clothes::getCategoryId, id));
        if (used > 0) {
            throw new BizException("这个分类下还有服装，先把服装挪走再删分类");
        }
        categoryMapper.deleteById(id);
    }

    private void checkCategoryName(ClothesCategory category, boolean isCreate) {
        if (!StringUtils.hasText(category.getCategoryName())) {
            throw new BizException("分类名称不能为空");
        }
        Long same = categoryMapper.selectCount(
                new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<ClothesCategory>()
                        .eq(ClothesCategory::getCategoryName, category.getCategoryName())
                        .ne(!isCreate && category.getId() != null, ClothesCategory::getId, category.getId()));
        if (same > 0) {
            throw new BizException("这个分类名已经有了");
        }
    }
}
