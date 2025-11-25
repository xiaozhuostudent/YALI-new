<template>
  <div class="discussion-container">
    <el-card class="header-card">
      <template #header>
        <div class="card-header">
          <h2>💬 课程讨论</h2>
          <el-button type="primary" @click="showCreateDialog">发起讨论</el-button>
        </div>
      </template>

      <el-table :data="discussionList" stripe @row-click="viewDiscussion" style="cursor: pointer;">
        <el-table-column prop="title" label="标题" min-width="300" />
        <el-table-column prop="topicType" label="类型" width="100">
          <template #default="{ row }">
            <el-tag :type="getTopicTypeColor(row.topicType)" size="small">
              {{ getTopicTypeText(row.topicType) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="authorName" label="发起人" width="120" />
        <el-table-column prop="viewCount" label="浏览" width="80" />
        <el-table-column prop="replyCount" label="回复" width="80" />
        <el-table-column prop="createTime" label="发布时间" width="180" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <el-tag v-if="row.isPinned" type="warning" size="small">置顶</el-tag>
            <el-tag v-else-if="row.isResolved" type="success" size="small">已解决</el-tag>
            <el-tag v-else type="info" size="small">进行中</el-tag>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        :page-size="pageSize"
        :total="total"
        layout="total, prev, pager, next"
        style="margin-top: 20px; justify-content: center;"
      />
    </el-card>

    <!-- 创建讨论对话框 -->
    <el-dialog v-model="createDialogVisible" title="发起讨论" width="600px">
      <el-form :model="discussionForm" label-width="80px">
        <el-form-item label="标题">
          <el-input v-model="discussionForm.title" placeholder="请输入讨论标题" />
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="discussionForm.topicType" placeholder="请选择">
            <el-option label="❓ 提问" value="question" />
            <el-option label="💡 讨论" value="discussion" />
            <el-option label="📢 分享" value="sharing" />
            <el-option label="📌 通知" value="notice" />
          </el-select>
        </el-form-item>
        <el-form-item label="内容">
          <el-input v-model="discussionForm.content" type="textarea" :rows="6" placeholder="请输入讨论内容" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="createDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="createDiscussion">发布</el-button>
      </template>
    </el-dialog>

    <!-- 讨论详情对话框 -->
    <el-dialog v-model="detailDialogVisible" title="讨论详情" width="80%" top="5vh">
      <div v-if="currentDiscussion" class="discussion-detail">
        <div class="discussion-header">
          <h3>{{ currentDiscussion.title }}</h3>
          <div class="discussion-meta">
            <el-tag :type="getTopicTypeColor(currentDiscussion.topicType)" size="small">
              {{ getTopicTypeText(currentDiscussion.topicType) }}
            </el-tag>
            <span class="author">{{ currentDiscussion.authorName }}</span>
            <span class="time">{{ currentDiscussion.createTime }}</span>
            <span class="stats">👀 {{ currentDiscussion.viewCount }} 💬 {{ currentDiscussion.replyCount }}</span>
          </div>
        </div>
        <div class="discussion-content">
          {{ currentDiscussion.content }}
        </div>

        <el-divider content-position="left">
          <h4>回复列表 ({{ replyList.length }})</h4>
        </el-divider>

        <div v-for="reply in replyList" :key="reply.id" class="reply-item">
          <div class="reply-header">
            <strong>{{ reply.replyerName }}</strong>
            <span class="reply-time">{{ reply.createTime }}</span>
          </div>
          <div class="reply-content">{{ reply.content }}</div>
          <div class="reply-actions">
            <el-button size="small" text @click="likeReply(reply)">
              👍 {{ reply.likeCount }}
            </el-button>
            <el-button v-if="!reply.isAccepted && currentDiscussion.authorId === userStore.userInfo.id" 
              size="small" type="success" text @click="acceptReply(reply)">
              ✓ 采纳
            </el-button>
            <el-tag v-if="reply.isAccepted" type="success" size="small">已采纳</el-tag>
          </div>
        </div>

        <el-divider />

        <el-form>
          <el-form-item label="我的回复">
            <el-input v-model="replyContent" type="textarea" :rows="4" placeholder="输入你的回复..." />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="submitReply">提交回复</el-button>
          </el-form-item>
        </el-form>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { 
  getDiscussions, 
  createDiscussion as createDiscussionApi, 
  getReplies,
  createReply as createReplyApi,
  likeReply as likeReplyApi,
  acceptReply as acceptReplyApi 
} from '@/api/discussion'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()
const discussionList = ref([])
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)
const createDialogVisible = ref(false)
const detailDialogVisible = ref(false)
const currentDiscussion = ref(null)
const replyList = ref([])
const replyContent = ref('')

const discussionForm = ref({
  title: '',
  topicType: 'question',
  content: '',
  courseId: 1 // 示例课程ID
})

const loadDiscussions = async () => {
  try {
    const res = await getDiscussions(1) // 示例课程ID
    discussionList.value = res.data
    total.value = res.data.length
  } catch (error) {
    ElMessage.error('加载讨论列表失败')
  }
}

const showCreateDialog = () => {
  discussionForm.value = {
    title: '',
    topicType: 'question',
    content: '',
    courseId: 1
  }
  createDialogVisible.value = true
}

const createDiscussion = async () => {
  try {
    await createDiscussionApi({
      ...discussionForm.value,
      authorId: userStore.userInfo.id,
      authorName: userStore.userInfo.realName
    })
    ElMessage.success('发布成功')
    createDialogVisible.value = false
    loadDiscussions()
  } catch (error) {
    ElMessage.error('发布失败')
  }
}

const viewDiscussion = async (row) => {
  currentDiscussion.value = row
  detailDialogVisible.value = true
  try {
    const res = await getReplies(row.id)
    replyList.value = res.data
  } catch (error) {
    ElMessage.error('加载回复失败')
  }
}

const submitReply = async () => {
  if (!replyContent.value) {
    ElMessage.warning('请输入回复内容')
    return
  }
  try {
    await createReplyApi({
      discussionId: currentDiscussion.value.id,
      content: replyContent.value,
      replyerId: userStore.userInfo.id,
      replyerName: userStore.userInfo.realName
    })
    ElMessage.success('回复成功')
    replyContent.value = ''
    const res = await getReplies(currentDiscussion.value.id)
    replyList.value = res.data
  } catch (error) {
    ElMessage.error('回复失败')
  }
}

const likeReply = async (reply) => {
  try {
    await likeReplyApi(reply.id)
    ElMessage.success('点赞成功')
    reply.likeCount++
  } catch (error) {
    ElMessage.error('点赞失败')
  }
}

const acceptReply = async (reply) => {
  try {
    await acceptReplyApi(currentDiscussion.value.id, reply.id)
    ElMessage.success('采纳成功')
    reply.isAccepted = true
    currentDiscussion.value.isResolved = true
  } catch (error) {
    ElMessage.error('采纳失败')
  }
}

const getTopicTypeText = (type) => {
  const texts = {
    question: '提问',
    discussion: '讨论',
    sharing: '分享',
    notice: '通知'
  }
  return texts[type] || type
}

const getTopicTypeColor = (type) => {
  const colors = {
    question: 'warning',
    discussion: 'primary',
    sharing: 'success',
    notice: 'danger'
  }
  return colors[type] || 'info'
}

onMounted(() => {
  loadDiscussions()
})
</script>

<style scoped>
.discussion-container {
  padding: 20px;
  background: var(--bg-primary);
  min-height: 100vh;
}

.header-card {
  margin-bottom: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-header h2 {
  margin: 0;
  font-size: 24px;
  font-weight: 600;
}

.discussion-detail {
  color: var(--text-primary);
}

.discussion-header h3 {
  margin: 0 0 10px 0;
  color: var(--text-primary);
}

.discussion-meta {
  display: flex;
  align-items: center;
  gap: 15px;
  color: var(--text-muted);
  font-size: 14px;
}

.discussion-content {
  padding: 20px;
  background: var(--bg-secondary);
  border-radius: 8px;
  margin: 20px 0;
  line-height: 1.8;
}

.reply-item {
  padding: 15px;
  background: var(--bg-secondary);
  border-radius: 8px;
  margin-bottom: 15px;
}

.reply-header {
  display: flex;
  justify-content: space-between;
  margin-bottom: 10px;
  color: var(--text-primary);
}

.reply-time {
  color: var(--text-muted);
  font-size: 13px;
}

.reply-content {
  color: var(--text-secondary);
  line-height: 1.6;
  margin-bottom: 10px;
}

.reply-actions {
  display: flex;
  gap: 10px;
  align-items: center;
}
</style>
