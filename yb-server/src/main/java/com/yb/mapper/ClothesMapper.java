package com.yb.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yb.entity.Clothes;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface ClothesMapper extends BaseMapper<Clothes> {

    /** 这件衣服上还有多少条没走完的订单（普通单 + 定制单） */
    @Select("SELECT (" +
            "  SELECT COUNT(1) FROM order_clothes oc " +
            "  JOIN order_info oi ON oi.id = oc.order_id " +
            "  WHERE oc.clothes_id = #{clothesId} AND oc.is_deleted = 0 AND oi.is_deleted = 0 " +
            "  AND oi.status IN (0,1,2)" +
            ") + (" +
            "  SELECT COUNT(1) FROM custom_order_clothes cc " +
            "  JOIN custom_order co ON co.id = cc.custom_order_id " +
            "  WHERE cc.clothes_id = #{clothesId} AND cc.is_deleted = 0 AND co.is_deleted = 0 " +
            "  AND co.status IN (0,1,2,3)" +
            ")")
    int countUnfinishedOrders(@Param("clothesId") Long clothesId);
}
