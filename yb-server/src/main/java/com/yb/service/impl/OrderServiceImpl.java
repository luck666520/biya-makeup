package com.yb.service.impl;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.yb.common.BizException;
import com.yb.common.UserContext;
import com.yb.dto.OrderCreateDTO;
import com.yb.entity.Avatar;
import com.yb.entity.Clothes;
import com.yb.entity.Makeup;
import com.yb.entity.OrderClothes;
import com.yb.entity.OrderInfo;
import com.yb.entity.SysUser;
import com.yb.mapper.OrderClothesMapper;
import com.yb.mapper.OrderInfoMapper;
import com.yb.mapper.SysUserMapper;
import com.yb.service.AvatarService;
import com.yb.service.ClothesService;
import com.yb.service.MakeupService;
import com.yb.service.OrderService;
import com.yb.vo.OrderVO;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.concurrent.ThreadLocalRandom;

@Service
public class OrderServiceImpl extends ServiceImpl<OrderInfoMapper, OrderInfo> implements OrderService {

    private static final DateTimeFormatter NO_FMT = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    private final OrderClothesMapper orderClothesMapper;
    private final ClothesService clothesService;
    private final MakeupService makeupService;
    private final AvatarService avatarService;
    private final SysUserMapper sysUserMapper;
    private final ObjectMapper objectMapper;

    public OrderServiceImpl(OrderClothesMapper orderClothesMapper,
                            ClothesService clothesService,
                            MakeupService makeupService,
                            AvatarService avatarService,
                            SysUserMapper sysUserMapper,
                            ObjectMapper objectMapper) {
        this.orderClothesMapper = orderClothesMapper;
        this.clothesService = clothesService;
        this.makeupService = makeupService;
        this.avatarService = avatarService;
        this.sysUserMapper = sysUserMapper;
        this.objectMapper = objectMapper;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public OrderVO create(OrderCreateDTO dto) {
        Long userId = UserContext.requireUserId();
        LocalDate date = dto.getOrderDate();
        String slot = dto.getTimeSlot() == null ? "" : dto.getTimeSlot().trim();

        if (date.isBefore(LocalDate.now())) {
            throw new BizException("预约日期不能选今天以前的");
        }
        if (slot.isEmpty()) {
            throw new BizException("请选择预约时段");
        }

        // 服装去重，顺序保留
        Set<Long> idSet = new LinkedHashSet<>();
        if (dto.getClothesIds() != null) {
            dto.getClothesIds().stream().filter(Objects::nonNull).forEach(idSet::add);
        }
        if (idSet.isEmpty() && dto.getMakeupId() == null) {
            throw new BizException("至少选一件服装或者一个妆面，不能空着手下单");
        }

        // 角色档案必须是自己的
        Avatar avatar = null;
        if (dto.getAvatarId() != null) {
            avatar = avatarService.getOwned(dto.getAvatarId());
        }

        // 服装逐件校验：存在、上架、空闲、该时段没被占
        List<Clothes> clothesList = new ArrayList<>();
        for (Long clothesId : idSet) {
            Clothes c = clothesService.getById(clothesId);
            if (c == null) {
                throw new BizException("有一件服装找不到了，刷新页面重新选");
            }
            if (c.getIsOnline() == null || c.getIsOnline() != 1) {
                throw new BizException("「" + c.getClothesName() + "」还没上架，暂时不能约");
            }
            if (c.getStatus() != null && c.getStatus() != 0) {
                throw new BizException("「" + c.getClothesName() + "」正在清洗或维修，换一件或者换个时间");
            }
            if (orderClothesMapper.countClothesConflict(clothesId, date, slot) > 0) {
                throw new BizException("「" + c.getClothesName() + "」这个时段已经被约走了，换个时段试试");
            }
            clothesList.add(c);
        }

        // 妆面校验
        Makeup makeup = null;
        if (dto.getMakeupId() != null) {
            makeup = makeupService.getById(dto.getMakeupId());
            if (makeup == null) {
                throw new BizException("这个妆面套餐不存在");
            }
            if (makeup.getIsOnline() == null || makeup.getIsOnline() != 1) {
                throw new BizException("这个妆面还没上架，暂时不能约");
            }
            if (makeup.getPrice() == null || makeup.getPrice().compareTo(BigDecimal.ZERO) <= 0) {
                throw new BizException("这个妆面还没定价，暂时不能约");
            }
        }

        // 金额 = 妆面价 + 所选服装的租用价（没定价的服装按 0 计，只在到店结算）
        BigDecimal amount = makeup == null || makeup.getPrice() == null ? BigDecimal.ZERO : makeup.getPrice();
        for (Clothes c : clothesList) {
            if (c.getPrice() != null && c.getPrice().compareTo(BigDecimal.ZERO) > 0) {
                amount = amount.add(c.getPrice());
            }
        }

        OrderInfo order = new OrderInfo();
        order.setOrderNo(genOrderNo());
        order.setUserId(userId);
        order.setAvatarId(avatar == null ? null : avatar.getId());
        order.setAvatarSnapshot(avatar == null ? null : snapshot(avatar));
        order.setMakeupId(makeup == null ? null : makeup.getId());
        order.setOrderDate(date);
        order.setTimeSlot(slot);
        order.setAmount(amount);
        order.setStatus(0);
        order.setRemark(dto.getRemark());
        save(order);

        for (Clothes c : clothesList) {
            OrderClothes oc = new OrderClothes();
            oc.setOrderId(order.getId());
            oc.setClothesId(c.getId());
            orderClothesMapper.insert(oc);
        }

        return detail(order.getId());
    }

    @Override
    public List<OrderVO> listMine(Integer status) {
        Long userId = UserContext.requireUserId();
        List<OrderInfo> list = lambdaQuery()
                .eq(OrderInfo::getUserId, userId)
                .eq(status != null, OrderInfo::getStatus, status)
                .orderByDesc(OrderInfo::getCreateTime)
                .list();
        return list.stream().map(this::toVO).toList();
    }

    @Override
    public OrderVO detail(Long id) {
        OrderInfo order = getById(id);
        if (order == null) {
            throw new BizException("订单不存在");
        }
        Long me = UserContext.requireUserId();
        if (!order.getUserId().equals(me) && !isStaff()) {
            throw new BizException("这个订单不是你的");
        }
        return toVO(order);
    }

    @Override
    public void cancel(Long id) {
        OrderInfo order = getById(id);
        if (order == null) {
            throw new BizException("订单不存在");
        }
        if (!order.getUserId().equals(UserContext.requireUserId())) {
            throw new BizException("这个订单不是你的");
        }
        int s = order.getStatus() == null ? 0 : order.getStatus();
        if (s == 3) {
            throw new BizException("已完成的订单不能取消");
        }
        if (s == 4) {
            throw new BizException("这单已经取消过了");
        }
        if (s == 5) {
            throw new BizException("这单已经被驳回，不需要再取消");
        }
        if (order.getOrderDate() != null && order.getOrderDate().isBefore(LocalDate.now())) {
            throw new BizException("已经过了预约日期，取消请联系店家");
        }
        changeStatus(id, 4, null);
    }

    @Override
    public List<OrderVO> listAll(Integer status) {
        UserContext.requireStaff();
        List<OrderInfo> list = lambdaQuery()
                .eq(status != null, OrderInfo::getStatus, status)
                .orderByDesc(OrderInfo::getCreateTime)
                .list();
        return list.stream().map(this::toVO).toList();
    }

    @Override
    public void confirm(Long id) {
        UserContext.requireStaff();
        OrderInfo order = mustGet(id);
        int s = order.getStatus() == null ? 0 : order.getStatus();
        if (s != 0 && s != 2) {
            throw new BizException("只有待审核或已改期的订单可以确认");
        }
        changeStatus(id, 1, null);
    }

    @Override
    public void reject(Long id, String reason) {
        UserContext.requireStaff();
        if (!StringUtils.hasText(reason)) {
            throw new BizException("驳回要写个理由，方便顾客知道怎么改");
        }
        OrderInfo order = mustGet(id);
        int s = order.getStatus() == null ? 0 : order.getStatus();
        if (s != 0 && s != 2) {
            throw new BizException("只有待审核或已改期的订单可以驳回");
        }
        changeStatus(id, 5, reason.trim());
    }

    @Override
    public void finish(Long id) {
        UserContext.requireStaff();
        OrderInfo order = mustGet(id);
        if (order.getStatus() == null || order.getStatus() != 1) {
            throw new BizException("只有已确认的订单可以标记完成");
        }
        changeStatus(id, 3, null);
    }

    // ---------------- 内部 ----------------

    private OrderInfo mustGet(Long id) {
        OrderInfo order = getById(id);
        if (order == null) {
            throw new BizException("订单不存在");
        }
        return order;
    }

    private void changeStatus(Long id, int status, String rejectReason) {
        OrderInfo up = new OrderInfo();
        up.setId(id);
        up.setStatus(status);
        if (rejectReason != null) {
            up.setRejectReason(rejectReason);
        }
        updateById(up);
    }

    private boolean isStaff() {
        Integer role = UserContext.role();
        return role != null && (role == 2 || role == 3);
    }

    private String genOrderNo() {
        return "YB" + LocalDateTime.now().format(NO_FMT) + ThreadLocalRandom.current().nextInt(100, 1000);
    }

    /** 下单时把档案关键信息存一份，之后档案改了也不影响这单 */
    private String snapshot(Avatar a) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("avatarName", a.getAvatarName());
        m.put("styleTag", a.getStyleTag());
        m.put("measureType", a.getMeasureType());
        m.put("height", a.getHeight());
        m.put("bust", a.getBust());
        m.put("waist", a.getWaist());
        m.put("hip", a.getHip());
        m.put("remark", a.getRemark());
        try {
            return objectMapper.writeValueAsString(m);
        } catch (Exception e) {
            return null;
        }
    }

    private OrderVO toVO(OrderInfo order) {
        OrderVO vo = new OrderVO();
        vo.setId(order.getId());
        vo.setOrderNo(order.getOrderNo());
        vo.setUserId(order.getUserId());
        vo.setAvatarId(order.getAvatarId());
        vo.setMakeupId(order.getMakeupId());
        vo.setArtistId(order.getArtistId());
        vo.setOrderDate(order.getOrderDate());
        vo.setTimeSlot(order.getTimeSlot());
        vo.setAmount(order.getAmount());
        vo.setStatus(order.getStatus());
        vo.setStatusName(statusName(order.getStatus()));
        vo.setRemark(order.getRemark());
        vo.setRejectReason(order.getRejectReason());
        vo.setCreateTime(order.getCreateTime());

        if (order.getAvatarId() != null) {
            Avatar a = avatarService.getById(order.getAvatarId());
            vo.setAvatarName(a == null ? "档案已删除" : a.getAvatarName());
        }
        if (order.getMakeupId() != null) {
            Makeup m = makeupService.getById(order.getMakeupId());
            if (m != null) {
                vo.setMakeupName(m.getMakeupName());
                vo.setMakeupPrice(m.getPrice());
            }
        }
        SysUser u = sysUserMapper.selectById(order.getUserId());
        vo.setUsername(u == null ? null : u.getUsername());

        List<Long> ids = orderClothesMapper.listClothesIds(order.getId());
        if (ids != null && !ids.isEmpty()) {
            vo.setClothesList(clothesService.listByIds(ids));
        } else {
            vo.setClothesList(List.of());
        }
        return vo;
    }

    @Override
    public Map<String, Object> slots(LocalDate date) {
        if (date == null) {
            throw new BizException("要指定查哪一天");
        }
        if (date.isBefore(LocalDate.now())) {
            throw new BizException("这是已经过去的日期了");
        }
        // 待审核、已确认、已改期都算占着档期
        List<OrderInfo> orders = lambdaQuery()
                .eq(OrderInfo::getOrderDate, date)
                .in(OrderInfo::getStatus, 0, 1, 2)
                .list();

        Map<String, Integer> countBySlot = new LinkedHashMap<>();
        Map<String, Set<Long>> clothesBySlot = new LinkedHashMap<>();
        Map<String, Set<Long>> makeupBySlot = new LinkedHashMap<>();

        for (OrderInfo o : orders) {
            String s = o.getTimeSlot() == null ? "" : o.getTimeSlot().trim();
            if (s.isEmpty()) {
                continue;
            }
            countBySlot.merge(s, 1, Integer::sum);
            Set<Long> cs = clothesBySlot.computeIfAbsent(s, k -> new LinkedHashSet<>());
            List<Long> ids = orderClothesMapper.listClothesIds(o.getId());
            if (ids != null) {
                cs.addAll(ids);
            }
            if (o.getMakeupId() != null) {
                makeupBySlot.computeIfAbsent(s, k -> new LinkedHashSet<>()).add(o.getMakeupId());
            }
        }

        List<Map<String, Object>> list = new ArrayList<>();
        for (Map.Entry<String, Integer> e : countBySlot.entrySet()) {
            String s = e.getKey();
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("timeSlot", s);
            m.put("count", e.getValue());
            Set<Long> cs = clothesBySlot.get(s);
            m.put("clothesIds", cs == null ? List.of() : new ArrayList<>(cs));
            Set<Long> ms = makeupBySlot.get(s);
            m.put("makeupIds", ms == null ? List.of() : new ArrayList<>(ms));
            list.add(m);
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("date", date.toString());
        result.put("slots", list);
        return result;
    }

    private String statusName(Integer status) {
        if (status == null) {
            return "待审核";
        }
        return switch (status) {
            case 1 -> "已确认";
            case 2 -> "已改期";
            case 3 -> "已完成";
            case 4 -> "已取消";
            case 5 -> "已驳回";
            default -> "待审核";
        };
    }
}
