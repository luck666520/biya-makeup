package com.yb.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yb.entity.Makeup;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface MakeupMapper extends BaseMapper<Makeup> {

    /** 这个套餐上还有多少条没走完的订单 */
    @Select("SELECT COUNT(1) FROM order_info " +
            "WHERE makeup_id = #{makeupId} AND is_deleted = 0 AND status IN (0,1,2)")
    int countUnfinishedOrders(@Param("makeupId") Long makeupId);
}
