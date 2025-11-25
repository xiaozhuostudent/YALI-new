package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalTime;

/**
 * 课程排班实体类
 */
@Data
public class Schedule {
    private Long id;
    private Long courseId;
    private String courseName;
    private Integer weekday; // 1-7 (周一到周日)
    private LocalTime startTime;
    private LocalTime endTime;
    private String classroom;
    private Integer weekStart;
    private Integer weekEnd;
}
