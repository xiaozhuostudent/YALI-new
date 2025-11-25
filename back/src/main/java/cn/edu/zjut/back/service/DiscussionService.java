package cn.edu.zjut.back.service;

import cn.edu.zjut.back.entity.Discussion;
import cn.edu.zjut.back.entity.DiscussionReply;
import cn.edu.zjut.back.mapper.DiscussionMapper;
import cn.edu.zjut.back.mapper.DiscussionReplyMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * 讨论服务类
 */
@Service
public class DiscussionService {
    
    @Autowired
    private DiscussionMapper discussionMapper;
    
    @Autowired
    private DiscussionReplyMapper replyMapper;
    
    /**
     * 创建讨论
     */
    public Discussion createDiscussion(Discussion discussion) {
        discussion.setStatus("active");
        discussion.setViewCount(0);
        discussion.setReplyCount(0);
        discussionMapper.insert(discussion);
        return discussion;
    }
    
    /**
     * 获取课程讨论列表
     */
    public List<Discussion> getDiscussionsByCourse(Long courseId) {
        return discussionMapper.findByCourseId(courseId);
    }
    
    /**
     * 获取讨论详情(增加浏览量)
     */
    @Transactional
    public Discussion getDiscussionDetail(Long id) {
        discussionMapper.incrementViewCount(id);
        return discussionMapper.findById(id);
    }
    
    /**
     * 创建回复
     */
    @Transactional
    public DiscussionReply createReply(DiscussionReply reply) {
        reply.setStatus("active");
        reply.setLikeCount(0);
        replyMapper.insert(reply);
        
        // 增加讨论的回复数
        discussionMapper.incrementReplyCount(reply.getDiscussionId());
        return reply;
    }
    
    /**
     * 获取讨论的所有回复
     */
    public List<DiscussionReply> getReplies(Long discussionId) {
        return replyMapper.findByDiscussionId(discussionId);
    }
    
    /**
     * 点赞回复
     */
    public void likeReply(Long replyId) {
        replyMapper.incrementLikeCount(replyId);
    }
    
    /**
     * 采纳回复
     */
    @Transactional
    public void acceptReply(Long discussionId, Long replyId) {
        DiscussionReply reply = new DiscussionReply();
        reply.setId(replyId);
        reply.setIsAccepted(true);
        replyMapper.update(reply);
        
        // 标记讨论为已解决
        Discussion discussion = discussionMapper.findById(discussionId);
        discussion.setIsResolved(true);
        discussionMapper.update(discussion);
    }
}
