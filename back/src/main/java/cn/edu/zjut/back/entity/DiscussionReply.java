package cn.edu.zjut.back.entity;

import lombok.Data;
import java.time.LocalDateTime;

/**
 * 讨论回复实体类
 */
@Data
public class DiscussionReply {
    private Long id;
    private Long discussionId;
    private Long parentId;
    private String content;
    private Long authorId;
    private String authorName;
    private String authorRole;
    private Boolean isAccepted;
    private Integer likeCount;
    private String status; // active, hidden, deleted
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
