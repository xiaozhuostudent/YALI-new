<template>
  <div class="courses-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>课程管理</span>
          <el-button type="primary" @click="showCreateDialog">创建课程</el-button>
        </div>
      </template>

      <el-table :data="courses" style="width: 100%">
        <el-table-column prop="name" label="课程名称" width="200" />
        <el-table-column prop="code" label="课程代码" width="120" />
        <el-table-column prop="credit" label="学分" width="80" />
        <el-table-column prop="capacity" label="容量" width="100">
          <template #default="scope">
            {{ scope.row.enrolled }} / {{ scope.row.capacity }}
          </template>
        </el-table-column>
        <el-table-column prop="semester" label="学期" width="120" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="scope">
            <el-tag :type="scope.row.status === '进行中' ? 'success' : 'info'">
              {{ scope.row.status }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" fixed="right" width="250">
          <template #default="scope">
            <el-button size="small" @click="viewCourse(scope.row)">查看</el-button>
            <el-button size="small" type="primary" @click="editCourse(scope.row)">编辑</el-button>
            <el-button size="small" type="danger" @click="deleteCourse(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 创建/编辑课程对话框 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="600px">
      <el-form :model="courseForm" label-width="100px">
        <el-form-item label="课程名称">
          <el-input v-model="courseForm.name" placeholder="请输入课程名称" />
        </el-form-item>
        <el-form-item label="课程代码">
          <el-input v-model="courseForm.code" placeholder="请输入课程代码" />
        </el-form-item>
        <el-form-item label="学分">
          <el-input-number v-model="courseForm.credit" :min="1" :max="10" />
        </el-form-item>
        <el-form-item label="容量">
          <el-input-number v-model="courseForm.capacity" :min="1" :max="200" />
        </el-form-item>
        <el-form-item label="学期">
          <el-input v-model="courseForm.semester" placeholder="如：2025年春季学期" />
        </el-form-item>
        <el-form-item label="课程简介">
          <el-input
            v-model="courseForm.description"
            type="textarea"
            :rows="4"
            placeholder="请输入课程简介"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getTeacherCourses, getAllCourses } from '@/api/course'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()

const dialogVisible = ref(false)
const isEdit = ref(false)
const courses = ref([])
const courseForm = ref({
  name: '',
  code: '',
  credit: 3,
  capacity: 50,
  semester: '',
  description: ''
})

const dialogTitle = computed(() => isEdit.value ? '编辑课程' : '创建课程')

const loadCourses = async () => {
  try {
    const teacherId = userStore.userInfo.id || 1
    const res = await getTeacherCourses(teacherId)
    if (res.code === 200) {
      courses.value = res.data || []
    } else {
      ElMessage.error(res.message || '加载课程失败')
    }
  } catch (error) {
    console.error('加载课程失败:', error)
    ElMessage.error('加载课程失败')
  }
}

const showCreateDialog = () => {
  isEdit.value = false
  courseForm.value = {
    name: '',
    code: '',
    credit: 3,
    capacity: 50,
    semester: '',
    description: ''
  }
  dialogVisible.value = true
}

const viewCourse = (course) => {
  ElMessage.info(`查看课程：${course.name}`)
}

const editCourse = (course) => {
  isEdit.value = true
  courseForm.value = { ...course }
  dialogVisible.value = true
}

const deleteCourse = (course) => {
  ElMessageBox.confirm(`确定要删除课程《${course.name}》吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    ElMessage.info('删除功能需要后端实现')
    // TODO: 实现删除接口
  })
}

const handleSubmit = async () => {
  ElMessage.info('创建/编辑功能需要后端实现')
  dialogVisible.value = false
  // TODO: 实现创建/编辑接口
}

onMounted(() => {
  loadCourses()
})
</script>

<style scoped>
.courses-page {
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

:deep(.el-input__wrapper) {
  background-color: var(--bg-secondary);
}

:deep(.el-textarea__inner) {
  background-color: var(--bg-secondary);
  color: var(--text-primary);
}
</style>
