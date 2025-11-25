-- 插入测试数据

USE javaee;

-- 插入课程数据
INSERT INTO course (course_name, course_code, description, teacher_id, teacher_name, max_students, current_students, credit, semester, status) VALUES
('Java程序设计', 'CS101', 'Java语言基础与面向对象编程', 2, '张教师', 50, 0, 4, '2024-2025学年第一学期', 1),
('数据结构与算法', 'CS102', '线性表、树、图等数据结构及常用算法', 2, '张教师', 45, 0, 4, '2024-2025学年第一学期', 1),
('JavaEE企业级开发', 'CS201', 'Spring Boot、MyBatis等企业级框架', 3, '李教师', 40, 0, 4, '2024-2025学年第一学期', 1),
('数据库系统原理', 'CS103', 'MySQL数据库设计与SQL编程', 3, '李教师', 50, 0, 3, '2024-2025学年第一学期', 1),
('Web前端开发', 'CS104', 'HTML、CSS、JavaScript、Vue框架', 2, '张教师', 45, 0, 3, '2024-2025学年第一学期', 1);

-- 插入选课记录(学生选课)
INSERT INTO enrollment (student_id, student_name, course_id, course_name, status) VALUES
(4, '王同学', 1, 'Java程序设计', 1),
(4, '王同学', 3, 'JavaEE企业级开发', 1),
(4, '王同学', 5, 'Web前端开发', 1),
(5, '赵同学', 1, 'Java程序设计', 1),
(5, '赵同学', 2, '数据结构与算法', 1),
(6, '钱同学', 1, 'Java程序设计', 1),
(6, '钱同学', 4, '数据库系统原理', 1);

-- 更新课程的当前学生数
UPDATE course SET current_students = 3 WHERE id = 1;
UPDATE course SET current_students = 1 WHERE id = 2;
UPDATE course SET current_students = 1 WHERE id = 3;
UPDATE course SET current_students = 1 WHERE id = 4;
UPDATE course SET current_students = 1 WHERE id = 5;

-- 插入作业数据
INSERT INTO homework (course_id, course_name, title, description, deadline, total_score, status) VALUES
(1, 'Java程序设计', 'Java第一章作业', '完成第一章课后习题1-10', '2024-12-01 23:59:59', 100, 1),
(1, 'Java程序设计', 'Java第二章作业', '面向对象编程练习', '2024-12-08 23:59:59', 100, 1),
(1, 'Java程序设计', 'Java第三章作业', '继承与多态编程实践', '2024-12-15 23:59:59', 100, 1),
(2, '数据结构与算法', '线性表实现', '用Java实现顺序表和链表', '2024-12-05 23:59:59', 100, 1),
(3, 'JavaEE企业级开发', 'Spring Boot入门', '创建第一个Spring Boot项目', '2024-12-10 23:59:59', 100, 1),
(4, '数据库系统原理', 'SQL查询练习', '完成50道SQL查询题', '2024-12-03 23:59:59', 100, 1),
(5, 'Web前端开发', 'Vue组件开发', '开发一个Todo List组件', '2024-12-12 23:59:59', 100, 1);

-- 插入作业提交记录
INSERT INTO homework_submission (homework_id, student_id, student_name, content, score, feedback, status, submit_time, grade_time) VALUES
(1, 4, '王同学', '已完成第一章所有习题', 95, '完成质量很好,注意代码规范', 2, '2024-11-20 18:30:00', '2024-11-21 10:00:00'),
(1, 5, '赵同学', '完成了大部分习题', 85, '还有2道题未完成', 2, '2024-11-21 20:00:00', '2024-11-22 09:00:00'),
(2, 4, '王同学', '面向对象作业已提交', NULL, NULL, 1, '2024-11-23 16:00:00', NULL);

-- 插入实验数据
INSERT INTO experiment (course_id, course_name, title, description, deadline, total_score, status) VALUES
(1, 'Java程序设计', '实验1：Java开发环境搭建', '安装JDK和IDE,编写Hello World程序', '2024-11-30 23:59:59', 100, 1),
(1, 'Java程序设计', '实验2：面向对象编程', '设计一个学生管理系统', '2024-12-07 23:59:59', 100, 1),
(2, '数据结构与算法', '实验1：线性表实验', '实现顺序表的基本操作', '2024-12-06 23:59:59', 100, 1),
(3, 'JavaEE企业级开发', '实验1：Spring Boot基础', '创建RESTful API', '2024-12-13 23:59:59', 100, 1),
(5, 'Web前端开发', '实验1：Vue基础', '使用Vue创建简单应用', '2024-12-14 23:59:59', 100, 1);

-- 插入实验提交记录
INSERT INTO experiment_submission (experiment_id, student_id, student_name, score, feedback, status, submit_time, grade_time) VALUES
(1, 4, '王同学', 100, '环境配置正确,代码运行良好', 2, '2024-11-22 19:00:00', '2024-11-23 10:00:00'),
(1, 5, '赵同学', 95, 'JDK版本选择正确', 2, '2024-11-23 15:00:00', '2024-11-24 09:00:00');

-- 插入教学资源数据
INSERT INTO resource (course_id, course_name, title, description, file_url, file_type, file_size, uploader_id, uploader_name, download_count) VALUES
(1, 'Java程序设计', 'Java基础教程PPT', '第一章Java语言概述', 'resources/documents/课件/Java程序设计_第01章_语言概述.pdf', 'pdf', 2048576, 2, '张教师', 15),
(1, 'Java程序设计', 'Java面向对象PPT', '第二章面向对象编程', 'resources/documents/课件/Java程序设计_第02章_面向对象.pdf', 'pdf', 3145728, 2, '张教师', 12),
(1, 'Java程序设计', 'Java核心技术卷I', 'Java经典教材', 'resources/documents/教材/Java核心技术卷I.pdf', 'pdf', 15728640, 2, '张教师', 25),
(2, '数据结构与算法', '数据结构课件', '线性表章节', 'resources/documents/课件/数据结构_第01章_线性表.pdf', 'pdf', 2621440, 2, '张教师', 10),
(3, 'JavaEE企业级开发', 'Spring Boot教程', 'Spring Boot入门指南', 'resources/documents/课件/JavaEE_第01章_SpringBoot入门.pdf', 'pdf', 4194304, 3, '李教师', 18),
(3, 'JavaEE企业级开发', 'Spring Boot实战视频', '第一节课程录像', 'resources/videos/课程录像/JavaEE开发_20241120_第01章.mp4', 'mp4', 104857600, 3, '李教师', 8),
(5, 'Web前端开发', 'Vue3官方文档', 'Vue3框架文档', 'resources/documents/教材/Vue3开发指南.pdf', 'pdf', 5242880, 2, '张教师', 20);

-- 插入课程排班数据
INSERT INTO schedule (course_id, course_name, weekday, start_time, end_time, classroom, week_start, week_end) VALUES
(1, 'Java程序设计', 1, '08:00:00', '09:40:00', '教学楼A101', 1, 16),
(1, 'Java程序设计', 3, '10:00:00', '11:40:00', '教学楼A101', 1, 16),
(2, '数据结构与算法', 2, '14:00:00', '15:40:00', '教学楼A102', 1, 16),
(2, '数据结构与算法', 4, '08:00:00', '09:40:00', '教学楼A102', 1, 16),
(3, 'JavaEE企业级开发', 1, '14:00:00', '15:40:00', '实验楼B201', 1, 16),
(3, 'JavaEE企业级开发', 5, '10:00:00', '11:40:00', '实验楼B201', 1, 16),
(4, '数据库系统原理', 2, '08:00:00', '09:40:00', '教学楼A103', 1, 16),
(4, '数据库系统原理', 4, '14:00:00', '15:40:00', '教学楼A103', 1, 16),
(5, 'Web前端开发', 3, '14:00:00', '15:40:00', '实验楼B202', 1, 16),
(5, 'Web前端开发', 5, '14:00:00', '15:40:00', '实验楼B202', 1, 16);
