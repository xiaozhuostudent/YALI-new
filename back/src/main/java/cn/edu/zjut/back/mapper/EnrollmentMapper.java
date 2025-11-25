package cn.edu.zjut.back.mapper;

import cn.edu.zjut.back.entity.Enrollment;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 选课Mapper
 */
@Mapper
public interface EnrollmentMapper {
    
    @Select("SELECT * FROM enrollment WHERE student_id = #{studentId} AND course_id = #{courseId}")
    Enrollment findByStudentAndCourse(@Param("studentId") Long studentId, @Param("courseId") Long courseId);
    
    @Select("SELECT * FROM enrollment WHERE course_id = #{courseId} AND status = 1")
    List<Enrollment> findByCourseId(Long courseId);
    
    @Insert("INSERT INTO enrollment (student_id, student_name, course_id, course_name, enroll_time, status) " +
            "VALUES (#{studentId}, #{studentName}, #{courseId}, #{courseName}, NOW(), 1)")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Enrollment enrollment);
    
    @Update("UPDATE enrollment SET status = 0 WHERE student_id = #{studentId} AND course_id = #{courseId}")
    int withdraw(@Param("studentId") Long studentId, @Param("courseId") Long courseId);
}
