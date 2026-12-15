package com.yb.controller;

import com.yb.common.R;
import com.yb.common.UserContext;
import com.yb.entity.Avatar;
import com.yb.service.AvatarService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 角色档案接口：归属人从登录态取，前端不再传 userId
 */
@RestController
@RequestMapping("/api/avatar")
public class AvatarController {

    private final AvatarService avatarService;

    public AvatarController(AvatarService avatarService) {
        this.avatarService = avatarService;
    }

    /** 当前登录用户的全部档案 */
    @GetMapping("/list")
    public R<List<Avatar>> list() {
        return R.ok(avatarService.listByUser(UserContext.requireUserId()));
    }

    /** 档案详情，只能看自己的 */
    @GetMapping("/{id}")
    public R<Avatar> detail(@PathVariable Long id) {
        return R.ok(avatarService.getOwned(id));
    }

    /** 新建档案 */
    @PostMapping
    public R<Avatar> create(@RequestBody Avatar avatar) {
        return R.ok(avatarService.create(avatar));
    }

    /** 修改档案 */
    @PutMapping
    public R<Void> modify(@RequestBody Avatar avatar) {
        avatarService.modify(avatar);
        return R.ok();
    }

    /** 删除档案，有未完成订单绑定时会拒绝 */
    @DeleteMapping("/{id}")
    public R<Void> remove(@PathVariable Long id) {
        avatarService.removeSafely(id);
        return R.ok();
    }
}
