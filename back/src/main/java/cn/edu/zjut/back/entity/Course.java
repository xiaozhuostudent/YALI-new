package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 课程实体类
 */
@Data
public class Course {
    private Long id;
    private String courseName;
    private String courseCode;
    private String description;
    private Long teacherId;
    private String teacherName;
    private Integer maxStudents;
    private Integer currentStudents;
    private Integer credit;
    private String semester;
    private Integer status; // 0-禁用 1-启用
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
