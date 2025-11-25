package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 教学资源实体类
 */
@Data
public class Resource {
    private Long id;
    private Long courseId;
    private String courseName;
    private String title;
    private String description;
    private String fileUrl;
    private String fileType;
    private Long fileSize;
    private Long uploaderId;
    private String uploaderName;
    private Integer downloadCount;
    private LocalDateTime createTime;
}
