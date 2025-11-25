package cn.edu.zjut.back.mapper;

import cn.edu.zjut.back.entity.Course;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 课程Mapper
 */
@Mapper
public interface CourseMapper {
    
    @Select("SELECT * FROM course WHERE id = #{id}")
    Course findById(Long id);
    
    @Select("SELECT * FROM course WHERE teacher_id = #{teacherId}")
    List<Course> findByTeacherId(Long teacherId);
    
    @Select("SELECT c.* FROM course c " +
            "INNER JOIN enrollment e ON c.id = e.course_id " +
            "WHERE e.student_id = #{studentId} AND e.status = 1")
    List<Course> findByStudentId(Long studentId);
    
    @Select("SELECT * FROM course WHERE status = 1")
    List<Course> findAll();
    
    @Insert("INSERT INTO course (course_name, course_code, description, teacher_id, teacher_name, " +
            "max_students, current_students, credit, semester, status, create_time, update_time) " +
            "VALUES (#{courseName}, #{courseCode}, #{description}, #{teacherId}, #{teacherName}, " +
            "#{maxStudents}, 0, #{credit}, #{semester}, 1, NOW(), NOW())")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Course course);
    
    @Update("UPDATE course SET course_name = #{courseName}, course_code = #{courseCode}, " +
            "description = #{description}, max_students = #{maxStudents}, credit = #{credit}, " +
            "semester = #{semester}, update_time = NOW() WHERE id = #{id}")
    int update(Course course);
    
    @Delete("DELETE FROM course WHERE id = #{id}")
    int delete(Long id);
    
    @Update("UPDATE course SET current_students = current_students + 1 WHERE id = #{courseId}")
    int incrementStudentCount(Long courseId);
    
    @Update("UPDATE course SET current_students = current_students - 1 WHERE id = #{courseId}")
    int decrementStudentCount(Long courseId);
}
