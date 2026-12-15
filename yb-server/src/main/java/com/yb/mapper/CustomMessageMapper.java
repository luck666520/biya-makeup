package com.yb.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.yb.entity.CustomMessage;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface CustomMessageMapper extends BaseMapper<CustomMessage> {
}
