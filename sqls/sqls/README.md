# 教学管理系统数据库SQL文件说明

## 📁 文件结构

```
sqls/
├── 01-schema.sql        # 数据库表结构定义
├── 02-indexes.sql       # 索引优化
├── 03-init-data.sql     # 初始化测试数据
├── 04-views.sql         # 视图定义
├── 05-procedures.sql    # 存储过程
└── README.md            # 本文档
```

---

## 🚀 快速开始

### 1. 执行顺序

**必须按照以下顺序执行SQL文件**:

```bash
# 方式1: 使用MySQL命令行
mysql -u root -p < 01-schema.sql
mysql -u root -p < 02-indexes.sql
mysql -u root -p < 03-init-data.sql
mysql -u root -p < 04-views.sql
mysql -u root -p < 05-procedures.sql

# 方式2: 使用Docker MySQL容器
docker exec -i fts-mysql mysql -uroot -p@Xsz041211 < 01-schema.sql
docker exec -i fts-mysql mysql -uroot -p@Xsz041211 < 02-indexes.sql
docker exec -i fts-mysql mysql -uroot -p@Xsz041211 < 03-init-data.sql
docker exec -i fts-mysql mysql -uroot -p@Xsz041211 < 04-views.sql
docker exec -i fts-mysql mysql -uroot -p@Xsz041211 < 05-procedures.sql

# 方式3: 一键执行所有SQL文件
cat 01-schema.sql 02-indexes.sql 03-init-data.sql 04-views.sql 05-procedures.sql | \
    docker exec -i fts-mysql mysql -uroot -p@Xsz041211
```

### 2. 验证安装

```sql
-- 连接数据库
mysql -uroot -p@Xsz041211

-- 切换到teaching_system数据库
USE teaching_system;

-- 查看所有表
SHOW TABLES;

-- 查看表数量(应该是23张表)
SELECT COUNT(*) AS table_count FROM information_schema.tables 
WHERE table_schema = 'teaching_system';

-- 查看视图数量(应该是20个视图)
SELECT COUNT(*) AS view_count FROM information_schema.views 
WHERE table_schema = 'teaching_system';

-- 查看存储过程数量(应该是11个存储过程)
SELECT COUNT(*) AS procedure_count FROM information_schema.routines 
WHERE routine_schema = 'teaching_system' AND routine_type = 'PROCEDURE';

-- 查看初始数据
SELECT '用户' AS 表名, COUNT(*) AS 记录数 FROM tb_user
UNION ALL SELECT '学生', COUNT(*) FROM tb_student
UNION ALL SELECT '教师', COUNT(*) FROM tb_teacher
UNION ALL SELECT '管理员', COUNT(*) FROM tb_admin
UNION ALL SELECT '课程', COUNT(*) FROM tb_course
UNION ALL SELECT '选课记录', COUNT(*) FROM tb_course_selection
UNION ALL SELECT '作业', COUNT(*) FROM tb_homework
UNION ALL SELECT '实验', COUNT(*) FROM tb_experiment
UNION ALL SELECT '教学资源', COUNT(*) FROM tb_resource
UNION ALL SELECT '课程表', COUNT(*) FROM tb_schedule
UNION ALL SELECT '公告', COUNT(*) FROM tb_announcement
UNION ALL SELECT '题库', COUNT(*) FROM tb_question_bank
UNION ALL SELECT '试卷', COUNT(*) FROM tb_exam_paper
UNION ALL SELECT '讨论', COUNT(*) FROM tb_discussion;
```

---

## 📋 文件详细说明

### 01-schema.sql - 数据库表结构

**包含表 (23张)**:
1. `tb_user` - 用户表
2. `tb_student` - 学生表
3. `tb_teacher` - 教师表
4. `tb_admin` - 管理员表
5. `tb_course` - 课程表
6. `tb_course_selection` - 选课记录表
7. `tb_homework` - 作业表
8. `tb_homework_submission` - 作业提交表
9. `tb_experiment` - 实验表
10. `tb_experiment_report` - 实验报告表
11. `tb_resource` - 教学资源表
12. `tb_schedule` - 课程表
13. `tb_announcement` - 公告通知表
14. `tb_exam_paper` - 试卷表 ⭐新增
15. `tb_question_bank` - 题库表 ⭐新增
16. `tb_exam_question` - 试卷题目关联表 ⭐新增
17. `tb_student_exam` - 学生考试记录表 ⭐新增
18. `tb_student_answer` - 学生答题详情表 ⭐新增
19. `tb_file_preview` - 文件预览记录表 ⭐新增
20. `tb_discussion` - 在线讨论表 ⭐新增
21. `tb_discussion_reply` - 讨论回复表 ⭐新增
22. `tb_learning_progress` - 学习进度表 ⭐新增
23. `tb_operation_log` - 系统操作日志表 ⭐新增

**特点**:
- ✅ 使用 `utf8mb4` 字符集,支持emoji和生僻字
- ✅ 所有表使用 InnoDB 引擎,支持事务和外键
- ✅ 采用 `DROP TABLE IF EXISTS` 确保可重复执行
- ✅ 合理的冗余字段设计,提高查询性能
- ✅ JSON字段存储复杂数据(选项、附件、配置等)

---

### 02-indexes.sql - 索引优化

**索引类型**:
- **主键索引**: 每张表的 `id` 字段
- **唯一索引**: 用户名、邮箱、学号、工号等
- **普通索引**: 外键、状态字段、时间字段等
- **组合索引**: 多条件查询优化
- **全文索引**: 资源名称、讨论内容搜索

**优化原则**:
- 高选择性字段优先建索引
- 覆盖常用查询的WHERE、ORDER BY字段
- 避免过度索引(单表不超过6个)
- 定期监控慢查询,动态调整

**示例索引**:
```sql
-- 课程表组合索引(教师ID + 状态)
ALTER TABLE tb_course ADD INDEX idx_teacher_status (teacher_id, status);

-- 选课记录组合索引(学生ID + 状态)
ALTER TABLE tb_course_selection ADD INDEX idx_student_status (student_id, status);

-- 资源表全文索引
ALTER TABLE tb_resource ADD FULLTEXT INDEX idx_fulltext_name (name);
```

---

### 03-init-data.sql - 初始化测试数据

**初始账号 (密码统一为: 123456)**:

| 角色 | 用户名 | 姓名 | 说明 |
|------|--------|------|------|
| 管理员 | admin001 | 系统管理员 | 超级管理员 |
| 管理员 | admin002 | 王管理 | 普通管理员 |
| 教师 | teacher001 | 张教授 | Java程序设计老师 |
| 教师 | teacher002 | 李老师 | 数据库原理老师 |
| 教师 | teacher003 | 王讲师 | Web开发技术老师 |
| 学生 | student001 | 张三 | 计算机2101班 |
| 学生 | student002 | 李四 | 计算机2101班 |
| 学生 | student003 | 王五 | 软件2101班 |
| 学生 | student004 | 赵六 | 计算机2201班 |
| 学生 | student005 | 孙七 | 软件2201班 |

**测试数据统计**:
- 用户: 10人
- 课程: 5门
- 选课记录: 6条
- 作业: 3个
- 实验: 3个
- 教学资源: 5个
- 课程表: 7条
- 公告: 3条
- 题库: 15道题 ⭐新增
- 试卷: 3份 ⭐新增
- 讨论: 3个话题 ⭐新增
- 学习进度: 5条记录 ⭐新增

---

### 04-views.sql - 视图定义

**包含视图 (20个)**:

| 视图名 | 说明 | 主要用途 |
|--------|------|---------|
| `v_student_info` | 学生详细信息 | 学生管理 |
| `v_teacher_info` | 教师详细信息 | 教师管理 |
| `v_course_detail` | 课程详细信息 | 课程浏览 |
| `v_student_course_detail` | 学生选课详情 | 我的课程 |
| `v_homework_statistics` | 作业提交统计 | 作业批改 |
| `v_teacher_course_statistics` | 教师课程统计 | 工作量统计 |
| `v_course_resource_statistics` | 课程资源统计 | 资源管理 |
| `v_weekly_schedule` | 每周课程表 | 课表展示 |
| `v_student_transcript` | 学生成绩单 | 成绩查询 |
| `v_popular_resources` | 热门资源排行 | 资源推荐 |
| `v_experiment_completion` | 实验完成情况 | 实验统计 |
| `v_system_statistics` | 系统统计汇总 | 仪表盘 |
| `v_exam_paper_statistics` | 试卷统计 ⭐新增 | 考试管理 |
| `v_student_exam_scores` | 学生考试成绩 ⭐新增 | 成绩查询 |
| `v_question_usage_statistics` | 题目使用统计 ⭐新增 | 题库管理 |
| `v_student_answer_detail` | 学生答题详情 ⭐新增 | 试卷批改 |
| `v_course_discussion_activity` | 课程讨论活跃度 ⭐新增 | 讨论统计 |
| `v_student_learning_progress` | 学生学习进度 ⭐新增 | 进度追踪 |
| `v_file_preview_statistics` | 文件预览统计 ⭐新增 | 资源分析 |
| `v_teacher_workload` | 教师工作量统计 ⭐新增 | 工作量分析 |

**使用示例**:
```sql
-- 查询学生详细信息
SELECT * FROM v_student_info WHERE student_number = '2021001';

-- 查询课程资源统计
SELECT * FROM v_course_resource_statistics WHERE course_id = 1;

-- 查询学生成绩单
SELECT * FROM v_student_transcript WHERE student_id = 1;

-- 查询试卷统计
SELECT * FROM v_exam_paper_statistics WHERE status = 'published';

-- 查询学生学习进度
SELECT * FROM v_student_learning_progress WHERE student_id = 1;
```

---

### 05-procedures.sql - 存储过程

**包含存储过程 (11个)**:

| 存储过程名 | 功能说明 | 参数 |
|-----------|---------|------|
| `sp_select_course` | 学生选课 | 学生ID、课程ID |
| `sp_drop_course` | 学生退课 | 学生ID、课程ID |
| `sp_batch_import_students` | 批量导入学生 | JSON数据 |
| `sp_check_schedule_conflict` | 检查排课冲突 | 排课信息 |
| `sp_calculate_student_gpa` | 计算学生GPA | 学生ID |
| `sp_cleanup_expired_data` | 清理过期数据 | 无 |
| `sp_start_exam` | 学生开始考试 ⭐新增 | 试卷ID、学生ID |
| `sp_submit_exam` | 提交考试(自动批改客观题) ⭐新增 | 考试记录ID |
| `sp_grade_subjective_questions` | 教师批改主观题 ⭐新增 | 考试记录ID、批改信息 |
| `sp_generate_random_exam` | 生成随机试卷 ⭐新增 | 课程ID、题目数量 |
| `sp_course_grade_distribution` | 统计课程成绩分布 ⭐新增 | 课程ID |

**使用示例**:
```sql
-- 1. 学生选课
CALL sp_select_course(1, 1, @result, @message);
SELECT @result AS 结果码, @message AS 提示信息;
-- 结果码: 1=成功, -1=学生不存在, -2=课程不存在, -3=已选该课程, -4=课程已满

-- 2. 学生退课
CALL sp_drop_course(1, 1, @result, @message);
SELECT @result AS 结果码, @message AS 提示信息;
-- 结果码: 1=成功, -1=未选该课程

-- 3. 检查排课冲突
CALL sp_check_schedule_conflict(1, 1, 'A101', 1, 1, '2025-2026-1', @has_conflict, @conflict_info);
SELECT @has_conflict AS 是否冲突, @conflict_info AS 冲突信息;

-- 4. 计算学生GPA
CALL sp_calculate_student_gpa(1, @gpa, @total_credits);
SELECT @gpa AS GPA, @total_credits AS 总学分;

-- 5. 学生开始考试
CALL sp_start_exam(1, 1, @result, @message, @student_exam_id);
SELECT @result AS 结果码, @message AS 提示信息, @student_exam_id AS 考试记录ID;

-- 6. 提交考试(自动批改客观题)
CALL sp_submit_exam(@student_exam_id, @result, @message, @objective_score);
SELECT @result AS 结果码, @message AS 提示信息, @objective_score AS 客观题得分;

-- 7. 教师批改主观题
CALL sp_grade_subjective_questions(@student_exam_id, 1, '张教授', '回答较好', @result, @message);
SELECT @result AS 结果码, @message AS 提示信息;

-- 8. 生成随机试卷(单选10题、多选5题、判断5题)
CALL sp_generate_random_exam(1, 'Java随机测试', 10, 5, 5, 1, @result, @exam_id);
SELECT @result AS 结果码, @exam_id AS 试卷ID;

-- 9. 统计课程成绩分布
CALL sp_course_grade_distribution(1, @exc, @good, @med, @pass, @fail, @avg);
SELECT @exc AS 优秀人数, @good AS 良好人数, @med AS 中等人数, 
       @pass AS 及格人数, @fail AS 不及格人数, @avg AS 平均分;

-- 10. 清理过期数据(定期执行)
CALL sp_cleanup_expired_data();
```

---

## 🌟 核心功能特性

### 1. 在线考试系统 ⭐新增

**功能亮点**:
- ✅ 支持6种题型: 单选、多选、判断、填空、简答、编程
- ✅ 客观题自动批改,主观题教师批改
- ✅ 支持题目乱序、选项乱序
- ✅ 断点续考功能
- ✅ 随机组卷功能
- ✅ 考试时长控制
- ✅ 防作弊(记录IP、答题时间)

**使用流程**:
1. 教师创建题库 → 组卷 → 发布试卷
2. 学生进入考试 → 答题 → 提交
3. 系统自动批改客观题
4. 教师批改主观题
5. 学生查看成绩和答题详情

---

### 2. 文件在线预览 ⭐新增

**支持格式**:
- 📄 文档: PDF, Word, Excel, PPT
- 🎥 视频: MP4, AVI, MKV(流式播放)
- 🖼️ 图片: JPG, PNG, GIF
- 📦 代码: 高亮显示

**功能特性**:
- ✅ 在线预览无需下载
- ✅ 文档转PDF预览
- ✅ 视频断点续播
- ✅ 预览进度记录
- ✅ 查看次数统计

---

### 3. 在线讨论系统 ⭐新增

**功能特性**:
- ✅ 课程内讨论区
- ✅ 话题分类(问题/讨论/分享/通知)
- ✅ 多级回复
- ✅ 最佳答案采纳
- ✅ 点赞功能
- ✅ 话题置顶
- ✅ 问题已解决标记
- ✅ 全文搜索

---

### 4. 学习进度追踪 ⭐新增

**功能特性**:
- ✅ 视频断点续看
- ✅ 文档阅读进度
- ✅ 学习时长统计
- ✅ 完成度百分比
- ✅ 学习路径推荐

---

### 5. 系统操作日志 ⭐新增

**记录内容**:
- 用户登录/登出
- 选课/退课
- 作业提交
- 考试答题
- 资源下载/预览
- 管理员操作

**用途**:
- 安全审计
- 行为分析
- 问题追踪
- 数据恢复

---

## 🔧 高级功能

### 1. 事务处理

所有存储过程都使用事务确保数据一致性:
```sql
START TRANSACTION;
-- SQL操作
IF 错误 THEN
    ROLLBACK;
ELSE
    COMMIT;
END IF;
```

### 2. 冗余字段维护

使用触发器自动维护冗余字段(待实现):
```sql
-- 示例: 课程名称变更时更新所有相关表
DELIMITER $$
CREATE TRIGGER trg_course_name_update
AFTER UPDATE ON tb_course
FOR EACH ROW
BEGIN
    IF NEW.name != OLD.name THEN
        UPDATE tb_homework SET course_name = NEW.name WHERE course_id = NEW.id;
        UPDATE tb_experiment SET course_name = NEW.name WHERE course_id = NEW.id;
        UPDATE tb_resource SET course_name = NEW.name WHERE course_id = NEW.id;
        -- ... 其他表
    END IF;
END$$
DELIMITER ;
```

### 3. 定时任务

使用MySQL事件调度器执行定时任务:
```sql
-- 启用事件调度器
SET GLOBAL event_scheduler = ON;

-- 每月1号凌晨3点清理过期数据
CREATE EVENT evt_cleanup_expired_data
ON SCHEDULE EVERY 1 MONTH
STARTS '2025-12-01 03:00:00'
DO CALL sp_cleanup_expired_data();

-- 每天凌晨2点备份数据
CREATE EVENT evt_daily_backup
ON SCHEDULE EVERY 1 DAY
STARTS '2025-11-25 02:00:00'
DO
BEGIN
    -- 调用备份脚本
END;
```

---

## 📊 数据统计查询

### 系统整体统计
```sql
-- 使用统计视图
SELECT * FROM v_system_statistics;
```

### 课程统计
```sql
-- 最热门的5门课程
SELECT name, enrolled, capacity,
       ROUND(enrolled * 100.0 / capacity, 2) AS enrollment_rate
FROM tb_course
WHERE status = 'approved'
ORDER BY enrolled DESC
LIMIT 5;
```

### 学生学习统计
```sql
-- 学生总学习时长排行
SELECT student_id, student_name, course_name,
       ROUND(SUM(duration_seconds) / 3600.0, 2) AS study_hours,
       SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) AS completed_count
FROM v_student_learning_progress
GROUP BY student_id, student_name, course_name
ORDER BY study_hours DESC
LIMIT 10;
```

### 考试统计
```sql
-- 考试及格率统计
SELECT ep.title AS 试卷名称,
       COUNT(se.id) AS 参考人数,
       SUM(CASE WHEN se.total_score >= ep.pass_score THEN 1 ELSE 0 END) AS 及格人数,
       ROUND(SUM(CASE WHEN se.total_score >= ep.pass_score THEN 1 ELSE 0 END) * 100.0 / COUNT(se.id), 2) AS 及格率,
       ROUND(AVG(se.total_score), 2) AS 平均分
FROM tb_exam_paper ep
LEFT JOIN tb_student_exam se ON ep.id = se.exam_paper_id AND se.status = 'graded'
WHERE ep.status = 'published'
GROUP BY ep.id, ep.title;
```

---

## 🛠️ 故障排查

### 1. 检查表结构
```sql
DESC tb_course;
SHOW CREATE TABLE tb_course;
```

### 2. 检查索引
```sql
SHOW INDEX FROM tb_course;
```

### 3. 查看存储过程
```sql
SHOW PROCEDURE STATUS WHERE Db = 'teaching_system';
SHOW CREATE PROCEDURE sp_select_course;
```

### 4. 查看视图定义
```sql
SHOW CREATE VIEW v_student_info;
```

### 5. 分析慢查询
```sql
-- 开启慢查询日志
SET GLOBAL slow_query_log = ON;
SET GLOBAL long_query_time = 2;

-- 查看慢查询
SELECT * FROM mysql.slow_log ORDER BY start_time DESC LIMIT 10;
```

---

## 🔄 更新与维护

### 删除所有表(谨慎操作!)
```sql
USE teaching_system;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS tb_operation_log, tb_learning_progress, tb_discussion_reply, 
    tb_discussion, tb_file_preview, tb_student_answer, tb_student_exam, 
    tb_exam_question, tb_question_bank, tb_exam_paper, tb_announcement, 
    tb_schedule, tb_resource, tb_experiment_report, tb_experiment, 
    tb_homework_submission, tb_homework, tb_course_selection, tb_course, 
    tb_admin, tb_teacher, tb_student, tb_user;
SET FOREIGN_KEY_CHECKS = 1;
```

### 重置自增ID
```sql
ALTER TABLE tb_user AUTO_INCREMENT = 1;
ALTER TABLE tb_course AUTO_INCREMENT = 1;
-- ... 其他表
```

### 优化表
```sql
-- 优化所有表
OPTIMIZE TABLE tb_user, tb_course, tb_homework, tb_experiment, tb_resource;

-- 分析表
ANALYZE TABLE tb_course, tb_course_selection;
```

---

## 📚 参考资料

- [MySQL 8.0 官方文档](https://dev.mysql.com/doc/refman/8.0/en/)
- [数据库设计文档](../docs/数据库设计文档.md)
- [API接口文档](../docs/API接口文档.md)

---

## 📝 版本历史

### v2.0 (2025-11-24)
- ✅ 新增在线考试系统(试卷、题库、答题)
- ✅ 新增文件预览功能
- ✅ 新增在线讨论系统
- ✅ 新增学习进度追踪
- ✅ 新增系统操作日志
- ✅ 新增11个存储过程
- ✅ 新增20个视图
- ✅ 完善索引优化

### v1.0 (2025-11-20)
- ✅ 基础表结构设计
- ✅ 用户、课程、作业、实验模块
- ✅ 初始化测试数据
- ✅ 基础视图和存储过程

---

## 💡 最佳实践建议

1. **备份优先**: 执行任何SQL前先备份数据库
2. **环境隔离**: 开发、测试、生产环境分离
3. **版本控制**: 所有SQL文件纳入Git管理
4. **增量更新**: 生产环境使用增量SQL而非全量重建
5. **性能监控**: 定期检查慢查询和索引使用情况
6. **权限最小化**: 应用连接使用受限权限账号
7. **参数化查询**: 防止SQL注入攻击
8. **定期维护**: 每月执行OPTIMIZE TABLE和ANALYZE TABLE

---

## 🙋 常见问题

### Q1: 为什么执行SQL文件报错?
A: 检查执行顺序,必须按01→02→03→04→05顺序执行。

### Q2: 如何重置数据库?
A: 删除teaching_system数据库后重新执行所有SQL文件。

### Q3: 如何添加新的测试数据?
A: 编辑03-init-data.sql文件,添加INSERT语句。

### Q4: 视图查询很慢怎么办?
A: 检查相关表是否有正确的索引,使用EXPLAIN分析查询计划。

### Q5: 如何备份数据库?
A: 使用mysqldump命令:
```bash
mysqldump -u root -p teaching_system > backup_$(date +%Y%m%d).sql
```

---

## 📞 技术支持

如有问题,请联系开发团队或提交Issue到项目仓库。
