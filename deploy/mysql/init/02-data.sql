-- 容器初始化种子数据（分类/店铺/商品/订单/评价，首行声明 utf8mb4）
SET NAMES utf8mb4;
SET character_set_client = utf8mb4;

INSERT IGNORE INTO categories
(id, name, icon, description, sort_order, enabled)
VALUES
(1, '非遗工艺', '绣', '汴绣、木版年画与手作温度', 1, 1),
(2, '宋韵文创', '宋', '把东京梦华带进日常', 2, 1),
(3, '传统糕点', '糕', '老手艺里的节令甜香', 3, 1),
(4, '茶饮特产', '茶', '黄河岸边的一盏清欢', 4, 1),
(5, '地方风味', '味', '值得带走的开封烟火气', 5, 1);

INSERT IGNORE INTO shops
(id, owner_id, name, intro, cover, contact_phone, address, culture, status, rating)
VALUES
(1, 2, '汴绣山房', '一针一线续写宋都风雅，专注汴绣书签与家居小品。', '/assets/photos/shops/1-bianxiu.jpg', '13800001001', '开封市龙亭区宋都御街18号', '汴绣源于北宋，以针代笔、以线晕色，2008年列入国家级非物质文化遗产名录。', 'OPEN', 4.9),
(2, 3, '朱仙镇年画铺', '木版套印、手工点染，让古老门神住进现代生活。', '/assets/photos/shops/2-nianhua.jpg', '13800001002', '开封市祥符区朱仙镇年画街6号', '朱仙镇木版年画线条粗犷、色彩浓烈，是年画史上的重要流派。', 'OPEN', 4.8),
(3, 4, '东京食礼局', '从花生糕到菊花茶，把开封的时令滋味装进礼盒。', '/assets/photos/shops/3-shifu.jpg', '13800001003', '开封市鼓楼区书店街32号', '开封饮食承袭宋式风雅，讲究时令、火候与礼赠心意。', 'OPEN', 4.7);

INSERT IGNORE INTO products
(id, shop_id, category_id, name, subtitle, price, stock, sales, cover, images, tags, origin, story, craft, shipping_note, status)
VALUES
(1, 1, 1, '宋莲双面绣书签', '双面异色，一线成莲', 68.00, 36, 128, '/assets/photos/products/1-embroidery.jpg', '/assets/photos/products/1-embroidery.jpg', '汴绣,手作,书签', '开封·龙亭区', '取北宋莲纹为样，绣娘以细如发丝的丝线在两面绣出不同色泽的莲花。', '纯手工双面绣，桑蚕丝线，真丝面料，黄铜流苏。', '48小时内发出，礼盒包装', 'ON_SALE'),
(2, 1, 2, '东京梦华丝巾', '把州桥明月系在颈间', 159.00, 18, 76, '/assets/photos/products/2-silk-scarf.jpg', '/assets/photos/products/2-silk-scarf.jpg', '宋韵,丝巾,礼盒', '开封·宋都御街', '设计取《清明上河图》中的桥市与舟楫，经现代纹样重绘。', '数码印花，12姆米桑蚕丝，手工卷边。', '礼盒装，支持附赠祝福卡', 'ON_SALE'),
(3, 2, 1, '朱仙镇门神年画', '秦琼敬德，守一岁平安', 88.00, 25, 94, '/assets/photos/products/3-woodblock-print.jpg', '/assets/photos/products/3-woodblock-print.jpg', '年画,非遗,门神', '开封·朱仙镇', '以梨木老版套印，再以手工点染补色，保留北方木版年画的民间气息。', '梨木雕版，矿植物颜料，手工套印。', '卷筒发货，避免折损', 'ON_SALE'),
(4, 2, 2, '祥瑞年画冰箱贴', '小尺寸里的吉祥话', 39.00, 52, 186, '/assets/photos/products/4-new-year-magnet.jpg', '/assets/photos/products/4-new-year-magnet.jpg', '文创,年画,随手礼', '开封·朱仙镇', '从传统年画中提取瑞兽与花鸟元素，用温润木质重新制作。', '椴木激光雕刻，手工上色，软磁背贴。', '现货24小时内发出', 'ON_SALE'),
(5, 3, 3, '开封花生糕礼盒', '酥松绵密，落口生香', 46.80, 80, 245, '/assets/photos/products/5-peanut-cake.jpg', '/assets/photos/products/5-peanut-cake.jpg', '花生糕,传统糕点,伴手礼', '开封·鼓楼区', '选用饱满花生低温焙香，以传统熬糖工艺层层叠压。', '古法熬糖，手工压片，独立小包装。', '常温阴凉保存，保质期25天', 'ON_SALE'),
(6, 3, 3, '宋式四味茶点', '一盏茶，四时味', 59.90, 44, 117, '/assets/photos/products/6-chinese-pastry.jpg', '/assets/photos/products/6-chinese-pastry.jpg', '茶点,礼盒,宋韵', '开封·书店街', '桂花酥、芝麻薄脆、枣泥方糕和菊花酥四味相配。', '小批次手工烘制，低糖配方，独立分装。', '易碎品加厚包装，顺丰陆运', 'ON_SALE'),
(7, 3, 4, '黄河菊韵茶', '一朵菊，泡开汴梁秋色', 42.00, 63, 208, '/assets/photos/products/7-chrysanthemum-tea.jpg', '/assets/photos/products/7-chrysanthemum-tea.jpg', '菊花茶,花草茶,开封', '开封·城乡一体化示范区', '取头茬胎菊低温烘焙，保留清雅花香与淡金色茶汤。', '人工采摘，低温烘干，无添加。', '密封避光保存，建议12个月内饮用', 'ON_SALE'),
(8, 3, 4, '菊花雪梨茶礼盒', '清润一盏，慰藉秋燥', 76.00, 29, 81, '/assets/photos/products/8-tea-gift.jpg', '/assets/photos/products/8-tea-gift.jpg', '花果茶,礼盒,清润', '开封·鼓楼区', '将开封胎菊、雪梨片与少量枸杞搭配，茶汤清亮。', '原料分罐锁鲜，配方无香精。', '礼盒含12袋，冲泡方便', 'ON_SALE'),
(9, 1, 2, '州桥明月团扇', '轻摇一扇宋时风', 128.00, 14, 63, '/assets/photos/products/9-round-fan.jpg', '/assets/photos/products/9-round-fan.jpg', '团扇,宋画,家居', '开封·龙亭区', '以州桥月夜为画题，竹骨绢面，月色与汴水波光相映。', '真丝绢面，竹制扇骨，手工包边。', '配锦袋与礼盒发货', 'ON_SALE'),
(10, 2, 1, '朱仙镇剪纸灯', '光影里开出四季花', 99.00, 22, 57, '/assets/photos/products/10-paper-lamp.jpg', '/assets/photos/products/10-paper-lamp.jpg', '剪纸,灯具,非遗', '开封·朱仙镇', '以朱仙镇剪纸纹样为装饰，点亮时花鸟纹样投下柔和影子。', '实木灯架，手工剪纸，暖光LED。', '含USB灯线，纸艺部分注意防潮', 'ON_SALE'),
(11, 3, 5, '开封酱菜小食礼盒', '一碗粥的绝配', 52.00, 37, 102, '/assets/photos/products/11-pickles.jpg', '/assets/photos/products/11-pickles.jpg', '酱菜,早餐,地方风味', '开封·鼓楼区', '萝卜、黄瓜与花生仁分坛腌制，咸鲜爽脆。', '传统酱制，72小时低温入味，独立罐装。', '常温运输，开封后冷藏', 'ON_SALE'),
(12, 1, 5, '宋宴茶果子', '细点如画，茶席生香', 118.00, 16, 48, '/assets/photos/products/12-tea-pastry.jpg', '/assets/photos/products/12-tea-pastry.jpg', '茶果子,手作,宋宴', '开封·龙亭区', '以白芸豆沙手工塑形，取莲花、柿子与银杏意象。', '每日现做，低甜配方，手工捏塑。', '冷链配送，收到后3日内食用', 'ON_SALE');

INSERT IGNORE INTO banners
(id, title, subtitle, image, link, sort_order, enabled)
VALUES
(1, '一城宋韵，半城烟火', '从汴绣针脚到菊花茶香，带走属于开封的礼物', '/assets/photos/banners/1-songyun.jpg', '/products', 1, 1),
(2, '非遗不只在展柜里', '朱仙镇年画的手作新表达', '/assets/photos/banners/2-feiyi.jpg', '/products/3', 2, 1),
(3, '把秋天泡进一杯茶', '黄河菊韵，清润入盏', '/assets/photos/banners/3-juhua.jpg', '/products/7', 3, 1);

INSERT IGNORE INTO addresses
(id, user_id, receiver, phone, region, detail, is_default)
VALUES
(1, 5, '宋小满', '13800003001', '河南省开封市龙亭区', '宋都御街88号2栋201', 1),
(2, 6, '林小满', '13800002001', '河南省开封市顺河回族区', '双龙巷9号', 1);

INSERT IGNORE INTO favorites
(id, user_id, product_id)
VALUES
(1, 5, 3),
(2, 5, 7);

INSERT IGNORE INTO orders
(id, order_no, user_id, shop_id, address_snapshot, total_amount, status, pay_time, ship_time, finish_time, logistics_no, created_at)
VALUES
(1001, 'FW202612010001', 5, 1, '宋小满 / 13800003001 / 河南省开封市龙亭区宋都御街88号', 227.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY), 'FWLY20261201001', DATE_SUB(NOW(), INTERVAL 6 DAY)),
(1002, 'FW202612030002', 5, 3, '宋小满 / 13800003001 / 河南省开封市龙亭区宋都御街88号', 106.70, 'PENDING_SHIPMENT', DATE_SUB(NOW(), INTERVAL 1 DAY), NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(1003, 'FW202612040003', 6, 2, '林小满 / 13800002001 / 河南省开封市顺河回族区双龙巷9号', 127.00, 'PENDING_PAYMENT', NULL, NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(1004, 'FW202612050004', 6, 3, '林小满 / 13800002001 / 河南省开封市顺河回族区双龙巷9号', 76.00, 'PENDING_RECEIPT', DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY), NULL, 'FWLY20261205004', DATE_SUB(NOW(), INTERVAL 3 DAY));

INSERT IGNORE INTO order_items
(id, order_id, product_id, product_name, product_cover, price, quantity, reviewed)
VALUES
(1, 1001, 1, '宋莲双面绣书签', '/assets/photos/products/1-embroidery.jpg', 68.00, 1, 1),
(2, 1001, 2, '东京梦华丝巾', '/assets/photos/products/2-silk-scarf.jpg', 159.00, 1, 0),
(3, 1002, 5, '开封花生糕礼盒', '/assets/photos/products/5-peanut-cake.jpg', 46.80, 1, 0),
(4, 1002, 6, '宋式四味茶点', '/assets/photos/products/6-chinese-pastry.jpg', 59.90, 1, 0),
(5, 1003, 3, '朱仙镇门神年画', '/assets/photos/products/3-woodblock-print.jpg', 88.00, 1, 0),
(6, 1003, 4, '祥瑞年画冰箱贴', '/assets/photos/products/4-new-year-magnet.jpg', 39.00, 1, 0),
(7, 1004, 8, '菊花雪梨茶礼盒', '/assets/photos/products/8-tea-gift.jpg', 76.00, 1, 0);

INSERT IGNORE INTO reviews
(id, order_item_id, user_id, product_id, shop_id, rating, content, reply, reply_at, status, created_at)
VALUES
(1, 1, 5, 1, 1, 5, '双面绣真的很精致，莲花的颜色在光下会变化，送人很有心意。', '谢谢喜欢，愿这枚书签常伴你的阅读时光。', DATE_SUB(NOW(), INTERVAL 1 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 2 DAY));
-- 扩展演示数据：商家 / 店铺 / 商品 / 订单 / 评价

INSERT IGNORE INTO users (id, username, password_hash, nickname, phone, role, status, avatar)
VALUES
(7, 'guanci', '$2a$10$Xk13AHWDfxGA/ow6Dg4gceP5NiSq1rTL/QZRu.D1uWq6cszRCnRx6', '官瓷坊主', '13800000007', 'MERCHANT', 'ACTIVE', '/assets/avatars/user-7.svg'),
(8, 'dianxin', '$2a$10$Xk13AHWDfxGA/ow6Dg4gceP5NiSq1rTL/QZRu.D1uWq6cszRCnRx6', '点心铺掌柜', '13800000008', 'MERCHANT', 'ACTIVE', '/assets/avatars/user-8.svg'),
(9, 'user3', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '顾青禾', '13800000009', 'USER', 'ACTIVE', '/assets/avatars/user-9.svg'),
(10, 'user4', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '周予安', '13800000010', 'USER', 'ACTIVE', '/assets/avatars/user-10.svg'),
(11, 'user5', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '沈听澜', '13800000011', 'USER', 'ACTIVE', '/assets/avatars/user-11.svg'),
(12, 'user6', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '陆时雨', '13800000012', 'USER', 'ACTIVE', '/assets/avatars/user-12.svg'),
(13, 'user7', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '许南枝', '13800000013', 'USER', 'ACTIVE', '/assets/avatars/user-13.svg'),
(14, 'user8', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '程未晚', '13800000014', 'USER', 'ACTIVE', '/assets/avatars/user-14.svg'),
(15, 'user9', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '叶知秋', '13800000015', 'USER', 'ACTIVE', '/assets/avatars/user-15.svg'),
(16, 'user10', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '唐小满', '13800000016', 'USER', 'ACTIVE', '/assets/avatars/user-16.svg'),
(17, 'user11', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '孟照野', '13800000017', 'USER', 'ACTIVE', '/assets/avatars/user-17.svg'),
(18, 'user12', '$2a$10$YxDSja3VocThvvTQNsV6/uwiEUmZPwpFmPmtLyA.dN3vrXE2StJnC', '白露生', '13800000018', 'USER', 'ACTIVE', '/assets/avatars/user-18.svg');

INSERT IGNORE INTO shops (id, owner_id, name, intro, cover, contact_phone, address, culture, status, rating)
VALUES
(4, 7, '官瓷坊', '复原北宋官窑的天青釉色，一器一窑，慢火烧成。', '/assets/photos/shops/4-guangci.jpg', '13800002004', '开封市龙亭区龙亭北路9号', '北宋官窑设于汴京，专烧宫廷用瓷，釉色以天青为上，开片如冰裂。', 'OPEN', 4.8),
(5, 8, '汴梁点心铺', '老式蜜食与节气米糕，每天只做当天卖的量。', '/assets/photos/shops/5-dianxin.jpg', '13800002005', '开封市鼓楼区寺后街12号', '开封点心讲究时令：春做青团，夏制绿豆糕，秋蒸桂花米糕，冬熬蜜食。', 'OPEN', 4.8);

INSERT IGNORE INTO products (id, shop_id, category_id, name, subtitle, price, stock, sales, cover, images, tags, origin, story, craft, shipping_note, status)
VALUES
(13, 4, 1, '汴京官瓷天青釉茶盏', '雨过天青云破处', 268.00, 18, 96, '/assets/photos/products/13-guangci-tea-bowl.jpg', '/assets/photos/products/13-guangci-tea-bowl.jpg', '官瓷,茶器,非遗', '开封·龙亭区', '北宋官窑专为宫廷烧造，釉色取雨后天空的淡青，开片如冰裂，是宋人审美的极致注脚。', '仿宋官窑工艺，天青釉，自然开片，手工修坯。', '锦盒包装，48小时内发出', 'ON_SALE'),
(14, 4, 1, '官瓷莲纹小口瓶', '一器一世界', 428.00, 9, 41, '/assets/photos/products/14-guangci-vase.jpg', '/assets/photos/products/14-guangci-vase.jpg', '官瓷,摆件,窑变', '开封·龙亭区', '小口、长颈、圆腹，瓶身暗刻莲纹，摆在案头，是宋人插一枝梅的雅事。', '手工拉坯，1300℃高温还原烧，窑变釉面。', '木架加固，顺丰陆运', 'ON_SALE'),
(15, 1, 1, '汴绣并蒂莲香囊', '针脚里藏着一整个夏天', 88.00, 42, 152, '/assets/photos/products/15-sachet.jpg', '/assets/photos/products/15-sachet.jpg', '汴绣,香囊,手作', '开封·龙亭区', '并蒂莲取同心之意，内填艾草与白芷，端午挂于襟前，是旧时开封的节气仪式。', '纯手工刺绣，真丝缎面，内填中草药香包。', '含替换香芯，礼袋发货', 'ON_SALE'),
(16, 2, 2, '朱仙镇年画明信片（十二张）', '把门神寄给远方的朋友', 29.00, 120, 231, '/assets/photos/products/16-postcard.jpg', '/assets/photos/products/16-postcard.jpg', '年画,明信片,文创', '开封·朱仙镇', '十二张一套，从门神、财神到戏曲故事，选的是朱仙镇老版中最有代表性的图样。', '原版高清扫描，特种纸印刷，烫金边框。', '现货24小时内发出', 'ON_SALE'),
(17, 3, 4, '宋式点茶茶筅套装', '击拂之间，雪沫乳花', 158.00, 26, 88, '/assets/photos/products/17-chaxian.jpg', '/assets/photos/products/17-chaxian.jpg', '点茶,茶器,宋韵', '开封·书店街', '宋人点茶以茶筅击拂，白沫浮盏如雪。套装含茶筅、茶盏与点茶手册，还原一盏宋茶。', '手工竹制茶筅，白瓷茶盏，附点茶步骤图册。', '礼盒装，易碎件加厚包装', 'ON_SALE'),
(18, 3, 5, '开封桶子鸡（整只）', '老汤卤出来的开封味', 78.00, 30, 174, '/assets/photos/products/18-tongziji.jpg', '/assets/photos/products/18-tongziji.jpg', '桶子鸡,卤味,老字号', '开封·鼓楼区', '桶子鸡形如桶状，皮脆肉嫩，讲究用老汤慢卤，凉透后切块，佐酒最宜。', '老汤卤制8小时，真空锁鲜，冷链发出。', '冷链配送，收到后冷藏3日内食用', 'ON_SALE'),
(19, 5, 5, '开封灌汤包（速冻装）', '先开窗，后喝汤', 42.00, 60, 268, '/assets/photos/products/19-guanzhu.jpg', '/assets/photos/products/19-guanzhu.jpg', '灌汤包,早餐,手工', '开封·鼓楼区', '灌汤包的汤是皮冻遇热化开的，十八道褶收口，蒸足八分钟，先咬一小口吸汤。', '手工擀皮包制，速冻锁鲜，附蒸制说明。', '冷链配送，-18℃冷冻保存', 'ON_SALE'),
(20, 5, 3, '蜜三刀（老式蜜食）', '甜得理直气壮', 26.00, 80, 196, '/assets/photos/products/20-misandao.jpg', '/assets/photos/products/20-misandao.jpg', '蜜三刀,传统糕点,甜食', '开封·鼓楼区', '三刀划开一道蜜，糖浆浸透面坯，外脆里软，是开封人茶桌上的老甜点。', '传统糖浆浸制，手工切制，独立小包。', '常温阴凉保存，保质期20天', 'ON_SALE'),
(21, 5, 3, '桂花米糕', '一屉桂花，半城香气', 32.00, 55, 143, '/assets/photos/products/21-guihuagao.jpg', '/assets/photos/products/21-guihuagao.jpg', '桂花,米糕,节气', '开封·书店街', '秋天开封满城桂香，米糕上撒一层糖桂花，软糯清甜，配茶正好。', '现磨米粉，手工过筛，当日现蒸。', '当日现做，冷链配送，2日内食用', 'ON_SALE'),
(22, 5, 3, '手工花生酥', '一口碎在舌尖的花生', 22.00, 90, 302, '/assets/photos/products/22-huashengsu.jpg', '/assets/photos/products/22-huashengsu.jpg', '花生酥,酥糖,伴手礼', '开封·鼓楼区', '选用本地饱满花生，低温焙香后与麦芽糖同熬，切块时能听到酥脆声。', '低温烘焙，麦芽糖熬制，手工切块。', '独立包装，常温保存30天', 'ON_SALE'),
(23, 3, 5, '汴梁西瓜酱豆', '一碗白粥的灵魂搭档', 34.00, 48, 129, '/assets/photos/products/23-xiguajiang.jpg', '/assets/photos/products/23-xiguajiang.jpg', '西瓜酱,下饭,老味道', '开封·顺河区', '夏日西瓜入酱，与黄豆同晒，咸香微甜，是老开封人早餐桌上的固定角色。', '传统晒制，无防腐剂，玻璃罐密封。', '常温运输，开封后冷藏', 'ON_SALE'),
(24, 3, 4, '大宋龙团茶饼', '碾茶为末，点成一盏', 198.00, 22, 67, '/assets/photos/products/24-longtuan.jpg', '/assets/photos/products/24-longtuan.jpg', '龙团,茶饼,宋茶', '开封·龙亭区', '龙团凤饼是宋代贡茶形制，饼面压龙纹，饮时碾末点汤，一盏里尽是宋人风雅。', '古法蒸青压制，龙纹模具成型，附茶刀。', '礼盒装，防潮避光保存', 'ON_SALE'),
(25, 3, 4, '玫瑰花冠茶', '花冠完整，一朵一杯', 58.00, 66, 158, '/assets/photos/products/25-meiguihua.jpg', '/assets/photos/products/25-meiguihua.jpg', '玫瑰花茶,花草茶,养颜', '开封·鼓楼区', '清晨采摘的头茬玫瑰花冠，烘干后完整如初，一朵入杯，汤色由浅转粉。', '低温烘干，无硫熏，独立小罐。', '密封避光，建议12个月内饮用', 'ON_SALE');

INSERT IGNORE INTO orders (id, order_no, user_id, shop_id, address_snapshot, total_amount, status, pay_time, ship_time, finish_time, cancel_time, created_at)
VALUES
(1004, 'FW2026001004', 18, 4, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 268.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 60 DAY), DATE_SUB(NOW(), INTERVAL 59 DAY), DATE_SUB(NOW(), INTERVAL 58 DAY), NULL, DATE_SUB(NOW(), INTERVAL 61 DAY)),
(1005, 'FW2026001005', 11, 4, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 268.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 57 DAY), DATE_SUB(NOW(), INTERVAL 56 DAY), DATE_SUB(NOW(), INTERVAL 55 DAY), NULL, DATE_SUB(NOW(), INTERVAL 58 DAY)),
(1006, 'FW2026001006', 14, 4, '北京市朝阳区望京街道望京西路9号 许南枝 13800000013', 268.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 55 DAY), DATE_SUB(NOW(), INTERVAL 54 DAY), DATE_SUB(NOW(), INTERVAL 53 DAY), NULL, DATE_SUB(NOW(), INTERVAL 56 DAY)),
(1007, 'FW2026001007', 18, 4, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 428.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 52 DAY), DATE_SUB(NOW(), INTERVAL 51 DAY), DATE_SUB(NOW(), INTERVAL 50 DAY), NULL, DATE_SUB(NOW(), INTERVAL 53 DAY)),
(1008, 'FW2026001008', 11, 4, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 428.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 49 DAY), DATE_SUB(NOW(), INTERVAL 48 DAY), DATE_SUB(NOW(), INTERVAL 47 DAY), NULL, DATE_SUB(NOW(), INTERVAL 50 DAY)),
(1009, 'FW2026001009', 15, 1, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 88.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 46 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 44 DAY), NULL, DATE_SUB(NOW(), INTERVAL 47 DAY)),
(1010, 'FW2026001010', 18, 1, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 88.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 43 DAY), DATE_SUB(NOW(), INTERVAL 42 DAY), DATE_SUB(NOW(), INTERVAL 41 DAY), NULL, DATE_SUB(NOW(), INTERVAL 44 DAY)),
(1011, 'FW2026001011', 11, 1, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 88.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 41 DAY), DATE_SUB(NOW(), INTERVAL 40 DAY), DATE_SUB(NOW(), INTERVAL 39 DAY), NULL, DATE_SUB(NOW(), INTERVAL 42 DAY)),
(1012, 'FW2026001012', 15, 2, '北京市朝阳区望京街道望京西路9号 许南枝 13800000013', 29.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 38 DAY), DATE_SUB(NOW(), INTERVAL 37 DAY), DATE_SUB(NOW(), INTERVAL 36 DAY), NULL, DATE_SUB(NOW(), INTERVAL 39 DAY)),
(1013, 'FW2026001013', 18, 2, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 29.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 37 DAY), DATE_SUB(NOW(), INTERVAL 36 DAY), DATE_SUB(NOW(), INTERVAL 35 DAY), NULL, DATE_SUB(NOW(), INTERVAL 38 DAY)),
(1014, 'FW2026001014', 11, 2, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 29.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 34 DAY), DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY), NULL, DATE_SUB(NOW(), INTERVAL 35 DAY)),
(1015, 'FW2026001015', 15, 3, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 158.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY), DATE_SUB(NOW(), INTERVAL 31 DAY), NULL, DATE_SUB(NOW(), INTERVAL 34 DAY)),
(1016, 'FW2026001016', 18, 3, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 158.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY), NULL, DATE_SUB(NOW(), INTERVAL 31 DAY)),
(1017, 'FW2026001017', 11, 3, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 158.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY), NULL, DATE_SUB(NOW(), INTERVAL 30 DAY)),
(1018, 'FW2026001018', 15, 3, '北京市朝阳区望京街道望京西路9号 许南枝 13800000013', 78.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY), NULL, DATE_SUB(NOW(), INTERVAL 29 DAY)),
(1019, 'FW2026001019', 18, 3, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 78.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY), NULL, DATE_SUB(NOW(), INTERVAL 28 DAY)),
(1020, 'FW2026001020', 11, 3, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 78.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY), NULL, DATE_SUB(NOW(), INTERVAL 27 DAY)),
(1021, 'FW2026001021', 15, 5, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 42.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 23 DAY), DATE_SUB(NOW(), INTERVAL 22 DAY), DATE_SUB(NOW(), INTERVAL 21 DAY), NULL, DATE_SUB(NOW(), INTERVAL 24 DAY)),
(1022, 'FW2026001022', 18, 5, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 42.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 21 DAY), DATE_SUB(NOW(), INTERVAL 20 DAY), DATE_SUB(NOW(), INTERVAL 19 DAY), NULL, DATE_SUB(NOW(), INTERVAL 22 DAY)),
(1023, 'FW2026001023', 11, 5, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 42.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 17 DAY), DATE_SUB(NOW(), INTERVAL 16 DAY), NULL, DATE_SUB(NOW(), INTERVAL 19 DAY)),
(1024, 'FW2026001024', 15, 5, '北京市朝阳区望京街道望京西路9号 许南枝 13800000013', 26.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 17 DAY), DATE_SUB(NOW(), INTERVAL 16 DAY), DATE_SUB(NOW(), INTERVAL 15 DAY), NULL, DATE_SUB(NOW(), INTERVAL 18 DAY)),
(1025, 'FW2026001025', 18, 5, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 26.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 15 DAY), DATE_SUB(NOW(), INTERVAL 14 DAY), DATE_SUB(NOW(), INTERVAL 13 DAY), NULL, DATE_SUB(NOW(), INTERVAL 16 DAY)),
(1026, 'FW2026001026', 12, 5, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 32.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 11 DAY), DATE_SUB(NOW(), INTERVAL 10 DAY), NULL, DATE_SUB(NOW(), INTERVAL 13 DAY)),
(1027, 'FW2026001027', 15, 5, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 32.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_SUB(NOW(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 8 DAY), NULL, DATE_SUB(NOW(), INTERVAL 11 DAY)),
(1028, 'FW2026001028', 18, 5, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 32.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 8 DAY), DATE_SUB(NOW(), INTERVAL 7 DAY), DATE_SUB(NOW(), INTERVAL 6 DAY), NULL, DATE_SUB(NOW(), INTERVAL 9 DAY)),
(1029, 'FW2026001029', 12, 5, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 22.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY), NULL, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(1030, 'FW2026001030', 15, 5, '北京市朝阳区望京街道望京西路9号 许南枝 13800000013', 22.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY), NULL, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(1031, 'FW2026001031', 18, 5, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 22.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), NULL, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(1032, 'FW2026001032', 12, 3, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 34.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1033, 'FW2026001033', 15, 3, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 34.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1034, 'FW2026001034', 18, 3, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 34.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1035, 'FW2026001035', 12, 3, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 198.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1036, 'FW2026001036', 15, 3, '北京市朝阳区望京街道望京西路9号 许南枝 13800000013', 198.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1037, 'FW2026001037', 18, 3, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 198.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1038, 'FW2026001038', 12, 3, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 58.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1039, 'FW2026001039', 15, 3, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 58.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(1040, 'FW2026001040', 18, 3, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 58.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL -1 DAY), NULL, DATE_SUB(NOW(), INTERVAL 2 DAY));

INSERT IGNORE INTO order_items (id, order_id, product_id, product_name, product_cover, price, quantity, reviewed)
VALUES
(1000, 1004, 13, '汴京官瓷天青釉茶盏', '/assets/photos/products/13-guangci-tea-bowl.jpg', 268.00, 1, 1),
(1001, 1005, 13, '汴京官瓷天青釉茶盏', '/assets/photos/products/13-guangci-tea-bowl.jpg', 268.00, 1, 1),
(1002, 1006, 13, '汴京官瓷天青釉茶盏', '/assets/photos/products/13-guangci-tea-bowl.jpg', 268.00, 1, 1),
(1003, 1007, 14, '官瓷莲纹小口瓶', '/assets/photos/products/14-guangci-vase.jpg', 428.00, 1, 1),
(1004, 1008, 14, '官瓷莲纹小口瓶', '/assets/photos/products/14-guangci-vase.jpg', 428.00, 1, 1),
(1005, 1009, 15, '汴绣并蒂莲香囊', '/assets/photos/products/15-sachet.jpg', 88.00, 1, 1),
(1006, 1010, 15, '汴绣并蒂莲香囊', '/assets/photos/products/15-sachet.jpg', 88.00, 1, 1),
(1007, 1011, 15, '汴绣并蒂莲香囊', '/assets/photos/products/15-sachet.jpg', 88.00, 1, 1),
(1008, 1012, 16, '朱仙镇年画明信片（十二张）', '/assets/photos/products/16-postcard.jpg', 29.00, 1, 1),
(1009, 1013, 16, '朱仙镇年画明信片（十二张）', '/assets/photos/products/16-postcard.jpg', 29.00, 1, 1),
(1010, 1014, 16, '朱仙镇年画明信片（十二张）', '/assets/photos/products/16-postcard.jpg', 29.00, 1, 1),
(1011, 1015, 17, '宋式点茶茶筅套装', '/assets/photos/products/17-chaxian.jpg', 158.00, 1, 1),
(1012, 1016, 17, '宋式点茶茶筅套装', '/assets/photos/products/17-chaxian.jpg', 158.00, 1, 1),
(1013, 1017, 17, '宋式点茶茶筅套装', '/assets/photos/products/17-chaxian.jpg', 158.00, 1, 1),
(1014, 1018, 18, '开封桶子鸡（整只）', '/assets/photos/products/18-tongziji.jpg', 78.00, 1, 1),
(1015, 1019, 18, '开封桶子鸡（整只）', '/assets/photos/products/18-tongziji.jpg', 78.00, 1, 1),
(1016, 1020, 18, '开封桶子鸡（整只）', '/assets/photos/products/18-tongziji.jpg', 78.00, 1, 1),
(1017, 1021, 19, '开封灌汤包（速冻装）', '/assets/photos/products/19-guanzhu.jpg', 42.00, 1, 1),
(1018, 1022, 19, '开封灌汤包（速冻装）', '/assets/photos/products/19-guanzhu.jpg', 42.00, 1, 1),
(1019, 1023, 19, '开封灌汤包（速冻装）', '/assets/photos/products/19-guanzhu.jpg', 42.00, 1, 1),
(1020, 1024, 20, '蜜三刀（老式蜜食）', '/assets/photos/products/20-misandao.jpg', 26.00, 1, 1),
(1021, 1025, 20, '蜜三刀（老式蜜食）', '/assets/photos/products/20-misandao.jpg', 26.00, 1, 1),
(1022, 1026, 21, '桂花米糕', '/assets/photos/products/21-guihuagao.jpg', 32.00, 1, 1),
(1023, 1027, 21, '桂花米糕', '/assets/photos/products/21-guihuagao.jpg', 32.00, 1, 1),
(1024, 1028, 21, '桂花米糕', '/assets/photos/products/21-guihuagao.jpg', 32.00, 1, 1),
(1025, 1029, 22, '手工花生酥', '/assets/photos/products/22-huashengsu.jpg', 22.00, 1, 1),
(1026, 1030, 22, '手工花生酥', '/assets/photos/products/22-huashengsu.jpg', 22.00, 1, 1),
(1027, 1031, 22, '手工花生酥', '/assets/photos/products/22-huashengsu.jpg', 22.00, 1, 1),
(1028, 1032, 23, '汴梁西瓜酱豆', '/assets/photos/products/23-xiguajiang.jpg', 34.00, 1, 1),
(1029, 1033, 23, '汴梁西瓜酱豆', '/assets/photos/products/23-xiguajiang.jpg', 34.00, 1, 1),
(1030, 1034, 23, '汴梁西瓜酱豆', '/assets/photos/products/23-xiguajiang.jpg', 34.00, 1, 1),
(1031, 1035, 24, '大宋龙团茶饼', '/assets/photos/products/24-longtuan.jpg', 198.00, 1, 1),
(1032, 1036, 24, '大宋龙团茶饼', '/assets/photos/products/24-longtuan.jpg', 198.00, 1, 1),
(1033, 1037, 24, '大宋龙团茶饼', '/assets/photos/products/24-longtuan.jpg', 198.00, 1, 1),
(1034, 1038, 25, '玫瑰花冠茶', '/assets/photos/products/25-meiguihua.jpg', 58.00, 1, 1),
(1035, 1039, 25, '玫瑰花冠茶', '/assets/photos/products/25-meiguihua.jpg', 58.00, 1, 1),
(1036, 1040, 25, '玫瑰花冠茶', '/assets/photos/products/25-meiguihua.jpg', 58.00, 1, 1);

INSERT IGNORE INTO reviews (id, order_item_id, user_id, product_id, shop_id, rating, content, reply, reply_at, status, created_at)
VALUES
(2, 1000, 18, 13, 4, 5, '茶盏釉色太漂亮了，天青里透一点月白，放在茶席上一下子就有宋味了。', '谢谢您的喜欢，官瓷讲究的是釉色与开片的耐看，愿它常伴您的茶席。', DATE_SUB(NOW(), INTERVAL 57 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 58 DAY)),
(3, 1001, 11, 13, 4, 5, '开片纹路很自然，摸着温润，用它点茶仪式感拉满。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 55 DAY)),
(4, 1002, 14, 13, 4, 5, '包装很用心，锦盒里还有防撞棉，送长辈很合适。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 53 DAY)),
(5, 1003, 18, 14, 4, 5, '瓶身线条很秀气，摆在书架上配一枝干花正好。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 50 DAY)),
(6, 1004, 11, 14, 4, 5, '窑变每只都不一样，我这只带一点淡紫，很喜欢。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 47 DAY)),
(7, 1005, 15, 15, 1, 5, '香囊绣得细致，并蒂莲的针脚很密，味道是淡淡的草药香。', '并蒂莲的纹样我们每年只绣一批，感谢您把它带回家。', DATE_SUB(NOW(), INTERVAL 43 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 44 DAY)),
(8, 1006, 18, 15, 1, 4, '端午买来送朋友，她说挂在包上很好看。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 41 DAY)),
(9, 1007, 11, 15, 1, 5, '香味不冲，放衣柜里衣服都有淡淡药香。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 39 DAY)),
(10, 1008, 15, 16, 2, 5, '十二张一套，每张都想寄出去，最后自己留了一半。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 36 DAY)),
(11, 1009, 18, 16, 2, 4, '印刷很清晰，纸张厚实，背面留白写字很舒服。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 35 DAY)),
(12, 1010, 11, 16, 2, 5, '买给外地朋友介绍朱仙镇年画，性价比很高。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 32 DAY)),
(13, 1011, 15, 17, 3, 5, '按册子练了两次就打出沫了，茶筅弹性很好。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 31 DAY)),
(14, 1012, 18, 17, 3, 4, '第一次点茶成功，雪沫浮在盏面上，仪式感满分。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 28 DAY)),
(15, 1013, 11, 17, 3, 5, '套装很齐全，茶盏比想象中大一点。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 27 DAY)),
(16, 1014, 15, 18, 3, 5, '皮脆肉嫩，蘸一点卤汁，配米饭能吃两碗。', '建议切块后回温几分钟，皮会更脆一些，谢谢支持。', DATE_SUB(NOW(), INTERVAL 25 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 26 DAY)),
(17, 1015, 18, 18, 3, 5, '冷链到的时候还是凉的，切块摆盘很有老字号的样子。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 25 DAY)),
(18, 1016, 11, 18, 3, 5, '咸淡刚好，就是整只处理起来要费点功夫。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 24 DAY)),
(19, 1017, 15, 19, 5, 5, '蒸八分钟刚好，汤汁很足，先咬小口吸汤差点烫到。', '蒸制时水开再上笼，八分钟刚好，汤最鲜。', DATE_SUB(NOW(), INTERVAL 20 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 21 DAY)),
(20, 1018, 18, 19, 5, 4, '十八个褶很均匀，看得出是手工的。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 19 DAY)),
(21, 1019, 11, 19, 5, 5, '速冻装很方便，早上蒸一屉当早餐。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 16 DAY)),
(22, 1020, 15, 20, 5, 5, '甜是真甜，配茶刚好中和，小时候的味道。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 15 DAY)),
(23, 1021, 18, 20, 5, 4, '外皮脆里面软，蜜味很足，一袋很快见底。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 13 DAY)),
(24, 1022, 12, 21, 5, 5, '桂花的香气很正，米糕软糯不粘牙。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 10 DAY)),
(25, 1023, 15, 21, 5, 5, '当天现做的，收到还带着凉气，配龙井很好。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 8 DAY)),
(26, 1024, 18, 21, 5, 5, '甜度克制，比外面卖的清爽。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 6 DAY)),
(27, 1025, 12, 22, 5, 5, '咬下去满口花生香，酥得掉渣。', '花生酥受潮会软，开封后记得密封，谢谢喜欢。', DATE_SUB(NOW(), INTERVAL 3 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(28, 1026, 15, 22, 5, 4, '办公室常备，配咖啡意外地搭。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(29, 1027, 18, 22, 5, 5, '独立小包很方便，送人也体面。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 0 DAY)),
(30, 1028, 12, 23, 3, 5, '咸香带一点西瓜的清甜，拌面条很下饭。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(31, 1029, 15, 23, 3, 5, '玻璃罐装得很满，够吃一阵子。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(32, 1030, 18, 23, 3, 5, '味道比超市买的更家常，能吃出晒过的香气。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(33, 1031, 12, 24, 3, 5, '饼面龙纹压得很清楚，碾茶的时候茶香很足。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(34, 1032, 15, 24, 3, 4, '第一次喝宋式点茶，按步骤做下来很有成就感。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(35, 1033, 18, 24, 3, 5, '茶味偏醇厚，回甘慢但持久。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(36, 1034, 12, 25, 3, 5, '一朵泡开占满整个杯子，汤色粉得很自然。', '头茬花冠产量不多，感谢您的认可。', DATE_SUB(NOW(), INTERVAL 0 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(37, 1035, 15, 25, 3, 5, '香气清甜不冲，睡前一杯很舒服。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY)),
(38, 1036, 18, 25, 3, 5, '花冠是完整的，不是碎花瓣，看得出挑过。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL -1 DAY));
-- 为原有 12 件商品补足评价（含已完成订单）

INSERT IGNORE INTO orders (id, order_no, user_id, shop_id, address_snapshot, total_amount, status, pay_time, ship_time, finish_time, cancel_time, created_at)
VALUES
(2001, 'FW2026002001', 10, 1, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 68.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 56 DAY), DATE_SUB(NOW(), INTERVAL 55 DAY), DATE_SUB(NOW(), INTERVAL 54 DAY), NULL, DATE_SUB(NOW(), INTERVAL 57 DAY)),
(2002, 'FW2026002002', 17, 1, '上海市徐汇区漕溪北路88号 许南枝 13800000013', 68.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 54 DAY), DATE_SUB(NOW(), INTERVAL 53 DAY), DATE_SUB(NOW(), INTERVAL 52 DAY), NULL, DATE_SUB(NOW(), INTERVAL 55 DAY)),
(2003, 'FW2026002003', 14, 1, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 68.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 53 DAY), DATE_SUB(NOW(), INTERVAL 52 DAY), DATE_SUB(NOW(), INTERVAL 51 DAY), NULL, DATE_SUB(NOW(), INTERVAL 54 DAY)),
(2004, 'FW2026002004', 12, 1, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 159.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 52 DAY), DATE_SUB(NOW(), INTERVAL 51 DAY), DATE_SUB(NOW(), INTERVAL 50 DAY), NULL, DATE_SUB(NOW(), INTERVAL 53 DAY)),
(2005, 'FW2026002005', 9, 1, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 159.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 51 DAY), DATE_SUB(NOW(), INTERVAL 50 DAY), DATE_SUB(NOW(), INTERVAL 49 DAY), NULL, DATE_SUB(NOW(), INTERVAL 52 DAY)),
(2006, 'FW2026002006', 16, 1, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 159.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 49 DAY), DATE_SUB(NOW(), INTERVAL 48 DAY), DATE_SUB(NOW(), INTERVAL 47 DAY), NULL, DATE_SUB(NOW(), INTERVAL 50 DAY)),
(2007, 'FW2026002007', 14, 1, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 88.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 48 DAY), DATE_SUB(NOW(), INTERVAL 47 DAY), DATE_SUB(NOW(), INTERVAL 46 DAY), NULL, DATE_SUB(NOW(), INTERVAL 49 DAY)),
(2008, 'FW2026002008', 11, 1, '上海市徐汇区漕溪北路88号 许南枝 13800000013', 88.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 47 DAY), DATE_SUB(NOW(), INTERVAL 46 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY), NULL, DATE_SUB(NOW(), INTERVAL 48 DAY)),
(2009, 'FW2026002009', 18, 1, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 88.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 46 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 44 DAY), NULL, DATE_SUB(NOW(), INTERVAL 47 DAY)),
(2010, 'FW2026002010', 16, 1, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 39.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 44 DAY), DATE_SUB(NOW(), INTERVAL 43 DAY), NULL, DATE_SUB(NOW(), INTERVAL 46 DAY)),
(2011, 'FW2026002011', 13, 1, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 39.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 43 DAY), DATE_SUB(NOW(), INTERVAL 42 DAY), DATE_SUB(NOW(), INTERVAL 41 DAY), NULL, DATE_SUB(NOW(), INTERVAL 44 DAY)),
(2012, 'FW2026002012', 10, 1, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 39.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 42 DAY), DATE_SUB(NOW(), INTERVAL 41 DAY), DATE_SUB(NOW(), INTERVAL 40 DAY), NULL, DATE_SUB(NOW(), INTERVAL 43 DAY)),
(2013, 'FW2026002013', 18, 3, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 46.80, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 40 DAY), DATE_SUB(NOW(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 38 DAY), NULL, DATE_SUB(NOW(), INTERVAL 41 DAY)),
(2014, 'FW2026002014', 15, 3, '上海市徐汇区漕溪北路88号 许南枝 13800000013', 46.80, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 38 DAY), DATE_SUB(NOW(), INTERVAL 37 DAY), NULL, DATE_SUB(NOW(), INTERVAL 40 DAY)),
(2015, 'FW2026002015', 12, 3, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 46.80, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 37 DAY), DATE_SUB(NOW(), INTERVAL 36 DAY), DATE_SUB(NOW(), INTERVAL 35 DAY), NULL, DATE_SUB(NOW(), INTERVAL 38 DAY)),
(2016, 'FW2026002016', 10, 3, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 59.90, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 36 DAY), DATE_SUB(NOW(), INTERVAL 35 DAY), DATE_SUB(NOW(), INTERVAL 34 DAY), NULL, DATE_SUB(NOW(), INTERVAL 37 DAY)),
(2017, 'FW2026002017', 17, 3, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 59.90, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 35 DAY), DATE_SUB(NOW(), INTERVAL 34 DAY), DATE_SUB(NOW(), INTERVAL 33 DAY), NULL, DATE_SUB(NOW(), INTERVAL 36 DAY)),
(2018, 'FW2026002018', 14, 3, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 59.90, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY), DATE_SUB(NOW(), INTERVAL 31 DAY), NULL, DATE_SUB(NOW(), INTERVAL 34 DAY)),
(2019, 'FW2026002019', 12, 3, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 42.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 32 DAY), DATE_SUB(NOW(), INTERVAL 31 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY), NULL, DATE_SUB(NOW(), INTERVAL 33 DAY)),
(2020, 'FW2026002020', 9, 3, '上海市徐汇区漕溪北路88号 许南枝 13800000013', 42.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 31 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 29 DAY), NULL, DATE_SUB(NOW(), INTERVAL 32 DAY)),
(2021, 'FW2026002021', 16, 3, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 42.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY), NULL, DATE_SUB(NOW(), INTERVAL 31 DAY)),
(2022, 'FW2026002022', 14, 3, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 76.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY), NULL, DATE_SUB(NOW(), INTERVAL 30 DAY)),
(2023, 'FW2026002023', 11, 3, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 76.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY), NULL, DATE_SUB(NOW(), INTERVAL 29 DAY)),
(2024, 'FW2026002024', 18, 3, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 76.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY), NULL, DATE_SUB(NOW(), INTERVAL 27 DAY)),
(2025, 'FW2026002025', 16, 1, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 128.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 23 DAY), NULL, DATE_SUB(NOW(), INTERVAL 26 DAY)),
(2026, 'FW2026002026', 13, 1, '上海市徐汇区漕溪北路88号 许南枝 13800000013', 128.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 23 DAY), DATE_SUB(NOW(), INTERVAL 22 DAY), NULL, DATE_SUB(NOW(), INTERVAL 25 DAY)),
(2027, 'FW2026002027', 10, 1, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 128.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 22 DAY), DATE_SUB(NOW(), INTERVAL 21 DAY), DATE_SUB(NOW(), INTERVAL 20 DAY), NULL, DATE_SUB(NOW(), INTERVAL 23 DAY)),
(2028, 'FW2026002028', 18, 2, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 99.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 21 DAY), DATE_SUB(NOW(), INTERVAL 20 DAY), DATE_SUB(NOW(), INTERVAL 19 DAY), NULL, DATE_SUB(NOW(), INTERVAL 22 DAY)),
(2029, 'FW2026002029', 15, 2, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 99.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 19 DAY), DATE_SUB(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 17 DAY), NULL, DATE_SUB(NOW(), INTERVAL 20 DAY)),
(2030, 'FW2026002030', 12, 2, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 99.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 17 DAY), DATE_SUB(NOW(), INTERVAL 16 DAY), NULL, DATE_SUB(NOW(), INTERVAL 19 DAY)),
(2031, 'FW2026002031', 10, 3, '河南省开封市祥符区朱仙镇年画街6号 陆时雨 13800000012', 52.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 16 DAY), DATE_SUB(NOW(), INTERVAL 15 DAY), DATE_SUB(NOW(), INTERVAL 14 DAY), NULL, DATE_SUB(NOW(), INTERVAL 17 DAY)),
(2032, 'FW2026002032', 17, 3, '上海市徐汇区漕溪北路88号 许南枝 13800000013', 52.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 14 DAY), DATE_SUB(NOW(), INTERVAL 13 DAY), DATE_SUB(NOW(), INTERVAL 12 DAY), NULL, DATE_SUB(NOW(), INTERVAL 15 DAY)),
(2033, 'FW2026002033', 14, 3, '河南省开封市顺河回族区解放路21号 程未晚 13800000014', 52.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 13 DAY), DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 11 DAY), NULL, DATE_SUB(NOW(), INTERVAL 14 DAY)),
(2034, 'FW2026002034', 12, 1, '河南省开封市龙亭区宋都御街18号 顾青禾 13800000009', 118.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 11 DAY), DATE_SUB(NOW(), INTERVAL 10 DAY), NULL, DATE_SUB(NOW(), INTERVAL 13 DAY)),
(2035, 'FW2026002035', 9, 1, '河南省开封市鼓楼区书店街32号 周予安 13800000010', 118.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_SUB(NOW(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 8 DAY), NULL, DATE_SUB(NOW(), INTERVAL 11 DAY)),
(2036, 'FW2026002036', 16, 1, '河南省郑州市金水区花园路56号 沈听澜 13800000011', 118.00, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 8 DAY), DATE_SUB(NOW(), INTERVAL 7 DAY), NULL, DATE_SUB(NOW(), INTERVAL 10 DAY));

INSERT IGNORE INTO order_items (id, order_id, product_id, product_name, product_cover, price, quantity, reviewed)
VALUES
(1100, 2001, 1, '宋莲双面绣书签', '/assets/photos/products/1-embroidery.jpg', 68.00, 1, 1),
(1101, 2002, 1, '宋莲双面绣书签', '/assets/photos/products/1-embroidery.jpg', 68.00, 1, 1),
(1102, 2003, 1, '宋莲双面绣书签', '/assets/photos/products/1-embroidery.jpg', 68.00, 1, 1),
(1103, 2004, 2, '东京梦华丝巾', '/assets/photos/products/2-silk-scarf.jpg', 159.00, 1, 1),
(1104, 2005, 2, '东京梦华丝巾', '/assets/photos/products/2-silk-scarf.jpg', 159.00, 1, 1),
(1105, 2006, 2, '东京梦华丝巾', '/assets/photos/products/2-silk-scarf.jpg', 159.00, 1, 1),
(1106, 2007, 3, '朱仙镇门神年画', '/assets/photos/products/3-woodblock-print.jpg', 88.00, 1, 1),
(1107, 2008, 3, '朱仙镇门神年画', '/assets/photos/products/3-woodblock-print.jpg', 88.00, 1, 1),
(1108, 2009, 3, '朱仙镇门神年画', '/assets/photos/products/3-woodblock-print.jpg', 88.00, 1, 1),
(1109, 2010, 4, '祥瑞年画冰箱贴', '/assets/photos/products/4-new-year-magnet.jpg', 39.00, 1, 1),
(1110, 2011, 4, '祥瑞年画冰箱贴', '/assets/photos/products/4-new-year-magnet.jpg', 39.00, 1, 1),
(1111, 2012, 4, '祥瑞年画冰箱贴', '/assets/photos/products/4-new-year-magnet.jpg', 39.00, 1, 1),
(1112, 2013, 5, '开封花生糕礼盒', '/assets/photos/products/5-peanut-cake.jpg', 46.80, 1, 1),
(1113, 2014, 5, '开封花生糕礼盒', '/assets/photos/products/5-peanut-cake.jpg', 46.80, 1, 1),
(1114, 2015, 5, '开封花生糕礼盒', '/assets/photos/products/5-peanut-cake.jpg', 46.80, 1, 1),
(1115, 2016, 6, '宋式四味茶点', '/assets/photos/products/6-chinese-pastry.jpg', 59.90, 1, 1),
(1116, 2017, 6, '宋式四味茶点', '/assets/photos/products/6-chinese-pastry.jpg', 59.90, 1, 1),
(1117, 2018, 6, '宋式四味茶点', '/assets/photos/products/6-chinese-pastry.jpg', 59.90, 1, 1),
(1118, 2019, 7, '黄河菊韵茶', '/assets/photos/products/7-chrysanthemum-tea.jpg', 42.00, 1, 1),
(1119, 2020, 7, '黄河菊韵茶', '/assets/photos/products/7-chrysanthemum-tea.jpg', 42.00, 1, 1),
(1120, 2021, 7, '黄河菊韵茶', '/assets/photos/products/7-chrysanthemum-tea.jpg', 42.00, 1, 1),
(1121, 2022, 8, '菊花雪梨茶礼盒', '/assets/photos/products/8-tea-gift.jpg', 76.00, 1, 1),
(1122, 2023, 8, '菊花雪梨茶礼盒', '/assets/photos/products/8-tea-gift.jpg', 76.00, 1, 1),
(1123, 2024, 8, '菊花雪梨茶礼盒', '/assets/photos/products/8-tea-gift.jpg', 76.00, 1, 1),
(1124, 2025, 9, '州桥明月团扇', '/assets/photos/products/9-round-fan.jpg', 128.00, 1, 1),
(1125, 2026, 9, '州桥明月团扇', '/assets/photos/products/9-round-fan.jpg', 128.00, 1, 1),
(1126, 2027, 9, '州桥明月团扇', '/assets/photos/products/9-round-fan.jpg', 128.00, 1, 1),
(1127, 2028, 10, '朱仙镇剪纸灯', '/assets/photos/products/10-paper-lamp.jpg', 99.00, 1, 1),
(1128, 2029, 10, '朱仙镇剪纸灯', '/assets/photos/products/10-paper-lamp.jpg', 99.00, 1, 1),
(1129, 2030, 10, '朱仙镇剪纸灯', '/assets/photos/products/10-paper-lamp.jpg', 99.00, 1, 1),
(1130, 2031, 11, '开封酱菜小食礼盒', '/assets/photos/products/11-pickles.jpg', 52.00, 1, 1),
(1131, 2032, 11, '开封酱菜小食礼盒', '/assets/photos/products/11-pickles.jpg', 52.00, 1, 1),
(1132, 2033, 11, '开封酱菜小食礼盒', '/assets/photos/products/11-pickles.jpg', 52.00, 1, 1),
(1133, 2034, 12, '宋宴茶果子', '/assets/photos/products/12-tea-pastry.jpg', 118.00, 1, 1),
(1134, 2035, 12, '宋宴茶果子', '/assets/photos/products/12-tea-pastry.jpg', 118.00, 1, 1),
(1135, 2036, 12, '宋宴茶果子', '/assets/photos/products/12-tea-pastry.jpg', 118.00, 1, 1);

INSERT IGNORE INTO reviews (id, order_item_id, user_id, product_id, shop_id, rating, content, reply, reply_at, status, created_at)
VALUES
(40, 1100, 10, 1, 1, 5, '双面绣真的细腻，莲纹两面颜色不一样，翻着看很有意思。', '谢谢您喜欢这枚书签，双面异色是绣娘一针一线换色绣出来的。', DATE_SUB(NOW(), INTERVAL 53 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 54 DAY)),
(41, 1101, 17, 1, 1, 5, '书签比想象中小一点，但做工扎实，配流苏很雅。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 52 DAY)),
(42, 1102, 14, 1, 1, 4, '夹在诗集里，每次翻到都心情很好。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 51 DAY)),
(43, 1103, 12, 2, 1, 5, '丝巾的印花很有古画的味道，搭素色衣服很好看。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 50 DAY)),
(44, 1104, 9, 2, 1, 5, '12姆米的手感垂顺，卷边做得很齐。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 49 DAY)),
(45, 1105, 16, 2, 1, 5, '送妈妈的礼物，她说颜色显气质。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 47 DAY)),
(46, 1106, 14, 3, 1, 5, '线条和配色都是老味道，卷筒发货没有折痕。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 46 DAY)),
(47, 1107, 11, 3, 1, 5, '贴在门上有点舍不得，先挂起来看看。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 45 DAY)),
(48, 1108, 18, 3, 1, 5, '手工点染的颜色比印刷的活，色差是特色。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 44 DAY)),
(49, 1109, 16, 4, 1, 5, '木质冰箱贴很有分量，磁力够，不掉。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 43 DAY)),
(50, 1110, 13, 4, 1, 5, '年画图案挑得好，冰箱一下子有了年味。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 41 DAY)),
(51, 1111, 10, 4, 1, 4, '买了三个送同事，都问在哪买的。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 40 DAY)),
(52, 1112, 18, 5, 3, 5, '酥到掉渣，花生香很足，不齁甜。', '花生糕没有防腐剂，收到后建议两周内吃完，谢谢支持。', DATE_SUB(NOW(), INTERVAL 37 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 38 DAY)),
(53, 1113, 15, 5, 3, 5, '独立小包装方便，带到办公室分给大家。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 37 DAY)),
(54, 1114, 12, 5, 3, 5, '礼盒装送人合适，就是保质期短要尽快吃。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 35 DAY)),
(55, 1115, 10, 6, 3, 5, '四味配茶正好，桂花酥最惊艳。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 34 DAY)),
(56, 1116, 17, 6, 3, 5, '小批次做的，能吃出新鲜感，不似工厂货。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 33 DAY)),
(57, 1117, 14, 6, 3, 5, '礼盒里分装得很整齐，摆茶席很上镜。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 31 DAY)),
(58, 1118, 12, 7, 3, 5, '胎菊很干净，泡开是一整朵，汤色淡金。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 30 DAY)),
(59, 1119, 9, 7, 3, 5, '香气清雅不苦，办公室常备。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 29 DAY)),
(60, 1120, 16, 7, 3, 4, '一罐能喝很久，性价比不错。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 28 DAY)),
(61, 1121, 14, 8, 3, 5, '配比很舒服，雪梨的清甜中和了菊花的凉。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 27 DAY)),
(62, 1122, 11, 8, 3, 5, '分罐锁鲜做得好，送长辈很体面。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 26 DAY)),
(63, 1123, 18, 8, 3, 4, '12袋刚好一个月，冲起来方便。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 24 DAY)),
(64, 1124, 16, 9, 1, 5, '扇面的绣工很细，花鸟层次分明。', '团扇的锦袋是随扇附赠的，出门带着方便，谢谢喜欢。', DATE_SUB(NOW(), INTERVAL 22 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 23 DAY)),
(65, 1125, 13, 9, 1, 5, '竹骨轻，摇起来不累，配锦袋可以随身带。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 22 DAY)),
(66, 1126, 10, 9, 1, 4, '拍照道具一流，朋友都以为我在开封。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 20 DAY)),
(67, 1127, 18, 10, 2, 5, '灯亮起来花鸟的纹样投在墙上，氛围感十足。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 19 DAY)),
(68, 1128, 15, 10, 2, 5, '剪纸部分比想象中结实，木架也稳。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 17 DAY)),
(69, 1129, 12, 10, 2, 4, 'USB灯线方便，书桌上一放就有故事。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 16 DAY)),
(70, 1130, 10, 11, 3, 5, '咸鲜脆爽，配白粥是绝配。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 14 DAY)),
(71, 1131, 17, 11, 3, 5, '三罐分量足，开封后记得冷藏。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 12 DAY)),
(72, 1132, 14, 11, 3, 5, '味道家常，能吃到老手艺的影子。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 11 DAY)),
(73, 1133, 12, 12, 1, 5, '造型太精致了，莲花、柿子各一只，舍不得下口。', '茶果子每日现做，收到后三天内口感最好，谢谢认可。', DATE_SUB(NOW(), INTERVAL 9 DAY), 'VISIBLE', DATE_SUB(NOW(), INTERVAL 10 DAY)),
(74, 1134, 9, 12, 1, 5, '低甜不腻，配龙井正好。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 8 DAY)),
(75, 1135, 16, 12, 1, 4, '冷链到的时候还很凉，摆盘拍照很出片。', NULL, NULL, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 7 DAY));
