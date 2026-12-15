package com.yb.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.yb.entity.Avatar;

import java.util.List;

public interface AvatarService extends IService<Avatar> {

    /** 某个用户的全部角色档案 */
    List<Avatar> listByUser(Long userId);

    /** 取自己的档案，不是自己的直接拒绝 */
    Avatar getOwned(Long id);

    /** 新建档案，同一用户下角色名不能重复 */
    Avatar create(Avatar avatar);

    /** 修改档案 */
    void modify(Avatar avatar);

    /**
     * 删除档案。
     * 规则：只要还有未完成的订单绑着这份档案，就不允许删，只能先解绑。
     */
    void removeSafely(Long id);
}
