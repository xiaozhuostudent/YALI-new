package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 实验实体类
 */
@Data
public class Experiment {
    private Long id;
    private Long courseId;
    private String courseName;
    private String title;
    private String description;
    private String environmentUrl;
    private LocalDateTime deadline;
    private Integer totalScore;
    private Integer status; // 0-草稿 1-已发布
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
