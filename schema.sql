-- =============================================================
-- 杭电校园 7-Eleven 临期食品动态折扣与库存管理系统
-- 数据库建表脚本  schema.sql
-- MySQL 8.0 / InnoDB / utf8mb4
-- 版本：V1.0  日期：2026-12-11
-- 共 16 张表：商品主数据3 + 批次库存3 + 折扣2 + 销售2 + 报损2 + 支撑4
-- =============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `hdu_711_expiry`
  DEFAULT CHARSET utf8mb4 COLLATE utf8mb4_general_ci;
USE `hdu_711_expiry`;

-- -------------------------------------------------------------
-- 1. 商品类别
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_category`;
CREATE TABLE `t_category` (
  `category_id`    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '类别ID',
  `category_name`  VARCHAR(50)     NOT NULL COMMENT '类别名称',
  `is_short_shelf` TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否短保(1=短保,折扣管理重点)',
  `sort_no`        INT             NOT NULL DEFAULT 0 COMMENT '排序号',
  `status`         TINYINT         NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  PRIMARY KEY (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品类别表';

-- -------------------------------------------------------------
-- 2. 供应商
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_supplier`;
CREATE TABLE `t_supplier` (
  `supplier_id`   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '供应商ID',
  `supplier_name` VARCHAR(100)    NOT NULL COMMENT '供应商名称',
  `contact`       VARCHAR(50)     DEFAULT NULL COMMENT '联系人',
  `phone`         VARCHAR(20)     DEFAULT NULL COMMENT '联系电话',
  `status`        TINYINT         NOT NULL DEFAULT 1 COMMENT '1合作中 0已终止',
  PRIMARY KEY (`supplier_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='供应商表';

-- -------------------------------------------------------------
-- 3. 商品
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_product`;
CREATE TABLE `t_product` (
  `prod_id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '商品ID',
  `prod_code`          VARCHAR(32)     NOT NULL COMMENT '商品编码/条码',
  `prod_name`          VARCHAR(100)    NOT NULL COMMENT '商品名称',
  `category_id`        BIGINT UNSIGNED NOT NULL COMMENT '类别ID',
  `supplier_id`        BIGINT UNSIGNED DEFAULT NULL COMMENT '默认供应商ID',
  `spec`               VARCHAR(50)     DEFAULT NULL COMMENT '规格',
  `unit`               VARCHAR(10)     NOT NULL DEFAULT '件' COMMENT '单位',
  `orig_price`         DECIMAL(10,2)   NOT NULL COMMENT '原价(零售价)',
  `purchase_price`     DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '参考进价',
  `shelf_life_days`    INT             NOT NULL COMMENT '保质期(天)',
  `storage_cond`       VARCHAR(50)     DEFAULT '常温' COMMENT '贮存条件',
  `warn_qty`           INT             NOT NULL DEFAULT 5 COMMENT '库存预警阈值',
  `advance_stop_hours` DECIMAL(5,1)    NOT NULL DEFAULT 0.0 COMMENT '提前停售小时数(0=按到期日)',
  `discount_enabled`   TINYINT(1)      NOT NULL DEFAULT 1 COMMENT '是否参与临期动态折扣',
  `near_area_flag`     TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否临期专区陈列',
  `status`             TINYINT         NOT NULL DEFAULT 1 COMMENT '1在售 0停售',
  `create_time`        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`prod_id`),
  UNIQUE KEY `uk_prod_code` (`prod_code`),
  KEY `idx_category` (`category_id`),
  KEY `idx_status_name` (`status`,`prod_name`),
  CONSTRAINT `fk_prod_category`  FOREIGN KEY (`category_id`)  REFERENCES `t_category`(`category_id`),
  CONSTRAINT `fk_prod_supplier`  FOREIGN KEY (`supplier_id`)  REFERENCES `t_supplier`(`supplier_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品表';

-- -------------------------------------------------------------
-- 4. 商品批次（核心：效期与折扣的最小管理单元）
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_product_batch`;
CREATE TABLE `t_product_batch` (
  `batch_id`       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '批次ID',
  `prod_id`        BIGINT UNSIGNED NOT NULL COMMENT '商品ID',
  `batch_no`       VARCHAR(50)     NOT NULL COMMENT '批次号(生产批号/入库批次)',
  `produce_date`   DATE            NOT NULL COMMENT '生产日期',
  `expire_date`    DATE            NOT NULL COMMENT '到效日期(最后保质日)',
  `last_sale_time` DATETIME        NOT NULL COMMENT '最后可售时间',
  `purchase_price` DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '本批进价',
  `batch_qty_in`   DECIMAL(10,2)   NOT NULL COMMENT '入库数量',
  `batch_qty_now`  DECIMAL(10,2)   NOT NULL COMMENT '当前可售数量(余额快照)',
  `discount_id`    BIGINT UNSIGNED DEFAULT NULL COMMENT '当前命中折扣规则ID',
  `discount_rate`  DECIMAL(5,2)    NOT NULL DEFAULT 100.00 COMMENT '当前折扣率(%) 100=无折扣',
  `discount_price` DECIMAL(10,2)   DEFAULT NULL COMMENT '当前折扣价',
  `is_near_expiry` TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否临期',
  `near_mark_time` DATETIME        DEFAULT NULL COMMENT '标记临期时间',
  `status`         TINYINT         NOT NULL DEFAULT 1 COMMENT '1在售 2已下架 3已过期 4已清库',
  `create_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`batch_id`),
  UNIQUE KEY `uk_batch` (`prod_id`,`batch_no`),
  KEY `idx_expire` (`expire_date`),
  KEY `idx_last_sale` (`last_sale_time`),
  KEY `idx_near_status` (`is_near_expiry`,`status`,`batch_qty_now`),
  CONSTRAINT `fk_batch_prod` FOREIGN KEY (`prod_id`) REFERENCES `t_product`(`prod_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品批次表';

-- -------------------------------------------------------------
-- 5. 折扣规则（甲方可配，不改代码）
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_discount_rule`;
CREATE TABLE `t_discount_rule` (
  `rule_id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '规则ID',
  `rule_name`       VARCHAR(50)     NOT NULL COMMENT '档位名称,如 D2-临期8折',
  `remain_hours_le` DECIMAL(6,1)    NOT NULL COMMENT '剩余可售时间阈值(小时,<=即命中)',
  `discount_rate`   DECIMAL(5,2)    NOT NULL COMMENT '折扣率(%),80.00=8折',
  `effect_start`    TIME            DEFAULT '00:00:00' COMMENT '生效开始时刻',
  `effect_end`      TIME            DEFAULT '23:59:59' COMMENT '生效结束时刻',
  `priority`        INT             NOT NULL DEFAULT 0 COMMENT '优先级(数字小优先)',
  `auto_apply`      TINYINT(1)      NOT NULL DEFAULT 1 COMMENT '1自动应用 0仅建议待确认',
  `status`          TINYINT         NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  `create_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`rule_id`),
  KEY `idx_status_hours` (`status`,`remain_hours_le`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态折扣规则表';

-- -------------------------------------------------------------
-- 6. 折扣调整日志
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_discount_log`;
CREATE TABLE `t_discount_log` (
  `log_id`       BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `batch_id`     BIGINT UNSIGNED NOT NULL,
  `prod_id`      BIGINT UNSIGNED NOT NULL,
  `rule_id`      BIGINT UNSIGNED DEFAULT NULL,
  `rate_before`  DECIMAL(5,2)    DEFAULT NULL COMMENT '调整前折扣率',
  `rate_after`   DECIMAL(5,2)    NOT NULL COMMENT '调整后折扣率',
  `price_before` DECIMAL(10,2)   DEFAULT NULL COMMENT '调整前价',
  `price_after`  DECIMAL(10,2)   NOT NULL COMMENT '调整后价',
  `adjust_type`  TINYINT         NOT NULL DEFAULT 1 COMMENT '1系统自动 2店员调整 3店长加码',
  `operator_id`  BIGINT UNSIGNED NOT NULL COMMENT '操作人',
  `adjust_time`  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `reason`       VARCHAR(200)    DEFAULT NULL COMMENT '调整原因',
  PRIMARY KEY (`log_id`),
  KEY `idx_batch_time` (`batch_id`,`adjust_time`),
  CONSTRAINT `fk_dlog_batch` FOREIGN KEY (`batch_id`) REFERENCES `t_product_batch`(`batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='折扣调整日志';

-- -------------------------------------------------------------
-- 7. 角色 / 8. 用户
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_role`;
CREATE TABLE `t_role` (
  `role_id`     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `role_code`   VARCHAR(20)     NOT NULL COMMENT 'ADMIN/MANAGER/STAFF',
  `role_name`   VARCHAR(50)     NOT NULL COMMENT '角色名称',
  `permissions` VARCHAR(500)    DEFAULT NULL COMMENT '权限标识,逗号分隔',
  PRIMARY KEY (`role_id`),
  UNIQUE KEY `uk_role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

DROP TABLE IF EXISTS `t_user`;
CREATE TABLE `t_user` (
  `user_id`     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `username`    VARCHAR(50)     NOT NULL COMMENT '账号',
  `real_name`   VARCHAR(50)     NOT NULL COMMENT '姓名',
  `password`    VARCHAR(100)    NOT NULL COMMENT '密码(BCrypt)',
  `emp_no`      VARCHAR(20)     DEFAULT NULL COMMENT '工号',
  `role_id`     BIGINT UNSIGNED NOT NULL,
  `store_name`  VARCHAR(50)     NOT NULL DEFAULT '杭电子情店' COMMENT '门店',
  `status`      TINYINT         NOT NULL DEFAULT 1 COMMENT '1正常 0禁用',
  `create_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_username` (`username`),
  CONSTRAINT `fk_user_role` FOREIGN KEY (`role_id`) REFERENCES `t_role`(`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统用户表';

-- -------------------------------------------------------------
-- 9. 入库单 / 10. 入库明细
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_stock_in`;
CREATE TABLE `t_stock_in` (
  `stock_in_id`  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `in_no`        VARCHAR(32)     NOT NULL COMMENT '入库单号',
  `supplier_id`  BIGINT UNSIGNED DEFAULT NULL COMMENT '供应商ID',
  `operator_id`  BIGINT UNSIGNED NOT NULL COMMENT '操作人ID',
  `in_time`      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  `total_amount` DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '入库金额',
  `status`       TINYINT         NOT NULL DEFAULT 1 COMMENT '1已完成 0草稿',
  `remark`       VARCHAR(200)    DEFAULT NULL,
  PRIMARY KEY (`stock_in_id`),
  UNIQUE KEY `uk_in_no` (`in_no`),
  KEY `idx_in_time` (`in_time`),
  CONSTRAINT `fk_in_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `t_supplier`(`supplier_id`),
  CONSTRAINT `fk_in_operator` FOREIGN KEY (`operator_id`) REFERENCES `t_user`(`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入库单主表';

DROP TABLE IF EXISTS `t_stock_in_item`;
CREATE TABLE `t_stock_in_item` (
  `in_item_id`  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `stock_in_id` BIGINT UNSIGNED NOT NULL,
  `prod_id`     BIGINT UNSIGNED NOT NULL,
  `batch_id`    BIGINT UNSIGNED NOT NULL,
  `in_qty`      DECIMAL(10,2)   NOT NULL COMMENT '入库数量',
  `in_price`    DECIMAL(10,2)   NOT NULL COMMENT '进价',
  PRIMARY KEY (`in_item_id`),
  KEY `idx_in_item_batch` (`batch_id`),
  CONSTRAINT `fk_item_in`    FOREIGN KEY (`stock_in_id`) REFERENCES `t_stock_in`(`stock_in_id`),
  CONSTRAINT `fk_item_prod`  FOREIGN KEY (`prod_id`)     REFERENCES `t_product`(`prod_id`),
  CONSTRAINT `fk_item_batch` FOREIGN KEY (`batch_id`)    REFERENCES `t_product_batch`(`batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入库单明细';

-- -------------------------------------------------------------
-- 11. 库存流水（只追加）
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_stock_record`;
CREATE TABLE `t_stock_record` (
  `record_id`    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `batch_id`     BIGINT UNSIGNED NOT NULL,
  `prod_id`      BIGINT UNSIGNED NOT NULL,
  `record_type`  TINYINT         NOT NULL COMMENT '1入库 2销售出库 3报损 4退货入库 5盘点调整',
  `change_qty`   DECIMAL(10,2)   NOT NULL COMMENT '变动量(带符号)',
  `qty_before`   DECIMAL(10,2)   NOT NULL COMMENT '变动前数量',
  `qty_after`    DECIMAL(10,2)   NOT NULL COMMENT '变动后数量',
  `ref_no`       VARCHAR(32)     DEFAULT NULL COMMENT '关联单号',
  `operator_id`  BIGINT UNSIGNED NOT NULL COMMENT '操作人',
  `operate_time` DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `remark`       VARCHAR(200)    DEFAULT NULL,
  PRIMARY KEY (`record_id`),
  KEY `idx_batch_time` (`batch_id`,`operate_time`),
  KEY `idx_type_time`  (`record_type`,`operate_time`),
  CONSTRAINT `fk_rec_batch` FOREIGN KEY (`batch_id`) REFERENCES `t_product_batch`(`batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存流水表';

-- -------------------------------------------------------------
-- 12. 销售单 / 13. 销售明细
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_sale_order`;
CREATE TABLE `t_sale_order` (
  `order_id`        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_no`        VARCHAR(32)     NOT NULL COMMENT '销售单号',
  `cashier_id`      BIGINT UNSIGNED NOT NULL COMMENT '收银员',
  `sale_time`       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '销售时间',
  `total_amount`    DECIMAL(10,2)   NOT NULL COMMENT '原价总额',
  `discount_amount` DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '优惠金额',
  `actual_amount`   DECIMAL(10,2)   NOT NULL COMMENT '实收金额',
  `pay_type`        TINYINT         NOT NULL DEFAULT 1 COMMENT '1现金 2微信 3支付宝 4校园卡',
  `order_status`    TINYINT         NOT NULL DEFAULT 1 COMMENT '1已完成 2已退货 3已撤销',
  `idempotent_key`  VARCHAR(64)     DEFAULT NULL COMMENT '幂等键,防重复提交',
  `remark`          VARCHAR(200)    DEFAULT NULL,
  PRIMARY KEY (`order_id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  UNIQUE KEY `uk_idem` (`idempotent_key`),
  KEY `idx_sale_time` (`sale_time`),
  KEY `idx_cashier` (`cashier_id`),
  CONSTRAINT `fk_so_cashier` FOREIGN KEY (`cashier_id`) REFERENCES `t_user`(`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售单主表';

DROP TABLE IF EXISTS `t_sale_order_item`;
CREATE TABLE `t_sale_order_item` (
  `item_id`        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id`       BIGINT UNSIGNED NOT NULL,
  `prod_id`        BIGINT UNSIGNED NOT NULL,
  `batch_id`       BIGINT UNSIGNED NOT NULL COMMENT '实际出库批次(FIFO)',
  `sale_qty`       DECIMAL(10,2)   NOT NULL COMMENT '销售数量',
  `orig_price`     DECIMAL(10,2)   NOT NULL COMMENT '原价快照',
  `discount_rate`  DECIMAL(5,2)    NOT NULL DEFAULT 100.00 COMMENT '折扣率快照(%)',
  `discount_price` DECIMAL(10,2)   NOT NULL COMMENT '成交单价',
  `item_amount`    DECIMAL(10,2)   NOT NULL COMMENT '小计',
  PRIMARY KEY (`item_id`),
  UNIQUE KEY `uk_order_batch` (`order_id`,`batch_id`),
  KEY `idx_prod` (`prod_id`),
  CONSTRAINT `fk_soi_order` FOREIGN KEY (`order_id`) REFERENCES `t_sale_order`(`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售明细(价格快照)';

-- -------------------------------------------------------------
-- 14. 报损单 / 15. 报损明细
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_loss_order`;
CREATE TABLE `t_loss_order` (
  `loss_id`      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `loss_no`      VARCHAR(32)     NOT NULL COMMENT '报损单号',
  `apply_user`   BIGINT UNSIGNED NOT NULL COMMENT '申请人',
  `confirm_user` BIGINT UNSIGNED DEFAULT NULL COMMENT '确认人(店长)',
  `loss_time`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '报损时间',
  `loss_reason`  TINYINT         NOT NULL COMMENT '1过期 2破损 3变质 4盘点差异',
  `total_amount` DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '报损金额(按成本)',
  `status`       TINYINT         NOT NULL DEFAULT 1 COMMENT '1待确认 2已确认 3已驳回',
  `remark`       VARCHAR(200)    DEFAULT NULL,
  PRIMARY KEY (`loss_id`),
  UNIQUE KEY `uk_loss_no` (`loss_no`),
  CONSTRAINT `fk_loss_apply`  FOREIGN KEY (`apply_user`)  REFERENCES `t_user`(`user_id`),
  CONSTRAINT `fk_loss_confirm` FOREIGN KEY (`confirm_user`) REFERENCES `t_user`(`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报损单主表';

DROP TABLE IF EXISTS `t_loss_order_item`;
CREATE TABLE `t_loss_order_item` (
  `loss_item_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `loss_id`      BIGINT UNSIGNED NOT NULL,
  `prod_id`      BIGINT UNSIGNED NOT NULL,
  `batch_id`     BIGINT UNSIGNED NOT NULL,
  `loss_qty`     DECIMAL(10,2)   NOT NULL COMMENT '报损数量',
  `cost_price`   DECIMAL(10,2)   NOT NULL COMMENT '成本单价',
  `loss_amount`  DECIMAL(10,2)   NOT NULL COMMENT '报损金额',
  PRIMARY KEY (`loss_item_id`),
  KEY `idx_loss_batch` (`batch_id`),
  CONSTRAINT `fk_li_loss` FOREIGN KEY (`loss_id`) REFERENCES `t_loss_order`(`loss_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报损明细';

-- -------------------------------------------------------------
-- 16. 系统参数 / 17. 经营日报
-- -------------------------------------------------------------
DROP TABLE IF EXISTS `t_sys_config`;
CREATE TABLE `t_sys_config` (
  `config_id`   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `config_key`  VARCHAR(50)     NOT NULL COMMENT '参数键',
  `config_val`  VARCHAR(100)    NOT NULL COMMENT '参数值',
  `config_name` VARCHAR(50)     NOT NULL COMMENT '参数名称',
  `remark`      VARCHAR(200)    DEFAULT NULL,
  PRIMARY KEY (`config_id`),
  UNIQUE KEY `uk_config_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统参数表';

DROP TABLE IF EXISTS `t_stat_daily`;
CREATE TABLE `t_stat_daily` (
  `stat_id`          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `stat_date`        DATE            NOT NULL,
  `store_name`       VARCHAR(50)     NOT NULL DEFAULT '杭电子情店',
  `sale_amount`      DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '当日销售额',
  `near_sale_amount` DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '临期折扣售出额',
  `discount_amount`  DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '当日优惠让利额',
  `loss_amount`      DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '当日报损金额',
  `near_qty`         INT             NOT NULL DEFAULT 0 COMMENT '当日临期商品数',
  `order_cnt`        INT             NOT NULL DEFAULT 0 COMMENT '订单数',
  `loss_rate`        DECIMAL(6,2)    NOT NULL DEFAULT 0.00 COMMENT '损耗率(%)',
  PRIMARY KEY (`stat_id`),
  UNIQUE KEY `uk_stat` (`stat_date`,`store_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='经营日报快照';

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================
-- 视图：当前库存（批次余额汇总到商品维度）
-- =============================================================
DROP VIEW IF EXISTS `v_stock_on_hand`;
CREATE VIEW `v_stock_on_hand` AS
SELECT p.prod_id, p.prod_code, p.prod_name, p.warn_qty,
       IFNULL(SUM(CASE WHEN b.status = 1 THEN b.batch_qty_now ELSE 0 END), 0) AS on_hand_qty,
       COUNT(CASE WHEN b.status = 1 AND b.batch_qty_now > 0 THEN 1 END)       AS active_batch_cnt
FROM t_product p
LEFT JOIN t_product_batch b ON b.prod_id = p.prod_id
WHERE p.status = 1
GROUP BY p.prod_id, p.prod_code, p.prod_name, p.warn_qty;

-- =============================================================
-- 视图：临期商品清单（剩余可售时间 <= 48 小时）
-- =============================================================
DROP VIEW IF EXISTS `v_near_expiry`;
CREATE VIEW `v_near_expiry` AS
SELECT b.batch_id, p.prod_id, p.prod_name, b.batch_no, b.produce_date, b.expire_date,
       b.last_sale_time,
       TIMESTAMPDIFF(HOUR, NOW(), b.last_sale_time) AS remain_hours,
       b.batch_qty_now, b.discount_rate, b.discount_price, p.orig_price
FROM t_product_batch b
JOIN t_product p ON p.prod_id = b.prod_id
WHERE b.status = 1 AND b.batch_qty_now > 0
  AND b.last_sale_time <= DATE_ADD(NOW(), INTERVAL 48 HOUR)
  AND b.last_sale_time > NOW();
