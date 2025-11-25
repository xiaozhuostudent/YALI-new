package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 作业实体类
 */
@Data
public class Homework {
    private Long id;
    private Long courseId;
    private String courseName;
    private String title;
    private String description;
    private LocalDateTime deadline;
    private Integer totalScore;
    private String attachmentUrl;
    private Integer status; // 0-草稿 1-已发布
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
