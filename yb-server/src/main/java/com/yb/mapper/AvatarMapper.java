package com.yb.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yb.entity.Avatar;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface AvatarMapper extends BaseMapper<Avatar> {

    /** 未完成的普通订单里，绑定了这份档案的数量 */
    @Select("select count(*) from order_info where avatar_id = #{id} and is_deleted = 0 and status in (0,1,2)")
    int countUnfinishedOrders(@Param("id") Long id);

    /** 未完成的定制订单里，绑定了这份档案的数量 */
    @Select("select count(*) from custom_order where avatar_id = #{id} and is_deleted = 0 and status in (0,1,2,3)")
    int countUnfinishedCustoms(@Param("id") Long id);
}
