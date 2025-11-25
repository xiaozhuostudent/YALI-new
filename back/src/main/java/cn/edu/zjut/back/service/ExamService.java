package cn.edu.zjut.back.service;

import cn.edu.zjut.back.entity.*;
import cn.edu.zjut.back.mapper.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;

/**
 * 考试服务类
 */
@Service
public class ExamService {
    
    @Autowired
    private ExamPaperMapper examPaperMapper;
    
    @Autowired
    private QuestionBankMapper questionBankMapper;
    
    @Autowired
    private StudentExamMapper studentExamMapper;
    
    @Autowired
    private StudentAnswerMapper studentAnswerMapper;
    
    /**
     * 创建试卷
     */
    @Transactional
    public ExamPaper createExamPaper(ExamPaper examPaper) {
        examPaperMapper.insert(examPaper);
        return examPaper;
    }
    
    /**
     * 获取试卷列表
     */
    public List<ExamPaper> getExamPapersByCourse(Long courseId) {
        return examPaperMapper.findByCourseId(courseId);
    }
    
    /**
     * 学生开始考试
     */
    @Transactional
    public StudentExam startExam(Long examPaperId, Long studentId, String studentName, 
                                  String studentNumber, String ipAddress) {
        // 检查是否已有考试记录
        StudentExam existing = studentExamMapper.findByExamAndStudent(examPaperId, studentId);
        if (existing != null) {
            if ("in_progress".equals(existing.getStatus())) {
                return existing;
            }
            throw new RuntimeException("已提交该考试,不能重复考试");
        }
        
        // 创建考试记录
        StudentExam studentExam = new StudentExam();
        studentExam.setExamPaperId(examPaperId);
        studentExam.setStudentId(studentId);
        studentExam.setStudentName(studentName);
        studentExam.setStudentNumber(studentNumber);
        studentExam.setStartTime(LocalDateTime.now());
        studentExam.setStatus("in_progress");
        studentExam.setIpAddress(ipAddress);
        
        studentExamMapper.insert(studentExam);
        return studentExam;
    }
    
    /**
     * 提交考试答案
     */
    @Transactional
    public void submitExam(Long studentExamId, List<StudentAnswer> answers) {
        StudentExam studentExam = studentExamMapper.findById(studentExamId);
        if (studentExam == null || !"in_progress".equals(studentExam.getStatus())) {
            throw new RuntimeException("考试记录不存在或状态错误");
        }
        
        // 保存答案
        for (StudentAnswer answer : answers) {
            answer.setStudentExamId(studentExamId);
            answer.setAnswerTime(LocalDateTime.now());
            studentAnswerMapper.insert(answer);
        }
        
        // 自动批改客观题
        int objectiveScore = autoGradeObjectiveQuestions(studentExamId);
        
        // 更新考试记录
        studentExam.setSubmitTime(LocalDateTime.now());
        studentExam.setStatus("submitted");
        studentExam.setObjectiveScore(objectiveScore);
        studentExamMapper.update(studentExam);
    }
    
    /**
     * 自动批改客观题
     */
    private int autoGradeObjectiveQuestions(Long studentExamId) {
        List<StudentAnswer> answers = studentAnswerMapper.findByStudentExamId(studentExamId);
        int totalScore = 0;
        
        for (StudentAnswer answer : answers) {
            QuestionBank question = questionBankMapper.findById(answer.getQuestionId());
            if (question != null && isObjectiveQuestion(question.getQuestionType())) {
                boolean isCorrect = question.getAnswer().equals(answer.getStudentAnswer());
                answer.setIsCorrect(isCorrect);
                answer.setScore(isCorrect ? question.getScore() : 0);
                studentAnswerMapper.update(answer);
                
                if (isCorrect) {
                    totalScore += question.getScore();
                }
            }
        }
        
        return totalScore;
    }
    
    private boolean isObjectiveQuestion(String questionType) {
        return "single_choice".equals(questionType) || 
               "multiple_choice".equals(questionType) || 
               "true_false".equals(questionType);
    }
    
    /**
     * 获取学生考试记录
     */
    public List<StudentExam> getStudentExams(Long studentId) {
        return studentExamMapper.findByStudentId(studentId);
    }
    
    /**
     * 获取学生答题详情
     */
    public List<StudentAnswer> getStudentAnswers(Long studentExamId) {
        return studentAnswerMapper.findByStudentExamId(studentExamId);
    }
    
    /**
     * 创建题目
     */
    public QuestionBank createQuestion(QuestionBank question) {
        questionBankMapper.insert(question);
        return question;
    }
    
    /**
     * 获取题库列表
     */
    public List<QuestionBank> getQuestionsByCourse(Long courseId) {
        return questionBankMapper.findByCourseId(courseId);
    }
    
    /**
     * 获取试卷题目列表
     */
    public List<QuestionBank> getExamQuestions(Long examPaperId) {
        return questionBankMapper.findByExamPaperId(examPaperId);
    }
    
    /**
     * 根据ID获取学生考试记录
     */
    public StudentExam getStudentExamById(Long studentExamId) {
        return studentExamMapper.findById(studentExamId);
    }
}
