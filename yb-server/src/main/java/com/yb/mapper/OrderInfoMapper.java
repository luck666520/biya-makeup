package com.yb.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yb.entity.OrderInfo;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDate;

@Mapper
public interface OrderInfoMapper extends BaseMapper<OrderInfo> {

    /** 同一化妆师在同一时段有几张还没结束的单 */
    @Select("select count(*) from order_info " +
            "where is_deleted = 0 and artist_id = #{artistId} " +
            "  and order_date = #{date} and time_slot = #{slot} " +
            "  and status in (0, 1, 2)")
    int countArtistConflict(@Param("artistId") Long artistId,
                            @Param("date") LocalDate date,
                            @Param("slot") String slot);
}
