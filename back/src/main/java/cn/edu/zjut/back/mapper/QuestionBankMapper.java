package cn.edu.zjut.back.mapper;

import cn.edu.zjut.back.entity.QuestionBank;
import org.apache.ibatis.annotations.*;
import java.util.List;

/**
 * 题库Mapper接口
 */
@Mapper
public interface QuestionBankMapper {
    
    @Select("SELECT * FROM tb_question_bank WHERE id = #{id}")
    QuestionBank findById(Long id);
    
    @Select("SELECT * FROM tb_question_bank WHERE course_id = #{courseId} AND status = 'active' " +
            "ORDER BY create_time DESC")
    List<QuestionBank> findByCourseId(Long courseId);
    
    @Select("SELECT * FROM tb_question_bank WHERE question_type = #{questionType} AND status = 'active' " +
            "ORDER BY RAND() LIMIT #{limit}")
    List<QuestionBank> findRandomByType(@Param("questionType") String questionType, @Param("limit") int limit);
    
    @Insert("INSERT INTO tb_question_bank (course_id, question_type, difficulty, content, options, answer, " +
            "explanation, score, tags, knowledge_points, creator_id, creator_name, status) VALUES " +
            "(#{courseId}, #{questionType}, #{difficulty}, #{content}, #{options}, #{answer}, " +
            "#{explanation}, #{score}, #{tags}, #{knowledgePoints}, #{creatorId}, #{creatorName}, #{status})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(QuestionBank question);
    
    @Update("UPDATE tb_question_bank SET content = #{content}, options = #{options}, answer = #{answer}, " +
            "explanation = #{explanation}, difficulty = #{difficulty}, tags = #{tags} WHERE id = #{id}")
    int update(QuestionBank question);
    
    @Delete("DELETE FROM tb_question_bank WHERE id = #{id}")
    int delete(Long id);
    
    @Select("SELECT qb.* FROM tb_question_bank qb " +
            "JOIN tb_exam_question eq ON qb.id = eq.question_id " +
            "WHERE eq.exam_paper_id = #{examPaperId} " +
            "ORDER BY eq.question_order")
    List<QuestionBank> findByExamPaperId(Long examPaperId);
}
