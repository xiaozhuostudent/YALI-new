<template>
  <div class="homework-page">
    <el-card>
      <template #header>
        <span>课程作业</span>
      </template>

      <el-tabs v-model="activeTab">
        <el-tab-pane label="待提交" name="pending">
          <el-table :data="pendingHomework" style="width: 100%">
            <el-table-column prop="title" label="作业标题" width="200" />
            <el-table-column prop="courseName" label="课程" width="150" />
            <el-table-column prop="deadline" label="截止时间" width="180" />
            <el-table-column prop="score" label="分值" width="80" />
            <el-table-column label="操作" width="150">
              <template #default="scope">
                <el-button size="small" type="primary" @click="submitHomework(scope.row)">
                  提交作业
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>

        <el-tab-pane label="已提交" name="submitted">
          <el-table :data="submittedHomework" style="width: 100%">
            <el-table-column prop="title" label="作业标题" width="200" />
            <el-table-column prop="courseName" label="课程" width="150" />
            <el-table-column prop="submitTime" label="提交时间" width="180" />
            <el-table-column prop="grade" label="成绩" width="100">
              <template #default="scope">
                <el-tag v-if="scope.row.grade" type="success">{{ scope.row.grade }}</el-tag>
                <el-tag v-else type="info">未批改</el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="150">
              <template #default="scope">
                <el-button size="small" @click="viewHomework(scope.row)">查看详情</el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 提交作业对话框 -->
    <el-dialog v-model="submitDialogVisible" title="提交作业" width="600px">
      <el-form :model="submitForm" label-width="100px">
        <el-form-item label="作业标题">
          <el-input v-model="currentHomework.title" disabled />
        </el-form-item>
        <el-form-item label="作业内容">
          <el-input
            v-model="submitForm.content"
            type="textarea"
            :rows="6"
            placeholder="请输入作业内容"
          />
        </el-form-item>
        <el-form-item label="附件">
          <el-upload
            action="/api/upload"
            :file-list="submitForm.files"
            :on-success="handleUploadSuccess"
          >
            <el-button size="small">点击上传</el-button>
          </el-upload>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="submitDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">提交</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getStudentSubmissions, submitHomework as submitHomeworkApi } from '@/api/homework'
import { getMyCourses } from '@/api/course'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()

const activeTab = ref('pending')
const submitDialogVisible = ref(false)
const currentHomework = ref({})
const submitForm = ref({
  content: '',
  files: []
})

const pendingHomework = ref([])
const submittedHomework = ref([])

const loadHomework = async () => {
  try {
    const studentId = userStore.userInfo.id || 1
    
    // 加载已提交的作业
    const res = await getStudentSubmissions(studentId)
    if (res.code === 200) {
      submittedHomework.value = res.data || []
    }
    
    // TODO: 加载待提交的作业需要从课程列表获取
    pendingHomework.value = []
  } catch (error) {
    console.error('加载作业失败:', error)
  }
}

const submitHomework = (homework) => {
  currentHomework.value = homework
  submitDialogVisible.value = true
}

const handleUploadSuccess = (response, file, fileList) => {
  submitForm.value.files = fileList
}

const handleSubmit = async () => {
  try {
    const studentId = userStore.userInfo.id || 1
    const data = {
      homeworkId: currentHomework.value.id,
      content: submitForm.value.content,
      attachmentUrl: submitForm.value.files.map(f => f.url).join(',')
    }
    
    const res = await submitHomeworkApi(data, studentId)
    if (res.code === 200) {
      ElMessage.success('作业提交成功')
      submitDialogVisible.value = false
      loadHomework()
    } else {
      ElMessage.error(res.message || '提交失败')
    }
  } catch (error) {
    console.error(error)
    ElMessage.error('提交失败')
  }
}

const viewHomework = (homework) => {
  ElMessage.info(`查看作业：${homework.title}`)
}

onMounted(() => {
  loadHomework()
})
</script>

<style scoped>
.homework-page {
  padding: 0;
}

.homework-page ::v-deep .el-card {
  background: var(--bg-float);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
}

.homework-page ::v-deep .el-card__header {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  color: var(--text-primary);
}

.homework-page ::v-deep .el-tabs__header {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  margin: 0;
  padding: 0 20px;
}

.homework-page ::v-deep .el-tabs__nav {
  border: none;
}

.homework-page ::v-deep .el-tabs__item {
  color: var(--text-primary);
}

.homework-page ::v-deep .el-tabs__item.is-active {
  color: var(--accent-cyan);
}

.homework-page ::v-deep .el-tabs__active-bar {
  background: var(--accent-cyan);
}

.homework-page ::v-deep .el-table {
  background: transparent;
  color: var(--text-primary);
}

.homework-page ::v-deep .el-table th {
  background: var(--bg-secondary);
  color: var(--text-primary);
  border-color: var(--border);
}

.homework-page ::v-deep .el-table td {
  border-color: var(--border);
}

.homework-page ::v-deep .el-table tr:hover > td {
  background: var(--bg-highlight) !important;
}

.homework-page ::v-deep .el-dialog {
  background: var(--bg-float);
  border: 1px solid var(--border);
}

.homework-page ::v-deep .el-dialog__title {
  color: var(--text-primary);
}

.homework-page ::v-deep .el-form-item__label {
  color: var(--text-primary);
}

.homework-page ::v-deep .el-input__wrapper,
.homework-page ::v-deep .el-textarea__inner {
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  color: var(--text-primary);
  box-shadow: none;
}
</style>
