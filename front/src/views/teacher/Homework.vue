<template>
  <div class="homework-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>作业管理</span>
          <el-button type="primary" @click="showCreateDialog">布置作业</el-button>
        </div>
      </template>

      <el-tabs v-model="activeTab" @tab-change="handleTabChange">
        <el-tab-pane label="全部作业" name="all">
          <el-table :data="homeworkList" style="width: 100%">
            <el-table-column prop="title" label="作业标题" width="200" />
            <el-table-column prop="courseName" label="课程" width="150" />
            <el-table-column prop="deadline" label="截止时间" width="180" />
            <el-table-column prop="score" label="分值" width="80" />
            <el-table-column label="提交情况" width="120">
              <template #default="scope">
                <span>{{ scope.row.submittedCount || 0 }} / {{ scope.row.totalStudents || 0 }}</span>
              </template>
            </el-table-column>
            <el-table-column label="待批改" width="100">
              <template #default="scope">
                <el-tag type="warning" v-if="scope.row.unGradedCount > 0">
                  {{ scope.row.unGradedCount }}
                </el-tag>
                <span v-else>-</span>
              </template>
            </el-table-column>
            <el-table-column label="操作" fixed="right" width="280">
              <template #default="scope">
                <el-button size="small" @click="viewSubmissions(scope.row)">查看提交</el-button>
                <el-button size="small" type="primary" @click="editHomework(scope.row)">编辑</el-button>
                <el-button size="small" type="danger" @click="deleteHomework(scope.row)">删除</el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>

        <el-tab-pane label="待批改" name="grading">
          <el-table :data="gradingList" style="width: 100%">
            <el-table-column prop="homeworkTitle" label="作业" width="180" />
            <el-table-column prop="studentName" label="学生" width="100" />
            <el-table-column prop="studentNumber" label="学号" width="120" />
            <el-table-column prop="submitTime" label="提交时间" width="180" />
            <el-table-column label="操作" width="150">
              <template #default="scope">
                <el-button size="small" type="primary" @click="gradeSubmission(scope.row)">
                  批改
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 创建/编辑作业对话框 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="700px">
      <el-form :model="homeworkForm" label-width="100px">
        <el-form-item label="课程">
          <el-select v-model="homeworkForm.courseId" placeholder="请选择课程" style="width: 100%">
            <el-option
              v-for="course in myCourses"
              :key="course.id"
              :label="course.name"
              :value="course.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="作业标题">
          <el-input v-model="homeworkForm.title" placeholder="请输入作业标题" />
        </el-form-item>
        <el-form-item label="作业描述">
          <el-input
            v-model="homeworkForm.description"
            type="textarea"
            :rows="4"
            placeholder="请输入作业描述"
          />
        </el-form-item>
        <el-form-item label="作业要求">
          <el-input
            v-model="homeworkForm.requirements"
            type="textarea"
            :rows="4"
            placeholder="请输入详细要求"
          />
        </el-form-item>
        <el-form-item label="分值">
          <el-input-number v-model="homeworkForm.score" :min="0" :max="200" />
        </el-form-item>
        <el-form-item label="截止时间">
          <el-date-picker
            v-model="homeworkForm.deadline"
            type="datetime"
            placeholder="选择截止时间"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="附件">
          <el-upload
            action="/api/upload"
            :file-list="homeworkForm.attachments"
          >
            <el-button size="small">上传附件</el-button>
          </el-upload>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>

    <!-- 作业提交列表对话框 -->
    <el-dialog v-model="submissionsDialogVisible" title="作业提交列表" width="900px">
      <el-table :data="submissions" style="width: 100%">
        <el-table-column prop="studentName" label="学生" width="100" />
        <el-table-column prop="studentNumber" label="学号" width="120" />
        <el-table-column prop="submitTime" label="提交时间" width="180" />
        <el-table-column label="成绩" width="100">
          <template #default="scope">
            <el-tag v-if="scope.row.grade !== null" type="success">{{ scope.row.grade }}</el-tag>
            <el-tag v-else type="info">未批改</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150">
          <template #default="scope">
            <el-button size="small" @click="viewSubmissionDetail(scope.row)">查看</el-button>
            <el-button size="small" type="primary" @click="gradeSubmission(scope.row)">
              批改
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-dialog>

    <!-- 批改作业对话框 -->
    <el-dialog v-model="gradeDialogVisible" title="批改作业" width="800px">
      <div class="submission-detail">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="学生">{{ currentSubmission.studentName }}</el-descriptions-item>
          <el-descriptions-item label="学号">{{ currentSubmission.studentNumber }}</el-descriptions-item>
          <el-descriptions-item label="提交时间">{{ currentSubmission.submitTime }}</el-descriptions-item>
          <el-descriptions-item label="作业分值">{{ currentSubmission.score }}</el-descriptions-item>
        </el-descriptions>
        
        <el-divider>作业内容</el-divider>
        <div class="submission-content">
          {{ currentSubmission.content }}
        </div>

        <el-divider>附件</el-divider>
        <div class="submission-files">
          <el-tag v-for="file in currentSubmission.files" :key="file.url">
            {{ file.name }}
          </el-tag>
        </div>

        <el-divider>批改</el-divider>
        <el-form :model="gradeForm" label-width="100px">
          <el-form-item label="成绩">
            <el-input-number v-model="gradeForm.grade" :min="0" :max="currentSubmission.score || 100" />
          </el-form-item>
          <el-form-item label="评语">
            <el-input
              v-model="gradeForm.feedback"
              type="textarea"
              :rows="4"
              placeholder="请输入评语"
            />
          </el-form-item>
        </el-form>
      </div>
      <template #footer>
        <el-button @click="gradeDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleGrade">提交批改</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { 
  getHomeworkList, 
  createHomework, 
  updateHomework, 
  deleteHomework as deleteHomeworkApi,
  getSubmissionList,
  gradeHomework as gradeHomeworkApi
} from '@/api/homework'
import { getMyCourses } from '@/api/course'

const activeTab = ref('all')
const dialogVisible = ref(false)
const submissionsDialogVisible = ref(false)
const gradeDialogVisible = ref(false)
const isEdit = ref(false)

const homeworkList = ref([])
const gradingList = ref([])
const myCourses = ref([])
const submissions = ref([])
const currentSubmission = ref({})

const homeworkForm = ref({
  courseId: null,
  title: '',
  description: '',
  requirements: '',
  score: 100,
  deadline: '',
  attachments: []
})

const gradeForm = ref({
  grade: 0,
  feedback: ''
})

const dialogTitle = computed(() => isEdit.value ? '编辑作业' : '布置作业')

const loadHomeworkList = async () => {
  try {
    const res = await getHomeworkList()
    homeworkList.value = res.data.list
  } catch (error) {
    // 模拟数据
    homeworkList.value = [
      {
        id: 1,
        title: 'Java第三章作业',
        courseName: 'Java程序设计',
        deadline: '2025-11-25 23:59:00',
        score: 100,
        totalStudents: 45,
        submittedCount: 30,
        unGradedCount: 10
      }
    ]
  }
}

const loadGradingList = () => {
  // 模拟待批改列表
  gradingList.value = [
    {
      id: 1,
      homeworkTitle: 'Java第三章作业',
      studentName: '张三',
      studentNumber: '2021001',
      submitTime: '2025-11-20 18:30:00'
    }
  ]
}

const loadMyCourses = async () => {
  try {
    const res = await getMyCourses()
    myCourses.value = res.data
  } catch (error) {
    myCourses.value = [
      { id: 1, name: 'Java程序设计' },
      { id: 2, name: '数据库原理' }
    ]
  }
}

const handleTabChange = (tab) => {
  if (tab === 'grading') {
    loadGradingList()
  }
}

const showCreateDialog = () => {
  isEdit.value = false
  homeworkForm.value = {
    courseId: null,
    title: '',
    description: '',
    requirements: '',
    score: 100,
    deadline: '',
    attachments: []
  }
  dialogVisible.value = true
}

const editHomework = (homework) => {
  isEdit.value = true
  homeworkForm.value = { ...homework }
  dialogVisible.value = true
}

const deleteHomework = (homework) => {
  ElMessageBox.confirm(`确定要删除作业《${homework.title}》吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    try {
      await deleteHomeworkApi(homework.id)
      ElMessage.success('删除成功')
      loadHomeworkList()
    } catch (error) {
      console.error(error)
    }
  })
}

const handleSubmit = async () => {
  try {
    if (isEdit.value) {
      await updateHomework(homeworkForm.value.id, homeworkForm.value)
      ElMessage.success('更新成功')
    } else {
      await createHomework(homeworkForm.value)
      ElMessage.success('创建成功')
    }
    dialogVisible.value = false
    loadHomeworkList()
  } catch (error) {
    console.error(error)
  }
}

const viewSubmissions = async (homework) => {
  try {
    const res = await getSubmissionList(homework.id)
    submissions.value = res.data
    submissionsDialogVisible.value = true
  } catch (error) {
    // 模拟数据
    submissions.value = [
      {
        id: 1,
        studentName: '张三',
        studentNumber: '2021001',
        submitTime: '2025-11-20 18:30:00',
        grade: 95
      }
    ]
    submissionsDialogVisible.value = true
  }
}

const viewSubmissionDetail = (submission) => {
  ElMessage.info('查看提交详情')
}

const gradeSubmission = (submission) => {
  currentSubmission.value = {
    ...submission,
    content: '作业内容示例...',
    files: [],
    score: 100
  }
  gradeForm.value = {
    grade: 0,
    feedback: ''
  }
  gradeDialogVisible.value = true
}

const handleGrade = async () => {
  try {
    await gradeHomeworkApi(currentSubmission.value.id, gradeForm.value)
    ElMessage.success('批改成功')
    gradeDialogVisible.value = false
    loadHomeworkList()
    loadGradingList()
  } catch (error) {
    console.error(error)
  }
}

onMounted(() => {
  loadHomeworkList()
  loadMyCourses()
})
</script>

<style scoped>
.homework-page {
  padding: 24px;
  background-color: var(--bg-primary);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.submission-detail {
  padding: 24px;
}

.submission-content {
  padding: 16px;
  background: var(--bg-secondary);
  border-radius: 8px;
  margin: 12px 0;
  min-height: 100px;
  border: 1px solid var(--border);
  color: var(--text-primary);
}

.submission-files {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
}

:deep(.el-card) {
  background-color: var(--bg-float);
  border-color: var(--border);
}

:deep(.el-card__header) {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
  font-weight: 600;
}

:deep(.el-table) {
  background-color: var(--bg-float);
  color: var(--text-primary);
}

:deep(.el-table th.el-table__cell) {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
}

:deep(.el-table td.el-table__cell) {
  border-color: var(--border);
}

:deep(.el-dialog) {
  background-color: var(--bg-float);
}

:deep(.el-dialog__header) {
  background-color: var(--bg-secondary);
}

:deep(.el-tabs__header) {
  background-color: var(--bg-float);
}

:deep(.el-input__wrapper), :deep(.el-textarea__inner) {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
}

:deep(.el-descriptions) {
  background-color: var(--bg-float);
}

:deep(.el-descriptions__label) {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
}

:deep(.el-descriptions__content) {
  background-color: var(--bg-float);
  color: var(--text-primary);
}
</style>
