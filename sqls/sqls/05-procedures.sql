-- =============================================
-- 教学管理系统存储过程
-- 封装复杂业务逻辑
-- =============================================

USE `javaee`;

-- 修改默认分隔符,避免与存储过程中的分号冲突
DELIMITER $$

-- =============================================
-- 1. 学生选课存储过程
-- 功能: 检查容量、冲突,完成选课操作
-- =============================================
DROP PROCEDURE IF EXISTS `sp_select_course`$$
CREATE PROCEDURE `sp_select_course`(
    IN p_student_id BIGINT,
    IN p_course_id BIGINT,
    OUT p_result INT,
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_enrolled INT;
    DECLARE v_student_name VARCHAR(50);
    DECLARE v_course_name VARCHAR(100);
    DECLARE v_exists INT;
    
    -- 初始化返回值
    SET p_result = 0;
    SET p_message = '';
    
    -- 开始事务
    START TRANSACTION;
    
    -- 检查学生是否存在
    SELECT COUNT(*) INTO v_exists FROM `tb_student` WHERE `id` = p_student_id;
    IF v_exists = 0 THEN
        SET p_result = -1;
        SET p_message = '学生不存在';
        ROLLBACK;
    ELSE
        -- 检查课程是否存在且已审核通过
        SELECT COUNT(*) INTO v_exists FROM `tb_course` WHERE `id` = p_course_id AND `status` = 'approved';
        IF v_exists = 0 THEN
            SET p_result = -2;
            SET p_message = '课程不存在或未通过审核';
            ROLLBACK;
        ELSE
            -- 检查是否已选该课程
            SELECT COUNT(*) INTO v_exists 
            FROM `tb_course_selection` 
            WHERE `student_id` = p_student_id AND `course_id` = p_course_id AND `status` = 'selected';
            
            IF v_exists > 0 THEN
                SET p_result = -3;
                SET p_message = '已选过该课程';
                ROLLBACK;
            ELSE
                -- 检查课程容量
                SELECT `capacity`, `enrolled` INTO v_capacity, v_enrolled 
                FROM `tb_course` WHERE `id` = p_course_id;
                
                IF v_enrolled >= v_capacity THEN
                    SET p_result = -4;
                    SET p_message = '课程已满';
                    ROLLBACK;
                ELSE
                    -- 获取学生和课程名称
                    SELECT u.`real_name` INTO v_student_name 
                    FROM `tb_user` u 
                    INNER JOIN `tb_student` s ON u.id = s.user_id 
                    WHERE s.id = p_student_id;
                    
                    SELECT `name` INTO v_course_name FROM `tb_course` WHERE `id` = p_course_id;
                    
                    -- 插入选课记录
                    INSERT INTO `tb_course_selection` (`student_id`, `student_name`, `course_id`, `course_name`, `status`)
                    VALUES (p_student_id, v_student_name, p_course_id, v_course_name, 'selected');
                    
                    -- 更新课程已选人数
                    UPDATE `tb_course` SET `enrolled` = `enrolled` + 1 WHERE `id` = p_course_id;
                    
                    SET p_result = 1;
                    SET p_message = '选课成功';
                    COMMIT;
                END IF;
            END IF;
        END IF;
    END IF;
END$$

-- =============================================
-- 2. 学生退课存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_drop_course`$$
CREATE PROCEDURE `sp_drop_course`(
    IN p_student_id BIGINT,
    IN p_course_id BIGINT,
    OUT p_result INT,
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_exists INT;
    
    SET p_result = 0;
    SET p_message = '';
    
    START TRANSACTION;
    
    -- 检查选课记录是否存在
    SELECT COUNT(*) INTO v_exists 
    FROM `tb_course_selection` 
    WHERE `student_id` = p_student_id AND `course_id` = p_course_id AND `status` = 'selected';
    
    IF v_exists = 0 THEN
        SET p_result = -1;
        SET p_message = '未选该课程';
        ROLLBACK;
    ELSE
        -- 更新选课状态
        UPDATE `tb_course_selection` 
        SET `status` = 'dropped' 
        WHERE `student_id` = p_student_id AND `course_id` = p_course_id;
        
        -- 减少课程已选人数
        UPDATE `tb_course` SET `enrolled` = `enrolled` - 1 WHERE `id` = p_course_id;
        
        SET p_result = 1;
        SET p_message = '退课成功';
        COMMIT;
    END IF;
END$$

-- =============================================
-- 3. 批量导入学生存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_batch_import_students`$$
CREATE PROCEDURE `sp_batch_import_students`(
    IN p_student_data JSON,
    OUT p_success_count INT,
    OUT p_fail_count INT
)
BEGIN
    DECLARE i INT DEFAULT 0;
    DECLARE v_count INT;
    DECLARE v_username VARCHAR(50);
    DECLARE v_password VARCHAR(255);
    DECLARE v_real_name VARCHAR(50);
    DECLARE v_student_number VARCHAR(20);
    DECLARE v_major VARCHAR(100);
    DECLARE v_user_id BIGINT;
    
    SET p_success_count = 0;
    SET p_fail_count = 0;
    
    -- 获取数组长度
    SET v_count = JSON_LENGTH(p_student_data);
    
    WHILE i < v_count DO
        START TRANSACTION;
        
        -- 提取JSON数据
        SET v_username = JSON_UNQUOTE(JSON_EXTRACT(p_student_data, CONCAT('$[', i, '].username')));
        SET v_password = JSON_UNQUOTE(JSON_EXTRACT(p_student_data, CONCAT('$[', i, '].password')));
        SET v_real_name = JSON_UNQUOTE(JSON_EXTRACT(p_student_data, CONCAT('$[', i, '].real_name')));
        SET v_student_number = JSON_UNQUOTE(JSON_EXTRACT(p_student_data, CONCAT('$[', i, '].student_number')));
        SET v_major = JSON_UNQUOTE(JSON_EXTRACT(p_student_data, CONCAT('$[', i, '].major')));
        
        -- 插入用户表
        INSERT INTO `tb_user` (`username`, `password`, `role`, `real_name`)
        VALUES (v_username, v_password, 'student', v_real_name);
        
        SET v_user_id = LAST_INSERT_ID();
        
        -- 插入学生表
        INSERT INTO `tb_student` (`user_id`, `student_number`, `major`)
        VALUES (v_user_id, v_student_number, v_major);
        
        SET p_success_count = p_success_count + 1;
        COMMIT;
        
        SET i = i + 1;
    END WHILE;
END$$

-- =============================================
-- 4. 检查排课冲突存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_check_schedule_conflict`$$
CREATE PROCEDURE `sp_check_schedule_conflict`(
    IN p_course_id BIGINT,
    IN p_teacher_id BIGINT,
    IN p_classroom VARCHAR(50),
    IN p_day_of_week TINYINT,
    IN p_period TINYINT,
    IN p_semester VARCHAR(20),
    OUT p_has_conflict INT,
    OUT p_conflict_info VARCHAR(500)
)
BEGIN
    DECLARE v_count INT;
    
    SET p_has_conflict = 0;
    SET p_conflict_info = '';
    
    -- 检查教室冲突
    SELECT COUNT(*) INTO v_count 
    FROM `tb_schedule` 
    WHERE `classroom` = p_classroom 
        AND `day_of_week` = p_day_of_week 
        AND `period` = p_period 
        AND `semester` = p_semester
        AND `course_id` != p_course_id;
    
    IF v_count > 0 THEN
        SET p_has_conflict = 1;
        SELECT CONCAT('教室冲突: ', `course_name`) INTO p_conflict_info 
        FROM `tb_schedule` 
        WHERE `classroom` = p_classroom 
            AND `day_of_week` = p_day_of_week 
            AND `period` = p_period 
            AND `semester` = p_semester
        LIMIT 1;
    END IF;
    
    -- 检查教师冲突
    IF p_has_conflict = 0 THEN
        SELECT COUNT(*) INTO v_count 
        FROM `tb_schedule` 
        WHERE `teacher_id` = p_teacher_id 
            AND `day_of_week` = p_day_of_week 
            AND `period` = p_period 
            AND `semester` = p_semester
            AND `course_id` != p_course_id;
        
        IF v_count > 0 THEN
            SET p_has_conflict = 1;
            SELECT CONCAT('教师冲突: ', `teacher_name`, ' - ', `course_name`) INTO p_conflict_info 
            FROM `tb_schedule` 
            WHERE `teacher_id` = p_teacher_id 
                AND `day_of_week` = p_day_of_week 
                AND `period` = p_period 
                AND `semester` = p_semester
            LIMIT 1;
        END IF;
    END IF;
END$$

-- =============================================
-- 5. 计算学生GPA存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_calculate_student_gpa`$$
CREATE PROCEDURE `sp_calculate_student_gpa`(
    IN p_student_id BIGINT,
    OUT p_gpa DECIMAL(3,2),
    OUT p_total_credits DECIMAL(5,1)
)
BEGIN
    DECLARE v_total_grade_points DECIMAL(10,2);
    
    SELECT 
        SUM(c.credit * 
            CASE 
                WHEN cs.final_score >= 90 THEN 4.0
                WHEN cs.final_score >= 80 THEN 3.0
                WHEN cs.final_score >= 70 THEN 2.0
                WHEN cs.final_score >= 60 THEN 1.0
                ELSE 0.0
            END
        ),
        SUM(c.credit)
    INTO v_total_grade_points, p_total_credits
    FROM `tb_course_selection` cs
    INNER JOIN `tb_course` c ON cs.course_id = c.id
    WHERE cs.student_id = p_student_id 
        AND cs.status = 'completed'
        AND cs.final_score IS NOT NULL;
    
    IF p_total_credits > 0 THEN
        SET p_gpa = v_total_grade_points / p_total_credits;
    ELSE
        SET p_gpa = 0.0;
    END IF;
END$$

-- =============================================
-- 6. 定期清理过期数据存储过程
-- 建议配合MySQL事件调度器每月执行一次
-- =============================================
DROP PROCEDURE IF EXISTS `sp_cleanup_expired_data`$$
CREATE PROCEDURE `sp_cleanup_expired_data`()
BEGIN
    DECLARE v_cutoff_date DATETIME;
    DECLARE v_deleted_count INT DEFAULT 0;
    
    -- 计算截止日期(3年前)
    SET v_cutoff_date = DATE_SUB(NOW(), INTERVAL 3 YEAR);
    
    START TRANSACTION;
    
    -- 归档并删除3年前的作业提交记录
    DELETE FROM `tb_homework_submission` 
    WHERE `submit_time` < v_cutoff_date;
    SET v_deleted_count = v_deleted_count + ROW_COUNT();
    
    -- 归档并删除3年前的实验报告
    DELETE FROM `tb_experiment_report` 
    WHERE `submit_time` < v_cutoff_date;
    SET v_deleted_count = v_deleted_count + ROW_COUNT();
    
    -- 归档已发布超过1年的公告
    UPDATE `tb_announcement` 
    SET `status` = 'archived' 
    WHERE `publish_time` < DATE_SUB(NOW(), INTERVAL 1 YEAR) 
        AND `status` = 'published';
    
    COMMIT;
    
    SELECT CONCAT('清理完成,共删除 ', v_deleted_count, ' 条过期记录') AS result;
END$$

-- =============================================
-- 7. 学生开始考试存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_start_exam`$$
CREATE PROCEDURE `sp_start_exam`(
    IN p_exam_paper_id BIGINT,
    IN p_student_id BIGINT,
    OUT p_result INT,
    OUT p_message VARCHAR(200),
    OUT p_student_exam_id BIGINT
)
BEGIN
    DECLARE v_exam_exists INT;
    DECLARE v_exam_status VARCHAR(20);
    DECLARE v_start_time DATETIME;
    DECLARE v_end_time DATETIME;
    DECLARE v_now DATETIME;
    DECLARE v_record_exists INT;
    DECLARE v_student_name VARCHAR(50);
    DECLARE v_student_number VARCHAR(20);
    
    SET p_result = 0;
    SET p_message = '';
    SET p_student_exam_id = 0;
    SET v_now = NOW();
    
    START TRANSACTION;
    
    -- 检查试卷是否存在并已发布
    SELECT COUNT(*), `status`, `start_time`, `end_time` 
    INTO v_exam_exists, v_exam_status, v_start_time, v_end_time
    FROM `tb_exam_paper` 
    WHERE `id` = p_exam_paper_id;
    
    IF v_exam_exists = 0 THEN
        SET p_result = -1;
        SET p_message = '试卷不存在';
        ROLLBACK;
    ELSEIF v_exam_status != 'published' THEN
        SET p_result = -2;
        SET p_message = '试卷未发布';
        ROLLBACK;
    ELSEIF v_now < v_start_time THEN
        SET p_result = -3;
        SET p_message = '考试尚未开始';
        ROLLBACK;
    ELSEIF v_now > v_end_time THEN
        SET p_result = -4;
        SET p_message = '考试已结束';
        ROLLBACK;
    ELSE
        -- 检查是否已有考试记录
        SELECT COUNT(*), MAX(`id`) 
        INTO v_record_exists, p_student_exam_id
        FROM `tb_student_exam` 
        WHERE `exam_paper_id` = p_exam_paper_id 
            AND `student_id` = p_student_id;
        
        IF v_record_exists > 0 THEN
            -- 已有记录,检查状态
            BEGIN
                DECLARE v_record_status VARCHAR(20);
                SELECT `status` INTO v_record_status 
                FROM `tb_student_exam` 
                WHERE `id` = p_student_exam_id;
                
                IF v_record_status = 'not_started' THEN
                -- 更新为进行中
                UPDATE `tb_student_exam` 
                SET `status` = 'in_progress', `start_time` = v_now
                WHERE `id` = p_student_exam_id;
                
                SET p_result = 1;
                SET p_message = '开始考试成功';
                COMMIT;
            ELSEIF v_record_status = 'in_progress' THEN
                SET p_result = 2;
                SET p_message = '考试进行中';
                COMMIT;
            ELSE
                SET p_result = -5;
                SET p_message = '考试已提交,不能重复考试';
                ROLLBACK;
                END IF;
            END;
        ELSE
            -- 创建新的考试记录
            SELECT u.`real_name`, s.`student_number`
            INTO v_student_name, v_student_number
            FROM `tb_user` u
            INNER JOIN `tb_student` s ON u.id = s.user_id
            WHERE s.id = p_student_id;
            
            INSERT INTO `tb_student_exam` 
            (`exam_paper_id`, `student_id`, `student_name`, `student_number`, 
             `start_time`, `status`)
            VALUES 
            (p_exam_paper_id, p_student_id, v_student_name, v_student_number,
             v_now, 'in_progress');
            
            SET p_student_exam_id = LAST_INSERT_ID();
            SET p_result = 1;
            SET p_message = '开始考试成功';
            COMMIT;
        END IF;
    END IF;
END$$

-- =============================================
-- 8. 提交考试存储过程(自动批改客观题)
-- =============================================
DROP PROCEDURE IF EXISTS `sp_submit_exam`$$
CREATE PROCEDURE `sp_submit_exam`(
    IN p_student_exam_id BIGINT,
    OUT p_result INT,
    OUT p_message VARCHAR(200),
    OUT p_objective_score INT
)
BEGIN
    DECLARE v_exam_exists INT;
    DECLARE v_exam_status VARCHAR(20);
    DECLARE v_total_objective_score INT;
    DECLARE v_exam_paper_id BIGINT;
    
    SET p_result = 0;
    SET p_message = '';
    SET p_objective_score = 0;
    SET v_total_objective_score = 0;
    
    START TRANSACTION;
    
    -- 检查考试记录是否存在
    SELECT COUNT(*), `status`, `exam_paper_id`
    INTO v_exam_exists, v_exam_status, v_exam_paper_id
    FROM `tb_student_exam` 
    WHERE `id` = p_student_exam_id;
    
    IF v_exam_exists = 0 THEN
        SET p_result = -1;
        SET p_message = '考试记录不存在';
        ROLLBACK;
    ELSEIF v_exam_status != 'in_progress' THEN
        SET p_result = -2;
        SET p_message = '考试未在进行中';
        ROLLBACK;
    ELSE
        -- 自动批改客观题(单选、多选、判断)
        UPDATE `tb_student_answer` sa
        INNER JOIN `tb_question_bank` qb ON sa.question_id = qb.id
        SET sa.is_correct = (sa.student_answer = qb.answer),
            sa.score = CASE 
                WHEN sa.student_answer = qb.answer THEN 
                    (SELECT question_score FROM tb_exam_question 
                     WHERE exam_paper_id = v_exam_paper_id AND question_id = qb.id)
                ELSE 0
            END
        WHERE sa.student_exam_id = p_student_exam_id
            AND qb.question_type IN ('single_choice', 'multiple_choice', 'true_false');
        
        -- 计算客观题总分
        SELECT COALESCE(SUM(score), 0) INTO v_total_objective_score
        FROM `tb_student_answer`
        WHERE `student_exam_id` = p_student_exam_id
            AND `score` IS NOT NULL;
        
        -- 更新考试记录
        UPDATE `tb_student_exam`
        SET `submit_time` = NOW(),
            `status` = 'submitted',
            `objective_score` = v_total_objective_score
        WHERE `id` = p_student_exam_id;
        
        SET p_objective_score = v_total_objective_score;
        SET p_result = 1;
        SET p_message = '提交成功,客观题已自动批改';
        COMMIT;
    END IF;
END$$

-- =============================================
-- 9. 教师批改主观题存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_grade_subjective_questions`$$
CREATE PROCEDURE `sp_grade_subjective_questions`(
    IN p_student_exam_id BIGINT,
    IN p_grader_id BIGINT,
    IN p_grader_name VARCHAR(50),
    IN p_feedback TEXT,
    OUT p_result INT,
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_exam_exists INT;
    DECLARE v_exam_status VARCHAR(20);
    DECLARE v_objective_score INT;
    DECLARE v_subjective_score INT;
    DECLARE v_total_score INT;
    
    SET p_result = 0;
    SET p_message = '';
    
    START TRANSACTION;
    
    -- 检查考试记录
    SELECT COUNT(*), `status`, `objective_score`
    INTO v_exam_exists, v_exam_status, v_objective_score
    FROM `tb_student_exam` 
    WHERE `id` = p_student_exam_id;
    
    IF v_exam_exists = 0 THEN
        SET p_result = -1;
        SET p_message = '考试记录不存在';
        ROLLBACK;
    ELSEIF v_exam_status != 'submitted' THEN
        SET p_result = -2;
        SET p_message = '考试未提交,无法批改';
        ROLLBACK;
    ELSE
        -- 计算主观题总分
        SELECT COALESCE(SUM(score), 0) INTO v_subjective_score
        FROM `tb_student_answer` sa
        INNER JOIN `tb_question_bank` qb ON sa.question_id = qb.id
        WHERE sa.student_exam_id = p_student_exam_id
            AND qb.question_type IN ('fill_blank', 'short_answer', 'programming')
            AND sa.score IS NOT NULL;
        
        -- 计算总分
        SET v_total_score = COALESCE(v_objective_score, 0) + v_subjective_score;
        
        -- 更新考试记录
        UPDATE `tb_student_exam`
        SET `status` = 'graded',
            `subjective_score` = v_subjective_score,
            `total_score` = v_total_score,
            `grader_id` = p_grader_id,
            `grader_name` = p_grader_name,
            `grade_time` = NOW(),
            `feedback` = p_feedback
        WHERE `id` = p_student_exam_id;
        
        SET p_result = 1;
        SET p_message = CONCAT('批改成功,总分: ', v_total_score);
        COMMIT;
    END IF;
END$$

-- =============================================
-- 10. 生成随机试卷存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_generate_random_exam`$$
CREATE PROCEDURE `sp_generate_random_exam`(
    IN p_course_id BIGINT,
    IN p_title VARCHAR(200),
    IN p_single_choice_count INT,
    IN p_multiple_choice_count INT,
    IN p_true_false_count INT,
    IN p_creator_id BIGINT,
    OUT p_result INT,
    OUT p_exam_paper_id BIGINT
)
BEGIN
    DECLARE v_course_name VARCHAR(100);
    DECLARE v_creator_name VARCHAR(50);
    DECLARE v_total_score INT;
    DECLARE done INT DEFAULT 0;
    DECLARE v_question_id BIGINT;
    DECLARE v_order INT DEFAULT 0;
    
    -- 游标声明
    DECLARE cur_single CURSOR FOR 
        SELECT id FROM tb_question_bank 
        WHERE course_id = p_course_id AND question_type = 'single_choice' AND status = 'active'
        ORDER BY RAND() LIMIT p_single_choice_count;
    DECLARE cur_multiple CURSOR FOR 
        SELECT id FROM tb_question_bank 
        WHERE course_id = p_course_id AND question_type = 'multiple_choice' AND status = 'active'
        ORDER BY RAND() LIMIT p_multiple_choice_count;
    DECLARE cur_true_false CURSOR FOR 
        SELECT id FROM tb_question_bank 
        WHERE course_id = p_course_id AND question_type = 'true_false' AND status = 'active'
        ORDER BY RAND() LIMIT p_true_false_count;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
    
    SET p_result = 0;
    SET p_exam_paper_id = 0;
    
    START TRANSACTION;
    
    -- 获取课程和创建者信息
    SELECT name INTO v_course_name FROM tb_course WHERE id = p_course_id;
    SELECT real_name INTO v_creator_name FROM tb_user u 
    INNER JOIN tb_teacher t ON u.id = t.user_id WHERE t.id = p_creator_id;
    
    -- 计算总分
    SET v_total_score = p_single_choice_count * 5 + p_multiple_choice_count * 10 + p_true_false_count * 5;
    
    -- 创建试卷
    INSERT INTO tb_exam_paper 
    (course_id, course_name, title, total_score, pass_score, duration, 
     start_time, end_time, creator_id, creator_name, status)
    VALUES 
    (p_course_id, v_course_name, p_title, v_total_score, v_total_score * 0.6, 90,
     NOW(), DATE_ADD(NOW(), INTERVAL 7 DAY), p_creator_id, v_creator_name, 'draft');
    
    SET p_exam_paper_id = LAST_INSERT_ID();
    
    -- 添加单选题
    OPEN cur_single;
    read_single: LOOP
        FETCH cur_single INTO v_question_id;
        IF done THEN
            LEAVE read_single;
        END IF;
        SET v_order = v_order + 1;
        INSERT INTO tb_exam_question (exam_paper_id, question_id, question_order, question_score)
        VALUES (p_exam_paper_id, v_question_id, v_order, 5);
    END LOOP;
    CLOSE cur_single;
    
    SET done = 0;
    
    -- 添加多选题
    OPEN cur_multiple;
    read_multiple: LOOP
        FETCH cur_multiple INTO v_question_id;
        IF done THEN
            LEAVE read_multiple;
        END IF;
        SET v_order = v_order + 1;
        INSERT INTO tb_exam_question (exam_paper_id, question_id, question_order, question_score)
        VALUES (p_exam_paper_id, v_question_id, v_order, 10);
    END LOOP;
    CLOSE cur_multiple;
    
    SET done = 0;
    
    -- 添加判断题
    OPEN cur_true_false;
    read_tf: LOOP
        FETCH cur_true_false INTO v_question_id;
        IF done THEN
            LEAVE read_tf;
        END IF;
        SET v_order = v_order + 1;
        INSERT INTO tb_exam_question (exam_paper_id, question_id, question_order, question_score)
        VALUES (p_exam_paper_id, v_question_id, v_order, 5);
    END LOOP;
    CLOSE cur_true_false;
    
    SET p_result = 1;
    COMMIT;
END$$

-- =============================================
-- 11. 统计课程学生成绩分布存储过程
-- =============================================
DROP PROCEDURE IF EXISTS `sp_course_grade_distribution`$$
CREATE PROCEDURE `sp_course_grade_distribution`(
    IN p_course_id BIGINT,
    OUT p_excellent_count INT,
    OUT p_good_count INT,
    OUT p_medium_count INT,
    OUT p_pass_count INT,
    OUT p_fail_count INT,
    OUT p_average_score DECIMAL(5,2)
)
BEGIN
    -- 统计各分数段人数
    SELECT 
        SUM(CASE WHEN final_score >= 90 THEN 1 ELSE 0 END),
        SUM(CASE WHEN final_score >= 80 AND final_score < 90 THEN 1 ELSE 0 END),
        SUM(CASE WHEN final_score >= 70 AND final_score < 80 THEN 1 ELSE 0 END),
        SUM(CASE WHEN final_score >= 60 AND final_score < 70 THEN 1 ELSE 0 END),
        SUM(CASE WHEN final_score < 60 THEN 1 ELSE 0 END),
        AVG(final_score)
    INTO 
        p_excellent_count, p_good_count, p_medium_count, p_pass_count, p_fail_count, p_average_score
    FROM `tb_course_selection`
    WHERE `course_id` = p_course_id 
        AND `status` = 'completed'
        AND `final_score` IS NOT NULL;
END$$

-- 恢复默认分隔符
DELIMITER ;

-- =============================================
-- 使用示例
-- =============================================

-- 示例1: 学生选课
-- CALL sp_select_course(1, 1, @result, @message);
-- SELECT @result, @message;

-- 示例2: 学生退课
-- CALL sp_drop_course(1, 1, @result, @message);
-- SELECT @result, @message;

-- 示例3: 检查排课冲突
-- CALL sp_check_schedule_conflict(1, 1, 'A101', 1, 1, '2025-2026-1', @has_conflict, @conflict_info);
-- SELECT @has_conflict, @conflict_info;

-- 示例4: 计算学生GPA
-- CALL sp_calculate_student_gpa(1, @gpa, @total_credits);
-- SELECT @gpa, @total_credits;

-- 示例5: 清理过期数据
-- CALL sp_cleanup_expired_data();

-- =============================================
-- 使用示例(新增存储过程)
-- =============================================

-- 示例6: 学生开始考试
-- CALL sp_start_exam(1, 1, @result, @message, @student_exam_id);
-- SELECT @result, @message, @student_exam_id;

-- 示例7: 提交考试
-- CALL sp_submit_exam(@student_exam_id, @result, @message, @objective_score);
-- SELECT @result, @message, @objective_score;

-- 示例8: 教师批改主观题
-- CALL sp_grade_subjective_questions(@student_exam_id, 1, '张教授', '回答较好', @result, @message);
-- SELECT @result, @message;

-- 示例9: 生成随机试卷
-- CALL sp_generate_random_exam(1, 'Java随机测试', 10, 5, 5, 1, @result, @exam_id);
-- SELECT @result, @exam_id;

-- 示例10: 统计课程成绩分布
-- CALL sp_course_grade_distribution(1, @exc, @good, @med, @pass, @fail, @avg);
-- SELECT @exc AS 优秀, @good AS 良好, @med AS 中等, @pass AS 及格, @fail AS 不及格, @avg AS 平均分;
