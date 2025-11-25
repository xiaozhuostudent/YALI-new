<template>
  <div class="admin-courses-page">
    <el-card>
      <template #header>
        <span>课程管理</span>
      </template>

      <el-tabs v-model="activeTab">
        <el-tab-pane label="全部课程" name="all">
          <el-table :data="courses" style="width: 100%">
            <el-table-column prop="name" label="课程名称" width="200" />
            <el-table-column prop="teacherName" label="授课教师" width="120" />
            <el-table-column prop="semester" label="学期" width="150" />
            <el-table-column prop="capacity" label="容量" width="100" />
            <el-table-column prop="enrolled" label="已选人数" width="100" />
            <el-table-column prop="status" label="状态" width="100">
              <template #default="scope">
                <el-tag :type="getStatusType(scope.row.status)">
                  {{ getStatusLabel(scope.row.status) }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" fixed="right" width="200">
              <template #default="scope">
                <el-button size="small" @click="viewCourse(scope.row)">详情</el-button>
                <el-button 
                  v-if="scope.row.status === 'pending'"
                  size="small" 
                  type="success" 
                  @click="approveCourse(scope.row)"
                >
                  审核
                </el-button>
                <el-button size="small" type="primary" @click="adjustCapacity(scope.row)">
                  调整容量
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>

        <el-tab-pane label="待审核" name="pending">
          <el-table :data="pendingCourses" style="width: 100%">
            <el-table-column prop="name" label="课程名称" width="200" />
            <el-table-column prop="teacherName" label="申请教师" width="120" />
            <el-table-column prop="createTime" label="申请时间" width="180" />
            <el-table-column label="操作" width="150">
              <template #default="scope">
                <el-button size="small" type="success" @click="handleApprove(scope.row, 'approved')">
                  通过
                </el-button>
                <el-button size="small" type="danger" @click="handleApprove(scope.row, 'rejected')">
                  拒绝
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 调整容量对话框 -->
    <el-dialog v-model="capacityDialogVisible" title="调整课程容量" width="500px">
      <el-form label-width="100px">
        <el-form-item label="当前容量">
          <el-input-number v-model="currentCourse.capacity" :min="currentCourse.enrolled" disabled />
        </el-form-item>
        <el-form-item label="新容量">
          <el-input-number v-model="newCapacity" :min="currentCourse.enrolled" :max="500" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="capacityDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleCapacityChange">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getAllCourses, approveCourse as approveCourseApi, updateCourseCapacity } from '@/api/admin'

const activeTab = ref('all')
const capacityDialogVisible = ref(false)
const courses = ref([])
const currentCourse = ref({})
const newCapacity = ref(0)

const pendingCourses = computed(() => courses.value.filter(c => c.status === 'pending'))

const getStatusType = (status) => {
  const types = { approved: 'success', pending: 'warning', rejected: 'danger' }
  return types[status] || ''
}

const getStatusLabel = (status) => {
  const labels = { approved: '已通过', pending: '待审核', rejected: '已拒绝' }
  return labels[status] || status
}

const loadCourses = async () => {
  try {
    // 使用Course API的all endpoint而不是admin endpoint
    const { getAllCourses: getCourses } = await import('@/api/course')
    const res = await getCourses()
    if (res.code === 200) {
      courses.value = res.data || []
    }
  } catch (error) {
    console.error('加载课程失败:', error)
    ElMessage.error('加载课程失败')
  }
}

const viewCourse = (course) => {
  ElMessage.info('查看课程详情')
}

const approveCourse = (course) => {
  currentCourse.value = course
}

const handleApprove = async (course, status) => {
  ElMessage.info('课程审核功能需要后端实现')
  // TODO: 后端需要实现课程审核接口
}

const adjustCapacity = (course) => {
  currentCourse.value = course
  newCapacity.value = course.capacity
  capacityDialogVisible.value = true
}

const handleCapacityChange = async () => {
  ElMessage.info('容量调整功能需要后端实现')
  capacityDialogVisible.value = false
  // TODO: 后端需要实现容量调整接口
}

onMounted(() => {
  loadCourses()
})
</script>

<style scoped>
.admin-courses-page {
  padding: 24px;
  background-color: var(--bg-primary);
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

:deep(.el-tabs__header) {
  background-color: var(--bg-float);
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
</style>
