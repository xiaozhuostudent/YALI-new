-- 教学管理系统数据库初始化脚本

-- 创建数据库
CREATE DATABASE IF NOT EXISTS javaee DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE javaee;

-- 用户表
CREATE TABLE IF NOT EXISTS `user` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    `password` VARCHAR(100) NOT NULL COMMENT '密码(BCrypt加密)',
    `real_name` VARCHAR(50) NOT NULL COMMENT '真实姓名',
    `email` VARCHAR(100) COMMENT '邮箱',
    `phone` VARCHAR(20) COMMENT '手机号',
    `role` VARCHAR(20) NOT NULL COMMENT '角色: STUDENT/TEACHER/ADMIN',
    `avatar` VARCHAR(255) COMMENT '头像URL',
    `status` TINYINT DEFAULT 1 COMMENT '状态: 0-禁用 1-启用',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_username (`username`),
    INDEX idx_role (`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 课程表
CREATE TABLE IF NOT EXISTS `course` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称',
    `course_code` VARCHAR(50) NOT NULL UNIQUE COMMENT '课程代码',
    `description` TEXT COMMENT '课程描述',
    `teacher_id` BIGINT NOT NULL COMMENT '教师ID',
    `teacher_name` VARCHAR(50) NOT NULL COMMENT '教师姓名',
    `max_students` INT DEFAULT 50 COMMENT '最大学生数',
    `current_students` INT DEFAULT 0 COMMENT '当前学生数',
    `credit` INT DEFAULT 3 COMMENT '学分',
    `semester` VARCHAR(50) NOT NULL COMMENT '学期',
    `status` TINYINT DEFAULT 1 COMMENT '状态: 0-禁用 1-启用',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_teacher_id (`teacher_id`),
    INDEX idx_course_code (`course_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程表';

-- 选课记录表
CREATE TABLE IF NOT EXISTS `enrollment` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '选课ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `student_name` VARCHAR(50) NOT NULL COMMENT '学生姓名',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称',
    `enroll_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '选课时间',
    `status` TINYINT DEFAULT 1 COMMENT '状态: 0-已退课 1-已选课',
    UNIQUE KEY uk_student_course (`student_id`, `course_id`),
    INDEX idx_student_id (`student_id`),
    INDEX idx_course_id (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='选课记录表';

-- 作业表
CREATE TABLE IF NOT EXISTS `homework` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '作业ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称',
    `title` VARCHAR(200) NOT NULL COMMENT '作业标题',
    `description` TEXT COMMENT '作业描述',
    `deadline` DATETIME NOT NULL COMMENT '截止时间',
    `total_score` INT DEFAULT 100 COMMENT '总分',
    `attachment_url` VARCHAR(500) COMMENT '附件URL',
    `status` TINYINT DEFAULT 1 COMMENT '状态: 0-草稿 1-已发布',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_course_id (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业表';

-- 作业提交表
CREATE TABLE IF NOT EXISTS `homework_submission` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '提交ID',
    `homework_id` BIGINT NOT NULL COMMENT '作业ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `student_name` VARCHAR(50) NOT NULL COMMENT '学生姓名',
    `content` TEXT COMMENT '作业内容',
    `attachment_url` VARCHAR(500) COMMENT '附件URL',
    `score` INT COMMENT '得分',
    `feedback` TEXT COMMENT '教师反馈',
    `status` TINYINT DEFAULT 0 COMMENT '状态: 0-未提交 1-已提交 2-已批改',
    `submit_time` DATETIME COMMENT '提交时间',
    `grade_time` DATETIME COMMENT '批改时间',
    UNIQUE KEY uk_homework_student (`homework_id`, `student_id`),
    INDEX idx_homework_id (`homework_id`),
    INDEX idx_student_id (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业提交表';

-- 实验表
CREATE TABLE IF NOT EXISTS `experiment` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '实验ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称',
    `title` VARCHAR(200) NOT NULL COMMENT '实验标题',
    `description` TEXT COMMENT '实验描述',
    `environment_url` VARCHAR(500) COMMENT '实验环境URL',
    `deadline` DATETIME NOT NULL COMMENT '截止时间',
    `total_score` INT DEFAULT 100 COMMENT '总分',
    `status` TINYINT DEFAULT 1 COMMENT '状态: 0-草稿 1-已发布',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_course_id (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='实验表';

-- 实验提交表
CREATE TABLE IF NOT EXISTS `experiment_submission` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '提交ID',
    `experiment_id` BIGINT NOT NULL COMMENT '实验ID',
    `student_id` BIGINT NOT NULL COMMENT '学生ID',
    `student_name` VARCHAR(50) NOT NULL COMMENT '学生姓名',
    `report_url` VARCHAR(500) COMMENT '实验报告URL',
    `score` INT COMMENT '得分',
    `feedback` TEXT COMMENT '教师反馈',
    `status` TINYINT DEFAULT 0 COMMENT '状态: 0-未提交 1-已提交 2-已批改',
    `submit_time` DATETIME COMMENT '提交时间',
    `grade_time` DATETIME COMMENT '批改时间',
    UNIQUE KEY uk_experiment_student (`experiment_id`, `student_id`),
    INDEX idx_experiment_id (`experiment_id`),
    INDEX idx_student_id (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='实验提交表';

-- 教学资源表
CREATE TABLE IF NOT EXISTS `resource` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '资源ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称',
    `title` VARCHAR(200) NOT NULL COMMENT '资源标题',
    `description` TEXT COMMENT '资源描述',
    `file_url` VARCHAR(500) NOT NULL COMMENT '文件URL',
    `file_type` VARCHAR(50) COMMENT '文件类型',
    `file_size` BIGINT COMMENT '文件大小(字节)',
    `uploader_id` BIGINT NOT NULL COMMENT '上传者ID',
    `uploader_name` VARCHAR(50) NOT NULL COMMENT '上传者姓名',
    `download_count` INT DEFAULT 0 COMMENT '下载次数',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_course_id (`course_id`),
    INDEX idx_uploader_id (`uploader_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教学资源表';

-- 课程排班表
CREATE TABLE IF NOT EXISTS `schedule` (
    `id` BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '排班ID',
    `course_id` BIGINT NOT NULL COMMENT '课程ID',
    `course_name` VARCHAR(100) NOT NULL COMMENT '课程名称',
    `weekday` TINYINT NOT NULL COMMENT '星期: 1-周一 7-周日',
    `start_time` TIME NOT NULL COMMENT '开始时间',
    `end_time` TIME NOT NULL COMMENT '结束时间',
    `classroom` VARCHAR(100) NOT NULL COMMENT '教室',
    `week_start` INT NOT NULL COMMENT '开始周',
    `week_end` INT NOT NULL COMMENT '结束周',
    INDEX idx_course_id (`course_id`),
    INDEX idx_weekday (`weekday`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程排班表';

-- 初始化管理员账号 (密码: admin123)
INSERT INTO `user` (`username`, `password`, `real_name`, `email`, `role`, `status`) 
VALUES ('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVKIUi', '系统管理员', 'admin@zjut.edu.cn', 'ADMIN', 1);

-- 初始化测试教师账号 (密码: 123456)
INSERT INTO `user` (`username`, `password`, `real_name`, `email`, `role`, `status`) 
VALUES 
    ('teacher001', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '张教师', 'zhang@zjut.edu.cn', 'TEACHER', 1),
    ('teacher002', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '李教师', 'li@zjut.edu.cn', 'TEACHER', 1);

-- 初始化测试学生账号 (密码: 123456)
INSERT INTO `user` (`username`, `password`, `real_name`, `email`, `role`, `status`) 
VALUES 
    ('student001', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '王同学', 'wang@zjut.edu.cn', 'STUDENT', 1),
    ('student002', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '赵同学', 'zhao@zjut.edu.cn', 'STUDENT', 1),
    ('student003', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '钱同学', 'qian@zjut.edu.cn', 'STUDENT', 1);
