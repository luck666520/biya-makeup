package com.yb.service.impl;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yb.common.BizException;
import com.yb.common.UserContext;
import com.yb.entity.Avatar;
import com.yb.mapper.AvatarMapper;
import com.yb.service.AvatarService;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
public class AvatarServiceImpl extends ServiceImpl<AvatarMapper, Avatar> implements AvatarService {

    @Override
    public List<Avatar> listByUser(Long userId) {
        return lambdaQuery()
                .eq(Avatar::getUserId, userId)
                .orderByDesc(Avatar::getCreateTime)
                .list();
    }

    @Override
    public Avatar getOwned(Long id) {
        Avatar avatar = getById(id);
        if (avatar == null) {
            throw new BizException("档案不存在");
        }
        Long me = UserContext.requireUserId();
        if (!me.equals(avatar.getUserId())) {
            throw new BizException("这份档案不是你的");
        }
        return avatar;
    }

    @Override
    public Avatar create(Avatar avatar) {
        // 归属人一律以登录态为准，前端传什么都不认
        avatar.setUserId(UserContext.requireUserId());
        validate(avatar, true);
        save(avatar);
        return getById(avatar.getId());
    }

    @Override
    public void modify(Avatar avatar) {
        if (avatar.getId() == null) {
            throw new BizException("缺少档案 id");
        }
        Avatar old = getOwned(avatar.getId());
        // 归属不允许被改掉
        avatar.setUserId(old.getUserId());
        validate(avatar, false);
        updateById(avatar);
    }

    @Override
    public void removeSafely(Long id) {
        Avatar old = getOwned(id);
        int orderCount = baseMapper.countUnfinishedOrders(old.getId());
        int customCount = baseMapper.countUnfinishedCustoms(old.getId());
        if (orderCount + customCount > 0) {
            throw new BizException("该角色还有未完成的订单，请先解绑或等订单结束再删除");
        }
        removeById(id);
    }

    /**
     * 建档案和改档案共用的校验
     */
    private void validate(Avatar avatar, boolean isCreate) {
        if (avatar.getUserId() == null) {
            throw new BizException("缺少所属用户");
        }
        if (!StringUtils.hasText(avatar.getAvatarName())) {
            throw new BizException("角色名称不能为空");
        }
        if (avatar.getMeasureType() == null) {
            avatar.setMeasureType(1);
        }

        // 同一用户下角色名不能重复
        Long sameName = count(Wrappers.<Avatar>lambdaQuery()
                .eq(Avatar::getUserId, avatar.getUserId())
                .eq(Avatar::getAvatarName, avatar.getAvatarName())
                .ne(!isCreate && avatar.getId() != null, Avatar::getId, avatar.getId()));
        if (sameName > 0) {
            throw new BizException("你已经有一个叫这个名字的角色了，换个名字吧");
        }

        // 自行测量时，身高和胸腰臀不能全空，否则档案没有意义
        if (avatar.getMeasureType() == 1
                && avatar.getHeight() == null
                && avatar.getBust() == null
                && avatar.getWaist() == null) {
            throw new BizException("自行测量的档案，至少要填身高、胸围、腰围中的一项");
        }
    }
}
