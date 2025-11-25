package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 作业提交记录实体类
 */
@Data
public class HomeworkSubmission {
    private Long id;
    private Long homeworkId;
    private Long studentId;
    private String studentName;
    private String content;
    private String attachmentUrl;
    private Integer score;
    private String feedback;
    private Integer status; // 0-未提交 1-已提交 2-已批改
    private LocalDateTime submitTime;
    private LocalDateTime gradeTime;
}
