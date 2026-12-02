-- ====================================================================
-- 图书管理系统 · Java/JDBC 配套测试数据
-- 定位：本文件是 src/backend/sql/06_测试数据.sql 的同步副本，口径完全一致；
--       修改数据基线请先改 06_测试数据.sql 再同步本文件。
-- 执行前提：先建表（create_tables.sql 或 04_init.sql）
-- 基线：管理员 10 / 分类 11 / 读者 10 / 书籍 20 / 副本 30 / 借阅 15；
--       当前未归还 8（其中当前逾期 2：BR004、BR009）；曾逾期 4（含已归还的 BR005、BR015）。
-- ====================================================================

SET NAMES utf8mb4;
USE storageoflibrarysys;

-- --- 管理员 10 人（密码仅为课程演示值，SHA256 落库）---
INSERT INTO Admin (admin_id, name, account, pwd, role) VALUES
('AD001', '图书管理员', 'admin',  SHA2('123456', 256), '超级'),
('AD002', '王管理员',   'admin02', SHA2('123456', 256), '普通'),
('AD003', '李管理员',   'admin03', SHA2('123456', 256), '普通'),
('AD004', '赵管理员',   'admin04', SHA2('123456', 256), '普通'),
('AD005', '钱管理员',   'admin05', SHA2('123456', 256), '普通'),
('AD006', '孙管理员',   'admin06', SHA2('123456', 256), '普通'),
('AD007', '周管理员',   'admin07', SHA2('123456', 256), '普通'),
('AD008', '吴管理员',   'admin08', SHA2('123456', 256), '普通'),
('AD009', '郑管理员',   'admin09', SHA2('123456', 256), '普通'),
('AD010', '冯管理员',   'admin10', SHA2('123456', 256), '超级');

-- --- 分类 11 条：根节点 + 多级子分类（父分类必须先于子分类出现）---
INSERT INTO Category (cat_id, cat_name, parent_id) VALUES
('CAT01',   '计算机',         NULL),
('CAT0101', '计算机-数据库',  'CAT01'),
('CAT0102', '计算机-操作系统','CAT01'),
('CAT02',   '文学',           NULL),
('CAT0201', '文学-小说',      'CAT02'),
('CAT03',   '经济',           NULL),
('CAT0301', '经济-金融',      'CAT03'),
('CAT04',   '历史',           NULL),
('CAT05',   '艺术',           NULL),
('CAT06',   '自然科学',       NULL),
('CAT07',   '教育',           NULL);

-- --- 读者 10 人（R009 已禁用，可验证 borrow_book 返回 -2）---
INSERT INTO Reader (reader_id, name, sex, phone, email, reg_date, status) VALUES
('R001', '张三', '男', '13800000001', 'zhangsan@example.com', '2024-09-01', 1),
('R002', '李四', '女', '13800000002', 'lisi@example.com',     '2024-09-02', 1),
('R003', '王五', '男', '13800000003', 'wangwu@example.com',    '2024-09-03', 1),
('R004', '赵六', '女', '13800000004', 'zhaoliu@example.com',   '2024-09-04', 1),
('R005', '孙七', '男', '13800000005', 'sunqi@example.com',     '2024-09-05', 1),
('R006', '周八', '女', '13800000006', 'zhouba@example.com',    '2024-09-06', 1),
('R007', '吴九', '男', '13800000007', 'wujiu@example.com',     '2024-09-07', 1),
('R008', '郑十', '女', '13800000008', 'zhengshi@example.com',  '2024-09-08', 1),
('R009', '冯十一', '男', '13800000009', 'feng11@example.com',  '2024-09-09', 0),
('R010', '陈十二', '女', '13800000010', 'chen12@example.com',  '2024-09-10', 1);

-- --- 书籍 20 本 ---
INSERT INTO Book (book_id, isbn, title, author, publisher, pub_date, cat_id) VALUES
('B001', '978-7-111-21138-2', '数据库系统概念',     '王珊',     '机械工业', '2006-03-01', 'CAT0101'),
('B002', '978-7-111-54493-7', '操作系统概念',       'Abraham',  '机械工业', '2016-01-01', 'CAT0102'),
('B003', '978-7-111-40701-0', '计算机网络',         '谢希仁',   '电子工业', '2013-01-01', 'CAT01'),
('B004', '978-7-111-32751-0', 'Python 编程从入门到实践', 'Eric', '人民邮电', '2016-01-01', 'CAT01'),
('B005', '978-7-111-50606-0', '算法导论',           'CLRS',     '机械工业', '2013-01-01', 'CAT01'),
('B006', '978-7-0200-0103-0', '红楼梦',             '曹雪芹',   '人民文学', '1996-12-01', 'CAT0201'),
('B007', '978-7-0200-0220-0', '西游记',             '吴承恩',   '人民文学', '1996-12-01', 'CAT0201'),
('B008', '978-7-0200-0221-0', '三国演义',           '罗贯中',   '人民文学', '1996-12-01', 'CAT02'),
('B009', '978-7-0200-0222-0', '水浒传',             '施耐庵',   '人民文学', '1996-12-01', 'CAT02'),
('B010', '978-7-0200-0183-0', '活着',               '余华',     '作家',     '2012-08-01', 'CAT0201'),
('B011', '978-7-5086-4741-0', '经济学原理',         '曼昆',     '中信',     '2012-07-01', 'CAT0301'),
('B012', '978-7-5086-4742-0', '国富论',             '亚当·斯密', '中信',     '2012-07-01', 'CAT0301'),
('B013', '978-7-5086-4743-0', '资本论',             '马克思',   '中信',     '2012-07-01', 'CAT03'),
('B014', '978-7-111-59654-0', '深入理解计算机系统', 'Bryant',   '机械工业', '2016-01-01', 'CAT0102'),
('B015', '978-7-111-50588-0', '编译原理',           '龙书',     '机械工业', '2012-01-01', 'CAT01'),
('B016', '978-7-111-50589-0', '数据结构',           '严蔚敏',   '机械工业', '2011-01-01', 'CAT01'),
('B017', '978-7-111-50590-0', '软件工程',           '张海藩',   '机械工业', '2013-01-01', 'CAT01'),
('B018', '978-7-111-50591-0', '人工智能',           'Russell',  '机械工业', '2012-01-01', 'CAT01'),
('B019', '978-7-111-50592-0', '数据库设计',         '李明',     '机械工业', '2010-01-01', 'CAT0101'),
('B020', '978-7-111-50593-0', 'Java 核心技术',      'Horstmann','机械工业', '2013-01-01', 'CAT01');

-- --- 副本 30 本（C001~C022 为原基线，C023~C030 为补齐数据）---
INSERT INTO Copy (copy_id, book_id, asset_no, location, is_available) VALUES
('C001','B001','A00001','二楼A区-01架',1),
('C002','B001','A00002','二楼A区-01架',1),
('C003','B002','A00003','二楼A区-02架',1),
('C004','B003','A00004','二楼A区-03架',0),  -- BR001 在借
('C005','B004','A00005','二楼A区-04架',1),
('C006','B005','A00006','二楼A区-05架',1),
('C007','B006','B00001','二楼B区-01架',0),  -- BR004 当前逾期
('C008','B006','B00002','二楼B区-01架',1),  -- BR002 已归还
('C009','B007','B00003','二楼B区-02架',1),
('C010','B008','B00004','二楼B区-03架',1),
('C011','B009','B00005','二楼B区-04架',0),  -- BR007 在借
('C012','B010','B00006','二楼B区-05架',1),
('C013','B011','C00001','二楼C区-01架',0),  -- BR009 当前逾期
('C014','B012','C00002','二楼C区-02架',0),  -- BR010 在借
('C015','B013','C00003','二楼C区-03架',1),
('C016','B014','A00007','二楼A区-06架',0),  -- BR012 在借
('C017','B015','A00008','二楼A区-07架',1),
('C018','B016','A00009','二楼A区-08架',0),  -- BR014 在借
('C019','B017','A00010','二楼A区-09架',1),
('C020','B018','A00011','二楼A区-10架',0), -- BR003 在借
('C021','B019','A00012','二楼A区-11架',1),
('C022','B020','A00013','二楼A区-12架',1),
('C023','B002','A00014','二楼A区-02架',1),
('C024','B003','A00015','二楼A区-03架',1),
('C025','B005','A00016','二楼A区-05架',1),
('C026','B007','B00007','二楼B区-02架',1),
('C027','B009','B00008','二楼B区-04架',1),
('C028','B012','C00004','二楼C区-02架',1),
('C029','B013','C00005','二楼C区-03架',1),
('C030','B015','A00017','二楼A区-07架',1);

-- --- 借阅记录 15 条（日期按 CURDATE() 相对生成，基线不随当前日期漂移）---
-- 当前未归还 8：BR001/BR003/BR007/BR010/BR012/BR014 在借（借 10 天前、应还 20 天后）
--                + BR004/BR009 当前逾期（借 60 天前、应还 30 天前）；
-- 已归还 7：BR002/BR005/BR006/BR008/BR011/BR013/BR015；
-- 曾逾期 4：BR004/BR009（仍未还）+ BR005/BR015（归还日晚于应还日 5 天）。
INSERT INTO Borrow (borrow_id, reader_id, copy_id, borrow_date, due_date,
                    return_date, status, is_overdue, admin_id, handle_time) VALUES
('BR001','R001','C004', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), NULL, '在借', 0, NULL, NULL),
('BR002','R001','C008', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY), '已归还', 0, 'AD001', DATE_SUB(NOW(), INTERVAL 5 DAY)),
('BR003','R002','C020', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), NULL, '在借', 0, NULL, NULL),
('BR004','R003','C007', DATE_SUB(CURDATE(), INTERVAL 60 DAY), DATE_SUB(CURDATE(), INTERVAL 30 DAY), NULL, '已逾期', 1, NULL, NULL),
('BR005','R003','C009', DATE_SUB(CURDATE(), INTERVAL 70 DAY), DATE_SUB(CURDATE(), INTERVAL 40 DAY), DATE_SUB(CURDATE(), INTERVAL 35 DAY), '已归还', 1, 'AD001', DATE_SUB(NOW(), INTERVAL 35 DAY)),
('BR006','R004','C010', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY), '已归还', 0, 'AD001', DATE_SUB(NOW(), INTERVAL 5 DAY)),
('BR007','R005','C011', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), NULL, '在借', 0, NULL, NULL),
('BR008','R006','C012', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY), '已归还', 0, 'AD001', DATE_SUB(NOW(), INTERVAL 5 DAY)),
('BR009','R007','C013', DATE_SUB(CURDATE(), INTERVAL 60 DAY), DATE_SUB(CURDATE(), INTERVAL 30 DAY), NULL, '已逾期', 1, NULL, NULL),
('BR010','R008','C014', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), NULL, '在借', 0, NULL, NULL),
('BR011','R010','C015', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY), '已归还', 0, 'AD001', DATE_SUB(NOW(), INTERVAL 5 DAY)),
('BR012','R001','C016', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), NULL, '在借', 0, NULL, NULL),
('BR013','R002','C017', DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 5 DAY), '已归还', 0, 'AD001', DATE_SUB(NOW(), INTERVAL 5 DAY)),
('BR014','R005','C018', DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), NULL, '在借', 0, NULL, NULL),
('BR015','R008','C019', DATE_SUB(CURDATE(), INTERVAL 70 DAY), DATE_SUB(CURDATE(), INTERVAL 40 DAY), DATE_SUB(CURDATE(), INTERVAL 35 DAY), '已归还', 1, 'AD001', DATE_SUB(NOW(), INTERVAL 35 DAY));

-- --- 验证数据是否正确 ---
SELECT '管理员数' AS chk, COUNT(*) AS cnt FROM Admin
UNION ALL SELECT '分类数',       COUNT(*) FROM Category
UNION ALL SELECT '读者人数',     COUNT(*) FROM Reader
UNION ALL SELECT '书籍数',       COUNT(*) FROM Book
UNION ALL SELECT '副本总数',     COUNT(*) FROM Copy
UNION ALL SELECT '借阅记录总数', COUNT(*) FROM Borrow
UNION ALL SELECT '当前未归还',   COUNT(*) FROM Borrow WHERE return_date IS NULL
UNION ALL SELECT '当前逾期',     COUNT(*) FROM Borrow WHERE return_date IS NULL AND due_date < CURDATE()
UNION ALL SELECT '曾逾期',       COUNT(*) FROM Borrow WHERE is_overdue = 1;
