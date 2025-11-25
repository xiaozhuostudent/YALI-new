-- =============================================
-- 教学管理系统数据库表结构定义
-- MySQL 8.0+
-- 字符集: utf8mb4
-- 排序规则: utf8mb4_unicode_ci
-- =============================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS `javaee` 
DEFAULT CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `javaee`;

-- =============================================
-- 1. 用户表 (tb_user)
-- =============================================
DROP TABLE IF EXISTS `tb_user`;
CREATE TABLE `tb_user` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) NOT NULL COMMENT '登录账号',
    `password` VARCHAR(255) NOT NULL COMMENT '密码(BCrypt加密)',
    `role` ENUM('student', 'teacher', 'admin') NOT NULL COMMENT '用户角色',
    `real_name` VARCHAR(50) NOT NULL COMMENT '真实姓名',
    `gender` ENUM('male', 'female') DEFAULT 'male' COMMENT '性别',
    `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    `avatar` VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
    `status` ENUM('active', 'inactive') DEFAULT 'active' COMMENT '账户状态',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    UNIQUE KEY `uk_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- =============================================
-- 2. 学生表 (tb_student)
-- =============================================
DROP TABLE IF EXISTS `tb_student`;
CREATE TABLE `tb_student` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '学生ID',
    `user_id` BIGINT NOT NULL COMMENT '关联用户ID',
    `student_number` VARCHAR(20) NOT NULL COMMENT '学号',
    `major` VARCHAR(100) DEFAULT NULL COMMENT '专业',
    `class_name` VARCHAR(50) DEFAULT NULL COMMENT '班级',
    `enrollment_year` INT DEFAULT NULL COMMENT '入学年份',
    `grade` INT DEFAULT NULL COMMENT '年级',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    UNIQUE KEY `uk_student_number` (`student_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生表';

-- =============================================
-- 3. 教师表 (tb_teacher)
-- =============================================
DROP TABLE IF EXISTS `tb_teacher`;
CREATE TABLE `tb_teacher` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '教师ID',
    `user_id` BIGINT NOT NULL COMMENT '关联用户ID',
    `teacher_number` VARCHAR(20) NOT NULL COMMENT '工号',
    `department` VARCHAR(100) DEFAULT NULL COMMENT '所属院系',
    `title` ENUM('assistant', 'lecturer', 'associate_professor', 'professor') DEFAULT NULL COMMENT '职称',
    `research_field` VARCHAR(255) DEFAULT NULL COMMENT '研究方向',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    UNIQUE KEY `uk_teacher_number` (`teacher_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='教师表';

-- =============================================
-- 4. 管理员表 (tb_admin)
-- =============================================
DROP TABLE IF EXISTS `tb_admin`;
CREATE TABLE `tb_admin` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '管理员ID',
    `user_id` BIGINT NOT NULL COMMENT '关联用户ID',
    `admin_number` VARCHAR(20) NOT NULL COMMENT '管理员编号',
    `permission_level` INT DEFAULT 1 COMMENT '权限等级(1-5)',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理员表';

-- =============================================
-- 5. 课程表 (tb_course)
-- =============================================
DROP TABLE IF EXISTS `tb_course`;
CREATE TABLE `tb_course` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '课程ID',
    `course_code` VARCHAR(20) NOT NULL COMMENT '课程代码',
    `name` VARCHAR(100) NOT NULL COMMENT '课程名称',
    `teacher_id` BIGINT NOT NULL COMMENT '授课教师ID',
    `teacher_name` VARCHAR(50) NOT NULL COMMENT '教师姓名(冗余)',
    `description` TEXT DEFAULT NULL COMMENT '课程描述',
    `semester` VARCHAR(20) NOT NULL COMMENT '学期(如2025-2026-1)',
    `credit` DECIMAL(3,1) NOT NULL COMMENT '学分',
    `capacity` INT NOT NULL COMMENT '容量',
    `enrolled` INT DEFAULT 0 COMMENT '已选人数',
    `category` VARCHAR(50) DEFAULT NULL COMMENT '课程类别',
    `status` ENUM('pending', 'approved', 'rejected') DEFAULT 'pending' COMMENT '课程状态',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_course_code` (`course_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='课程表';

-- =============================================
-- 6. 选课记录表 (tb_course_selection)
-- =============================================
DROP TABLE IF EXISTS `tb_course_selection`;
CREATE TABLE `tb_course_selection` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '选课记录ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `student_name` VARCHAR(50) NOT NULL COMMENT '学生姓名(冗余)',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称(冗余)',
    `select_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '选课时间',
    `status` ENUM('selected', 'dropped', 'completed') DEFAULT 'selected' COMMENT '选课状态',
    `final_score` DECIMAL(5,2) DEFAULT NULL COMMENT '最终成绩',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_student_course` (`student_id`, `course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='选课记录表';

-- =============================================
-- 7. 作业表 (tb_homework)
-- =============================================
DROP TABLE IF EXISTS `tb_homework`;
CREATE TABLE `tb_homework` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '作业ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称(冗余)',
    `title` VARCHAR(200) NOT NULL COMMENT '作业标题',
    `description` TEXT DEFAULT NULL COMMENT '作业描述',
    `requirements` TEXT DEFAULT NULL COMMENT '作业要求',
    `score` INT NOT NULL COMMENT '分值',
    `deadline` DATETIME NOT NULL COMMENT '截止时间',
    `attachments` JSON DEFAULT NULL COMMENT '附件列表(JSON数组)',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='作业表';

-- =============================================
-- 8. 作业提交表 (tb_homework_submission)
-- =============================================
DROP TABLE IF EXISTS `tb_homework_submission`;
CREATE TABLE `tb_homework_submission` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '提交记录ID',
    `homework_id` BIGINT NOT NULL COMMENT '作业ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `student_name` VARCHAR(50) NOT NULL COMMENT '学生姓名(冗余)',
    `student_number` VARCHAR(20) NOT NULL COMMENT '学号(冗余)',
    `content` TEXT DEFAULT NULL COMMENT '提交内容',
    `files` JSON DEFAULT NULL COMMENT '附件文件列表',
    `submit_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
    `grade` DECIMAL(5,2) DEFAULT NULL COMMENT '成绩',
    `feedback` TEXT DEFAULT NULL COMMENT '教师评语',
    `status` ENUM('submitted', 'graded') DEFAULT 'submitted' COMMENT '批改状态',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_homework_student` (`homework_id`, `student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='作业提交表';

-- =============================================
-- 9. 实验表 (tb_experiment)
-- =============================================
DROP TABLE IF EXISTS `tb_experiment`;
CREATE TABLE `tb_experiment` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '实验ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称(冗余)',
    `title` VARCHAR(200) NOT NULL COMMENT '实验标题',
    `description` TEXT DEFAULT NULL COMMENT '实验描述',
    `requirements` TEXT DEFAULT NULL COMMENT '实验要求',
    `steps` TEXT DEFAULT NULL COMMENT '实验步骤',
    `deadline` DATETIME NOT NULL COMMENT '截止时间',
    `environment_type` ENUM('cloud', 'local') DEFAULT 'cloud' COMMENT '环境类型',
    `environment_config` JSON DEFAULT NULL COMMENT '环境配置(JSON对象)',
    `resources` JSON DEFAULT NULL COMMENT '实验资源(JSON数组)',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='实验表';

-- =============================================
-- 10. 实验报告表 (tb_experiment_report)
-- =============================================
DROP TABLE IF EXISTS `tb_experiment_report`;
CREATE TABLE `tb_experiment_report` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '报告ID',
    `experiment_id` BIGINT NOT NULL COMMENT '实验ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `student_name` VARCHAR(50) NOT NULL COMMENT '学生姓名(冗余)',
    `student_number` VARCHAR(20) NOT NULL COMMENT '学号(冗余)',
    `content` TEXT DEFAULT NULL COMMENT '报告内容',
    `files` JSON DEFAULT NULL COMMENT '报告文件列表',
    `submit_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
    `status` ENUM('submitted', 'completed') DEFAULT 'submitted' COMMENT '状态',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_experiment_student` (`experiment_id`, `student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='实验报告表';

-- =============================================
-- 11. 教学资源表 (tb_resource)
-- =============================================
DROP TABLE IF EXISTS `tb_resource`;
CREATE TABLE `tb_resource` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '资源ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称(冗余)',
    `name` VARCHAR(200) NOT NULL COMMENT '资源名称',
    `type` ENUM('document', 'video', 'code', 'other') NOT NULL COMMENT '资源类型',
    `description` TEXT DEFAULT NULL COMMENT '资源描述',
    `file_url` VARCHAR(500) NOT NULL COMMENT '文件URL(OSS)',
    `file_size` BIGINT NOT NULL COMMENT '文件大小(字节)',
    `uploader_id` BIGINT NOT NULL COMMENT '上传者ID',
    `uploader_name` VARCHAR(50) NOT NULL COMMENT '上传者姓名(冗余)',
    `download_count` INT DEFAULT 0 COMMENT '下载次数',
    `tags` VARCHAR(255) DEFAULT NULL COMMENT '标签(逗号分隔)',
    `status` ENUM('pending', 'approved', 'rejected') DEFAULT 'pending' COMMENT '审核状态',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='教学资源表';

-- =============================================
-- 12. 课程表 (tb_schedule)
-- =============================================
DROP TABLE IF EXISTS `tb_schedule`;
CREATE TABLE `tb_schedule` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '排课ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称(冗余)',
    `teacher_id` BIGINT NOT NULL COMMENT '教师ID',
    `teacher_name` VARCHAR(50) NOT NULL COMMENT '教师姓名(冗余)',
    `classroom` VARCHAR(50) NOT NULL COMMENT '教室',
    `day_of_week` TINYINT NOT NULL COMMENT '星期(1-7)',
    `period` TINYINT NOT NULL COMMENT '节次(1-5)',
    `start_week` TINYINT NOT NULL COMMENT '起始周',
    `end_week` TINYINT NOT NULL COMMENT '结束周',
    `semester` VARCHAR(20) NOT NULL COMMENT '学期',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_schedule` (`classroom`, `day_of_week`, `period`, `semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='课程表';

-- =============================================
-- 13. 公告通知表 (tb_announcement)
-- =============================================
DROP TABLE IF EXISTS `tb_announcement`;
CREATE TABLE `tb_announcement` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '公告ID',
    `title` VARCHAR(200) NOT NULL COMMENT '公告标题',
    `content` TEXT NOT NULL COMMENT '公告内容',
    `type` ENUM('system', 'course', 'exam', 'other') DEFAULT 'system' COMMENT '公告类型',
    `priority` ENUM('low', 'medium', 'high') DEFAULT 'medium' COMMENT '优先级',
    `target_role` ENUM('all', 'student', 'teacher', 'admin') DEFAULT 'all' COMMENT '目标角色',
    `publisher_id` BIGINT NOT NULL COMMENT '发布者ID',
    `publisher_name` VARCHAR(50) NOT NULL COMMENT '发布者姓名(冗余)',
    `publish_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
    `status` ENUM('draft', 'published', 'archived') DEFAULT 'published' COMMENT '状态',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='公告通知表';

-- =============================================
-- 14. 试卷表 (tb_exam_paper)
-- =============================================
DROP TABLE IF EXISTS `tb_exam_paper`;
CREATE TABLE `tb_exam_paper` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '试卷ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称(冗余)',
    `title` VARCHAR(200) NOT NULL COMMENT '试卷标题',
    `description` TEXT DEFAULT NULL COMMENT '试卷说明',
    `total_score` INT NOT NULL DEFAULT 100 COMMENT '试卷总分',
    `pass_score` INT NOT NULL DEFAULT 60 COMMENT '及格分数',
    `duration` INT NOT NULL COMMENT '考试时长(分钟)',
    `start_time` DATETIME NOT NULL COMMENT '开始时间',
    `end_time` DATETIME NOT NULL COMMENT '结束时间',
    `exam_type` ENUM('online', 'offline') DEFAULT 'online' COMMENT '考试类型',
    `shuffle_questions` TINYINT(1) DEFAULT 0 COMMENT '是否打乱题目顺序',
    `shuffle_options` TINYINT(1) DEFAULT 0 COMMENT '是否打乱选项顺序',
    `show_answer` TINYINT(1) DEFAULT 0 COMMENT '是否显示答案',
    `allow_review` TINYINT(1) DEFAULT 1 COMMENT '是否允许查看试卷',
    `creator_id` BIGINT NOT NULL COMMENT '创建者ID',
    `creator_name` VARCHAR(50) NOT NULL COMMENT '创建者姓名(冗余)',
    `status` ENUM('draft', 'published', 'closed', 'archived') DEFAULT 'draft' COMMENT '试卷状态',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    INDEX `idx_course_id` (`course_id`),
    INDEX `idx_status` (`status`),
    INDEX `idx_start_end_time` (`start_time`, `end_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='试卷表';

-- =============================================
-- 15. 题库表 (tb_question_bank)
-- =============================================
DROP TABLE IF EXISTS `tb_question_bank`;
CREATE TABLE `tb_question_bank` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '题目ID',
    `course_id` BIGINT DEFAULT NULL COMMENT '关联课程ID(可为空表示通用题库)',
    `question_type` ENUM('single_choice', 'multiple_choice', 'true_false', 'fill_blank', 'short_answer', 'programming') NOT NULL COMMENT '题目类型',
    `difficulty` ENUM('easy', 'medium', 'hard') DEFAULT 'medium' COMMENT '难度',
    `content` TEXT NOT NULL COMMENT '题目内容',
    `options` JSON DEFAULT NULL COMMENT '选项(JSON数组,仅选择题使用)',
    `answer` TEXT NOT NULL COMMENT '正确答案',
    `explanation` TEXT DEFAULT NULL COMMENT '答案解析',
    `score` INT NOT NULL DEFAULT 5 COMMENT '默认分值',
    `tags` VARCHAR(255) DEFAULT NULL COMMENT '标签(逗号分隔)',
    `knowledge_points` VARCHAR(500) DEFAULT NULL COMMENT '知识点',
    `usage_count` INT DEFAULT 0 COMMENT '使用次数',
    `creator_id` BIGINT NOT NULL COMMENT '创建者ID',
    `creator_name` VARCHAR(50) NOT NULL COMMENT '创建者姓名(冗余)',
    `status` ENUM('active', 'inactive') DEFAULT 'active' COMMENT '状态',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    INDEX `idx_course_id` (`course_id`),
    INDEX `idx_type_difficulty` (`question_type`, `difficulty`),
    INDEX `idx_creator_id` (`creator_id`),
    FULLTEXT INDEX `idx_fulltext_content` (`content`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题库表';

-- =============================================
-- 16. 试卷题目关联表 (tb_exam_question)
-- =============================================
DROP TABLE IF EXISTS `tb_exam_question`;
CREATE TABLE `tb_exam_question` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '关联ID',
    `exam_paper_id` BIGINT NOT NULL COMMENT '试卷ID',
    `question_id` BIGINT NOT NULL COMMENT '题目ID',
    `question_order` INT NOT NULL COMMENT '题目序号',
    `question_score` INT NOT NULL COMMENT '本题分值',
    `is_required` TINYINT(1) DEFAULT 1 COMMENT '是否必答',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_exam_question` (`exam_paper_id`, `question_id`),
    INDEX `idx_exam_paper_id` (`exam_paper_id`),
    INDEX `idx_question_id` (`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='试卷题目关联表';

-- =============================================
-- 17. 学生考试记录表 (tb_student_exam)
-- =============================================
DROP TABLE IF EXISTS `tb_student_exam`;
CREATE TABLE `tb_student_exam` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '考试记录ID',
    `exam_paper_id` BIGINT NOT NULL COMMENT '试卷ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `student_name` VARCHAR(50) NOT NULL COMMENT '学生姓名(冗余)',
    `student_number` VARCHAR(20) NOT NULL COMMENT '学号(冗余)',
    `start_time` DATETIME DEFAULT NULL COMMENT '开始答题时间',
    `submit_time` DATETIME DEFAULT NULL COMMENT '提交时间',
    `total_score` INT DEFAULT NULL COMMENT '总得分',
    `objective_score` INT DEFAULT NULL COMMENT '客观题得分(自动批改)',
    `subjective_score` INT DEFAULT NULL COMMENT '主观题得分(教师批改)',
    `status` ENUM('not_started', 'in_progress', 'submitted', 'graded') DEFAULT 'not_started' COMMENT '考试状态',
    `ip_address` VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    `answer_sheet` JSON DEFAULT NULL COMMENT '答题卡(JSON对象)',
    `grader_id` BIGINT DEFAULT NULL COMMENT '批改者ID',
    `grader_name` VARCHAR(50) DEFAULT NULL COMMENT '批改者姓名',
    `grade_time` DATETIME DEFAULT NULL COMMENT '批改时间',
    `feedback` TEXT DEFAULT NULL COMMENT '评语',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_exam_student` (`exam_paper_id`, `student_id`),
    INDEX `idx_student_id` (`student_id`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生考试记录表';

-- =============================================
-- 18. 学生答题详情表 (tb_student_answer)
-- =============================================
DROP TABLE IF EXISTS `tb_student_answer`;
CREATE TABLE `tb_student_answer` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '答题记录ID',
    `student_exam_id` BIGINT NOT NULL COMMENT '学生考试记录ID',
    `question_id` BIGINT NOT NULL COMMENT '题目ID',
    `question_order` INT NOT NULL COMMENT '题目序号',
    `student_answer` TEXT DEFAULT NULL COMMENT '学生答案',
    `is_correct` TINYINT(1) DEFAULT NULL COMMENT '是否正确(客观题)',
    `score` INT DEFAULT NULL COMMENT '得分',
    `answer_time` DATETIME DEFAULT NULL COMMENT '答题时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_exam_question_answer` (`student_exam_id`, `question_id`),
    INDEX `idx_student_exam_id` (`student_exam_id`),
    INDEX `idx_question_id` (`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学生答题详情表';

-- =============================================
-- 19. 文件预览记录表 (tb_file_preview)
-- =============================================
DROP TABLE IF EXISTS `tb_file_preview`;
CREATE TABLE `tb_file_preview` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '预览记录ID',
    `resource_id` BIGINT NOT NULL COMMENT '资源ID',
    `resource_type` ENUM('resource', 'homework', 'experiment', 'other') NOT NULL COMMENT '资源类型',
    `file_url` VARCHAR(500) NOT NULL COMMENT '原始文件URL',
    `preview_url` VARCHAR(500) DEFAULT NULL COMMENT '预览URL(转换后)',
    `file_type` VARCHAR(50) NOT NULL COMMENT '文件类型(pdf/doc/ppt/xls/jpg/mp4等)',
    `file_size` BIGINT NOT NULL COMMENT '文件大小(字节)',
    `preview_type` ENUM('online', 'download', 'stream') DEFAULT 'online' COMMENT '预览方式',
    `conversion_status` ENUM('pending', 'processing', 'success', 'failed') DEFAULT 'pending' COMMENT '转换状态',
    `viewer_id` BIGINT NOT NULL COMMENT '查看者ID',
    `viewer_name` VARCHAR(50) NOT NULL COMMENT '查看者姓名',
    `view_count` INT DEFAULT 0 COMMENT '查看次数',
    `last_view_time` DATETIME DEFAULT NULL COMMENT '最后查看时间',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_resource_viewer` (`resource_id`, `resource_type`, `viewer_id`),
    INDEX `idx_resource_id` (`resource_id`),
    INDEX `idx_viewer_id` (`viewer_id`),
    INDEX `idx_conversion_status` (`conversion_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='文件预览记录表';

-- =============================================
-- 20. 在线讨论表 (tb_discussion)
-- =============================================
DROP TABLE IF EXISTS `tb_discussion`;
CREATE TABLE `tb_discussion` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '讨论ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称(冗余)',
    `title` VARCHAR(200) NOT NULL COMMENT '讨论标题',
    `content` TEXT NOT NULL COMMENT '讨论内容',
    `topic_type` ENUM('question', 'discussion', 'sharing', 'notice') DEFAULT 'question' COMMENT '话题类型',
    `author_id` BIGINT NOT NULL COMMENT '发布者ID',
    `author_name` VARCHAR(50) NOT NULL COMMENT '发布者姓名',
    `author_role` ENUM('student', 'teacher', 'admin') NOT NULL COMMENT '发布者角色',
    `view_count` INT DEFAULT 0 COMMENT '浏览次数',
    `reply_count` INT DEFAULT 0 COMMENT '回复数量',
    `is_pinned` TINYINT(1) DEFAULT 0 COMMENT '是否置顶',
    `is_resolved` TINYINT(1) DEFAULT 0 COMMENT '是否已解决',
    `tags` VARCHAR(255) DEFAULT NULL COMMENT '标签',
    `status` ENUM('active', 'hidden', 'deleted') DEFAULT 'active' COMMENT '状态',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    INDEX `idx_course_id` (`course_id`),
    INDEX `idx_author_id` (`author_id`),
    INDEX `idx_create_time` (`create_time` DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='在线讨论表';

-- =============================================
-- 21. 讨论回复表 (tb_discussion_reply)
-- =============================================
DROP TABLE IF EXISTS `tb_discussion_reply`;
CREATE TABLE `tb_discussion_reply` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '回复ID',
    `discussion_id` BIGINT NOT NULL COMMENT '讨论ID',
    `parent_id` BIGINT DEFAULT NULL COMMENT '父回复ID(支持多级回复)',
    `content` TEXT NOT NULL COMMENT '回复内容',
    `author_id` BIGINT NOT NULL COMMENT '回复者ID',
    `author_name` VARCHAR(50) NOT NULL COMMENT '回复者姓名',
    `author_role` ENUM('student', 'teacher', 'admin') NOT NULL COMMENT '回复者角色',
    `is_accepted` TINYINT(1) DEFAULT 0 COMMENT '是否被采纳(最佳答案)',
    `like_count` INT DEFAULT 0 COMMENT '点赞数',
    `status` ENUM('active', 'hidden', 'deleted') DEFAULT 'active' COMMENT '状态',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    INDEX `idx_discussion_id` (`discussion_id`),
    INDEX `idx_parent_id` (`parent_id`),
    INDEX `idx_author_id` (`author_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='讨论回复表';

-- =============================================
-- 22. 学习进度表 (tb_learning_progress)
-- =============================================
DROP TABLE IF EXISTS `tb_learning_progress`;
CREATE TABLE `tb_learning_progress` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '进度ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `resource_id` BIGINT DEFAULT NULL COMMENT '资源ID',
    `resource_type` ENUM('video', 'document', 'code', 'other') NOT NULL COMMENT '资源类型',
    `progress_percent` INT DEFAULT 0 COMMENT '完成百分比',
    `duration_seconds` INT DEFAULT 0 COMMENT '学习时长(秒)',
    `last_position` VARCHAR(100) DEFAULT NULL COMMENT '最后位置(视频进度/文档页码)',
    `is_completed` TINYINT(1) DEFAULT 0 COMMENT '是否完成',
    `complete_time` DATETIME DEFAULT NULL COMMENT '完成时间',
    `last_study_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '最后学习时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_student_resource` (`student_id`, `resource_id`),
    INDEX `idx_student_course` (`student_id`, `course_id`),
    INDEX `idx_resource_id` (`resource_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='学习进度表';

-- =============================================
-- 23. 系统操作日志表 (tb_operation_log)
-- =============================================
DROP TABLE IF EXISTS `tb_operation_log`;
CREATE TABLE `tb_operation_log` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    `user_id` BIGINT DEFAULT NULL COMMENT '用户ID',
    `username` VARCHAR(50) DEFAULT NULL COMMENT '用户名',
    `operation` VARCHAR(100) NOT NULL COMMENT '操作类型',
    `method` VARCHAR(200) DEFAULT NULL COMMENT '请求方法',
    `params` TEXT DEFAULT NULL COMMENT '请求参数',
    `ip` VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    `location` VARCHAR(100) DEFAULT NULL COMMENT 'IP归属地',
    `status` ENUM('success', 'failed') DEFAULT 'success' COMMENT '操作状态',
    `error_msg` TEXT DEFAULT NULL COMMENT '错误信息',
    `execution_time` INT DEFAULT NULL COMMENT '执行时长(毫秒)',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    PRIMARY KEY (`id`),
    INDEX `idx_user_id` (`user_id`),
    INDEX `idx_operation` (`operation`),
    INDEX `idx_create_time` (`create_time` DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='系统操作日志表';
