-- 演示用考试数据 - 可反复使用
-- 使用方法：每次展示前执行此SQL重置数据

USE javaee;

-- 1. 清理旧的考试数据
DELETE FROM tb_student_answer WHERE student_exam_id IN (SELECT id FROM tb_student_exam WHERE exam_paper_id = 999);
DELETE FROM tb_student_exam WHERE exam_paper_id = 999;
DELETE FROM tb_exam_question WHERE exam_paper_id = 999;
DELETE FROM tb_exam_paper WHERE id = 999;
DELETE FROM tb_question_bank WHERE id >= 9001 AND id <= 9020;

-- 2. 插入演示题目（20道题，涵盖所有题型）
INSERT INTO tb_question_bank (id, course_id, question_type, content, options, answer, explanation, difficulty, creator_id, creator_name) VALUES
-- 单选题 (5道)
(9001, 1, 'single_choice', 'Spring Boot的核心注解是什么？', '["@SpringBootApplication", "@EnableAutoConfiguration", "@ComponentScan", "@Configuration"]', 'A', 'Spring Boot的核心注解是@SpringBootApplication，它是一个组合注解，包含了@Configuration、@EnableAutoConfiguration和@ComponentScan三个注解的功能。', 'easy', 1, '管理员'),
(9002, 1, 'single_choice', 'RESTful API中，HTTP GET方法的作用是？', '["获取资源", "创建资源", "更新资源", "删除资源"]', 'A', 'GET方法用于获取资源，是幂等且安全的操作。', 'easy', 1, '管理员'),
(9003, 1, 'single_choice', 'Spring中IoC容器的核心接口是？', '["ApplicationContext", "BeanFactory", "AnnotationConfigApplicationContext", "ClassPathXmlApplicationContext"]', 'B', 'BeanFactory是Spring IoC容器的核心接口，ApplicationContext是其子接口，提供了更多企业级功能。', 'medium', 1, '管理员'),
(9004, 1, 'single_choice', 'MyBatis中#{}和${}的区别是？', '["#{}预编译，${}字符串替换", "#{}字符串替换，${}预编译", "两者完全相同", "都不进行预编译"]', 'A', '#{}使用预编译可以防止SQL注入，${}直接字符串替换存在安全风险。', 'medium', 1, '管理员'),
(9005, 1, 'single_choice', 'Spring Boot默认使用的数据库连接池是？', '["HikariCP", "Druid", "C3P0", "DBCP"]', 'A', 'Spring Boot 2.x默认使用HikariCP连接池，性能优异。', 'easy', 1, '管理员'),

-- 多选题 (5道)
(9006, 1, 'multiple_choice', 'Spring Boot的自动配置原理涉及哪些技术？', '["@Conditional条件注解", "spring.factories文件", "类路径扫描", "反射机制"]', 'A,B,C,D', 'Spring Boot自动配置综合运用了条件注解、SPI机制、类路径扫描和反射等多种技术。', 'hard', 1, '管理员'),
(9007, 1, 'multiple_choice', 'HTTP协议的请求方法包括？', '["GET", "POST", "PUT", "DELETE", "PATCH"]', 'A,B,C,D,E', 'HTTP常用请求方法包括GET、POST、PUT、DELETE、PATCH等。', 'easy', 1, '管理员'),
(9008, 1, 'multiple_choice', 'Spring AOP的应用场景包括？', '["日志记录", "事务管理", "权限控制", "性能监控"]', 'A,B,C,D', 'AOP广泛应用于日志、事务、权限、性能等横切关注点。', 'medium', 1, '管理员'),
(9009, 1, 'multiple_choice', 'RESTful API设计原则包括？', '["资源导向", "统一接口", "无状态", "可缓存性"]', 'A,B,C,D', 'RESTful的核心原则包括资源导向、统一接口、无状态和可缓存性。', 'medium', 1, '管理员'),
(9010, 1, 'multiple_choice', 'MySQL事务的ACID特性包括？', '["原子性Atomicity", "一致性Consistency", "隔离性Isolation", "持久性Durability"]', 'A,B,C,D', 'ACID是数据库事务的四大特性：原子性、一致性、隔离性、持久性。', 'easy', 1, '管理员'),

-- 判断题 (5道)
(9011, 1, 'true_false', 'Spring Boot可以内嵌Tomcat服务器，无需额外部署。', NULL, 'true', 'Spring Boot支持内嵌Tomcat、Jetty、Undertow等服务器，实现了开箱即用。', 'easy', 1, '管理员'),
(9012, 1, 'true_false', 'RESTful API必须使用JSON格式传输数据。', NULL, 'false', 'RESTful API可以使用JSON、XML等多种数据格式，JSON只是最常用的一种。', 'easy', 1, '管理员'),
(9013, 1, 'true_false', 'MyBatis的一级缓存是SqlSession级别的。', NULL, 'true', 'MyBatis一级缓存是SqlSession级别，默认开启；二级缓存是Mapper级别。', 'medium', 1, '管理员'),
(9014, 1, 'true_false', 'Spring的单例Bean是线程安全的。', NULL, 'false', 'Spring的单例Bean不是线程安全的，需要开发者自己保证线程安全。', 'medium', 1, '管理员'),
(9015, 1, 'true_false', 'HTTP协议是有状态的协议。', NULL, 'false', 'HTTP协议是无状态的，每次请求都是独立的，通过Cookie、Session等机制实现状态保持。', 'easy', 1, '管理员'),

-- 填空题 (3道)
(9016, 1, 'fill_blank', 'Spring Boot项目的启动类需要使用___注解来标识。', NULL, '@SpringBootApplication', '使用@SpringBootApplication注解标识启动类，该注解是一个组合注解。', 'easy', 1, '管理员'),
(9017, 1, 'fill_blank', 'MyBatis中使用___标签定义SQL映射，使用___标签接收返回结果。', NULL, 'select;resultMap', 'select标签定义查询SQL，resultMap标签定义结果映射规则。', 'medium', 1, '管理员'),
(9018, 1, 'fill_blank', 'REST架构中，HTTP状态码___表示成功，___表示资源未找到。', NULL, '200;404', 'HTTP状态码200表示请求成功，404表示请求的资源不存在。', 'easy', 1, '管理员'),

-- 简答题 (1道)
(9019, 1, 'short_answer', '请简述Spring Boot的主要优势。', NULL, 'Spring Boot的主要优势包括：1.简化配置，采用约定优于配置的理念；2.内嵌服务器，无需单独部署；3.自动配置，减少样板代码；4.生产级特性，如监控、健康检查等；5.快速开发，提供大量starter简化依赖管理。', '考察对Spring Boot核心特性的理解，答出3-5点即可。', 'medium', 1, '管理员');

-- 3. 创建演示试卷
INSERT INTO tb_exam_paper (id, course_id, course_name, title, description, total_score, pass_score, duration, start_time, end_time, creator_id, creator_name, status, show_answer, allow_review) VALUES
(999, 1, 'Java企业级开发', '【演示】Java企业级开发期末考试', '本试卷共19道题，包含单选、多选、判断、填空和简答题。可反复参加，用于展示考试功能。', 100, 60, 60, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY), 1, '管理员', 'published', 1, 1);

-- 4. 关联试卷和题目
INSERT INTO tb_exam_question (exam_paper_id, question_id, question_order, question_score) VALUES
-- 单选题 每题4分
(999, 9001, 1, 4), (999, 9002, 2, 4), (999, 9003, 3, 4), (999, 9004, 4, 4), (999, 9005, 5, 4),
-- 多选题 每题6分
(999, 9006, 6, 6), (999, 9007, 7, 6), (999, 9008, 8, 6), (999, 9009, 9, 6), (999, 9010, 10, 6),
-- 判断题 每题3分
(999, 9011, 11, 3), (999, 9012, 12, 3), (999, 9013, 13, 3), (999, 9014, 14, 3), (999, 9015, 15, 3),
-- 填空题 每题5分
(999, 9016, 16, 5), (999, 9017, 17, 5), (999, 9018, 18, 5),
-- 简答题 每题10分
(999, 9019, 19, 10);

-- 5. 验证数据
SELECT '=== 题库数据 ===' as info;
SELECT id, question_type, LEFT(content, 50) as question_preview, difficulty FROM tb_question_bank WHERE id >= 9001 ORDER BY id;

SELECT '=== 试卷信息 ===' as info;
SELECT id, title, total_score, duration FROM tb_exam_paper WHERE id = 999;

SELECT '=== 试卷题目 ===' as info;
SELECT eq.question_order, qb.question_type, eq.question_score, LEFT(qb.content, 40) as content
FROM tb_exam_question eq
JOIN tb_question_bank qb ON eq.question_id = qb.id
WHERE eq.exam_paper_id = 999
ORDER BY eq.question_order;

SELECT CONCAT('✅ 演示数据创建完成！试卷ID: 999，共', COUNT(*), '道题') as result FROM tb_exam_question WHERE exam_paper_id = 999;
