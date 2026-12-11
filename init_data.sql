-- =============================================================
-- 模拟/演示数据  init_data.sql  （可反复执行：先执行 schema.sql 再执行本脚本）
-- 密码均为 123456 的 BCrypt 值，仅用于课程演示
-- =============================================================
USE `hdu_711_expiry`;
SET NAMES utf8mb4;

INSERT INTO t_category (category_id, category_name, is_short_shelf, sort_no) VALUES
(1,'鲜食饭团寿司',1,1),(2,'面包糕点',1,2),(3,'冷藏乳品',1,3),(4,'即饮饮料',0,4),
(5,'零食糖果',0,5),(6,'冷冻食品',1,6);

INSERT INTO t_supplier (supplier_id, supplier_name, contact, phone) VALUES
(1,'杭州顶园食品配送','王经理','13857100001'),
(2,'蒙牛乳业杭州经销部','李经理','13857100002'),
(3,'上海统一企业食品','赵经理','13857100003');

INSERT INTO t_role (role_id, role_code, role_name, permissions) VALUES
(1,'ADMIN','系统管理员','*:*'),
(2,'MANAGER','店长','product:*,near:*,discount:*,stock:*,sale:*,stats:*,loss:confirm'),
(3,'STAFF','店员','product:view,near:view,sale:add,stock:view');

INSERT INTO t_user (user_id, username, real_name, emp_no, role_id, password) VALUES
(1,'admin','系统管理员','A001',1,'$2a$10$eJfHJvKQp3vG1yY2Q3Z0eu0xU0YwV5dGf1KlYj1mSqb9n8o2nH7a'),
(2,'manager','店长 陈杭电','M001',2,'$2a$10$eJfHJvKQp3vG1yY2Q3Z0eu0xU0YwV5dGf1KlYj1mSqb9n8o2nH7a'),
(3,'staff01','店员 李同学','S001',3,'$2a$10$eJfHJvKQp3vG1yY2Q3Z0eu0xU0YwV5dGf1KlYj1mSqb9n8o2nH7a');

INSERT INTO t_product (prod_id, prod_code, prod_name, category_id, supplier_id, spec, unit, orig_price, purchase_price, shelf_life_days, storage_cond, warn_qty) VALUES
(1,'6901234500011','7-SELECT 金枪鱼饭团',1,3,'110g','个',6.50,4.20,1,'冷藏 0~10℃',10),
(2,'6901234500028','7-SELECT 照烧鸡肉三明治',1,3,'120g','个',7.50,4.80,1,'冷藏 0~10℃',8),
(3,'6901234500035','光明 鲜牛奶',3,2,'950ml','瓶',12.80,9.00,7,'冷藏 2~6℃',6),
(4,'6901234500042','明治 北海道面包',2,1,'4枚装','袋',8.90,5.50,3,'常温',8),
(5,'6901234500059','久光 原味酸奶',3,2,'200g','杯',5.50,3.50,14,'冷藏 2~6℃',10),
(6,'6901234500066','统一 冰红茶',4,3,'500ml','瓶',3.50,2.20,180,'常温',20),
(7,'6901234500073','好丽友 派',5,1,'12枚装','盒',13.90,9.00,90,'常温',10),
(8,'6901234500080','和路雪 可爱多',6,1,'68g','支',6.00,3.80,365,'-18℃冷冻',15);

INSERT INTO t_discount_rule (rule_id, rule_name, remain_hours_le, discount_rate, priority, auto_apply) VALUES
(1,'D1-剩余48h内 9折',48,90.00,40,1),
(2,'D2-剩余24h内 8折',24,80.00,30,1),
(3,'D3-剩余12h内 7折',12,70.00,20,1),
(4,'D4-剩余6h内 5折', 6,50.00,10,1);

-- 批次：prod 1~5 为当日/近期短保；6~8 为长保且无临期
INSERT INTO t_product_batch
(batch_id, prod_id, batch_no, produce_date, expire_date, last_sale_time, purchase_price, batch_qty_in, batch_qty_now, discount_id, discount_rate, discount_price, is_near_expiry, near_mark_time, status) VALUES
-- 今日生产，今晚 22:00 到期
(1,1,'B20261211',  '2026-12-11','2026-12-11','2026-12-11 22:00:00',4.20,20, 8, 4,50.00,3.25,1,'2026-12-11 08:00:00',1),
-- 昨日批次，已到期前停售
(2,1,'B20261210',  '2026-12-10','2026-12-11','2026-12-11 22:00:00',4.20,20, 0, 4,50.00,3.25,1,'2026-12-11 08:00:00',3),
(3,2,'B20261211',  '2026-12-11','2026-12-11','2026-12-11 22:00:00',4.80,15, 6, 4,50.00,3.75,1,'2026-12-11 08:00:00',1),
-- 面包：明天到期
(4,4,'B20261209',  '2026-12-09','2026-12-12','2026-12-12 23:59:59',5.50,20,11, 2,80.00,7.12,1,'2026-12-10 18:00:00',1),
(5,4,'B20261210',  '2026-12-10','2026-12-13','2026-12-13 23:59:59',5.50,20,16, 1,90.00,8.01,1,'2026-12-11 18:00:00',1),
-- 鲜奶：后天到期
(6,3,'B20261205',  '2026-12-05','2026-12-12','2026-12-12 23:59:59',9.00,12, 4, 2,80.00,10.24,1,'2026-12-10 18:00:00',1),
-- 酸奶：非临期
(7,5,'B20261201',  '2026-12-01','2026-12-15','2026-12-15 23:59:59',3.50,30,24,NULL,100.00,NULL,0,NULL,1),
(8,6,'B20260901',  '2026-09-01','2027-03-01','2027-03-01 23:59:59',2.20,48,40,NULL,100.00,NULL,0,NULL,1),
(9,7,'B20261001',  '2026-10-01','2027-01-01','2027-01-01 23:59:59',9.00,24,18,NULL,100.00,NULL,0,NULL,1),
(10,8,'B20260101', '2026-01-01','2026-12-31','2026-12-31 23:59:59',3.80,30,22,NULL,100.00,NULL,0,NULL,1);

INSERT INTO t_discount_log (batch_id, prod_id, rule_id, rate_before, rate_after, price_before, price_after, adjust_type, operator_id, reason) VALUES
(1,1,4,90.00,50.00,5.85,3.25,1,1,'系统自动：剩余<=6h 命中D4'),
(3,2,4,90.00,50.00,6.75,3.75,1,1,'系统自动：剩余<=6h 命中D4'),
(4,4,2,90.00,80.00,8.01,7.12,1,1,'系统自动：剩余<=24h 命中D2');

INSERT INTO t_stock_in (stock_in_id, in_no, supplier_id, operator_id, in_time, total_amount) VALUES
(1,'RK20261211001',3,2,'2026-12-11 06:30:00',168.00),
(2,'RK20261210001',2,2,'2026-12-10 06:30:00',205.00);

INSERT INTO t_stock_in_item (stock_in_id, prod_id, batch_id, in_qty, in_price) VALUES
(1,1,1,20,4.20),(1,2,2,20,4.20),(1,3,3,15,4.80),
(2,4,5,20,5.50),(2,3,6,12,9.00);

INSERT INTO t_stock_record (batch_id, prod_id, record_type, change_qty, qty_before, qty_after, ref_no, operator_id) VALUES
(1,1,1, 20,0,20,'RK20261211001',2),
(2,1,1, 20,0,20,'RK20261211001',2),
(3,2,1, 15,0,15,'RK20261211001',2),
(5,4,1, 20,0,20,'RK20261210001',2),
(6,3,1, 12,0,12,'RK20261210001',2),
(1,1,2,-12,20, 8,'XS20261210001',3),
(2,1,2,-20,20, 0,'XS20261210002',3),
(3,2,2, -9,15, 6,'XS20261210003',3),
(4,4,2, -9,20,11,'XS20261210004',3),
(5,4,2, -4,20,16,'XS20261210005',3),
(6,3,2, -8,12, 4,'XS20261210006',3),
(7,5,1, 30,0,30,'RK20261201001',2),
(7,5,2, -6,30,24,'XS20261210007',3);

INSERT INTO t_sale_order (order_id, order_no, cashier_id, sale_time, total_amount, discount_amount, actual_amount, pay_type) VALUES
(1,'XS20261210001',3,'2026-12-11 12:00:00', 78.00,19.50, 58.50,2),
(2,'XS20261210002',3,'2026-12-11 17:00:00',130.00,65.00, 65.00,3),
(3,'XS20261210003',3,'2026-12-11 18:00:00', 67.50,13.50, 54.00,2),
(4,'XS20261210004',3,'2026-12-10 19:00:00', 89.00, 8.90, 80.10,1),
(5,'XS20261210005',3,'2026-12-10 20:00:00', 44.50, 0.00, 44.50,4);

INSERT INTO t_sale_order_item (order_id, prod_id, batch_id, sale_qty, orig_price, discount_rate, discount_price, item_amount) VALUES
(1,1,1,12,6.50,50.00,3.25, 39.00),
(2,1,2,20,6.50,50.00,3.25, 65.00),
(3,2,3, 9,7.50,50.00,3.75, 33.75),
(4,4,4, 9,8.90,90.00,8.01, 72.09),
(5,5,7, 6,5.50,100.00,5.50, 33.00);

INSERT INTO t_loss_order (loss_id, loss_no, apply_user, confirm_user, loss_time, loss_reason, total_amount, status) VALUES
(1,'BS20261210001',3,2,'2026-12-10 23:30:00',1,25.20,2);

INSERT INTO t_loss_order_item (loss_id, prod_id, batch_id, loss_qty, cost_price, loss_amount) VALUES
(1,2,2,6,4.20,25.20);

INSERT INTO t_sys_config (config_key, config_val, config_name, remark) VALUES
('near_expiry.shelf_life_gte_365_days',  '45','保质期>=1年,到期前45天视为临期','参照流通行业临期界定标准'),
('near_expiry.shelf_life_180_365_days',  '30','半年~1年,到期前30天'),
('near_expiry.shelf_life_90_180_days',   '20','90天~半年,到期前20天'),
('near_expiry.shelf_life_30_90_days',    '10','30~90天,到期前10天'),
('near_expiry.shelf_life_10_30_days',    '3', '10~30天,到期前3天'),
('near_expiry.shelf_life_lt_10_days',    '1', '<10天,到期前1天'),
('discount.default_stop_time',          '23:59:59','最后可售时间默认时刻'),
('prod_advance_stop_hours',             '0', '统一提前停售小时数(商品级可覆盖)'),
('stock.warn.enabled',                  '1', '开启库存预警');

INSERT INTO t_stat_daily (stat_date, sale_amount, near_sale_amount, discount_amount, loss_amount, near_qty, order_cnt, loss_rate) VALUES
('2026-12-09', 820.00, 60.00, 6.00,  0.00, 4, 96, 0.00),
('2026-12-10', 915.50, 72.09, 73.90,25.20, 5,102, 2.75),
('2026-12-11',176.50,137.75, 98.00, 0.00, 6, 18, 0.00);
