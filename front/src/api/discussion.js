import request from '@/utils/request'

export default {
  // 获取讨论列表
  getDiscussions(params) {
    return request.get('/discussion/list', { params })
  },

  // 获取讨论详情
  getDiscussionDetail(id) {
    return request.get(`/discussion/${id}`)
  },

  // 创建讨论
  createDiscussion(data) {
    return request.post('/discussion/create', data)
  },

  // 删除讨论
  deleteDiscussion(id) {
    return request.delete(`/discussion/delete/${id}`)
  },

  // 创建回复
  createReply(data) {
    return request.post('/discussion/reply', data)
  },

  // 删除回复
  deleteReply(id) {
    return request.delete(`/discussion/reply/delete/${id}`)
  },

  // 点赞回复
  likeReply(id) {
    return request.post(`/discussion/reply/like/${id}`)
  }
}
