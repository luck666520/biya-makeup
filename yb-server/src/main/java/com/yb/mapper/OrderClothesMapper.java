package com.yb.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yb.entity.OrderClothes;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDate;
import java.util.List;

@Mapper
public interface OrderClothesMapper extends BaseMapper<OrderClothes> {

    /** 这件衣服在同一天同一时段被几张还没结束的单占着 */
    @Select("select count(*) from order_clothes oc " +
            "join order_info o on o.id = oc.order_id " +
            "where oc.is_deleted = 0 and o.is_deleted = 0 " +
            "  and oc.clothes_id = #{clothesId} " +
            "  and o.order_date = #{date} and o.time_slot = #{slot} " +
            "  and o.status in (0, 1, 2)")
    int countClothesConflict(@Param("clothesId") Long clothesId,
                             @Param("date") LocalDate date,
                             @Param("slot") String slot);

    /** 某个订单带了哪些衣服 id */
    @Select("select clothes_id from order_clothes where is_deleted = 0 and order_id = #{orderId}")
    List<Long> listClothesIds(@Param("orderId") Long orderId);
}
