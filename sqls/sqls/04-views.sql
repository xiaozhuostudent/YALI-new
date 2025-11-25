-- =============================================
-- 教学管理系统视图定义
-- 简化常用查询,提高查询效率
-- =============================================

USE `javaee`;

-- =============================================
-- 1. 学生详细信息视图
-- =============================================
CREATE OR REPLACE VIEW `v_student_info` AS
SELECT 
    u.id AS user_id,
    u.username,
    u.real_name,
    u.gender,
    u.email,
    u.phone,
    u.avatar,
    u.status,
    s.id AS student_id,
    s.student_number,
    s.major,
    s.class_name,
    s.enrollment_year,
    s.grade
FROM `tb_user` u
INNER JOIN `tb_student` s ON u.id = s.user_id
WHERE u.role = 'student';

-- =============================================
-- 2. 教师详细信息视图
-- =============================================
CREATE OR REPLACE VIEW `v_teacher_info` AS
SELECT 
    u.id AS user_id,
    u.username,
    u.real_name,
    u.gender,
    u.email,
    u.phone,
    u.avatar,
    u.status,
    t.id AS teacher_id,
    t.teacher_number,
    t.department,
    t.title,
    t.research_field
FROM `tb_user` u
INNER JOIN `tb_teacher` t ON u.id = t.user_id
WHERE u.role = 'teacher';

-- =============================================
-- 3. 课程详细信息视图(包含教师信息)
-- =============================================
CREATE OR REPLACE VIEW `v_course_detail` AS
SELECT 
    c.id,
    c.course_code,
    c.name,
    c.description,
    c.semester,
    c.credit,
    c.capacity,
    c.enrolled,
    c.category,
    c.status,
    c.teacher_id,
    c.teacher_name,
    t.department AS teacher_department,
    t.title AS teacher_title,
    t.user_id AS teacher_user_id,
    c.create_time,
    c.update_time
FROM `tb_course` c
LEFT JOIN `tb_teacher` t ON c.teacher_id = t.id;

-- =============================================
-- 4. 学生选课详情视图
-- =============================================
CREATE OR REPLACE VIEW `v_student_course_detail` AS
SELECT 
    cs.id AS selection_id,
    cs.student_id,
    cs.student_name,
    s.student_number,
    s.major,
    s.class_name,
    cs.course_id,
    cs.course_name,
    c.course_code,
    c.teacher_name,
    c.semester,
    c.credit,
    cs.select_time,
    cs.status AS selection_status,
    cs.final_score
FROM `tb_course_selection` cs
INNER JOIN `tb_student` s ON cs.student_id = s.id
INNER JOIN `tb_course` c ON cs.course_id = c.id;

-- =============================================
-- 5. 作业提交统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_homework_statistics` AS
SELECT 
    h.id AS homework_id,
    h.course_id,
    h.course_name,
    h.title AS homework_title,
    h.deadline,
    h.score AS total_score,
    COUNT(hs.id) AS submission_count,
    SUM(CASE WHEN hs.status = 'submitted' THEN 1 ELSE 0 END) AS ungraded_count,
    SUM(CASE WHEN hs.status = 'graded' THEN 1 ELSE 0 END) AS graded_count,
    AVG(hs.grade) AS average_grade
FROM `tb_homework` h
LEFT JOIN `tb_homework_submission` hs ON h.id = hs.homework_id
GROUP BY h.id, h.course_id, h.course_name, h.title, h.deadline, h.score;

-- =============================================
-- 6. 教师课程统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_teacher_course_statistics` AS
SELECT 
    t.id AS teacher_id,
    t.teacher_number,
    u.real_name AS teacher_name,
    t.department,
    COUNT(c.id) AS course_count,
    SUM(c.enrolled) AS total_students,
    AVG(c.enrolled * 1.0 / c.capacity) AS avg_enrollment_rate
FROM `tb_teacher` t
INNER JOIN `tb_user` u ON t.user_id = u.id
LEFT JOIN `tb_course` c ON t.id = c.teacher_id AND c.status = 'approved'
GROUP BY t.id, t.teacher_number, u.real_name, t.department;

-- =============================================
-- 7. 课程资源统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_course_resource_statistics` AS
SELECT 
    c.id AS course_id,
    c.name AS course_name,
    c.teacher_name,
    COUNT(r.id) AS resource_count,
    SUM(CASE WHEN r.type = 'document' THEN 1 ELSE 0 END) AS document_count,
    SUM(CASE WHEN r.type = 'video' THEN 1 ELSE 0 END) AS video_count,
    SUM(CASE WHEN r.type = 'code' THEN 1 ELSE 0 END) AS code_count,
    SUM(r.download_count) AS total_downloads,
    SUM(r.file_size) AS total_size
FROM `tb_course` c
LEFT JOIN `tb_resource` r ON c.id = r.course_id AND r.status = 'approved'
GROUP BY c.id, c.name, c.teacher_name;

-- =============================================
-- 8. 每周课程表视图
-- =============================================
CREATE OR REPLACE VIEW `v_weekly_schedule` AS
SELECT 
    s.id,
    s.course_id,
    s.course_name,
    s.teacher_name,
    s.classroom,
    s.day_of_week,
    CASE s.day_of_week
        WHEN 1 THEN '周一'
        WHEN 2 THEN '周二'
        WHEN 3 THEN '周三'
        WHEN 4 THEN '周四'
        WHEN 5 THEN '周五'
        WHEN 6 THEN '周六'
        WHEN 7 THEN '周日'
    END AS day_name,
    s.period,
    CASE s.period
        WHEN 1 THEN '08:00-09:40'
        WHEN 2 THEN '10:00-11:40'
        WHEN 3 THEN '14:00-15:40'
        WHEN 4 THEN '16:00-17:40'
        WHEN 5 THEN '19:00-20:40'
    END AS time_slot,
    s.start_week,
    s.end_week,
    s.semester
FROM `tb_schedule` s;

-- =============================================
-- 9. 学生成绩单视图
-- =============================================
CREATE OR REPLACE VIEW `v_student_transcript` AS
SELECT 
    s.id AS student_id,
    s.student_number,
    u.real_name AS student_name,
    s.major,
    s.class_name,
    cs.course_id,
    cs.course_name,
    c.course_code,
    c.semester,
    c.credit,
    cs.final_score,
    CASE 
        WHEN cs.final_score >= 90 THEN '优秀'
        WHEN cs.final_score >= 80 THEN '良好'
        WHEN cs.final_score >= 70 THEN '中等'
        WHEN cs.final_score >= 60 THEN '及格'
        ELSE '不及格'
    END AS grade_level
FROM `tb_student` s
INNER JOIN `tb_user` u ON s.user_id = u.id
INNER JOIN `tb_course_selection` cs ON s.id = cs.student_id
INNER JOIN `tb_course` c ON cs.course_id = c.id
WHERE cs.status IN ('selected', 'completed');

-- =============================================
-- 10. 热门资源排行视图
-- =============================================
CREATE OR REPLACE VIEW `v_popular_resources` AS
SELECT 
    r.id,
    r.name AS resource_name,
    r.type,
    r.course_name,
    r.uploader_name,
    r.download_count,
    r.file_size,
    r.tags,
    r.create_time,
    RANK() OVER (ORDER BY r.download_count DESC) AS popularity_rank
FROM `tb_resource` r
WHERE r.status = 'approved'
ORDER BY r.download_count DESC;

-- =============================================
-- 11. 实验完成情况视图
-- =============================================
CREATE OR REPLACE VIEW `v_experiment_completion` AS
SELECT 
    e.id AS experiment_id,
    e.course_id,
    e.course_name,
    e.title AS experiment_title,
    e.deadline,
    COUNT(cs.student_id) AS total_students,
    COUNT(er.id) AS submitted_count,
    (COUNT(er.id) * 100.0 / NULLIF(COUNT(cs.student_id), 0)) AS completion_rate
FROM `tb_experiment` e
INNER JOIN `tb_course` c ON e.course_id = c.id
LEFT JOIN `tb_course_selection` cs ON c.id = cs.course_id AND cs.status = 'selected'
LEFT JOIN `tb_experiment_report` er ON e.id = er.experiment_id
GROUP BY e.id, e.course_id, e.course_name, e.title, e.deadline;

-- =============================================
-- 12. 系统统计汇总视图
-- =============================================
CREATE OR REPLACE VIEW `v_system_statistics` AS
SELECT 
    (SELECT COUNT(*) FROM `tb_user` WHERE `role` = 'student' AND `status` = 'active') AS active_student_count,
    (SELECT COUNT(*) FROM `tb_user` WHERE `role` = 'teacher' AND `status` = 'active') AS active_teacher_count,
    (SELECT COUNT(*) FROM `tb_user` WHERE `role` = 'admin' AND `status` = 'active') AS active_admin_count,
    (SELECT COUNT(*) FROM `tb_course` WHERE `status` = 'approved') AS approved_course_count,
    (SELECT COUNT(*) FROM `tb_resource` WHERE `status` = 'approved') AS approved_resource_count,
    (SELECT SUM(`file_size`) FROM `tb_resource` WHERE `status` = 'approved') AS total_storage_used,
    (SELECT COUNT(*) FROM `tb_homework`) AS total_homework_count,
    (SELECT COUNT(*) FROM `tb_experiment`) AS total_experiment_count,
    (SELECT COUNT(*) FROM `tb_announcement` WHERE `status` = 'published') AS published_announcement_count;

-- =============================================
-- 13. 试卷统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_exam_paper_statistics` AS
SELECT 
    ep.id AS exam_paper_id,
    ep.course_id,
    ep.course_name,
    ep.title AS exam_title,
    ep.total_score,
    ep.duration,
    ep.start_time,
    ep.end_time,
    ep.status,
    COUNT(DISTINCT eq.question_id) AS question_count,
    COUNT(DISTINCT se.student_id) AS participant_count,
    SUM(CASE WHEN se.status = 'submitted' THEN 1 ELSE 0 END) AS submitted_count,
    SUM(CASE WHEN se.status = 'graded' THEN 1 ELSE 0 END) AS graded_count,
    AVG(se.total_score) AS average_score,
    MAX(se.total_score) AS highest_score,
    MIN(se.total_score) AS lowest_score
FROM `tb_exam_paper` ep
LEFT JOIN `tb_exam_question` eq ON ep.id = eq.exam_paper_id
LEFT JOIN `tb_student_exam` se ON ep.id = se.exam_paper_id
GROUP BY ep.id, ep.course_id, ep.course_name, ep.title, ep.total_score, ep.duration, 
         ep.start_time, ep.end_time, ep.status;

-- =============================================
-- 14. 学生考试成绩视图
-- =============================================
CREATE OR REPLACE VIEW `v_student_exam_scores` AS
SELECT 
    se.id AS exam_record_id,
    se.exam_paper_id,
    ep.title AS exam_title,
    ep.course_name,
    se.student_id,
    se.student_name,
    se.student_number,
    s.major,
    s.class_name,
    se.start_time,
    se.submit_time,
    TIMESTAMPDIFF(MINUTE, se.start_time, se.submit_time) AS used_minutes,
    ep.duration AS total_minutes,
    se.total_score,
    ep.total_score AS full_score,
    (se.total_score * 100.0 / ep.total_score) AS score_percent,
    CASE 
        WHEN se.total_score >= ep.pass_score THEN '及格'
        ELSE '不及格'
    END AS pass_status,
    CASE 
        WHEN se.total_score >= ep.total_score * 0.9 THEN '优秀'
        WHEN se.total_score >= ep.total_score * 0.8 THEN '良好'
        WHEN se.total_score >= ep.total_score * 0.7 THEN '中等'
        WHEN se.total_score >= ep.pass_score THEN '及格'
        ELSE '不及格'
    END AS grade_level,
    se.status
FROM `tb_student_exam` se
INNER JOIN `tb_exam_paper` ep ON se.exam_paper_id = ep.id
INNER JOIN `tb_student` s ON se.student_id = s.id
WHERE se.status IN ('submitted', 'graded');

-- =============================================
-- 15. 题目使用统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_question_usage_statistics` AS
SELECT 
    qb.id AS question_id,
    qb.question_type,
    qb.difficulty,
    LEFT(qb.content, 50) AS content_preview,
    qb.score AS default_score,
    qb.tags,
    qb.creator_name,
    COUNT(DISTINCT eq.exam_paper_id) AS used_in_exams,
    COUNT(sa.id) AS total_answers,
    SUM(CASE WHEN sa.is_correct = 1 THEN 1 ELSE 0 END) AS correct_answers,
    CASE 
        WHEN COUNT(sa.id) > 0 THEN 
            ROUND(SUM(CASE WHEN sa.is_correct = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(sa.id), 2)
        ELSE NULL
    END AS correct_rate,
    qb.create_time
FROM `tb_question_bank` qb
LEFT JOIN `tb_exam_question` eq ON qb.id = eq.question_id
LEFT JOIN `tb_student_answer` sa ON qb.id = sa.question_id
WHERE qb.status = 'active'
GROUP BY qb.id, qb.question_type, qb.difficulty, qb.content, qb.score, qb.tags, 
         qb.creator_name, qb.create_time;

-- =============================================
-- 16. 学生答题详情视图
-- =============================================
CREATE OR REPLACE VIEW `v_student_answer_detail` AS
SELECT 
    sa.id AS answer_id,
    sa.student_exam_id,
    se.exam_paper_id,
    ep.title AS exam_title,
    se.student_name,
    sa.question_id,
    qb.question_type,
    qb.difficulty,
    qb.content AS question_content,
    qb.options AS question_options,
    qb.answer AS correct_answer,
    sa.student_answer,
    sa.is_correct,
    sa.score AS earned_score,
    eq.question_score AS full_score,
    qb.explanation,
    sa.answer_time
FROM `tb_student_answer` sa
INNER JOIN `tb_student_exam` se ON sa.student_exam_id = se.id
INNER JOIN `tb_exam_paper` ep ON se.exam_paper_id = ep.id
INNER JOIN `tb_question_bank` qb ON sa.question_id = qb.id
INNER JOIN `tb_exam_question` eq ON ep.id = eq.exam_paper_id AND qb.id = eq.question_id;

-- =============================================
-- 17. 课程讨论活跃度视图
-- =============================================
CREATE OR REPLACE VIEW `v_course_discussion_activity` AS
SELECT 
    d.course_id,
    d.course_name,
    COUNT(d.id) AS total_topics,
    SUM(d.view_count) AS total_views,
    SUM(d.reply_count) AS total_replies,
    COUNT(DISTINCT d.author_id) AS active_users,
    SUM(CASE WHEN d.topic_type = 'question' THEN 1 ELSE 0 END) AS question_count,
    SUM(CASE WHEN d.is_resolved = 1 THEN 1 ELSE 0 END) AS resolved_count,
    MAX(d.create_time) AS last_topic_time
FROM `tb_discussion` d
WHERE d.status = 'active'
GROUP BY d.course_id, d.course_name;

-- =============================================
-- 18. 学生学习进度统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_student_learning_progress` AS
SELECT 
    lp.student_id,
    s.student_number,
    u.real_name AS student_name,
    lp.course_id,
    c.name AS course_name,
    COUNT(lp.resource_id) AS total_resources,
    SUM(CASE WHEN lp.is_completed = 1 THEN 1 ELSE 0 END) AS completed_resources,
    ROUND(SUM(CASE WHEN lp.is_completed = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(lp.resource_id), 2) AS completion_rate,
    SUM(lp.duration_seconds) AS total_study_seconds,
    ROUND(SUM(lp.duration_seconds) / 3600.0, 2) AS total_study_hours,
    MAX(lp.last_study_time) AS last_study_time
FROM `tb_learning_progress` lp
INNER JOIN `tb_student` s ON lp.student_id = s.id
INNER JOIN `tb_user` u ON s.user_id = u.id
INNER JOIN `tb_course` c ON lp.course_id = c.id
GROUP BY lp.student_id, s.student_number, u.real_name, lp.course_id, c.name;

-- =============================================
-- 19. 文件预览统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_file_preview_statistics` AS
SELECT 
    fp.resource_id,
    r.name AS resource_name,
    r.course_name,
    fp.file_type,
    fp.file_size,
    COUNT(DISTINCT fp.viewer_id) AS unique_viewers,
    SUM(fp.view_count) AS total_views,
    MAX(fp.last_view_time) AS last_view_time,
    fp.preview_type,
    fp.conversion_status
FROM `tb_file_preview` fp
INNER JOIN `tb_resource` r ON fp.resource_id = r.id
GROUP BY fp.resource_id, r.name, r.course_name, fp.file_type, fp.file_size, 
         fp.preview_type, fp.conversion_status;

-- =============================================
-- 20. 教师工作量统计视图
-- =============================================
CREATE OR REPLACE VIEW `v_teacher_workload` AS
SELECT 
    t.id AS teacher_id,
    t.teacher_number,
    u.real_name AS teacher_name,
    t.department,
    COUNT(DISTINCT c.id) AS course_count,
    SUM(c.enrolled) AS total_students,
    COUNT(DISTINCT h.id) AS homework_count,
    COUNT(DISTINCT e.id) AS experiment_count,
    COUNT(DISTINCT ep.id) AS exam_count,
    COUNT(DISTINCT r.id) AS resource_count,
    COUNT(DISTINCT hs.id) AS homework_to_grade,
    COUNT(DISTINCT se.id) AS exam_to_grade
FROM `tb_teacher` t
INNER JOIN `tb_user` u ON t.user_id = u.id
LEFT JOIN `tb_course` c ON t.id = c.teacher_id AND c.status = 'approved'
LEFT JOIN `tb_homework` h ON c.id = h.course_id
LEFT JOIN `tb_experiment` e ON c.id = e.course_id
LEFT JOIN `tb_exam_paper` ep ON c.id = ep.course_id
LEFT JOIN `tb_resource` r ON c.id = r.course_id AND r.status = 'approved'
LEFT JOIN `tb_homework_submission` hs ON h.id = hs.homework_id AND hs.status = 'submitted'
LEFT JOIN `tb_student_exam` se ON ep.id = se.exam_paper_id AND se.status = 'submitted'
GROUP BY t.id, t.teacher_number, u.real_name, t.department;
