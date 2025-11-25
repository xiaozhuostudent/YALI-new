package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 学生考试记录实体类
 */
@Data
public class StudentExam {
    private Long id;
    private Long examPaperId;
    private Long studentId;
    private String studentName;
    private String studentNumber;
    private LocalDateTime startTime;
    private LocalDateTime submitTime;
    private Integer totalScore;
    private Integer objectiveScore;
    private Integer subjectiveScore;
    private String status; // not_started, in_progress, submitted, graded
    private String ipAddress;
    private String answerSheet; // JSON字符串
    private Long graderId;
    private String graderName;
    private LocalDateTime gradeTime;
    private String feedback;
}
