package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 选课记录实体类
 */
@Data
public class Enrollment {
    private Long id;
    private Long studentId;
    private String studentName;
    private Long courseId;
    private String courseName;
    private LocalDateTime enrollTime;
    private Integer status; // 0-已退课 1-已选课
}
