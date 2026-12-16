package com.yb.service.impl;

import com.yb.common.BizException;
import com.yb.common.UserContext;
import com.yb.dao.AvatarDao;
import com.yb.entity.Avatar;
import com.yb.service.AvatarService;

import java.util.List;

/**
 * 角色档案业务
 */
public class AvatarServiceImpl implements AvatarService {

    private final AvatarDao dao = new AvatarDao();

    @Override
    public List<Avatar> listByUser(Long userId) {
        return dao.listByUser(userId);
    }

    @Override
    public Avatar getById(Long id) {
        return id == null ? null : dao.findById(id);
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
        dao.insert(avatar);
        return dao.findById(avatar.getId());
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
        dao.update(avatar);
    }

    @Override
    public void removeSafely(Long id) {
        Avatar old = getOwned(id);
        long busy = dao.countUnfinishedOrders(old.getId()) + dao.countUnfinishedCustoms(old.getId());
        if (busy > 0) {
            throw new BizException("该角色还有未完成的订单，请先解绑或等订单结束再删除");
        }
        dao.logicDelete(id);
    }

    /**
     * 建档案和改档案共用的校验
     */
    private void validate(Avatar avatar, boolean isCreate) {
        if (avatar.getUserId() == null) {
            throw new BizException("缺少所属用户");
        }
        if (avatar.getAvatarName() == null || avatar.getAvatarName().isBlank()) {
            throw new BizException("角色名称不能为空");
        }
        if (avatar.getMeasureType() == null) {
            avatar.setMeasureType(1);
        }

        // 同一用户下角色名不能重复
        long sameName = dao.countSameName(avatar.getUserId(), avatar.getAvatarName(),
                isCreate ? null : avatar.getId());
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
