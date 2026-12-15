package com.yb.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.yb.common.BizException;
import com.yb.common.UserContext;
import com.yb.entity.CustomMessage;
import com.yb.entity.CustomOrder;
import com.yb.entity.SysUser;
import com.yb.mapper.CustomMessageMapper;
import com.yb.mapper.CustomOrderMapper;
import com.yb.mapper.SysUserMapper;
import com.yb.service.AvatarService;
import com.yb.service.CustomService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;

@Service
public class CustomServiceImpl extends ServiceImpl<CustomOrderMapper, CustomOrder> implements CustomService {

    private static final DateTimeFormatter NO_FMT = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    private final SysUserMapper sysUserMapper;
    private final AvatarService avatarService;
    private final CustomMessageMapper messageMapper;

    public CustomServiceImpl(SysUserMapper sysUserMapper,
                             AvatarService avatarService,
                             CustomMessageMapper messageMapper) {
        this.sysUserMapper = sysUserMapper;
        this.avatarService = avatarService;
        this.messageMapper = messageMapper;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public CustomOrder create(CustomOrder order) {
        order.setId(null);
        order.setUserId(UserContext.requireUserId());
        if (!StringUtils.hasText(order.getStyleDesc())) {
            throw new BizException("写一句想要什么风格，不然店员没法给方案");
        }
        if (order.getStyleDesc() != null && order.getStyleDesc().length() > 2000) {
            throw new BizException("需求写得有点长，精简到 2000 字以内");
        }
        if (order.getAvatarId() != null) {
            // 档案必须是自己的，顺带拦住不存在的档案
            avatarService.getOwned(order.getAvatarId());
        }
        if (order.getExpectDate() != null && order.getExpectDate().isBefore(LocalDate.now())) {
            throw new BizException("期望日期不能选今天以前的");
        }
        if (order.getBudget() != null && order.getBudget().compareTo(BigDecimal.ZERO) < 0) {
            throw new BizException("预算不能填负数");
        }
        order.setCustomNo("CN" + LocalDateTime.now().format(NO_FMT)
                + String.format("%03d", ThreadLocalRandom.current().nextInt(1000)));
        order.setCustomType(order.getCustomType() == null ? 2 : order.getCustomType());
        order.setStatus(0);
        order.setAvatarSnapshot(null);
        order.setPlanContent(null);
        order.setQuotePrice(null);
        order.setOrderDate(null);
        order.setTimeSlot(null);
        save(order);
        return getById(order.getId());
    }

    @Override
    public List<Map<String, Object>> listMine(Integer status) {
        Long me = UserContext.requireUserId();
        return toMaps(lambdaQuery()
                .eq(CustomOrder::getUserId, me)
                .eq(status != null, CustomOrder::getStatus, status)
                .orderByDesc(CustomOrder::getCreateTime)
                .list());
    }

    @Override
    public List<Map<String, Object>> listAll(Integer status) {
        UserContext.requireStaff();
        return toMaps(lambdaQuery()
                .eq(status != null, CustomOrder::getStatus, status)
                .orderByDesc(CustomOrder::getCreateTime)
                .list());
    }

    @Override
    public Map<String, Object> detail(Long id) {
        CustomOrder o = getById(id);
        if (o == null) {
            throw new BizException("定制单不存在");
        }
        Integer role = UserContext.role();
        boolean staff = role != null && (role == 2 || role == 3);
        if (!staff && !UserContext.requireUserId().equals(o.getUserId())) {
            throw new BizException("这单不是你的");
        }
        return toMap(o);
    }

    @Override
    public void accept(Long id) {
        UserContext.requireStaff();
        CustomOrder o = mustGet(id);
        if (o.getStatus() != 0) {
            throw new BizException("这单已经受理过了");
        }
        o.setStatus(1);
        updateById(o);
    }

    @Override
    public void quote(Long id, BigDecimal price, String plan, LocalDate orderDate, String timeSlot) {
        UserContext.requireStaff();
        CustomOrder o = mustGet(id);
        if (o.getStatus() == 3) {
            throw new BizException("这单已经完成了，不用再报价");
        }
        if (o.getStatus() == 4) {
            throw new BizException("顾客已经取消，报不了价");
        }
        if (price == null || price.compareTo(BigDecimal.ZERO) <= 0) {
            throw new BizException("报价要填个大于 0 的数");
        }
        if (!StringUtils.hasText(plan)) {
            throw new BizException("方案说明写两句，顾客才知道钱花在哪");
        }
        o.setQuotePrice(price);
        o.setPlanContent(plan);
        o.setOrderDate(orderDate);
        o.setTimeSlot(timeSlot);
        o.setStatus(2);
        updateById(o);
    }

    @Override
    public void finish(Long id) {
        UserContext.requireStaff();
        CustomOrder o = mustGet(id);
        if (o.getStatus() != 2) {
            throw new BizException("只有已报价的单才能标记完成");
        }
        o.setStatus(3);
        updateById(o);
    }

    @Override
    public void cancel(Long id) {
        CustomOrder o = mustGet(id);
        Long me = UserContext.requireUserId();
        if (!me.equals(o.getUserId())) {
            throw new BizException("这单不是你的");
        }
        if (o.getStatus() == 3) {
            throw new BizException("已经完成的定制单不能取消");
        }
        if (o.getStatus() == 4) {
            throw new BizException("这单已经取消过了");
        }
        o.setStatus(4);
        updateById(o);
    }

    @Override
    public CustomMessage addMessage(Long customOrderId, String content, String imgUrl) {
        CustomOrder o = mustGet(customOrderId);
        Long me = UserContext.requireUserId();
        Integer role = UserContext.role();
        boolean staff = role != null && (role == 2 || role == 3);
        if (!staff && !me.equals(o.getUserId())) {
            throw new BizException("这单不是你的");
        }
        if (!StringUtils.hasText(content) && !StringUtils.hasText(imgUrl)) {
            throw new BizException("说点什么再发");
        }
        CustomMessage m = new CustomMessage();
        m.setCustomOrderId(customOrderId);
        m.setSenderId(me);
        m.setSenderType(staff ? 2 : 1);
        m.setContent(content);
        m.setImgUrl(imgUrl);
        m.setIsRead(0);
        messageMapper.insert(m);
        return messageMapper.selectById(m.getId());
    }

    @Override
    public List<Map<String, Object>> listMessages(Long customOrderId) {
        mustGet(customOrderId);
        List<CustomMessage> list = messageMapper.selectList(
                new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<CustomMessage>()
                        .eq(CustomMessage::getCustomOrderId, customOrderId)
                        .orderByAsc(CustomMessage::getCreateTime));
        List<Map<String, Object>> out = new ArrayList<>();
        for (CustomMessage m : list) {
            Map<String, Object> mm = new LinkedHashMap<>();
            mm.put("id", m.getId());
            mm.put("customOrderId", m.getCustomOrderId());
            mm.put("senderType", m.getSenderType());
            mm.put("senderName", senderName(m.getSenderType(), m.getSenderId()));
            mm.put("content", m.getContent());
            mm.put("imgUrl", m.getImgUrl());
            mm.put("createTime", m.getCreateTime());
            out.add(mm);
        }
        return out;
    }

    // ---------- 内部 ----------

    private CustomOrder mustGet(Long id) {
        CustomOrder o = getById(id);
        if (o == null) {
            throw new BizException("定制单不存在");
        }
        return o;
    }

    private String senderName(Integer type, Long senderId) {
        if (type != null && type == 2) {
            return "店员";
        }
        SysUser u = sysUserMapper.selectById(senderId);
        return u == null ? "顾客" : u.getUsername();
    }

    private List<Map<String, Object>> toMaps(List<CustomOrder> list) {
        List<Map<String, Object>> out = new ArrayList<>();
        for (CustomOrder o : list) {
            out.add(toMap(o));
        }
        return out;
    }

    private Map<String, Object> toMap(CustomOrder o) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", o.getId());
        m.put("customNo", o.getCustomNo());
        m.put("userId", o.getUserId());
        SysUser u = sysUserMapper.selectById(o.getUserId());
        m.put("username", u == null ? null : u.getUsername());
        m.put("avatarId", o.getAvatarId());
        m.put("customType", o.getCustomType());
        m.put("scene", o.getScene());
        m.put("styleDesc", o.getStyleDesc());
        m.put("refImg", o.getRefImg());
        m.put("budget", o.getBudget());
        m.put("expectDate", o.getExpectDate());
        m.put("orderDate", o.getOrderDate());
        m.put("timeSlot", o.getTimeSlot());
        m.put("planContent", o.getPlanContent());
        m.put("planImg", o.getPlanImg());
        m.put("quotePrice", o.getQuotePrice());
        m.put("status", o.getStatus());
        m.put("statusName", statusName(o.getStatus()));
        m.put("createTime", o.getCreateTime());
        return m;
    }

    private String statusName(Integer s) {
        if (s == null) {
            return "待受理";
        }
        return switch (s) {
            case 1 -> "沟通中";
            case 2 -> "已报价";
            case 3 -> "已完成";
            case 4 -> "已取消";
            default -> "待受理";
        };
    }
}
