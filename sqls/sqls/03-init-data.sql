-- =============================================
-- 教学管理系统初始数据
-- 包含测试账号和基础配置数据
-- 密码统一为: 123456 (BCrypt加密后)
-- =============================================

USE `javaee`;

-- =============================================
-- 1. 插入用户数据
-- =============================================

-- 管理员账号
INSERT INTO `tb_user` (`username`, `password`, `role`, `real_name`, `gender`, `email`, `phone`, `status`) VALUES
('admin001', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'admin', '系统管理员', 'male', 'admin@example.com', '13800000001', 'active'),
('admin002', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'admin', '王管理', 'female', 'admin2@example.com', '13800000002', 'active');

-- 教师账号
INSERT INTO `tb_user` (`username`, `password`, `role`, `real_name`, `gender`, `email`, `phone`, `status`) VALUES
('teacher001', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'teacher', '张教授', 'male', 'teacher001@example.com', '13800001001', 'active'),
('teacher002', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'teacher', '李老师', 'female', 'teacher002@example.com', '13800001002', 'active'),
('teacher003', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'teacher', '王讲师', 'male', 'teacher003@example.com', '13800001003', 'active');

-- 学生账号
INSERT INTO `tb_user` (`username`, `password`, `role`, `real_name`, `gender`, `email`, `phone`, `status`) VALUES
('student001', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'student', '张三', 'male', 'student001@example.com', '13900001001', 'active'),
('student002', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'student', '李四', 'male', 'student002@example.com', '13900001002', 'active'),
('student003', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'student', '王五', 'female', 'student003@example.com', '13900001003', 'active'),
('student004', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'student', '赵六', 'male', 'student004@example.com', '13900001004', 'active'),
('student005', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lZzaxYZfxP5dRBqEi', 'student', '孙七', 'female', 'student005@example.com', '13900001005', 'active');

-- =============================================
-- 2. 插入管理员数据
-- =============================================
INSERT INTO `tb_admin` (`user_id`, `admin_number`, `permission_level`) VALUES
(1, 'A001', 5),
(2, 'A002', 3);

-- =============================================
-- 3. 插入教师数据
-- =============================================
INSERT INTO `tb_teacher` (`user_id`, `teacher_number`, `department`, `title`, `research_field`) VALUES
(3, 'T001', '计算机学院', 'professor', 'Java程序设计,软件工程'),
(4, 'T002', '计算机学院', 'lecturer', '数据库原理,数据挖掘'),
(5, 'T003', '计算机学院', 'associate_professor', 'Web开发,云计算');

-- =============================================
-- 4. 插入学生数据
-- =============================================
INSERT INTO `tb_student` (`user_id`, `student_number`, `major`, `class_name`, `enrollment_year`, `grade`) VALUES
(6, '2021001', '计算机科学与技术', '计算机2101', 2021, 4),
(7, '2021002', '计算机科学与技术', '计算机2101', 2021, 4),
(8, '2021003', '软件工程', '软件2101', 2021, 4),
(9, '2022001', '计算机科学与技术', '计算机2201', 2022, 3),
(10, '2022002', '软件工程', '软件2201', 2022, 3);

-- =============================================
-- 5. 插入课程数据
-- =============================================
INSERT INTO `tb_course` (`course_code`, `name`, `teacher_id`, `teacher_name`, `description`, `semester`, `credit`, `capacity`, `enrolled`, `category`, `status`) VALUES
('CS101', 'Java程序设计', 1, '张教授', 'Java语言基础及面向对象编程', '2025-2026-1', 4.0, 50, 35, '专业必修', 'approved'),
('CS102', '数据结构', 1, '张教授', '数据结构与算法设计', '2025-2026-1', 4.0, 50, 40, '专业必修', 'approved'),
('CS201', '数据库原理', 2, '李老师', '关系型数据库设计与SQL', '2025-2026-1', 3.5, 60, 45, '专业必修', 'approved'),
('CS202', 'Web开发技术', 3, '王讲师', '前后端Web应用开发', '2025-2026-1', 3.0, 40, 30, '专业选修', 'approved'),
('CS203', '操作系统', 1, '张教授', '操作系统原理与实践', '2025-2026-1', 4.0, 50, 38, '专业必修', 'approved');

-- =============================================
-- 6. 插入选课记录(部分学生)
-- =============================================
INSERT INTO `tb_course_selection` (`student_id`, `student_name`, `course_id`, `course_name`, `status`, `final_score`) VALUES
(1, '张三', 1, 'Java程序设计', 'selected', NULL),
(1, '张三', 3, '数据库原理', 'selected', NULL),
(2, '李四', 1, 'Java程序设计', 'selected', NULL),
(2, '李四', 2, '数据结构', 'selected', NULL),
(3, '王五', 3, '数据库原理', 'selected', NULL),
(3, '王五', 4, 'Web开发技术', 'selected', NULL);

-- =============================================
-- 7. 插入作业数据
-- =============================================
INSERT INTO `tb_homework` (`course_id`, `course_name`, `title`, `description`, `requirements`, `score`, `deadline`) VALUES
(1, 'Java程序设计', 'Java基础练习1', '完成Java语法基础练习题', '1. 实现基本数据类型运算\n2. 完成字符串处理任务\n3. 编写简单类定义', 100, '2025-12-01 23:59:59'),
(1, 'Java程序设计', 'Java面向对象编程', '设计并实现一个图书管理系统', '1. 使用类和对象\n2. 实现继承和多态\n3. 异常处理', 150, '2025-12-15 23:59:59'),
(3, '数据库原理', 'SQL查询练习', '完成SQL查询题目', '编写复杂SQL查询语句，包含JOIN、子查询等', 100, '2025-12-05 23:59:59');

-- =============================================
-- 8. 插入实验数据
-- =============================================
INSERT INTO `tb_experiment` (`course_id`, `course_name`, `title`, `description`, `requirements`, `deadline`, `environment_type`, `environment_config`) VALUES
(1, 'Java程序设计', 'Java开发环境搭建', '配置Java开发环境并编写Hello World程序', '1. 安装JDK\n2. 配置环境变量\n3. 使用IDE编写程序', '2025-11-30 23:59:59', 'local', NULL),
(1, 'Java程序设计', 'Java集合框架实验', '熟练掌握Java集合框架的使用', '1. ArrayList使用\n2. HashMap使用\n3. 性能对比分析', '2025-12-10 23:59:59', 'cloud', '{"image": "openjdk:17", "cpu": "2核", "memory": "4GB"}'),
(3, '数据库原理', 'MySQL数据库实验', '创建数据库和表，执行CRUD操作', '1. 创建数据库\n2. 设计表结构\n3. 数据操作', '2025-12-08 23:59:59', 'cloud', '{"image": "mysql:8.0", "cpu": "2核", "memory": "4GB"}');

-- =============================================
-- 9. 插入教学资源数据
-- =============================================
INSERT INTO `tb_resource` (`course_id`, `course_name`, `name`, `type`, `description`, `file_url`, `file_size`, `uploader_id`, `uploader_name`, `download_count`, `tags`, `status`) VALUES
(1, 'Java程序设计', 'Java基础语法课件.pptx', 'document', 'Java基础语法讲解PPT', 'https://oss.example.com/java-basic.pptx', 2560000, 1, '张教授', 150, 'Java,基础语法', 'approved'),
(1, 'Java程序设计', 'Java面向对象编程.pdf', 'document', 'Java OOP详细教程', 'https://oss.example.com/java-oop.pdf', 5120000, 1, '张教授', 120, 'Java,面向对象', 'approved'),
(1, 'Java程序设计', 'Java入门视频教程', 'video', 'Java零基础入门视频', 'https://oss.example.com/java-intro.mp4', 512000000, 1, '张教授', 200, 'Java,视频教程', 'approved'),
(3, '数据库原理', 'SQL语法完全手册.pdf', 'document', 'SQL语句参考手册', 'https://oss.example.com/sql-manual.pdf', 3072000, 2, '李老师', 180, 'SQL,数据库', 'approved'),
(4, 'Web开发技术', 'Vue3项目示例代码.zip', 'code', 'Vue3完整项目示例', 'https://oss.example.com/vue3-demo.zip', 10240000, 3, '王讲师', 95, 'Vue,前端开发', 'approved');

-- =============================================
-- 10. 插入排课数据
-- =============================================
INSERT INTO `tb_schedule` (`course_id`, `course_name`, `teacher_id`, `teacher_name`, `classroom`, `day_of_week`, `period`, `start_week`, `end_week`, `semester`) VALUES
(1, 'Java程序设计', 1, '张教授', 'A101', 1, 1, 1, 16, '2025-2026-1'),
(1, 'Java程序设计', 1, '张教授', 'A101', 3, 2, 1, 16, '2025-2026-1'),
(2, '数据结构', 1, '张教授', 'A201', 2, 1, 1, 16, '2025-2026-1'),
(3, '数据库原理', 2, '李老师', 'B101', 1, 3, 1, 16, '2025-2026-1'),
(3, '数据库原理', 2, '李老师', 'B101', 4, 1, 1, 16, '2025-2026-1'),
(4, 'Web开发技术', 3, '王讲师', 'C101', 2, 3, 1, 16, '2025-2026-1'),
(5, '操作系统', 1, '张教授', 'A102', 5, 1, 1, 16, '2025-2026-1');

-- =============================================
-- 11. 插入系统公告
-- =============================================
INSERT INTO `tb_announcement` (`title`, `content`, `type`, `priority`, `target_role`, `publisher_id`, `publisher_name`, `status`) VALUES
('2025-2026学年第一学期选课通知', '各位同学：\n\n本学期选课时间为11月20日-11月30日，请及时登录系统进行选课。\n\n教务处\n2025年11月15日', 'course', 'high', 'student', 1, '系统管理员', 'published'),
('系统维护通知', '系统将于本周六（11月23日）凌晨2:00-5:00进行维护升级，期间将无法访问，请各位用户合理安排时间。', 'system', 'medium', 'all', 1, '系统管理员', 'published'),
('教师培训通知', '定于下周三（11月27日）下午2点在行政楼会议室举行教学系统使用培训，请各位教师准时参加。', 'other', 'medium', 'teacher', 1, '系统管理员', 'published');

-- 更新课程已选人数(根据选课记录)
UPDATE `tb_course` SET `enrolled` = (
    SELECT COUNT(*) FROM `tb_course_selection` 
    WHERE `tb_course_selection`.`course_id` = `tb_course`.`id` 
    AND `tb_course_selection`.`status` = 'selected'
);

-- =============================================
-- 12. 插入题库数据
-- =============================================

-- Java程序设计题目
INSERT INTO `tb_question_bank` (`course_id`, `question_type`, `difficulty`, `content`, `options`, `answer`, `explanation`, `score`, `tags`, `knowledge_points`, `creator_id`, `creator_name`) VALUES
(1, 'single_choice', 'easy', 'Java语言的特点不包括以下哪一项?', '["跨平台性", "面向对象", "指针运算", "自动垃圾回收"]', 'C', 'Java不支持指针运算,这是C/C++的特性。Java通过引用来操作对象,更加安全。', 5, 'Java基础', 'Java特性', 1, '张教授'),
(1, 'single_choice', 'medium', '以下关于Java继承的说法正确的是?', '["Java支持多继承", "子类可以继承父类的private成员", "子类不能重写父类的方法", "Java只支持单继承"]', 'D', 'Java只支持单继承,即一个类只能继承一个父类,但可以实现多个接口。', 5, 'Java,继承', 'Java继承机制', 1, '张教授'),
(1, 'multiple_choice', 'medium', '以下哪些是Java的关键字?(多选)', '["public", "static", "String", "void", "goto"]', 'A,B,D,E', 'String是Java的类名,不是关键字。goto虽然是保留字但不使用。public、static、void都是关键字。', 10, 'Java基础', 'Java关键字', 1, '张教授'),
(1, 'true_false', 'easy', 'Java中的String对象是可变的。', NULL, 'false', 'String对象是不可变的(immutable),每次修改都会生成新对象。如需可变字符串应使用StringBuilder或StringBuffer。', 5, 'String', 'String类', 1, '张教授'),
(1, 'fill_blank', 'medium', 'Java中有____种基本数据类型,分别是byte、short、int、long、float、double、boolean和____。', NULL, '8;char', '8种基本数据类型:4种整数型(byte/short/int/long)、2种浮点型(float/double)、1种字符型(char)、1种布尔型(boolean)。', 10, 'Java基础', '基本数据类型', 1, '张教授'),
(1, 'short_answer', 'hard', '请简述Java中equals()和==的区别。', NULL, '==比较的是两个对象的引用(内存地址)是否相同;equals()比较的是两个对象的内容是否相同。对于基本数据类型,==比较的是值;对于引用类型,==比较的是地址。String类重写了equals()方法来比较字符串内容。', '==用于比较基本类型的值或引用类型的地址,equals()用于比较对象内容,需要类重写该方法。', 15, 'Java,equals', 'Java对象比较', 1, '张教授'),
(1, 'programming', 'hard', '编写一个Java程序,实现冒泡排序算法,对整型数组进行升序排序。要求:1)方法签名为public static void bubbleSort(int[] arr) 2)需要处理空数组和单元素数组的情况', NULL, 'public static void bubbleSort(int[] arr) {\n    if (arr == null || arr.length <= 1) return;\n    for (int i = 0; i < arr.length - 1; i++) {\n        for (int j = 0; j < arr.length - 1 - i; j++) {\n            if (arr[j] > arr[j + 1]) {\n                int temp = arr[j];\n                arr[j] = arr[j + 1];\n                arr[j + 1] = temp;\n            }\n        }\n    }\n}', '冒泡排序通过重复遍历数组,比较相邻元素并交换位置,将最大值"冒泡"到末尾。外层循环控制轮数,内层循环进行比较和交换。', 20, 'Java,算法', '排序算法', 1, '张教授');

-- 数据库原理题目
INSERT INTO `tb_question_bank` (`course_id`, `question_type`, `difficulty`, `content`, `options`, `answer`, `explanation`, `score`, `tags`, `knowledge_points`, `creator_id`, `creator_name`) VALUES
(3, 'single_choice', 'easy', 'SQL语言中,用于查询数据的关键字是?', '["INSERT", "SELECT", "UPDATE", "DELETE"]', 'B', 'SELECT语句用于从数据库表中查询数据,是SQL中最常用的语句。', 5, 'SQL,查询', 'SQL基础', 2, '李老师'),
(3, 'single_choice', 'medium', '以下哪个不是关系数据库的完整性约束?', '["实体完整性", "参照完整性", "用户定义完整性", "数据独立性"]', 'D', '数据独立性是数据库的特性,不是完整性约束。完整性约束包括:实体完整性(主键)、参照完整性(外键)、用户定义完整性(自定义规则)。', 5, '数据库,完整性', '数据库完整性', 2, '李老师'),
(3, 'multiple_choice', 'medium', '事务的ACID特性包括哪些?(多选)', '["原子性(Atomicity)", "一致性(Consistency)", "隔离性(Isolation)", "持久性(Durability)", "并发性(Concurrency)"]', 'A,B,C,D', 'ACID是事务的四大特性:原子性(不可分割)、一致性(数据一致)、隔离性(事务隔离)、持久性(永久保存)。并发性不属于ACID特性。', 10, '事务,ACID', '事务管理', 2, '李老师'),
(3, 'short_answer', 'hard', '请解释数据库范式中的第三范式(3NF),并举例说明。', NULL, '第三范式(3NF)要求:1)满足第二范式 2)非主属性不传递依赖于主键。即消除传递依赖。例如:学生表(学号,姓名,系号,系名),系名传递依赖于学号(学号→系号→系名),不符合3NF。应拆分为学生表(学号,姓名,系号)和系表(系号,系名)。', '3NF要求非主属性直接依赖主键,不能通过其他非主属性间接依赖。', 15, '数据库,范式', '数据库规范化', 2, '李老师'),
(3, 'programming', 'medium', '编写SQL语句:查询选修了"Java程序设计"课程且成绩大于80分的学生姓名和成绩,按成绩降序排列。', NULL, 'SELECT s.real_name, cs.final_score\nFROM tb_user s\nJOIN tb_course_selection cs ON s.id = cs.student_id\nJOIN tb_course c ON cs.course_id = c.id\nWHERE c.name = ''Java程序设计''\n  AND cs.final_score > 80\nORDER BY cs.final_score DESC;', '使用JOIN连接三张表,WHERE条件过滤课程名称和成绩,ORDER BY降序排列。', 15, 'SQL,查询', 'SQL连接查询', 2, '李老师');

-- Web开发技术题目
INSERT INTO `tb_question_bank` (`course_id`, `question_type`, `difficulty`, `content`, `options`, `answer`, `explanation`, `score`, `tags`, `knowledge_points`, `creator_id`, `creator_name`) VALUES
(4, 'single_choice', 'easy', 'HTTP协议默认使用的端口号是?', '["80", "443", "8080", "3306"]', 'A', 'HTTP协议默认端口80,HTTPS默认端口443,Tomcat默认8080,MySQL默认3306。', 5, 'HTTP,网络', 'HTTP协议', 3, '王讲师'),
(4, 'multiple_choice', 'medium', '以下哪些是Vue3的核心特性?(多选)', '["响应式系统", "组件化", "虚拟DOM", "TypeScript支持", "JQuery集成"]', 'A,B,C,D', 'Vue3的核心特性包括响应式系统、组件化、虚拟DOM和完整的TypeScript支持。Vue不依赖jQuery。', 10, 'Vue,前端', 'Vue框架', 3, '王讲师'),
(4, 'short_answer', 'medium', '请简述RESTful API的设计原则。', NULL, 'RESTful API设计原则:1)使用HTTP方法(GET查询/POST创建/PUT更新/DELETE删除) 2)使用名词而非动词表示资源 3)使用复数形式 4)使用层级关系表示资源关系 5)返回合适的HTTP状态码 6)版本控制 7)过滤、排序、分页 8)统一的返回格式', '核心是资源导向,使用标准HTTP方法操作资源,URL表示资源路径。', 15, 'RESTful,API', 'RESTful设计', 3, '王讲师');

-- =============================================
-- 13. 插入试卷数据
-- =============================================
INSERT INTO `tb_exam_paper` (`course_id`, `course_name`, `title`, `description`, `total_score`, `pass_score`, `duration`, `start_time`, `end_time`, `exam_type`, `shuffle_questions`, `shuffle_options`, `show_answer`, `allow_review`, `creator_id`, `creator_name`, `status`) VALUES
(1, 'Java程序设计', 'Java程序设计期中考试', '本次考试涵盖Java基础语法、面向对象编程等内容。请认真答题,考试时长120分钟。', 100, 60, 120, '2025-12-10 09:00:00', '2025-12-10 11:30:00', 'online', 1, 1, 0, 1, 1, '张教授', 'published'),
(1, 'Java程序设计', 'Java面向对象编程测验', '测试对Java面向对象编程的理解。', 50, 30, 60, '2025-11-30 14:00:00', '2025-11-30 15:30:00', 'online', 1, 1, 1, 1, 1, '张教授', 'published'),
(3, '数据库原理', '数据库原理期中考试', '包含SQL语言、关系理论、事务处理等知识点。', 100, 60, 120, '2025-12-15 09:00:00', '2025-12-15 11:30:00', 'online', 0, 1, 0, 1, 2, '李老师', 'published');

-- =============================================
-- 14. 插入试卷题目关联
-- =============================================

-- Java期中考试(试卷ID=1)包含7道题
INSERT INTO `tb_exam_question` (`exam_paper_id`, `question_id`, `question_order`, `question_score`, `is_required`) VALUES
(1, 1, 1, 5, 1),   -- Java特点单选题
(1, 2, 2, 5, 1),   -- Java继承单选题
(1, 3, 3, 10, 1),  -- Java关键字多选题
(1, 4, 4, 5, 1),   -- String可变性判断题
(1, 5, 5, 10, 1),  -- 基本数据类型填空题
(1, 6, 6, 20, 1),  -- equals和==简答题
(1, 7, 7, 25, 1);  -- 冒泡排序编程题

-- Java面向对象测验(试卷ID=2)
INSERT INTO `tb_exam_question` (`exam_paper_id`, `question_id`, `question_order`, `question_score`, `is_required`) VALUES
(2, 2, 1, 10, 1),  -- Java继承单选题
(2, 3, 2, 15, 1),  -- Java关键字多选题
(2, 6, 3, 25, 1);  -- equals和==简答题

-- 数据库期中考试(试卷ID=3)
INSERT INTO `tb_exam_question` (`exam_paper_id`, `question_id`, `question_order`, `question_score`, `is_required`) VALUES
(3, 8, 1, 5, 1),   -- SQL查询关键字
(3, 9, 2, 5, 1),   -- 完整性约束
(3, 10, 3, 10, 1), -- ACID特性多选
(3, 11, 4, 20, 1), -- 第三范式简答
(3, 12, 5, 20, 1); -- SQL查询编程

-- =============================================
-- 15. 插入学生考试记录(部分学生)
-- =============================================
INSERT INTO `tb_student_exam` (`exam_paper_id`, `student_id`, `student_name`, `student_number`, `start_time`, `submit_time`, `total_score`, `objective_score`, `status`) VALUES
(2, 1, '张三', '2021001', '2025-11-30 14:05:00', '2025-11-30 14:50:00', 45, 25, 'graded'),
(2, 2, '李四', '2021002', '2025-11-30 14:02:00', '2025-11-30 14:55:00', 40, 20, 'graded');

-- =============================================
-- 16. 插入文件预览记录
-- =============================================
INSERT INTO `tb_file_preview` (`resource_id`, `resource_type`, `file_url`, `preview_url`, `file_type`, `file_size`, `preview_type`, `conversion_status`, `viewer_id`, `viewer_name`, `view_count`, `last_view_time`) VALUES
(1, 'resource', 'https://oss.example.com/java-basic.pptx', 'https://oss.example.com/preview/java-basic.pdf', 'pptx', 2560000, 'online', 'success', 1, '张三', 15, '2025-11-24 10:30:00'),
(2, 'resource', 'https://oss.example.com/java-oop.pdf', 'https://oss.example.com/java-oop.pdf', 'pdf', 5120000, 'online', 'success', 1, '张三', 8, '2025-11-23 15:20:00'),
(3, 'resource', 'https://oss.example.com/java-intro.mp4', 'https://oss.example.com/java-intro.mp4', 'mp4', 512000000, 'stream', 'success', 2, '李四', 3, '2025-11-22 20:15:00');

-- =============================================
-- 17. 插入讨论话题
-- =============================================
INSERT INTO `tb_discussion` (`course_id`, `course_name`, `title`, `content`, `topic_type`, `author_id`, `author_name`, `author_role`, `view_count`, `reply_count`, `is_pinned`, `tags`) VALUES
(1, 'Java程序设计', 'Java多线程如何实现?', '我在学习Java多线程时遇到了一些困惑,请问如何正确创建和使用线程?有哪些方式?', 'question', 1, '张三', 'student', 45, 3, 0, 'Java,多线程'),
(1, 'Java程序设计', 'Java集合框架学习资料分享', '分享一些我整理的Java集合框架学习资料和思维导图,希望对大家有帮助。', 'sharing', 2, '李四', 'student', 68, 5, 0, 'Java,集合框架'),
(3, '数据库原理', '关于数据库索引的问题', '什么时候应该创建索引?索引会影响性能吗?', 'question', 3, '王五', 'student', 32, 2, 0, '数据库,索引');

-- =============================================
-- 18. 插入讨论回复
-- =============================================
INSERT INTO `tb_discussion_reply` (`discussion_id`, `parent_id`, `content`, `author_id`, `author_name`, `author_role`, `is_accepted`, `like_count`) VALUES
(1, NULL, 'Java实现多线程主要有三种方式:1)继承Thread类 2)实现Runnable接口 3)实现Callable接口。推荐使用接口方式,因为Java不支持多继承。', 1, '张教授', 'teacher', 1, 12),
(1, 1, '老师讲得很清楚,谢谢!那请问线程池又是什么呢?', 1, '张三', 'student', 0, 3),
(1, 2, '线程池是一种线程复用技术,可以避免频繁创建和销毁线程的开销。Java提供了ExecutorService接口和Executors工具类来使用线程池。', 1, '张教授', 'teacher', 0, 8),
(2, NULL, '非常好的资料,收藏了!', 1, '张三', 'student', 0, 5),
(2, NULL, 'HashMap的实现原理也可以补充一下', 3, '王五', 'student', 0, 2);

-- =============================================
-- 19. 插入学习进度记录
-- =============================================
INSERT INTO `tb_learning_progress` (`student_id`, `course_id`, `resource_id`, `resource_type`, `progress_percent`, `duration_seconds`, `last_position`, `is_completed`, `complete_time`) VALUES
(1, 1, 1, 'document', 100, 1800, '45', 1, '2025-11-20 16:30:00'),
(1, 1, 2, 'document', 75, 2400, '68', 0, NULL),
(1, 1, 3, 'video', 60, 3600, '00:35:20', 0, NULL),
(2, 1, 1, 'document', 100, 1500, '45', 1, '2025-11-21 14:20:00'),
(2, 1, 3, 'video', 30, 1800, '00:18:45', 0, NULL);

-- =============================================
-- 20. 插入系统操作日志(示例)
-- =============================================
INSERT INTO `tb_operation_log` (`user_id`, `username`, `operation`, `method`, `params`, `ip`, `status`, `execution_time`) VALUES
(1, 'student001', '用户登录', 'POST /auth/login', '{"username":"student001"}', '192.168.1.100', 'success', 125),
(1, 'student001', '查看课程列表', 'GET /course/list', '{"page":1,"size":10}', '192.168.1.100', 'success', 45),
(1, 'student001', '选课', 'POST /course/enroll', '{"courseId":1}', '192.168.1.100', 'success', 230),
(2, 'teacher001', '用户登录', 'POST /auth/login', '{"username":"teacher001"}', '192.168.1.101', 'success', 110),
(2, 'teacher001', '发布作业', 'POST /homework/create', '{"courseId":1,"title":"..."}', '192.168.1.101', 'success', 180);
