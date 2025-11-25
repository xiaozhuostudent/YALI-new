package cn.edu.zjut.back.mapper;

import cn.edu.zjut.back.entity.Homework;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 作业Mapper
 */
@Mapper
public interface HomeworkMapper {
    
    @Select("SELECT * FROM homework WHERE id = #{id}")
    Homework findById(Long id);
    
    @Select("SELECT * FROM homework WHERE course_id = #{courseId}")
    List<Homework> findByCourseId(Long courseId);
    
    @Insert("INSERT INTO homework (course_id, course_name, title, description, deadline, total_score, " +
            "attachment_url, status, create_time, update_time) " +
            "VALUES (#{courseId}, #{courseName}, #{title}, #{description}, #{deadline}, #{totalScore}, " +
            "#{attachmentUrl}, 1, NOW(), NOW())")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Homework homework);
    
    @Update("UPDATE homework SET title = #{title}, description = #{description}, deadline = #{deadline}, " +
            "total_score = #{totalScore}, attachment_url = #{attachmentUrl}, update_time = NOW() WHERE id = #{id}")
    int update(Homework homework);
    
    @Delete("DELETE FROM homework WHERE id = #{id}")
    int delete(Long id);
}
