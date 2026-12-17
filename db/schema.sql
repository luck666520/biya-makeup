-- =========================================================
-- 彼雅妆造 数据库脚本
-- MySQL 8.0 以上
-- 执行方式：mysql -u root -p < schema.sql
-- =========================================================

DROP DATABASE IF EXISTS yb_makeup;
CREATE DATABASE yb_makeup DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE yb_makeup;

-- ---------------------------------------------------------
-- 1. 用户表：顾客 / 化妆师 / 店主
-- ---------------------------------------------------------
CREATE TABLE sys_user (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    openid      VARCHAR(64)  DEFAULT NULL COMMENT '微信 openid，顾客唯一标识',
    username    VARCHAR(50)  DEFAULT NULL COMMENT '昵称 / 登录名',
    password    VARCHAR(100) DEFAULT NULL COMMENT '密码（PBKDF2 加盐摘要，由 PasswordUtil 生成），顾客留空走微信登录',
    phone       VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
    role        TINYINT      NOT NULL DEFAULT 1 COMMENT '角色 1顾客 2化妆师 3店主',
    avatar_url  VARCHAR(255) DEFAULT NULL COMMENT '头像',
    is_deleted  TINYINT      NOT NULL DEFAULT 0 COMMENT '0未删 1已删',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_openid (openid),
    UNIQUE KEY uk_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ---------------------------------------------------------
-- 2. 角色档案：一个用户可以建多份
-- ---------------------------------------------------------
CREATE TABLE avatar (
    id           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id      BIGINT       NOT NULL COMMENT '所属用户',
    avatar_name  VARCHAR(50)  NOT NULL COMMENT '角色名称',
    avatar_img   VARCHAR(255) DEFAULT NULL COMMENT '角色参考图',
    style_tag    VARCHAR(100) DEFAULT NULL COMMENT '风格标签，逗号分隔',
    remark       TEXT         COMMENT '角色设定 / 避雷要求 / 过敏说明',
    measure_type TINYINT      NOT NULL DEFAULT 1 COMMENT '1自行测量 2到店测量',
    height       INT          DEFAULT NULL COMMENT '身高 cm',
    head_cir     INT          DEFAULT NULL COMMENT '头围 cm',
    neck_cir     INT          DEFAULT NULL COMMENT '颈围 cm',
    shoulder     INT          DEFAULT NULL COMMENT '肩宽 cm',
    bust         INT          DEFAULT NULL COMMENT '胸围 cm',
    waist        INT          DEFAULT NULL COMMENT '腰围 cm',
    hip          INT          DEFAULT NULL COMMENT '臀围 cm',
    upper_arm    INT          DEFAULT NULL COMMENT '上臂围 cm',
    arm_length   INT          DEFAULT NULL COMMENT '臂长 cm',
    back_length  INT          DEFAULT NULL COMMENT '背长 cm',
    ext_json     JSON         DEFAULT NULL COMMENT '预留扩展字段',
    is_deleted   TINYINT      NOT NULL DEFAULT 0,
    create_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_user (user_id),
    CONSTRAINT fk_avatar_user FOREIGN KEY (user_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色档案';

-- ---------------------------------------------------------
-- 3. 服装分类 / 服装
-- ---------------------------------------------------------
CREATE TABLE clothes_category (
    id            BIGINT      NOT NULL AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL COMMENT '分类名称',
    sort          INT         NOT NULL DEFAULT 0,
    is_deleted    TINYINT     NOT NULL DEFAULT 0,
    create_time   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='服装分类';

CREATE TABLE clothes (
    id           BIGINT       NOT NULL AUTO_INCREMENT,
    category_id  BIGINT       DEFAULT NULL COMMENT '分类 id',
    clothes_name VARCHAR(100) NOT NULL COMMENT '服装名称',
    cover_img    VARCHAR(255) DEFAULT NULL COMMENT '封面图',
    img_list     TEXT         COMMENT '多图，逗号分隔',
    size_info    VARCHAR(100) DEFAULT NULL COMMENT '尺码说明',
    style_tag    VARCHAR(100) DEFAULT NULL COMMENT '风格标签',
    price        DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '租用价',
    description  TEXT         COMMENT '描述',
    status       TINYINT      NOT NULL DEFAULT 0 COMMENT '0空闲 1清洗中 2维修中',
    is_online    TINYINT      NOT NULL DEFAULT 1 COMMENT '0下架 1上架',
    is_deleted   TINYINT      NOT NULL DEFAULT 0,
    create_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_category (category_id),
    CONSTRAINT fk_clothes_category FOREIGN KEY (category_id) REFERENCES clothes_category(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='服装';

-- ---------------------------------------------------------
-- 4. 妆面分类 / 妆面套餐
-- ---------------------------------------------------------
CREATE TABLE makeup_category (
    id            BIGINT      NOT NULL AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL,
    sort          INT         NOT NULL DEFAULT 0,
    is_deleted    TINYINT     NOT NULL DEFAULT 0,
    create_time   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='妆面分类';

CREATE TABLE makeup (
    id          BIGINT        NOT NULL AUTO_INCREMENT,
    category_id BIGINT        DEFAULT NULL,
    makeup_name VARCHAR(100)  NOT NULL COMMENT '套餐名称',
    cover_img   VARCHAR(255)  DEFAULT NULL,
    img_list    TEXT          COMMENT '多图，逗号分隔',
    style_tag   VARCHAR(100)  DEFAULT NULL COMMENT '风格标签',
    duration    INT           DEFAULT NULL COMMENT '预估时长（分钟）',
    price       DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '标价',
    description TEXT          COMMENT '说明',
    is_online   TINYINT       NOT NULL DEFAULT 1,
    is_deleted  TINYINT       NOT NULL DEFAULT 0,
    create_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_category (category_id),
    CONSTRAINT fk_makeup_category FOREIGN KEY (category_id) REFERENCES makeup_category(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='妆面套餐';

-- ---------------------------------------------------------
-- 5. 普通预约订单
-- ---------------------------------------------------------
CREATE TABLE order_info (
    id              BIGINT        NOT NULL AUTO_INCREMENT,
    order_no        VARCHAR(32)   NOT NULL COMMENT '订单号',
    user_id         BIGINT        NOT NULL,
    avatar_id       BIGINT        DEFAULT NULL COMMENT '关联角色档案，可空',
    avatar_snapshot JSON          DEFAULT NULL COMMENT '下单时的档案快照',
    makeup_id       BIGINT        DEFAULT NULL,
    artist_id       BIGINT        DEFAULT NULL COMMENT '指定化妆师',
    order_date      DATE          NOT NULL COMMENT '预约日期',
    time_slot       VARCHAR(30)   NOT NULL COMMENT '时段，如 09:00-11:00',
    amount          DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '订单金额',
    status          TINYINT       NOT NULL DEFAULT 0 COMMENT '0待审核 1已确认 2已改期 3已完成 4已取消 5已驳回',
    remark          TEXT          COMMENT '顾客备注',
    reject_reason   VARCHAR(255)  DEFAULT NULL COMMENT '驳回理由',
    is_deleted      TINYINT       NOT NULL DEFAULT 0,
    create_time     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_order_no (order_no),
    KEY idx_user (user_id),
    KEY idx_slot (order_date, time_slot),
    CONSTRAINT fk_order_user FOREIGN KEY (user_id) REFERENCES sys_user(id),
    CONSTRAINT fk_order_avatar FOREIGN KEY (avatar_id) REFERENCES avatar(id),
    CONSTRAINT fk_order_makeup FOREIGN KEY (makeup_id) REFERENCES makeup(id),
    CONSTRAINT fk_order_artist FOREIGN KEY (artist_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='普通预约订单';

CREATE TABLE order_clothes (
    id          BIGINT   NOT NULL AUTO_INCREMENT,
    order_id    BIGINT   NOT NULL,
    clothes_id  BIGINT   NOT NULL,
    is_deleted  TINYINT  NOT NULL DEFAULT 0,
    create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_order (order_id),
    KEY idx_clothes (clothes_id),
    CONSTRAINT fk_oc_order FOREIGN KEY (order_id) REFERENCES order_info(id),
    CONSTRAINT fk_oc_clothes FOREIGN KEY (clothes_id) REFERENCES clothes(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单-服装关联';

-- ---------------------------------------------------------
-- 6. 定制妆造订单
-- ---------------------------------------------------------
CREATE TABLE custom_order (
    id              BIGINT        NOT NULL AUTO_INCREMENT,
    custom_no       VARCHAR(32)   NOT NULL COMMENT '定制单号',
    user_id         BIGINT        NOT NULL,
    avatar_id       BIGINT        DEFAULT NULL,
    avatar_snapshot JSON          DEFAULT NULL,
    custom_type     TINYINT       NOT NULL DEFAULT 2 COMMENT '1仅妆面 2整套妆造',
    scene           VARCHAR(100)  DEFAULT NULL COMMENT '使用场景',
    style_desc      TEXT          COMMENT '风格描述 / 需求说明',
    ref_img         VARCHAR(500)  DEFAULT NULL COMMENT '参考图，逗号分隔',
    budget          DECIMAL(10,2) DEFAULT NULL COMMENT '预算',
    expect_date     DATE          DEFAULT NULL COMMENT '期望日期',
    order_date      DATE          DEFAULT NULL COMMENT '定稿后的实际档期',
    time_slot       VARCHAR(30)   DEFAULT NULL,
    plan_content    TEXT          COMMENT '店家方案说明',
    plan_img        VARCHAR(500)  DEFAULT NULL COMMENT '方案图，逗号分隔',
    quote_price     DECIMAL(10,2) DEFAULT NULL COMMENT '报价',
    status          TINYINT       NOT NULL DEFAULT 0 COMMENT '0待出方案 1待顾客确认 2修改中 3已定稿 4已完成 5已关闭',
    is_deleted      TINYINT       NOT NULL DEFAULT 0,
    create_time     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_custom_no (custom_no),
    KEY idx_user (user_id),
    CONSTRAINT fk_custom_user FOREIGN KEY (user_id) REFERENCES sys_user(id),
    CONSTRAINT fk_custom_avatar FOREIGN KEY (avatar_id) REFERENCES avatar(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='定制妆造订单';

CREATE TABLE custom_order_clothes (
    id              BIGINT   NOT NULL AUTO_INCREMENT,
    custom_order_id BIGINT   NOT NULL,
    clothes_id      BIGINT   NOT NULL,
    is_deleted      TINYINT  NOT NULL DEFAULT 0,
    create_time     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_custom (custom_order_id),
    CONSTRAINT fk_coc_custom FOREIGN KEY (custom_order_id) REFERENCES custom_order(id),
    CONSTRAINT fk_coc_clothes FOREIGN KEY (clothes_id) REFERENCES clothes(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='定制单-服装关联';

CREATE TABLE custom_message (
    id              BIGINT       NOT NULL AUTO_INCREMENT,
    custom_order_id BIGINT       NOT NULL,
    sender_id       BIGINT       NOT NULL,
    sender_type     TINYINT      NOT NULL COMMENT '1顾客 2店家',
    content         TEXT         COMMENT '文字内容',
    img_url         VARCHAR(255) DEFAULT NULL COMMENT '附图',
    is_read         TINYINT      NOT NULL DEFAULT 0,
    is_deleted      TINYINT      NOT NULL DEFAULT 0,
    create_time     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_custom (custom_order_id),
    CONSTRAINT fk_msg_custom FOREIGN KEY (custom_order_id) REFERENCES custom_order(id),
    CONSTRAINT fk_msg_sender FOREIGN KEY (sender_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='定制沟通留言';

-- ---------------------------------------------------------
-- 7. 心愿反馈
-- ---------------------------------------------------------
CREATE TABLE wish_feedback (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    user_id     BIGINT       NOT NULL,
    type        TINYINT      NOT NULL DEFAULT 1 COMMENT '1想要妆面 2想要服装',
    title       VARCHAR(100) NOT NULL,
    content     TEXT         COMMENT '需求描述',
    img_url     VARCHAR(255) DEFAULT NULL COMMENT '参考图',
    status      TINYINT      NOT NULL DEFAULT 0 COMMENT '0待处理 1计划上新 2已上新 3暂不上新',
    reply       TEXT         COMMENT '商家回复',
    is_deleted  TINYINT      NOT NULL DEFAULT 0,
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_user (user_id),
    CONSTRAINT fk_wish_user FOREIGN KEY (user_id) REFERENCES sys_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='心愿反馈';

-- ---------------------------------------------------------
-- 8. 字典表：风格标签、测量项、状态等都可配
-- ---------------------------------------------------------
CREATE TABLE sys_dict (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    dict_type   VARCHAR(50)  NOT NULL COMMENT '字典类型，如 style_tag',
    dict_code   VARCHAR(50)  NOT NULL COMMENT '编码',
    dict_label  VARCHAR(100) NOT NULL COMMENT '显示名',
    sort        INT          NOT NULL DEFAULT 0,
    is_deleted  TINYINT      NOT NULL DEFAULT 0,
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_type (dict_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='字典';

-- ---------------------------------------------------------
-- 初始数据
-- ---------------------------------------------------------
-- 账号初始口令统一为 123456，库里存的是 PBKDF2 加盐摘要，不是明文
-- 格式：pbkdf2$迭代次数$盐(Base64)$哈希(Base64)
INSERT INTO sys_user (username, password, role, phone) VALUES
('admin',   'pbkdf2$12000$+ypgMl1kk7m1nvcqnzHoag==$VzJG289PiStrEXZbj1+FwOCCuMU0IH4MyLa2rFpQIHY=', 3, NULL),
('owner',   'pbkdf2$12000$+ypgMl1kk7m1nvcqnzHoag==$VzJG289PiStrEXZbj1+FwOCCuMU0IH4MyLa2rFpQIHY=', 3, '13900000001'),
('xiaomei', 'pbkdf2$12000$+ypgMl1kk7m1nvcqnzHoag==$VzJG289PiStrEXZbj1+FwOCCuMU0IH4MyLa2rFpQIHY=', 1, '13900000002'),
('xiaoya',  'pbkdf2$12000$+ypgMl1kk7m1nvcqnzHoag==$VzJG289PiStrEXZbj1+FwOCCuMU0IH4MyLa2rFpQIHY=', 1, '13800138000'),
('yang',    'pbkdf2$12000$+ypgMl1kk7m1nvcqnzHoag==$VzJG289PiStrEXZbj1+FwOCCuMU0IH4MyLa2rFpQIHY=', 1, '19189741036');

INSERT INTO clothes_category (category_name, sort) VALUES
('汉服', 1), ('旗袍', 2), ('轻婚纱', 3), ('日常写真', 4), ('港风复古', 5), ('甜酷辣妹', 6);

INSERT INTO makeup_category (category_name, sort) VALUES
('清透日常', 1), ('古风氛围', 2), ('复古港风', 3), ('写真精致', 4), ('甜酷创意', 5);

INSERT INTO sys_dict (dict_type, dict_code, dict_label, sort) VALUES
('style_tag', 'hanfu', '古风', 1),
('style_tag', 'guofeng', '国风', 2),
('style_tag', 'gangfeng', '港风复古', 3),
('style_tag', 'tianku', '甜酷', 4),
('style_tag', 'cos', '角色扮演', 5),
('measure_item', 'height', '身高', 1),
('measure_item', 'head_cir', '头围', 2),
('measure_item', 'shoulder', '肩宽', 3),
('measure_item', 'bust', '胸围', 4),
('measure_item', 'waist', '腰围', 5);

-- 服装：6 件，汉服 / 旗袍 / 轻婚纱 / 日常 / 港风 / 甜酷 各一件
-- 租用价按“一套一档期”计，单位元；img_list 用英文逗号分隔多张图，第一张是封面
INSERT INTO `clothes` (`id`, `category_id`, `clothes_name`, `cover_img`, `img_list`, `size_info`, `style_tag`, `price`, `description`, `status`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (1,1,'明制交领襦裙','/img/hanfu1.jpg','/img/hanfu1.jpg,/img/hanfu1_d1.jpg','S/M/L','古风',168.00,NULL,0,1,0,'2026-12-14 09:43:23','2026-12-16 08:36:19');
INSERT INTO `clothes` (`id`, `category_id`, `clothes_name`, `cover_img`, `img_list`, `size_info`, `style_tag`, `price`, `description`, `status`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (2,2,'墨绿丝绒旗袍','/img/qipao1.jpg','/img/qipao1.jpg,/img/qipao1_d1.jpg','S/M/L','港风;复古',198.00,NULL,0,1,0,'2026-12-14 09:44:34','2026-12-16 08:36:19');
INSERT INTO `clothes` (`id`, `category_id`, `clothes_name`, `cover_img`, `img_list`, `size_info`, `style_tag`, `price`, `description`, `status`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (3,3,'白纱长裙','/img/white1.jpg','/img/white1.jpg,/img/white1_d1.jpg','S/M','轻婚纱',268.00,NULL,0,1,0,'2026-12-15 14:36:21','2026-12-16 08:36:19');
INSERT INTO `clothes` (`id`, `category_id`, `clothes_name`, `cover_img`, `img_list`, `size_info`, `style_tag`, `price`, `description`, `status`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (7,4,'法式白衬衫米色半裙','/img/daily1.jpg','/img/daily1.jpg,/img/daily1_d1.jpg','S/M/L','日系;清新',128.00,'棉质宽松衬衫配亚麻半裙，适合白天外景，配乐福鞋更利落',0,1,0,'2026-12-15 17:12:14','2026-12-16 08:36:19');
INSERT INTO `clothes` (`id`, `category_id`, `clothes_name`, `cover_img`, `img_list`, `size_info`, `style_tag`, `price`, `description`, `status`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (8,5,'墨红碎花吊带长裙','/img/retro1.jpg','/img/retro1.jpg,/img/retro1_d1.jpg','S/M/L','港风;复古',158.00,'深红底小碎花，垂坠雪纺，配大波浪卷发与红唇最有九十年代感',0,1,0,'2026-12-15 17:12:14','2026-12-16 08:36:19');
INSERT INTO `clothes` (`id`, `category_id`, `clothes_name`, `cover_img`, `img_list`, `size_info`, `style_tag`, `price`, `description`, `status`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (9,6,'黑针织短上衣配工装裤','/img/cool1.jpg','/img/cool1.jpg,/img/cool1_d1.jpg','S/M','甜酷;街头',138.00,'短款修身针织衫配多口袋工装阔腿裤，配马丁靴，适合夜景街头',0,1,0,'2026-12-15 17:12:14','2026-12-16 08:36:19');

-- 妆面套餐：5 套，覆盖五个妆面分类
-- duration 为服务时长（分钟），price 为单次价格（元）
INSERT INTO `makeup` (`id`, `category_id`, `makeup_name`, `cover_img`, `img_list`, `style_tag`, `duration`, `price`, `description`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (1,2,'唐风复原妆','/img/mk1.jpg','/img/mk1.jpg,/img/mk1_d1.jpg','古风',90,368.00,NULL,1,0,'2026-12-14 09:43:30','2026-12-15 16:09:46');
INSERT INTO `makeup` (`id`, `category_id`, `makeup_name`, `cover_img`, `img_list`, `style_tag`, `duration`, `price`, `description`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (3,1,'清透裸光日常妆','/img/mk2.jpg','/img/mk2.jpg,/img/mk2_d1.jpg','清透;日常',60,268.00,'裸感底妆加淡粉唇，适合通勤、证件照、日常外景',1,0,'2026-12-15 17:12:14','2026-12-15 17:12:14');
INSERT INTO `makeup` (`id`, `category_id`, `makeup_name`, `cover_img`, `img_list`, `style_tag`, `duration`, `price`, `description`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (4,3,'港风红唇妆','/img/mk3.jpg','/img/mk3.jpg,/img/mk3_d1.jpg','港风;复古',90,328.00,'挑眉粗眉、正红哑光唇、微挑眼线，配卷发造型',1,0,'2026-12-15 17:12:14','2026-12-15 17:12:14');
INSERT INTO `makeup` (`id`, `category_id`, `makeup_name`, `cover_img`, `img_list`, `style_tag`, `duration`, `price`, `description`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (5,4,'写真立体精妆','/img/mk4.jpg','/img/mk4.jpg,/img/mk4_d1.jpg','写真;精致',100,398.00,'立体修容加蜜桃腮红，缎面裸粉唇，适合精修写真',1,0,'2026-12-15 17:12:14','2026-12-15 17:12:14');
INSERT INTO `makeup` (`id`, `category_id`, `makeup_name`, `cover_img`, `img_list`, `style_tag`, `duration`, `price`, `description`, `is_online`, `is_deleted`, `create_time`, `update_time`) VALUES (6,5,'亮片甜酷妆','/img/mk5.jpg','/img/mk5.jpg,/img/mk5_d1.jpg','甜酷;创意',120,428.00,'眼尾细闪亮片加渐变唇，适合夜拍与舞台感写真',1,0,'2026-12-15 17:12:14','2026-12-15 17:12:14');

-- 角色档案：2 份演示数据，分属 xiaomei(id 5) 与 yang(id 3)
-- measure_type 1 自行测量 2 到店测量
INSERT INTO `avatar` (`id`, `user_id`, `avatar_name`, `avatar_img`, `style_tag`, `remark`, `measure_type`, `height`, `head_cir`, `neck_cir`, `shoulder`, `bust`, `waist`, `hip`, `upper_arm`, `arm_length`, `back_length`, `ext_json`, `is_deleted`, `create_time`, `update_time`) VALUES (2,5,'沈三白',NULL,'古风,清冷,书卷气','要清冷书卷气，不要浓艳',1,160,NULL,NULL,NULL,88,68,92,NULL,NULL,NULL,NULL,0,'2026-12-15 15:24:15','2026-12-15 15:24:42');
INSERT INTO `avatar` (`id`, `user_id`, `avatar_name`, `avatar_img`, `style_tag`, `remark`, `measure_type`, `height`, `head_cir`, `neck_cir`, `shoulder`, `bust`, `waist`, `hip`, `upper_arm`, `arm_length`, `back_length`, `ext_json`, `is_deleted`, `create_time`, `update_time`) VALUES (4,3,'黛玉','','古风','',1,157,NULL,NULL,39,85,75,92,NULL,NULL,NULL,NULL,0,'2026-12-15 16:26:30','2026-12-15 16:26:30');
