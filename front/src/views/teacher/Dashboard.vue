<template>
  <div class="dashboard">
    <el-row :gutter="20">
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#409eff"><Reading /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.courseCount }}</div>
              <div class="stat-label">教授课程</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#67c23a"><UserFilled /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.studentCount }}</div>
              <div class="stat-label">学生总数</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#e6a23c"><Document /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.homeworkCount }}</div>
              <div class="stat-label">待批改作业</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#f56c6c"><DataAnalysis /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.experimentCount }}</div>
              <div class="stat-label">实验任务</div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" style="margin-top: 20px">
      <el-col :span="24">
        <el-card>
          <template #header>
            <span>本周课程安排</span>
          </template>
          <el-table :data="weeklySchedule" style="width: 100%">
            <el-table-column prop="courseName" label="课程名称" />
            <el-table-column prop="time" label="时间" />
            <el-table-column prop="location" label="地点" />
            <el-table-column prop="students" label="学生人数" />
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

const stats = ref({
  courseCount: 0,
  studentCount: 0,
  homeworkCount: 0,
  experimentCount: 0
})

const weeklySchedule = ref([])

onMounted(() => {
  stats.value = {
    courseCount: 4,
    studentCount: 180,
    homeworkCount: 15,
    experimentCount: 8
  }
  
  weeklySchedule.value = [
    { courseName: 'Java程序设计', time: '周一 8:00-10:00', location: 'A101', students: 45 },
    { courseName: '数据库原理', time: '周二 14:00-16:00', location: 'B201', students: 50 },
    { courseName: 'Web开发技术', time: '周三 10:00-12:00', location: 'C301', students: 40 }
  ]
})
</script>

<style scoped>
.dashboard {
  padding: 24px;
  background-color: var(--bg-primary);
}

.stat-card {
  cursor: pointer;
  transition: all 0.3s ease;
  background-color: var(--bg-float);
  border: 1px solid var(--border);
}

.stat-card:hover {
  transform: translateY(-4px);
  box-shadow: var(--shadow-md);
  border-color: var(--primary);
}

.stat-content {
  display: flex;
  align-items: center;
  gap: 18px;
  padding: 10px;
}

.stat-icon {
  font-size: 48px;
}

.stat-info {
  flex: 1;
}

.stat-value {
  font-size: 34px;
  font-weight: 700;
  color: var(--text-primary);
  letter-spacing: -0.02em;
}

.stat-label {
  font-size: 14px;
  color: var(--text-primary);
  margin-top: 6px;
  font-weight: 500;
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
</style>
