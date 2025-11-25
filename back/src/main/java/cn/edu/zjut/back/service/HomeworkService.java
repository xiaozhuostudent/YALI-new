package cn.edu.zjut.back.service;

import cn.edu.zjut.back.common.Result;
import cn.edu.zjut.back.common.ResultCode;
import cn.edu.zjut.back.dto.HomeworkDTO;
import cn.edu.zjut.back.dto.HomeworkGradeDTO;
import cn.edu.zjut.back.dto.HomeworkSubmitDTO;
import cn.edu.zjut.back.entity.Course;
import cn.edu.zjut.back.entity.Homework;
import cn.edu.zjut.back.entity.HomeworkSubmission;
import cn.edu.zjut.back.entity.User;
import cn.edu.zjut.back.mapper.CourseMapper;
import cn.edu.zjut.back.mapper.HomeworkMapper;
import cn.edu.zjut.back.mapper.HomeworkSubmissionMapper;
import cn.edu.zjut.back.mapper.UserMapper;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 作业服务
 */
@Service
public class HomeworkService {
    
    private final HomeworkMapper homeworkMapper;
    private final HomeworkSubmissionMapper submissionMapper;
    private final CourseMapper courseMapper;
    private final UserMapper userMapper;
    
    public HomeworkService(HomeworkMapper homeworkMapper, HomeworkSubmissionMapper submissionMapper,
                          CourseMapper courseMapper, UserMapper userMapper) {
        this.homeworkMapper = homeworkMapper;
        this.submissionMapper = submissionMapper;
        this.courseMapper = courseMapper;
        this.userMapper = userMapper;
    }
    
    /**
     * 创建作业(教师)
     */
    public Result<String> createHomework(HomeworkDTO homeworkDTO, Long teacherId) {
        Course course = courseMapper.findById(homeworkDTO.getCourseId());
        if (course == null) {
            return Result.error(ResultCode.COURSE_NOT_FOUND);
        }
        
        if (!course.getTeacherId().equals(teacherId)) {
            return Result.error(ResultCode.FORBIDDEN);
        }
        
        Homework homework = new Homework();
        BeanUtils.copyProperties(homeworkDTO, homework);
        homework.setCourseName(course.getCourseName());
        
        homeworkMapper.insert(homework);
        return Result.success("作业创建成功");
    }
    
    /**
     * 获取课程作业列表
     */
    public Result<List<Homework>> getCourseHomeworks(Long courseId) {
        List<Homework> homeworks = homeworkMapper.findByCourseId(courseId);
        return Result.success(homeworks);
    }
    
    /**
     * 提交作业(学生)
     */
    public Result<String> submitHomework(HomeworkSubmitDTO submitDTO, Long studentId) {
        Homework homework = homeworkMapper.findById(submitDTO.getHomeworkId());
        if (homework == null) {
            return Result.error(ResultCode.HOMEWORK_NOT_FOUND);
        }
        
        User student = userMapper.findById(studentId);
        
        HomeworkSubmission submission = new HomeworkSubmission();
        submission.setHomeworkId(submitDTO.getHomeworkId());
        submission.setStudentId(studentId);
        submission.setStudentName(student.getRealName());
        submission.setContent(submitDTO.getContent());
        submission.setAttachmentUrl(submitDTO.getAttachmentUrl());
        
        submissionMapper.insert(submission);
        return Result.success("作业提交成功");
    }
    
    /**
     * 批改作业(教师)
     */
    public Result<String> gradeHomework(HomeworkGradeDTO gradeDTO) {
        HomeworkSubmission submission = new HomeworkSubmission();
        submission.setId(gradeDTO.getSubmissionId());
        submission.setScore(gradeDTO.getScore());
        submission.setFeedback(gradeDTO.getFeedback());
        
        submissionMapper.grade(submission);
        return Result.success("批改成功");
    }
    
    /**
     * 获取作业提交列表(教师)
     */
    public Result<List<HomeworkSubmission>> getHomeworkSubmissions(Long homeworkId) {
        List<HomeworkSubmission> submissions = submissionMapper.findByHomeworkId(homeworkId);
        return Result.success(submissions);
    }
    
    /**
     * 获取学生的作业提交记录
     */
    public Result<List<HomeworkSubmission>> getStudentSubmissions(Long studentId) {
        List<HomeworkSubmission> submissions = submissionMapper.findByStudentId(studentId);
        return Result.success(submissions);
    }
}
