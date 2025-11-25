package cn.edu.zjut.back.controller;

import cn.edu.zjut.back.common.Result;
import cn.edu.zjut.back.dto.HomeworkDTO;
import cn.edu.zjut.back.dto.HomeworkGradeDTO;
import cn.edu.zjut.back.dto.HomeworkSubmitDTO;
import cn.edu.zjut.back.entity.Homework;
import cn.edu.zjut.back.entity.HomeworkSubmission;
import cn.edu.zjut.back.service.HomeworkService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 作业控制器
 */
@RestController
@RequestMapping("/homework")
public class HomeworkController {
    
    private final HomeworkService homeworkService;
    
    public HomeworkController(HomeworkService homeworkService) {
        this.homeworkService = homeworkService;
    }
    
    /**
     * 创建作业(教师)
     */
    @PostMapping("/create")
    public Result<String> createHomework(@Valid @RequestBody HomeworkDTO homeworkDTO, @RequestParam Long teacherId) {
        return homeworkService.createHomework(homeworkDTO, teacherId);
    }
    
    /**
     * 获取课程作业列表
     */
    @GetMapping("/course/{courseId}")
    public Result<List<Homework>> getCourseHomeworks(@PathVariable Long courseId) {
        return homeworkService.getCourseHomeworks(courseId);
    }
    
    /**
     * 提交作业(学生)
     */
    @PostMapping("/submit")
    public Result<String> submitHomework(@Valid @RequestBody HomeworkSubmitDTO submitDTO, @RequestParam Long studentId) {
        return homeworkService.submitHomework(submitDTO, studentId);
    }
    
    /**
     * 批改作业(教师)
     */
    @PostMapping("/grade")
    public Result<String> gradeHomework(@Valid @RequestBody HomeworkGradeDTO gradeDTO) {
        return homeworkService.gradeHomework(gradeDTO);
    }
    
    /**
     * 获取作业提交列表(教师)
     */
    @GetMapping("/submissions/{homeworkId}")
    public Result<List<HomeworkSubmission>> getHomeworkSubmissions(@PathVariable Long homeworkId) {
        return homeworkService.getHomeworkSubmissions(homeworkId);
    }
    
    /**
     * 获取学生的作业提交记录
     */
    @GetMapping("/my-submissions")
    public Result<List<HomeworkSubmission>> getStudentSubmissions(@RequestParam Long studentId) {
        return homeworkService.getStudentSubmissions(studentId);
    }
}
