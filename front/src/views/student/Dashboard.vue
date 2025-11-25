<template>
  <div class="dashboard">
    <el-row :gutter="20">
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#409eff"><Reading /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.courseCount }}</div>
              <div class="stat-label">选修课程</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#67c23a"><Document /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.homeworkCount }}</div>
              <div class="stat-label">待提交作业</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#e6a23c"><DataAnalysis /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.experimentCount }}</div>
              <div class="stat-label">实验任务</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" color="#f56c6c"><TrophyBase /></el-icon>
            <div class="stat-info">
              <div class="stat-value">{{ stats.avgScore }}</div>
              <div class="stat-label">平均成绩</div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" style="margin-top: 20px">
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>最近课程</span>
          </template>
          <el-table :data="recentCourses" style="width: 100%">
            <el-table-column prop="name" label="课程名称" />
            <el-table-column prop="teacher" label="教师" />
            <el-table-column prop="time" label="上课时间" />
          </el-table>
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>待办事项</span>
          </template>
          <el-timeline>
            <el-timeline-item v-for="item in todoList" :key="item.id" :timestamp="item.deadline">
              {{ item.title }}
            </el-timeline-item>
          </el-timeline>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

const stats = ref({
  courseCount: 0,
  homeworkCount: 0,
  experimentCount: 0,
  avgScore: 0
})

const recentCourses = ref([])
const todoList = ref([])

onMounted(() => {
  // 模拟数据
  stats.value = {
    courseCount: 6,
    homeworkCount: 3,
    experimentCount: 2,
    avgScore: 88
  }
  
  recentCourses.value = [
    { name: 'Java程序设计', teacher: '张老师', time: '周一 8:00-10:00' },
    { name: '数据库原理', teacher: '李老师', time: '周二 14:00-16:00' },
    { name: '计算机网络', teacher: '王老师', time: '周三 10:00-12:00' }
  ]
  
  todoList.value = [
    { id: 1, title: 'Java第三章作业', deadline: '2025-11-25' },
    { id: 2, title: '数据库实验报告', deadline: '2025-11-28' },
    { id: 3, title: '网络协议分析', deadline: '2025-12-01' }
  ]
})
</script>

<style scoped>
.dashboard {
  padding: 0;
}

.stat-card {
  cursor: pointer;
  transition: all 0.25s ease;
  background: var(--bg-float);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
  border-radius: var(--radius-md);
}

.stat-card:hover {
  transform: translateY(-4px);
  border-color: var(--primary);
  box-shadow: var(--shadow-md);
}

.stat-content { display: flex; align-items: center; gap: 16px; }
.stat-icon { font-size: 40px; }
.stat-info { flex: 1; }
.stat-value { font-size: 32px; font-weight: 700; color: var(--text-primary); }
.stat-label { font-size: 13px; color: var(--text-primary); margin-top: 4px; }

/* Tokyo Night 卡片样式 */
.dashboard ::v-deep .el-card {
  background: var(--bg-float);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
}

.dashboard ::v-deep .el-card__header {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  color: var(--text-primary);
  font-weight: 600;
}

.dashboard ::v-deep .el-table {
  background: transparent;
  color: var(--text-primary);
}

.dashboard ::v-deep .el-table th {
  background: var(--bg-secondary);
  color: var(--text-primary);
  border-color: var(--border);
}

.dashboard ::v-deep .el-table td {
  border-color: var(--border);
}

.dashboard ::v-deep .el-table tr {
  background: transparent;
}

.dashboard ::v-deep .el-table tr:hover > td {
  background: var(--bg-highlight) !important;
}

</style>
