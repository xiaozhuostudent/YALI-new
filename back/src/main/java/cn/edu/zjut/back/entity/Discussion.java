package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 在线讨论实体类
 */
@Data
public class Discussion {
    private Long id;
    private Long courseId;
    private String courseName;
    private String title;
    private String content;
    private String topicType; // question, discussion, sharing, notice
    private Long authorId;
    private String authorName;
    private String authorRole;
    private Integer viewCount;
    private Integer replyCount;
    private Boolean isPinned;
    private Boolean isResolved;
    private String tags;
    private String status; // active, hidden, deleted
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
