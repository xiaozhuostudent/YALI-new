package cn.edu.zjut.back.mapper;

import cn.edu.zjut.back.entity.HomeworkSubmission;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 作业提交Mapper
 */
@Mapper
public interface HomeworkSubmissionMapper {
    
    @Select("SELECT * FROM homework_submission WHERE homework_id = #{homeworkId} AND student_id = #{studentId}")
    HomeworkSubmission findByHomeworkAndStudent(@Param("homeworkId") Long homeworkId, @Param("studentId") Long studentId);
    
    @Select("SELECT * FROM homework_submission WHERE homework_id = #{homeworkId}")
    List<HomeworkSubmission> findByHomeworkId(Long homeworkId);
    
    @Select("SELECT * FROM homework_submission WHERE student_id = #{studentId}")
    List<HomeworkSubmission> findByStudentId(Long studentId);
    
    @Insert("INSERT INTO homework_submission (homework_id, student_id, student_name, content, attachment_url, " +
            "status, submit_time) VALUES (#{homeworkId}, #{studentId}, #{studentName}, #{content}, #{attachmentUrl}, 1, NOW())")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(HomeworkSubmission submission);
    
    @Update("UPDATE homework_submission SET score = #{score}, feedback = #{feedback}, status = 2, " +
            "grade_time = NOW() WHERE id = #{id}")
    int grade(HomeworkSubmission submission);
}
