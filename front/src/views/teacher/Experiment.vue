<template>
  <div class="experiment-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>实验管理</span>
          <el-button type="primary" @click="showCreateDialog">创建实验</el-button>
        </div>
      </template>

      <el-table :data="experimentList" style="width: 100%">
        <el-table-column prop="title" label="实验名称" width="200" />
        <el-table-column prop="courseName" label="课程" width="150" />
        <el-table-column prop="deadline" label="截止时间" width="180" />
        <el-table-column label="提交情况" width="120">
          <template #default="scope">
            <span>{{ scope.row.submittedCount || 0 }} / {{ scope.row.totalStudents || 0 }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="environmentType" label="环境类型" width="100">
          <template #default="scope">
            <el-tag :type="scope.row.environmentType === 'cloud' ? 'success' : 'info'">
              {{ scope.row.environmentType === 'cloud' ? '云端' : '本地' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" fixed="right" width="280">
          <template #default="scope">
            <el-button size="small" @click="viewReports(scope.row)">查看报告</el-button>
            <el-button size="small" type="primary" @click="editExperiment(scope.row)">编辑</el-button>
            <el-button size="small" type="danger" @click="deleteExperiment(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 创建/编辑实验对话框 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="800px">
      <el-form :model="experimentForm" label-width="120px">
        <el-form-item label="课程">
          <el-select v-model="experimentForm.courseId" placeholder="请选择课程" style="width: 100%">
            <el-option
              v-for="course in myCourses"
              :key="course.id"
              :label="course.name"
              :value="course.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="实验名称">
          <el-input v-model="experimentForm.title" placeholder="请输入实验名称" />
        </el-form-item>
        <el-form-item label="实验描述">
          <el-input
            v-model="experimentForm.description"
            type="textarea"
            :rows="3"
            placeholder="请输入实验描述"
          />
        </el-form-item>
        <el-form-item label="实验要求">
          <el-input
            v-model="experimentForm.requirements"
            type="textarea"
            :rows="4"
            placeholder="请输入详细要求"
          />
        </el-form-item>
        <el-form-item label="实验步骤">
          <el-input
            v-model="experimentForm.steps"
            type="textarea"
            :rows="5"
            placeholder="请输入实验步骤"
          />
        </el-form-item>
        <el-form-item label="截止时间">
          <el-date-picker
            v-model="experimentForm.deadline"
            type="datetime"
            placeholder="选择截止时间"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="环境类型">
          <el-radio-group v-model="experimentForm.environmentType">
            <el-radio label="cloud">云端环境</el-radio>
            <el-radio label="local">本地环境</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="环境配置" v-if="experimentForm.environmentType === 'cloud'">
          <el-row :gutter="10">
            <el-col :span="12">
              <el-input v-model="experimentForm.environmentConfig.image" placeholder="镜像名称" />
            </el-col>
            <el-col :span="12">
              <el-input v-model="experimentForm.environmentConfig.cpu" placeholder="CPU配置" />
            </el-col>
          </el-row>
          <el-row :gutter="10" style="margin-top: 10px">
            <el-col :span="12">
              <el-input v-model="experimentForm.environmentConfig.memory" placeholder="内存配置" />
            </el-col>
            <el-col :span="12">
              <el-input v-model="experimentForm.environmentConfig.storage" placeholder="存储配置" />
            </el-col>
          </el-row>
        </el-form-item>
        <el-form-item label="实验资源">
          <el-upload
            action="/api/upload"
            :file-list="experimentForm.resources"
          >
            <el-button size="small">上传资源</el-button>
          </el-upload>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>

    <!-- 实验报告列表对话框 -->
    <el-dialog v-model="reportsDialogVisible" title="实验报告列表" width="900px">
      <el-table :data="reports" style="width: 100%">
        <el-table-column prop="studentName" label="学生" width="100" />
        <el-table-column prop="studentNumber" label="学号" width="120" />
        <el-table-column prop="submitTime" label="提交时间" width="180" />
        <el-table-column label="报告文件" width="200">
          <template #default="scope">
            <el-tag v-for="file in scope.row.files" :key="file.url" style="margin: 2px">
              {{ file.name }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="150">
          <template #default="scope">
            <el-button size="small" @click="viewReportDetail(scope.row)">查看详情</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { 
  getExperimentList, 
  createExperiment, 
  updateExperiment, 
  deleteExperiment as deleteExperimentApi
} from '@/api/experiment'
import { getMyCourses } from '@/api/course'

const dialogVisible = ref(false)
const reportsDialogVisible = ref(false)
const isEdit = ref(false)

const experimentList = ref([])
const myCourses = ref([])
const reports = ref([])

const experimentForm = ref({
  courseId: null,
  title: '',
  description: '',
  requirements: '',
  steps: '',
  deadline: '',
  environmentType: 'cloud',
  environmentConfig: {
    image: 'java:17',
    cpu: '2核',
    memory: '4GB',
    storage: '20GB'
  },
  resources: []
})

const dialogTitle = computed(() => isEdit.value ? '编辑实验' : '创建实验')

const loadExperimentList = async () => {
  try {
    const res = await getExperimentList()
    experimentList.value = res.data.list
  } catch (error) {
    // 模拟数据
    experimentList.value = [
      {
        id: 1,
        title: 'Java面向对象编程实验',
        courseName: 'Java程序设计',
        deadline: '2025-11-30 23:59:00',
        totalStudents: 45,
        submittedCount: 25,
        environmentType: 'cloud'
      }
    ]
  }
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

const showCreateDialog = () => {
  isEdit.value = false
  experimentForm.value = {
    courseId: null,
    title: '',
    description: '',
    requirements: '',
    steps: '',
    deadline: '',
    environmentType: 'cloud',
    environmentConfig: {
      image: 'java:17',
      cpu: '2核',
      memory: '4GB',
      storage: '20GB'
    },
    resources: []
  }
  dialogVisible.value = true
}

const editExperiment = (experiment) => {
  isEdit.value = true
  experimentForm.value = { ...experiment }
  dialogVisible.value = true
}

const deleteExperiment = (experiment) => {
  ElMessageBox.confirm(`确定要删除实验《${experiment.title}》吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    try {
      await deleteExperimentApi(experiment.id)
      ElMessage.success('删除成功')
      loadExperimentList()
    } catch (error) {
      console.error(error)
    }
  })
}

const handleSubmit = async () => {
  try {
    if (isEdit.value) {
      await updateExperiment(experimentForm.value.id, experimentForm.value)
      ElMessage.success('更新成功')
    } else {
      await createExperiment(experimentForm.value)
      ElMessage.success('创建成功')
    }
    dialogVisible.value = false
    loadExperimentList()
  } catch (error) {
    console.error(error)
  }
}

const viewReports = (experiment) => {
  // 模拟数据
  reports.value = [
    {
      id: 1,
      studentName: '张三',
      studentNumber: '2021001',
      submitTime: '2025-11-25 20:00:00',
      files: [
        { name: '实验报告.docx', url: 'http://example.com/report1.docx' }
      ]
    }
  ]
  reportsDialogVisible.value = true
}

const viewReportDetail = (report) => {
  ElMessage.info('查看报告详情')
}

onMounted(() => {
  loadExperimentList()
  loadMyCourses()
})
</script>

<style scoped>
.experiment-page {
  padding: 24px;
  background-color: var(--bg-primary);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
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

:deep(.el-input__wrapper), :deep(.el-textarea__inner) {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
}

:deep(.el-radio-group) {
  color: var(--text-primary);
}
</style>
