package cn.edu.zjut.back.service;

import cn.edu.zjut.back.common.Result;
import cn.edu.zjut.back.common.ResultCode;
import cn.edu.zjut.back.dto.CourseDTO;
import cn.edu.zjut.back.entity.Course;
import cn.edu.zjut.back.entity.Enrollment;
import cn.edu.zjut.back.entity.User;
import cn.edu.zjut.back.mapper.CourseMapper;
import cn.edu.zjut.back.mapper.EnrollmentMapper;
import cn.edu.zjut.back.mapper.UserMapper;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * 课程服务
 */
@Service
public class CourseService {
    
    private final CourseMapper courseMapper;
    private final EnrollmentMapper enrollmentMapper;
    private final UserMapper userMapper;
    
    public CourseService(CourseMapper courseMapper, EnrollmentMapper enrollmentMapper, UserMapper userMapper) {
        this.courseMapper = courseMapper;
        this.enrollmentMapper = enrollmentMapper;
        this.userMapper = userMapper;
    }
    
    /**
     * 创建课程(教师)
     */
    public Result<String> createCourse(CourseDTO courseDTO, Long teacherId) {
        User teacher = userMapper.findById(teacherId);
        
        Course course = new Course();
        BeanUtils.copyProperties(courseDTO, course);
        course.setTeacherId(teacherId);
        course.setTeacherName(teacher.getRealName());
        course.setCurrentStudents(0);
        
        courseMapper.insert(course);
        return Result.success("课程创建成功");
    }
    
    /**
     * 更新课程(教师)
     */
    public Result<String> updateCourse(CourseDTO courseDTO, Long teacherId) {
        Course existCourse = courseMapper.findById(courseDTO.getId());
        if (existCourse == null) {
            return Result.error(ResultCode.COURSE_NOT_FOUND);
        }
        
        if (!existCourse.getTeacherId().equals(teacherId)) {
            return Result.error(ResultCode.FORBIDDEN);
        }
        
        Course course = new Course();
        BeanUtils.copyProperties(courseDTO, course);
        courseMapper.update(course);
        return Result.success("课程更新成功");
    }
    
    /**
     * 删除课程(教师)
     */
    public Result<String> deleteCourse(Long courseId, Long teacherId) {
        Course course = courseMapper.findById(courseId);
        if (course == null) {
            return Result.error(ResultCode.COURSE_NOT_FOUND);
        }
        
        if (!course.getTeacherId().equals(teacherId)) {
            return Result.error(ResultCode.FORBIDDEN);
        }
        
        courseMapper.delete(courseId);
        return Result.success("课程删除成功");
    }
    
    /**
     * 获取教师的课程
     */
    public Result<List<Course>> getTeacherCourses(Long teacherId) {
        List<Course> courses = courseMapper.findByTeacherId(teacherId);
        return Result.success(courses);
    }
    
    /**
     * 获取学生的课程
     */
    public Result<List<Course>> getStudentCourses(Long studentId) {
        List<Course> courses = courseMapper.findByStudentId(studentId);
        return Result.success(courses);
    }
    
    /**
     * 获取所有课程
     */
    public Result<List<Course>> getAllCourses() {
        List<Course> courses = courseMapper.findAll();
        return Result.success(courses);
    }
    
    /**
     * 选课(学生)
     */
    @Transactional
    public Result<String> enrollCourse(Long courseId, Long studentId) {
        Course course = courseMapper.findById(courseId);
        if (course == null) {
            return Result.error(ResultCode.COURSE_NOT_FOUND);
        }
        
        // 检查是否已选
        Enrollment existEnrollment = enrollmentMapper.findByStudentAndCourse(studentId, courseId);
        if (existEnrollment != null && existEnrollment.getStatus() == 1) {
            return Result.error(ResultCode.ALREADY_ENROLLED);
        }
        
        // 检查人数
        if (course.getCurrentStudents() >= course.getMaxStudents()) {
            return Result.error("课程人数已满");
        }
        
        User student = userMapper.findById(studentId);
        Enrollment enrollment = new Enrollment();
        enrollment.setStudentId(studentId);
        enrollment.setStudentName(student.getRealName());
        enrollment.setCourseId(courseId);
        enrollment.setCourseName(course.getCourseName());
        
        enrollmentMapper.insert(enrollment);
        courseMapper.incrementStudentCount(courseId);
        
        return Result.success("选课成功");
    }
    
    /**
     * 退课(学生)
     */
    @Transactional
    public Result<String> withdrawCourse(Long courseId, Long studentId) {
        Enrollment enrollment = enrollmentMapper.findByStudentAndCourse(studentId, courseId);
        if (enrollment == null || enrollment.getStatus() == 0) {
            return Result.error("未选该课程");
        }
        
        enrollmentMapper.withdraw(studentId, courseId);
        courseMapper.decrementStudentCount(courseId);
        
        return Result.success("退课成功");
    }
}
