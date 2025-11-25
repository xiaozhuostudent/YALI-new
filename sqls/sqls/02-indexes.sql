-- =============================================
-- 教学管理系统索引优化
-- 优化查询性能
-- =============================================

USE `javaee`;

-- =============================================
-- 用户表索引
-- =============================================
ALTER TABLE `tb_user` ADD INDEX `idx_role_status` (`role`, `status`);

-- =============================================
-- 学生表索引
-- =============================================
ALTER TABLE `tb_student` ADD INDEX `idx_major_grade` (`major`, `grade`);

-- =============================================
-- 教师表索引
-- =============================================
ALTER TABLE `tb_teacher` ADD INDEX `idx_department` (`department`);

-- =============================================
-- 课程表索引
-- =============================================
ALTER TABLE `tb_course` ADD INDEX `idx_teacher_id` (`teacher_id`);
ALTER TABLE `tb_course` ADD INDEX `idx_semester_status` (`semester`, `status`);
ALTER TABLE `tb_course` ADD INDEX `idx_category` (`category`);

-- =============================================
-- 选课记录表索引
-- =============================================
ALTER TABLE `tb_course_selection` ADD INDEX `idx_course_id` (`course_id`);
ALTER TABLE `tb_course_selection` ADD INDEX `idx_status` (`status`);
ALTER TABLE `tb_course_selection` ADD INDEX `idx_student_status` (`student_id`, `status`);

-- =============================================
-- 作业表索引
-- =============================================
ALTER TABLE `tb_homework` ADD INDEX `idx_course_id` (`course_id`);
ALTER TABLE `tb_homework` ADD INDEX `idx_deadline` (`deadline`);
ALTER TABLE `tb_homework` ADD INDEX `idx_course_deadline` (`course_id`, `deadline`);

-- =============================================
-- 作业提交表索引
-- =============================================
ALTER TABLE `tb_homework_submission` ADD INDEX `idx_student_id` (`student_id`);
ALTER TABLE `tb_homework_submission` ADD INDEX `idx_status` (`status`);
ALTER TABLE `tb_homework_submission` ADD INDEX `idx_homework_status` (`homework_id`, `status`);

-- =============================================
-- 实验表索引
-- =============================================
ALTER TABLE `tb_experiment` ADD INDEX `idx_course_id` (`course_id`);
ALTER TABLE `tb_experiment` ADD INDEX `idx_deadline` (`deadline`);

-- =============================================
-- 实验报告表索引
-- =============================================
ALTER TABLE `tb_experiment_report` ADD INDEX `idx_student_id` (`student_id`);
ALTER TABLE `tb_experiment_report` ADD INDEX `idx_status` (`status`);

-- =============================================
-- 资源表索引
-- =============================================
ALTER TABLE `tb_resource` ADD INDEX `idx_course_id` (`course_id`);
ALTER TABLE `tb_resource` ADD INDEX `idx_type_status` (`type`, `status`);
ALTER TABLE `tb_resource` ADD INDEX `idx_uploader_id` (`uploader_id`);
ALTER TABLE `tb_resource` ADD INDEX `idx_create_time` (`create_time` DESC);
-- 全文索引用于资源名称搜索
ALTER TABLE `tb_resource` ADD FULLTEXT INDEX `idx_fulltext_name` (`name`);

-- =============================================
-- 排课表索引
-- =============================================
ALTER TABLE `tb_schedule` ADD INDEX `idx_course_id` (`course_id`);
ALTER TABLE `tb_schedule` ADD INDEX `idx_teacher_id` (`teacher_id`);
ALTER TABLE `tb_schedule` ADD INDEX `idx_semester` (`semester`);
ALTER TABLE `tb_schedule` ADD INDEX `idx_day_period` (`day_of_week`, `period`);

-- =============================================
-- 公告表索引
-- =============================================
ALTER TABLE `tb_announcement` ADD INDEX `idx_type_status` (`type`, `status`);
ALTER TABLE `tb_announcement` ADD INDEX `idx_target_role` (`target_role`);
ALTER TABLE `tb_announcement` ADD INDEX `idx_publish_time` (`publish_time` DESC);
ALTER TABLE `tb_announcement` ADD INDEX `idx_priority_status` (`priority`, `status`);

-- =============================================
-- 试卷表索引
-- =============================================
ALTER TABLE `tb_exam_paper` ADD INDEX `idx_course_status` (`course_id`, `status`);
ALTER TABLE `tb_exam_paper` ADD INDEX `idx_creator_id` (`creator_id`);
ALTER TABLE `tb_exam_paper` ADD INDEX `idx_time_range` (`start_time`, `end_time`);

-- =============================================
-- 题库表索引
-- =============================================
ALTER TABLE `tb_question_bank` ADD INDEX `idx_course_type` (`course_id`, `question_type`);
ALTER TABLE `tb_question_bank` ADD INDEX `idx_difficulty` (`difficulty`);
ALTER TABLE `tb_question_bank` ADD INDEX `idx_usage_count` (`usage_count` DESC);

-- =============================================
-- 试卷题目关联表索引
-- =============================================
ALTER TABLE `tb_exam_question` ADD INDEX `idx_order` (`exam_paper_id`, `question_order`);

-- =============================================
-- 学生考试记录表索引
-- =============================================
ALTER TABLE `tb_student_exam` ADD INDEX `idx_exam_status` (`exam_paper_id`, `status`);
ALTER TABLE `tb_student_exam` ADD INDEX `idx_student_status` (`student_id`, `status`);
ALTER TABLE `tb_student_exam` ADD INDEX `idx_submit_time` (`submit_time` DESC);

-- =============================================
-- 学生答题详情表索引
-- =============================================
ALTER TABLE `tb_student_answer` ADD INDEX `idx_exam_order` (`student_exam_id`, `question_order`);

-- =============================================
-- 文件预览记录表索引
-- =============================================
ALTER TABLE `tb_file_preview` ADD INDEX `idx_viewer_time` (`viewer_id`, `last_view_time` DESC);
ALTER TABLE `tb_file_preview` ADD INDEX `idx_file_type` (`file_type`);

-- =============================================
-- 在线讨论表索引
-- =============================================
ALTER TABLE `tb_discussion` ADD INDEX `idx_course_status` (`course_id`, `status`);
ALTER TABLE `tb_discussion` ADD INDEX `idx_topic_type` (`topic_type`);
ALTER TABLE `tb_discussion` ADD INDEX `idx_pinned_time` (`is_pinned`, `create_time` DESC);
ALTER TABLE `tb_discussion` ADD INDEX `idx_reply_count` (`reply_count` DESC);
-- 全文索引用于讨论内容搜索
ALTER TABLE `tb_discussion` ADD FULLTEXT INDEX `idx_fulltext_title_content` (`title`, `content`);

-- =============================================
-- 讨论回复表索引
-- =============================================
ALTER TABLE `tb_discussion_reply` ADD INDEX `idx_discussion_status` (`discussion_id`, `status`);
ALTER TABLE `tb_discussion_reply` ADD INDEX `idx_accepted` (`is_accepted`);
ALTER TABLE `tb_discussion_reply` ADD INDEX `idx_like_count` (`like_count` DESC);

-- =============================================
-- 学习进度表索引
-- =============================================
ALTER TABLE `tb_learning_progress` ADD INDEX `idx_student_complete` (`student_id`, `is_completed`);
ALTER TABLE `tb_learning_progress` ADD INDEX `idx_last_study_time` (`last_study_time` DESC);

-- =============================================
-- 系统操作日志表索引
-- =============================================
ALTER TABLE `tb_operation_log` ADD INDEX `idx_user_operation` (`user_id`, `operation`);
ALTER TABLE `tb_operation_log` ADD INDEX `idx_status` (`status`);
ALTER TABLE `tb_operation_log` ADD INDEX `idx_ip` (`ip`);
