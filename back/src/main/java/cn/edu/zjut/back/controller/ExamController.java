package cn.edu.zjut.back.controller;

import cn.edu.zjut.back.common.Result;
import cn.edu.zjut.back.entity.*;
import cn.edu.zjut.back.service.ExamService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

/**
 * 考试Controller
 */
@RestController
@RequestMapping("/exam")
@CrossOrigin
public class ExamController {
    
    @Autowired
    private ExamService examService;
    
    /**
     * 创建试卷
     */
    @PostMapping("/paper/create")
    public Result<ExamPaper> createExamPaper(@RequestBody ExamPaper examPaper) {
        try {
            ExamPaper created = examService.createExamPaper(examPaper);
            return Result.success(created);
        } catch (Exception e) {
            return Result.error("创建试卷失败: " + e.getMessage());
        }
    }
    
    /**
     * 获取课程试卷列表
     */
    @GetMapping("/paper/list/{courseId}")
    public Result<List<ExamPaper>> getExamPapers(@PathVariable Long courseId) {
        try {
            List<ExamPaper> papers = examService.getExamPapersByCourse(courseId);
            return Result.success(papers);
        } catch (Exception e) {
            return Result.error("获取试卷列表失败: " + e.getMessage());
        }
    }
    
    /**
     * 学生开始考试
     */
    @PostMapping("/start")
    public Result<StudentExam> startExam(@RequestBody Map<String, Object> params) {
        try {
            HttpServletRequest request = ((ServletRequestAttributes) RequestContextHolder.getRequestAttributes()).getRequest();
            Long examPaperId = Long.valueOf(params.get("examPaperId").toString());
            Long studentId = Long.valueOf(params.get("studentId").toString());
            String studentName = params.get("studentName").toString();
            String studentNumber = params.get("studentNumber").toString();
            String ipAddress = request.getRemoteAddr();
            
            StudentExam exam = examService.startExam(examPaperId, studentId, 
                studentName, studentNumber, ipAddress);
            return Result.success(exam);
        } catch (Exception e) {
            return Result.error("开始考试失败: " + e.getMessage());
        }
    }
    
    /**
     * 提交考试
     */
    @PostMapping("/submit")
    public Result<String> submitExam(@RequestBody Map<String, Object> params) {
        try {
            Long studentExamId = Long.valueOf(params.get("studentExamId").toString());
            @SuppressWarnings("unchecked")
            List<Map<String, Object>> answerList = (List<Map<String, Object>>) params.get("answers");
            
            List<StudentAnswer> answers = new java.util.ArrayList<>();
            for (Map<String, Object> item : answerList) {
                StudentAnswer answer = new StudentAnswer();
                answer.setQuestionId(Long.valueOf(item.get("questionId").toString()));
                answer.setQuestionOrder(Integer.valueOf(item.get("questionOrder").toString()));
                answer.setStudentAnswer(item.get("studentAnswer").toString());
                answers.add(answer);
            }
            
            examService.submitExam(studentExamId, answers);
            return Result.success("提交成功");
        } catch (Exception e) {
            return Result.error("提交考试失败: " + e.getMessage());
        }
    }
    
    /**
     * 获取学生考试记录
     */
    @GetMapping("/student/list/{studentId}")
    public Result<List<StudentExam>> getStudentExams(@PathVariable Long studentId) {
        try {
            List<StudentExam> exams = examService.getStudentExams(studentId);
            return Result.success(exams);
        } catch (Exception e) {
            return Result.error("获取考试记录失败: " + e.getMessage());
        }
    }
    
    /**
     * 获取试卷题目
     */
    @GetMapping("/questions/{examPaperId}")
    public Result<List<QuestionBank>> getExamQuestions(@PathVariable Long examPaperId) {
        try {
            List<QuestionBank> questions = examService.getExamQuestions(examPaperId);
            return Result.success(questions);
        } catch (Exception e) {
            return Result.error("获取试卷题目失败: " + e.getMessage());
        }
    }
    
    /**
     * 获取考试结果
     */
    @GetMapping("/result/{studentExamId}")
    public Result<StudentExam> getExamResult(@PathVariable Long studentExamId) {
        try {
            StudentExam result = examService.getStudentExamById(studentExamId);
            return Result.success(result);
        } catch (Exception e) {
            return Result.error("获取考试结果失败: " + e.getMessage());
        }
    }
    
    /**
     * 获取答题详情
     */
    @GetMapping("/answers/{studentExamId}")
    public Result<List<StudentAnswer>> getAnswers(@PathVariable Long studentExamId) {
        try {
            List<StudentAnswer> answers = examService.getStudentAnswers(studentExamId);
            return Result.success(answers);
        } catch (Exception e) {
            return Result.error("获取答题详情失败: " + e.getMessage());
        }
    }
    
    /**
     * 创建题目
     */
    @PostMapping("/question/create")
    public Result<QuestionBank> createQuestion(@RequestBody QuestionBank question) {
        try {
            QuestionBank created = examService.createQuestion(question);
            return Result.success(created);
        } catch (Exception e) {
            return Result.error("创建题目失败: " + e.getMessage());
        }
    }
    
    /**
     * 获取题库列表
     */
    @GetMapping("/question/list/{courseId}")
    public Result<List<QuestionBank>> getQuestions(@PathVariable Long courseId) {
        try {
            List<QuestionBank> questions = examService.getQuestionsByCourse(courseId);
            return Result.success(questions);
        } catch (Exception e) {
            return Result.error("获取题库失败: " + e.getMessage());
        }
    }
}
