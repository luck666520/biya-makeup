package com.yb.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDate;
import java.util.List;

/**
 * 顾客下单入参
 */
@Data
public class OrderCreateDTO {

    @NotNull(message = "请选择预约日期")
    private LocalDate orderDate;

    @NotBlank(message = "请选择预约时段")
    @Size(max = 30, message = "时段写得太长了")
    private String timeSlot;

    /** 用哪份角色档案，可以不选 */
    private Long avatarId;

    /** 选的妆面套餐，可以不选 */
    private Long makeupId;

    /** 选的服装，可以多件 */
    private List<Long> clothesIds;

    @Size(max = 500, message = "备注最多 500 字")
    private String remark;
}
