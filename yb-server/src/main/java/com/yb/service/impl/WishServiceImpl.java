package com.yb.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yb.common.BizException;
import com.yb.common.UserContext;
import com.yb.entity.SysUser;
import com.yb.entity.WishFeedback;
import com.yb.mapper.SysUserMapper;
import com.yb.mapper.WishFeedbackMapper;
import com.yb.service.WishService;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class WishServiceImpl extends ServiceImpl<WishFeedbackMapper, WishFeedback> implements WishService {

    private final SysUserMapper sysUserMapper;

    public WishServiceImpl(SysUserMapper sysUserMapper) {
        this.sysUserMapper = sysUserMapper;
    }

    @Override
    public WishFeedback create(WishFeedback wish) {
        wish.setId(null);
        wish.setUserId(UserContext.requireUserId());
        if (!StringUtils.hasText(wish.getTitle())) {
            throw new BizException("给这条心愿起个标题");
        }
        if (wish.getTitle().length() > 100) {
            throw new BizException("标题太长了，100 字以内");
        }
        if (!StringUtils.hasText(wish.getContent())) {
            throw new BizException("多写两句吧，只有标题店员看不懂");
        }
        if (wish.getType() == null) {
            wish.setType(1);
        }
        if (wish.getType() != 1 && wish.getType() != 2) {
            throw new BizException("类型只能是 1 心愿、2 意见反馈");
        }
        wish.setStatus(0);
        wish.setReply(null);
        save(wish);
        return getById(wish.getId());
    }

    @Override
    public List<Map<String, Object>> listMine() {
        Long me = UserContext.requireUserId();
        return toMaps(lambdaQuery()
                .eq(WishFeedback::getUserId, me)
                .orderByDesc(WishFeedback::getCreateTime)
                .list());
    }

    @Override
    public List<Map<String, Object>> listWall(Integer type) {
        return toMaps(lambdaQuery()
                .eq(type != null, WishFeedback::getType, type)
                .orderByDesc(WishFeedback::getCreateTime)
                .list());
    }

    @Override
    public List<Map<String, Object>> listAll(Integer status) {
        UserContext.requireStaff();
        return toMaps(lambdaQuery()
                .eq(status != null, WishFeedback::getStatus, status)
                .orderByDesc(WishFeedback::getCreateTime)
                .list());
    }

    @Override
    public void reply(Long id, String reply) {
        UserContext.requireStaff();
        WishFeedback w = getById(id);
        if (w == null) {
            throw new BizException("这条心愿不存在");
        }
        if (!StringUtils.hasText(reply)) {
            throw new BizException("回复不能是空的");
        }
        w.setReply(reply);
        w.setStatus(1);
        updateById(w);
    }

    @Override
    public void removeMine(Long id) {
        WishFeedback w = getById(id);
        if (w == null) {
            throw new BizException("这条心愿不存在");
        }
        Long me = UserContext.requireUserId();
        if (!me.equals(w.getUserId())) {
            throw new BizException("这条不是你发的");
        }
        if (w.getStatus() != null && w.getStatus() == 1) {
            throw new BizException("店员已经回应了，留着吧");
        }
        removeById(id);
    }

    // ---------- 内部 ----------

    private List<Map<String, Object>> toMaps(List<WishFeedback> list) {
        List<Map<String, Object>> out = new ArrayList<>();
        for (WishFeedback w : list) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", w.getId());
            m.put("userId", w.getUserId());
            SysUser u = sysUserMapper.selectById(w.getUserId());
            m.put("username", u == null ? null : u.getUsername());
            m.put("type", w.getType());
            m.put("title", w.getTitle());
            m.put("content", w.getContent());
            m.put("imgUrl", w.getImgUrl());
            m.put("status", w.getStatus());
            m.put("statusName", (w.getStatus() != null && w.getStatus() == 1) ? "已回应" : "待回应");
            m.put("reply", w.getReply());
            m.put("createTime", w.getCreateTime());
            out.add(m);
        }
        return out;
    }
}
