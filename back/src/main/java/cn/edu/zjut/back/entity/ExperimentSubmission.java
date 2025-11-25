package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 实验提交记录实体类
 */
@Data
public class ExperimentSubmission {
    private Long id;
    private Long experimentId;
    private Long studentId;
    private String studentName;
    private String reportUrl;
    private Integer score;
    private String feedback;
    private Integer status; // 0-未提交 1-已提交 2-已批改
    private LocalDateTime submitTime;
    private LocalDateTime gradeTime;
}
