<template>
  <div class="courses-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>我的课程</span>
          <el-button type="primary" @click="dialogVisible = true">选课</el-button>
        </div>
      </template>

      <el-table :data="myCourses" style="width: 100%">
        <el-table-column prop="name" label="课程名称" width="200" />
        <el-table-column prop="code" label="课程代码" width="120" />
        <el-table-column prop="teacher" label="授课教师" width="120" />
        <el-table-column prop="credit" label="学分" width="80" />
        <el-table-column prop="time" label="上课时间" width="180" />
        <el-table-column prop="location" label="教室" width="120" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="scope">
            <el-tag :type="scope.row.status === '进行中' ? 'success' : 'info'">
              {{ scope.row.status }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" fixed="right" width="180">
          <template #default="scope">
            <el-button size="small" @click="viewCourse(scope.row)">查看</el-button>
            <el-button size="small" type="danger" @click="dropCourse(scope.row)">退课</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 选课对话框 -->
    <el-dialog v-model="dialogVisible" title="选择课程" width="800px">
      <el-input
        v-model="searchKeyword"
        placeholder="搜索课程名称或教师"
        prefix-icon="Search"
        style="margin-bottom: 20px"
      />
      <el-table :data="filteredAvailableCourses" style="width: 100%" max-height="400">
        <el-table-column prop="name" label="课程名称" />
        <el-table-column prop="teacher" label="教师" />
        <el-table-column prop="credit" label="学分" width="80" />
        <el-table-column prop="capacity" label="容量" width="100">
          <template #default="scope">
            {{ scope.row.enrolled }} / {{ scope.row.capacity }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100">
          <template #default="scope">
            <el-button
              size="small"
              type="primary"
              @click="handleSelectCourse(scope.row)"
              :disabled="scope.row.enrolled >= scope.row.capacity"
            >
              选课
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getMyCourses, getAllCourses, enrollCourse, withdrawCourse } from '@/api/course'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()

const dialogVisible = ref(false)
const searchKeyword = ref('')
const myCourses = ref([])
const availableCourses = ref([])

const filteredAvailableCourses = computed(() => {
  if (!searchKeyword.value) return availableCourses.value
  return availableCourses.value.filter(course => 
    course.name.includes(searchKeyword.value) || course.teacher.includes(searchKeyword.value)
  )
})

const loadMyCourses = async () => {
  try {
    const studentId = userStore.userInfo.id || 1 // 从store获取用户ID
    const res = await getMyCourses(studentId)
    if (res.code === 200) {
      myCourses.value = res.data || []
    } else {
      ElMessage.error(res.message || '加载课程失败')
    }
  } catch (error) {
    console.error('加载课程失败:', error)
    ElMessage.error('加载课程失败')
  }
}

const loadAvailableCourses = async () => {
  try {
    const res = await getAllCourses()
    if (res.code === 200) {
      availableCourses.value = res.data || []
    }
  } catch (error) {
    console.error('加载可选课程失败:', error)
  }
}

const viewCourse = (course) => {
  ElMessage.info(`查看课程：${course.name}`)
}

const handleSelectCourse = async (course) => {
  try {
    const studentId = userStore.userInfo.id || 1
    const res = await enrollCourse(course.id, studentId)
    if (res.code === 200) {
      ElMessage.success('选课成功')
      dialogVisible.value = false
      loadMyCourses()
    } else {
      ElMessage.error(res.message || '选课失败')
    }
  } catch (error) {
    console.error(error)
    ElMessage.error('选课失败')
  }
}

const dropCourse = (course) => {
  ElMessageBox.confirm(`确定要退出课程《${course.name}》吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    try {
      const studentId = userStore.userInfo.id || 1
      const res = await withdrawCourse(course.id, studentId)
      if (res.code === 200) {
        ElMessage.success('退课成功')
        loadMyCourses()
      } else {
        ElMessage.error(res.message || '退课失败')
      }
    } catch (error) {
      console.error(error)
      ElMessage.error('退课失败')
    }
  })
}

onMounted(() => {
  loadMyCourses()
  loadAvailableCourses()
})
</script>

<style scoped>
.courses-page {
  padding: 0;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.courses-page ::v-deep .el-card {
  background: var(--bg-float);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
}

.courses-page ::v-deep .el-card__header {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  color: var(--text-primary);
}

.courses-page ::v-deep .el-table {
  background: transparent;
  color: var(--text-primary);
}

.courses-page ::v-deep .el-table th {
  background: var(--bg-secondary);
  color: var(--text-primary);
  border-color: var(--border);
}

.courses-page ::v-deep .el-table td {
  border-color: var(--border);
}

.courses-page ::v-deep .el-table tr:hover > td {
  background: var(--bg-highlight) !important;
}

.courses-page ::v-deep .el-dialog {
  background: var(--bg-float);
  border: 1px solid var(--border);
}

.courses-page ::v-deep .el-dialog__header {
  border-bottom: 1px solid var(--border);
}

.courses-page ::v-deep .el-dialog__title {
  color: var(--text-primary);
}

.courses-page ::v-deep .el-input__wrapper {
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  box-shadow: none;
}

.courses-page ::v-deep .el-input__inner {
  color: var(--text-primary);
}
</style>
