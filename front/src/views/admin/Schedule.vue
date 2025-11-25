<template>
  <div class="schedule-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>排课管理</span>
          <div>
            <el-button type="primary" @click="showScheduleDialog">安排课程</el-button>
            <el-button @click="checkConflicts">冲突检测</el-button>
          </div>
        </div>
      </template>

      <!-- 周课表视图 -->
      <div class="schedule-table">
        <table class="course-table">
          <thead>
            <tr>
              <th>时间</th>
              <th v-for="day in weekDays" :key="day">{{ day }}</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="period in timePeriods" :key="period.id">
              <td class="time-cell">{{ period.label }}</td>
              <td v-for="day in weekDays" :key="day" class="course-cell">
                <div 
                  v-for="course in getCoursesForSlot(day, period.id)" 
                  :key="course.id"
                  class="course-item"
                  @click="editSchedule(course)"
                >
                  <div class="course-name">{{ course.name }}</div>
                  <div class="course-info">{{ course.classroom }}</div>
                  <div class="course-info">{{ course.teacherName }}</div>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </el-card>

    <!-- 排课对话框 -->
    <el-dialog v-model="scheduleDialogVisible" title="安排课程" width="600px">
      <el-form :model="scheduleForm" label-width="100px">
        <el-form-item label="课程">
          <el-select v-model="scheduleForm.courseId" placeholder="请选择课程" style="width: 100%">
            <el-option
              v-for="course in availableCourses"
              :key="course.id"
              :label="course.name"
              :value="course.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="星期">
          <el-select v-model="scheduleForm.dayOfWeek" placeholder="请选择" style="width: 100%">
            <el-option v-for="(day, index) in weekDays" :key="index" :label="day" :value="index + 1" />
          </el-select>
        </el-form-item>
        <el-form-item label="时间段">
          <el-select v-model="scheduleForm.period" placeholder="请选择" style="width: 100%">
            <el-option
              v-for="period in timePeriods"
              :key="period.id"
              :label="period.label"
              :value="period.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="教室">
          <el-select v-model="scheduleForm.classroom" placeholder="请选择教室" style="width: 100%">
            <el-option v-for="room in classrooms" :key="room" :label="room" :value="room" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="scheduleDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSchedule">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getScheduleList, createSchedule, checkScheduleConflict } from '@/api/schedule'
import { getAllCourses } from '@/api/admin'

const scheduleDialogVisible = ref(false)
const schedules = ref([])
const availableCourses = ref([])

const weekDays = ['周一', '周二', '周三', '周四', '周五']
const timePeriods = [
  { id: 1, label: '08:00-09:40' },
  { id: 2, label: '10:00-11:40' },
  { id: 3, label: '14:00-15:40' },
  { id: 4, label: '16:00-17:40' },
  { id: 5, label: '19:00-20:40' }
]

const classrooms = ['A101', 'A102', 'A201', 'A202', 'B101', 'B102']

const scheduleForm = ref({
  courseId: null,
  dayOfWeek: 1,
  period: 1,
  classroom: ''
})

const getCoursesForSlot = (day, period) => {
  const dayIndex = weekDays.indexOf(day) + 1
  return schedules.value.filter(s => s.dayOfWeek === dayIndex && s.period === period)
}

const loadSchedules = async () => {
  try {
    const res = await getScheduleList()
    schedules.value = res.data.list
  } catch (error) {
    schedules.value = [
      {
        id: 1,
        courseId: 1,
        name: 'Java程序设计',
        teacherName: '张老师',
        classroom: 'A101',
        dayOfWeek: 1,
        period: 1
      }
    ]
  }
}

const loadCourses = async () => {
  try {
    const res = await getAllCourses()
    availableCourses.value = res.data.list
  } catch (error) {
    availableCourses.value = []
  }
}

const showScheduleDialog = () => {
  scheduleForm.value = {
    courseId: null,
    dayOfWeek: 1,
    period: 1,
    classroom: ''
  }
  scheduleDialogVisible.value = true
}

const editSchedule = (schedule) => {
  ElMessage.info('编辑排课')
}

const handleSchedule = async () => {
  try {
    await createSchedule(scheduleForm.value)
    ElMessage.success('排课成功')
    scheduleDialogVisible.value = false
    loadSchedules()
  } catch (error) {
    console.error(error)
  }
}

const checkConflicts = async () => {
  try {
    const res = await checkScheduleConflict()
    if (res.data.conflicts.length === 0) {
      ElMessage.success('未发现冲突')
    } else {
      ElMessage.warning(`发现 ${res.data.conflicts.length} 个冲突`)
    }
  } catch (error) {
    console.error(error)
  }
}

onMounted(() => {
  loadSchedules()
  loadCourses()
})
</script>

<style scoped>
.schedule-page {
  padding: 24px;
  background-color: var(--bg-primary);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.schedule-table {
  margin-top: 24px;
  overflow-x: auto;
}

.course-table {
  width: 100%;
  border-collapse: collapse;
}

.course-table th,
.course-table td {
  border: 1px solid var(--border);
  padding: 12px;
  text-align: center;
}

.course-table th {
  background: var(--bg-secondary);
  font-weight: 600;
  color: var(--text-primary);
}

.time-cell {
  background: var(--bg-highlight);
  font-weight: 500;
  color: var(--text-primary);
}

.course-cell {
  vertical-align: top;
  min-height: 80px;
  background: var(--bg-float);
}

.course-item {
  background: rgba(122, 162, 247, 0.1);
  border: 1px solid var(--primary);
  border-radius: 6px;
  padding: 10px;
  margin: 6px;
  cursor: pointer;
  transition: all 0.25s ease;
}

.course-item:hover {
  background: var(--primary);
  color: var(--bg-primary);
  transform: scale(1.02);
}

.course-name {
  font-weight: 600;
  margin-bottom: 5px;
  color: var(--text-primary);
}

.course-info {
  font-size: 12px;
  color: var(--text-primary);
}

.course-item:hover .course-name,
.course-item:hover .course-info {
  color: var(--bg-primary);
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
