-- ============================================
-- 校园闲置交易平台 - 完整数据库脚本
-- 日期: 2026-06-22
-- 数据库: campus_trading_db
-- ============================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS campus_trading_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_trading_db;

-- ----------------------------
-- 表1: 用户表
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `nickname` varchar(100) DEFAULT '',
  `phone` varchar(20) DEFAULT '',
  `avatar` varchar(500) DEFAULT '',
  `campus` varchar(100) DEFAULT '',
  `role` int(11) DEFAULT '0',
  `status` int(11) DEFAULT '1',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  KEY `idx_role` (`role`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4;

-- 用户数据（密码都是123456，admin是admin123）
INSERT INTO `user` VALUES (1,'admin','$2a$10$fCJEGTmFe0bo0qJljXJDsuBEGKECvOkin1EIOL68hNOcal7i/Gs9u','管理员','13800000001','','主校区',1,1,'2026-05-01 10:00:00','2026-05-01 10:00:00'),(2,'zhangsan','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','张三','13800000002','','主校区',0,1,'2026-05-02 14:30:00','2026-05-02 14:30:00'),(3,'lisi','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','李四','13800000003','','南校区',0,1,'2026-05-03 09:15:00','2026-05-03 09:15:00'),(4,'wangwu','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','王五','13800000004','','北校区',0,1,'2026-05-04 16:45:00','2026-05-04 16:45:00'),(5,'zhaoliu','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','赵六','13800000005','','东校区',0,1,'2026-05-05 11:20:00','2026-05-05 11:20:00'),(6,'sunqi','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','孙七','13800000006','','研究生院',0,1,'2026-05-06 08:00:00','2026-05-06 08:00:00'),(7,'zhouba','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','周八','13800000007','','主校区',0,1,'2026-05-07 13:30:00','2026-05-07 13:30:00'),(8,'wujiu','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','吴九','13800000008','','南校区',0,1,'2026-05-08 17:10:00','2026-05-08 17:10:00'),(9,'zhengshi','$2a$10$oDjLfbnwwmhSiGRYsZeadOx/GdtTCJ4Sfhq2da8BWzhEf.7jimrqS','郑十','13800000009','','北校区',0,1,'2026-05-09 10:50:00','2026-05-09 10:50:00');

-- ----------------------------
-- 表2: 商品表
-- ----------------------------
DROP TABLE IF EXISTS `product`;
CREATE TABLE `product` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `seller_id` bigint(20) NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text,
  `category` varchar(50) DEFAULT '',
  `price` decimal(10,2) NOT NULL,
  `original_price` decimal(10,2) DEFAULT '0.00',
  `images` text,
  `quality` varchar(20) DEFAULT '',
  `status` int(11) DEFAULT '1',
  `buyer_id` bigint(20) DEFAULT NULL,
  `locked_at` datetime DEFAULT NULL,
  `view_count` int(11) DEFAULT '0',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_seller` (`seller_id`),
  KEY `idx_status` (`status`),
  KEY `idx_category` (`category`),
  CONSTRAINT `FK_product_seller` FOREIGN KEY (`seller_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4;

-- 商品数据（images为空数组，后续批量更新）
INSERT INTO `product` VALUES (1,2,'高等数学 同济第七版 上下册','大一用了一学期，没有笔记划线','教材书籍',25.00,68.00,'[]','几乎全新',1,NULL,NULL,156,'2026-05-10 10:00:00','2026-06-15 10:00:00'),(2,2,'大学英语综合教程4 全新版','只翻过几次，跟新的一样','教材书籍',18.00,45.00,'[]','全新',1,NULL,NULL,89,'2026-05-11 14:30:00','2026-06-10 14:30:00'),(3,3,'数据结构与算法分析 C语言描述','经典教材，适合计算机专业','教材书籍',30.00,59.00,'[]','轻微使用痕迹',1,NULL,NULL,203,'2026-05-12 09:00:00','2026-06-18 09:00:00'),(4,5,'线性代数及其应用 第五版','Gilbert Strang经典版本，考研必备','教材书籍',35.00,79.00,'[]','九成新',1,NULL,NULL,178,'2026-05-15 16:00:00','2026-06-12 16:00:00'),(5,6,'概率论与数理统计 浙大第四版','期末考完了，书很新','教材书籍',20.00,42.00,'[]','几乎全新',1,NULL,NULL,67,'2026-05-20 11:00:00','2026-06-08 11:00:00'),(6,3,'AirPods Pro 2代 USB-C版','去年双十一买的，降噪完好','数码电子',899.00,1899.00,'[]','轻微使用痕迹',1,NULL,NULL,412,'2026-05-10 12:00:00','2026-06-19 12:00:00'),(7,4,'iPad Air 5 64G WiFi 星光色','带原装键盘和笔，考研结束用不上','数码电子',1800.00,4399.00,'[]','九成新',1,NULL,NULL,567,'2026-05-13 15:00:00','2026-06-20 15:00:00'),(8,2,'小米移动电源 20000mAh 50W','买了新的充电宝，这个用不上了','数码电子',89.00,199.00,'[]','九成新',1,NULL,NULL,134,'2026-05-18 10:30:00','2026-06-14 10:30:00'),(9,7,'罗技G304无线鼠标 白色','打游戏够用，换了新鼠标','数码电子',129.00,249.00,'[]','八成新',1,NULL,NULL,98,'2026-05-22 14:00:00','2026-06-11 14:00:00'),(10,8,'Kindle Paperwhite 5 8G','泡面盖退役，看了十几本书','数码电子',599.00,998.00,'[]','轻微使用痕迹',1,NULL,NULL,289,'2026-05-25 09:00:00','2026-06-17 09:00:00'),(11,4,'小米台灯Pro 护眼灯','毕业清闲置，宿舍用了一年','生活用品',79.00,199.00,'[]','九成新',1,NULL,NULL,76,'2026-05-14 11:00:00','2026-06-09 11:00:00'),(12,5,'无印良品 懒人沙发 灰色','宿舍放不下，搬家便宜出','生活用品',150.00,550.00,'[]','八成新',1,NULL,NULL,234,'2026-05-16 13:00:00','2026-06-13 13:00:00'),(13,6,'苏泊尔电饭煲 3L','研究生宿舍做饭神器','生活用品',65.00,169.00,'[]','七成新',1,NULL,NULL,45,'2026-05-19 17:00:00','2026-06-07 17:00:00'),(14,9,'宜家 KALLAX 书架 4格','组装好了搬不走，白色百搭','生活用品',80.00,299.00,'[]','九成新',1,NULL,NULL,56,'2026-05-23 10:00:00','2026-06-10 10:00:00'),(15,3,'美的电热水壶 1.7L','快毕业了，小家电一起清','生活用品',35.00,89.00,'[]','八成新',1,NULL,NULL,36,'2026-05-28 15:00:00','2026-06-06 15:00:00'),(16,7,'Nike Air Force 1 白色 42码','穿了两次觉得大了，鞋底干净','服饰鞋包',350.00,799.00,'[]','几乎全新',1,NULL,NULL,312,'2026-05-17 12:00:00','2026-06-16 12:00:00'),(17,8,'优衣库 无缝羽绒服 L码 黑色','去年冬天买的，洗过一次','服饰鞋包',199.00,599.00,'[]','九成新',1,NULL,NULL,145,'2026-05-21 14:00:00','2026-06-12 14:00:00'),(18,9,'Jansport 双肩包 藏青色','上课背了两年，拉链完好','服饰鞋包',89.00,299.00,'[]','八成新',1,NULL,NULL,67,'2026-05-26 11:00:00','2026-06-08 11:00:00'),(19,2,'李宁羽毛球拍 风刃900C','打了半年，手胶换了新的','运动户外',280.00,699.00,'[]','八成新',1,NULL,NULL,187,'2026-05-12 16:00:00','2026-06-14 16:00:00'),(20,4,'迪卡侬 登山包 40L','用过两次户外徒步','运动户外',120.00,299.00,'[]','九成新',1,NULL,NULL,79,'2026-05-24 09:00:00','2026-06-09 09:00:00'),(21,6,'Keep 瑜伽垫 加厚10mm','健身用的，搬家带不走','运动户外',45.00,129.00,'[]','八成新',1,NULL,NULL,23,'2026-05-29 10:00:00','2026-06-05 10:00:00'),(22,5,'SK-II 神仙水 230ml','过敏用不了，全新未拆封','美妆护肤',680.00,1190.00,'[]','全新',1,NULL,NULL,256,'2026-05-15 10:00:00','2026-06-18 10:00:00'),(23,8,'MAC 子弹头口红 Chili','试色一次，不适合黄皮','美妆护肤',99.00,170.00,'[]','全新',1,NULL,NULL,134,'2026-05-27 14:00:00','2026-06-11 14:00:00'),(24,3,'三顿半咖啡 超即溶 24颗装','囤多了喝不完，保质期到2027年','食品饮料',89.00,189.00,'[]','全新',1,NULL,NULL,50,'2026-05-30 09:00:00','2026-06-04 09:00:00'),(25,9,'考研资料合集','2026考研全套笔记+真题+网课','其他',49.00,0.00,'[]','电子版',1,NULL,NULL,345,'2026-05-11 08:00:00','2026-06-20 08:00:00'),(26,2,'旧手机壳 iPhone 15 Pro','换了新壳，旧的不要了','数码电子',9.90,39.00,'[]','明显使用痕迹',0,NULL,NULL,12,'2026-06-01 10:00:00','2026-06-10 10:00:00'),(27,4,'Switch OLED 日版','带塞尔达和马里奥，全套配件','数码电子',1650.00,2599.00,'[]','九成新',2,3,'2026-06-20 10:00:00',88,'2026-06-01 12:00:00','2026-06-20 10:00:00'),(28,5,'宿舍小冰箱 20L','毕业甩卖，制冷正常','生活用品',120.00,399.00,'[]','七成新',3,7,NULL,67,'2026-05-20 14:00:00','2026-06-15 14:00:00');

-- ----------------------------
-- 表3: 订单表
-- ----------------------------
DROP TABLE IF EXISTS `order_record`;
CREATE TABLE `order_record` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `order_no` varchar(32) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `product_title` varchar(200) DEFAULT '',
  `product_price` decimal(10,2) DEFAULT '0.00',
  `product_image` varchar(500) DEFAULT '',
  `buyer_id` bigint(20) NOT NULL,
  `seller_id` bigint(20) NOT NULL,
  `status` int(11) DEFAULT '0',
  `remark` varchar(500) DEFAULT '',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_buyer` (`buyer_id`),
  KEY `idx_seller` (`seller_id`),
  KEY `idx_product` (`product_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `FK_order_buyer` FOREIGN KEY (`buyer_id`) REFERENCES `user` (`id`),
  CONSTRAINT `FK_order_product` FOREIGN KEY (`product_id`) REFERENCES `product` (`id`),
  CONSTRAINT `FK_order_seller` FOREIGN KEY (`seller_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4;

INSERT INTO `order_record` VALUES (1,'ORD20260610001',27,'Switch OLED 日版',1650.00,'',3,4,1,'在宿舍楼下面交吧','2026-06-15 10:00:00','2026-06-16 10:00:00'),(2,'ORD20260610002',28,'宿舍小冰箱 20L',120.00,'',7,5,3,'已收到，很好用','2026-06-10 14:00:00','2026-06-15 14:00:00'),(3,'ORD20260610003',6,'AirPods Pro 2代',899.00,'',2,3,4,'想明天下午看货','2026-06-20 09:00:00','2026-06-20 09:00:00'),(4,'ORD20260610004',16,'Nike Air Force 1 白色 42码',350.00,'',4,7,2,'试穿了合适就要了','2026-06-12 16:00:00','2026-06-14 16:00:00'),(5,'ORD20260610005',12,'无印良品 懒人沙发',150.00,'',9,5,4,'临时有事不买了','2026-06-13 11:00:00','2026-06-14 11:00:00'),(6,'ORD20260610006',7,'iPad Air 5',1800.00,'',6,4,3,'考研利器！','2026-06-08 10:00:00','2026-06-12 10:00:00'),(7,'ORD20260610007',22,'SK-II 神仙水',680.00,'',8,5,0,'','2026-06-21 08:00:00','2026-06-21 08:00:00'),(8,'ORD20260610008',3,'数据结构与算法分析',30.00,'',2,3,1,'约图书馆门口取','2026-06-18 15:00:00','2026-06-19 15:00:00');

-- ----------------------------
-- 表4: 聊天消息表
-- ----------------------------
DROP TABLE IF EXISTS `chat_message`;
CREATE TABLE `chat_message` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `sender_id` bigint(20) NOT NULL,
  `receiver_id` bigint(20) NOT NULL,
  `content` text NOT NULL,
  `msg_type` varchar(255) DEFAULT 'TEXT',
  `product_id` bigint(20) DEFAULT NULL,
  `is_read` bit(1) DEFAULT b'0',
  `created_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4;

INSERT INTO `chat_message` VALUES (1,3,2,'你好，高等数学还在吗？','TEXT',1,b'1','2026-06-15 09:00:00.000000'),(2,2,3,'在的，你要的话可以便宜点','TEXT',1,b'1','2026-06-15 09:02:00.000000'),(3,3,2,'20块行吗？我过来拿','TEXT',1,b'1','2026-06-15 09:05:00.000000'),(4,2,3,'可以，约个时间吧','TEXT',1,b'1','2026-06-15 09:06:00.000000'),(5,3,2,'明天下午3点图书馆门口？','TEXT',1,b'1','2026-06-15 09:08:00.000000'),(6,2,3,'没问题👍','TEXT',1,b'0','2026-06-15 09:10:00.000000'),(7,6,4,'iPad还在吗？带笔和键盘？','TEXT',7,b'1','2026-06-07 14:00:00.000000'),(8,4,6,'全套都在，笔是Apple Pencil 2代','TEXT',7,b'1','2026-06-07 14:05:00.000000'),(9,6,4,'能再少点吗？1600？','TEXT',7,b'1','2026-06-07 14:10:00.000000'),(10,4,6,'最低1700了，全套很划算了','TEXT',7,b'1','2026-06-07 14:15:00.000000'),(11,6,4,'行，成交！','TEXT',7,b'1','2026-06-07 14:20:00.000000'),(12,7,5,'小冰箱还能便宜吗？','TEXT',28,b'1','2026-06-09 10:00:00.000000'),(13,5,7,'最低100了，制冷没问题','TEXT',28,b'1','2026-06-09 10:05:00.000000'),(14,7,5,'好，我要了','TEXT',28,b'1','2026-06-09 10:08:00.000000'),(15,8,5,'SK-II保质期到什么时候？','TEXT',22,b'1','2026-06-21 07:30:00.000000'),(16,5,8,'2028年，刚买的用不了','TEXT',22,b'1','2026-06-21 07:35:00.000000'),(17,8,5,'我要了，怎么交易？','TEXT',22,b'1','2026-06-21 07:40:00.000000'),(18,5,8,'你下单就行，我确认后约地点','TEXT',22,b'0','2026-06-21 07:45:00.000000'),(19,2,4,'AirPods还能少点吗？','TEXT',6,b'1','2026-06-20 08:00:00.000000'),(20,4,2,'最低850了，成色很好','TEXT',6,b'0','2026-06-20 08:10:00.000000');

-- ----------------------------
-- 表5: 收藏表
-- ----------------------------
DROP TABLE IF EXISTS `favorites`;
CREATE TABLE `favorites` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_product` (`user_id`,`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4;

INSERT INTO `favorites` VALUES (1,2,6,'2026-05-15 10:00:00.000000'),(2,2,7,'2026-05-15 10:05:00.000000'),(3,2,22,'2026-05-16 14:00:00.000000'),(4,3,1,'2026-05-12 09:00:00.000000'),(5,3,4,'2026-05-13 11:00:00.000000'),(6,3,19,'2026-05-14 16:00:00.000000'),(7,4,6,'2026-05-11 10:00:00.000000'),(8,4,10,'2026-05-20 14:00:00.000000'),(9,5,3,'2026-05-15 09:00:00.000000'),(10,5,7,'2026-05-18 11:00:00.000000'),(11,6,1,'2026-05-20 10:00:00.000000'),(12,6,25,'2026-05-21 08:00:00.000000'),(13,7,16,'2026-05-18 12:00:00.000000'),(14,8,10,'2026-05-26 09:00:00.000000'),(15,9,7,'2026-05-24 15:00:00.000000');

-- ----------------------------
-- 表6: 通知表
-- ----------------------------
DROP TABLE IF EXISTS `notification`;
CREATE TABLE `notification` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `title` varchar(200) NOT NULL,
  `content` text,
  `type` varchar(20) DEFAULT 'system',
  `is_read` int(11) DEFAULT '0',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_read` (`user_id`,`is_read`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4;

INSERT INTO `notification` VALUES (1,2,'新订单','有人想购买你的商品：AirPods Pro 2代','order',0,'2026-06-20 09:00:00'),(2,3,'卖家已确认','卖家已确认你的Switch订单','order',1,'2026-06-16 10:00:00'),(3,7,'交易完成','你的小冰箱订单已完成','order',0,'2026-06-15 14:00:00'),(4,4,'交易完成','你的AF1订单已完成','order',1,'2026-06-14 16:00:00'),(5,5,'订单已取消','你的懒人沙发订单已被取消','order',1,'2026-06-14 11:00:00'),(6,6,'交易完成','你的iPad订单已完成','order',0,'2026-06-12 10:00:00'),(7,2,'系统通知','欢迎来到校园闲置集！','system',1,'2026-05-02 14:35:00'),(8,3,'系统通知','欢迎来到校园闲置集！','system',1,'2026-05-03 09:20:00'),(9,8,'新订单','有人想购买你的商品：SK-II','order',0,'2026-06-21 08:00:00'),(10,9,'系统通知','你发布的考研资料已获得345次浏览','product',0,'2026-06-20 08:00:00'),(11,2,'订单超时取消','您的订单 ORD20260610003 因超时未被卖家确认，已自动取消','order',0,'2026-06-21 14:06:18'),(12,3,'订单超时取消','订单 ORD20260610003 因超时未确认，已自动取消并释放商品','order',0,'2026-06-21 14:06:18');

-- ----------------------------
-- 表7: 评价表
-- ----------------------------
DROP TABLE IF EXISTS `review`;
CREATE TABLE `review` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `order_id` bigint(20) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `reviewer_id` bigint(20) NOT NULL,
  `reviewee_id` bigint(20) NOT NULL,
  `rating` int(11) NOT NULL,
  `content` text,
  `tags` varchar(255) DEFAULT NULL,
  `review_type` varchar(255) NOT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_reviewer` (`order_id`,`reviewer_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4;

INSERT INTO `review` VALUES (1,2,28,7,5,5,'东西很好，跟描述一致！','[\"物美价廉\",\"沟通顺畅\"]','BUYER_TO_SELLER','2026-06-15 15:00:00.000000'),(2,2,28,5,7,4,'买家很准时，交易顺利。','[\"准时\",\"爽快\"]','SELLER_TO_BUYER','2026-06-15 16:00:00.000000'),(3,4,16,4,7,5,'鞋子跟新的一样，强烈推荐！','[\"品质好\",\"性价比高\"]','BUYER_TO_SELLER','2026-06-14 17:00:00.000000'),(4,6,7,6,4,5,'全套配件齐全，考研加油！','[\"配件齐全\",\"描述准确\"]','BUYER_TO_SELLER','2026-06-12 11:00:00.000000');

-- ----------------------------
-- 表8: 搜索历史
-- ----------------------------
DROP TABLE IF EXISTS `search_history`;
CREATE TABLE `search_history` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `keyword` varchar(200) NOT NULL,
  `category` varchar(255) DEFAULT NULL,
  `result_count` int(11) DEFAULT '0',
  `created_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4;

INSERT INTO `search_history` VALUES (1,2,'iPad','数码电子',3,'2026-06-01 10:00:00.000000'),(2,2,'耳机','数码电子',5,'2026-06-02 14:00:00.000000'),(3,2,'高等数学','教材书籍',2,'2026-06-03 09:00:00.000000'),(4,3,'考研','',8,'2026-06-01 08:00:00.000000'),(5,3,'羽毛球拍','运动户外',1,'2026-06-04 16:00:00.000000'),(6,3,'键盘','数码电子',4,'2026-06-05 10:00:00.000000'),(7,4,'台灯','生活用品',2,'2026-06-02 11:00:00.000000'),(8,4,'Switch','数码电子',1,'2026-06-06 14:00:00.000000'),(9,5,'SK-II','美妆护肤',1,'2026-06-03 10:00:00.000000'),(10,5,'咖啡','食品饮料',1,'2026-06-07 09:00:00.000000'),(11,6,'教材','教材书籍',10,'2026-06-01 08:30:00.000000'),(12,6,'iPad','数码电子',3,'2026-06-04 14:00:00.000000'),(13,7,'球鞋','服饰鞋包',3,'2026-06-05 12:00:00.000000'),(14,8,'口红','美妆护肤',2,'2026-06-08 14:00:00.000000'),(15,9,'考研资料','',5,'2026-06-02 08:00:00.000000');

-- ----------------------------
-- 表9: 消息通知表（旧）
-- ----------------------------
DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `content` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `is_read` int(11) DEFAULT NULL,
  `receiver_id` bigint(20) NOT NULL,
  `sender_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- 批量更新商品图片URL
-- 注意：以下URL中的IP需要根据实际部署环境修改
-- 模拟器使用: http://10.0.2.2:8080/uploads
-- 真机/同局域网: http://<服务器IP>:8080/uploads
-- ----------------------------
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_01_math.jpg"]' WHERE id = 1;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_02_english.jpg"]' WHERE id = 2;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_03_data.jpg"]' WHERE id = 3;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_04_linear.jpg"]' WHERE id = 4;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_05_prob.jpg"]' WHERE id = 5;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_06_airpod.jpg"]' WHERE id = 6;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_07_ipad.jpg"]' WHERE id = 7;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_08_power.jpg"]' WHERE id = 8;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_09_mouse.jpg"]' WHERE id = 9;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_10_kindle.jpg"]' WHERE id = 10;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_11_lamp.jpg"]' WHERE id = 11;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_12_sofa.jpg"]' WHERE id = 12;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_13_rice.jpg"]' WHERE id = 13;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_14_bookshelf.jpg"]' WHERE id = 14;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_15_kettle.jpg"]' WHERE id = 15;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_16_af1.jpg"]' WHERE id = 16;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_17_uniqlo.jpg"]' WHERE id = 17;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_18_bag.jpg"]' WHERE id = 18;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_19_badminton.jpg"]' WHERE id = 19;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_20_backpack.jpg"]' WHERE id = 20;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_21_yoga.jpg"]' WHERE id = 21;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_22_skii.jpg"]' WHERE id = 22;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_23_mac.jpg"]' WHERE id = 23;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_24_coffee.jpg"]' WHERE id = 24;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_25_study.jpg"]' WHERE id = 25;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_26_case.jpg"]' WHERE id = 26;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_27_switch.jpg"]' WHERE id = 27;
UPDATE product SET images = '["http://10.0.2.2:8080/uploads/images/2026/06/21/product_28_fridge.jpg"]' WHERE id = 28;
