<template>
  <div class="admin-dashboard">
    <!-- 统计卡片 -->
    <el-row :gutter="20" class="stats-row">
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-icon" style="background: #409eff;">
              <el-icon :size="40"><User /></el-icon>
            </div>
            <div class="stat-info">
              <div class="stat-value">{{ stats.totalUsers }}</div>
              <div class="stat-label">用户总数</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-icon" style="background: #67c23a;">
              <el-icon :size="40"><Reading /></el-icon>
            </div>
            <div class="stat-info">
              <div class="stat-value">{{ stats.totalCourses }}</div>
              <div class="stat-label">课程总数</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-icon" style="background: #e6a23c;">
              <el-icon :size="40"><Document /></el-icon>
            </div>
            <div class="stat-info">
              <div class="stat-value">{{ stats.totalResources }}</div>
              <div class="stat-label">资源总数</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-icon" style="background: #f56c6c;">
              <el-icon :size="40"><View /></el-icon>
            </div>
            <div class="stat-info">
              <div class="stat-value">{{ stats.todayVisits }}</div>
              <div class="stat-label">今日访问</div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 数据图表 -->
    <el-row :gutter="20" class="charts-row">
      <el-col :span="16">
        <el-card>
          <template #header>
            <span>用户增长趋势</span>
          </template>
          <div ref="userChart" style="height: 300px;"></div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card>
          <template #header>
            <span>课程类型分布</span>
          </template>
          <div ref="courseChart" style="height: 300px;"></div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 系统通知 -->
    <el-row :gutter="20">
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>系统通知</span>
          </template>
          <el-timeline>
            <el-timeline-item
              v-for="notice in notices"
              :key="notice.id"
              :timestamp="notice.time"
              :type="notice.type"
            >
              {{ notice.content }}
            </el-timeline-item>
          </el-timeline>
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>待处理事项</span>
          </template>
          <el-table :data="todos" style="width: 100%">
            <el-table-column prop="title" label="事项" />
            <el-table-column prop="priority" label="优先级" width="100">
              <template #default="scope">
                <el-tag :type="getPriorityType(scope.row.priority)">
                  {{ scope.row.priority }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="100">
              <template #default="scope">
                <el-button size="small" type="primary" @click="handleTodo(scope.row)">
                  处理
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { User, Reading, Document, View } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import * as echarts from 'echarts'

const stats = ref({
  totalUsers: 0,
  totalCourses: 0,
  totalResources: 0,
  todayVisits: 0
})

const notices = ref([
  { id: 1, time: '2025-11-20 10:00', type: 'success', content: '新学期课程安排已发布' },
  { id: 2, time: '2025-11-19 15:30', type: 'warning', content: '系统将于本周六进行维护' },
  { id: 3, time: '2025-11-18 09:00', type: 'info', content: '新增100个用户注册' }
])

const todos = ref([
  { id: 1, title: '审核待批准课程', priority: '高' },
  { id: 2, title: '处理用户反馈', priority: '中' },
  { id: 3, title: '更新系统公告', priority: '低' }
])

const userChart = ref(null)
const courseChart = ref(null)

const getPriorityType = (priority) => {
  const types = { '高': 'danger', '中': 'warning', '低': 'info' }
  return types[priority] || 'info'
}

const handleTodo = (todo) => {
  ElMessage.info(`处理事项：${todo.title}`)
}

const loadStats = () => {
  // 模拟数据
  stats.value = {
    totalUsers: 1250,
    totalCourses: 85,
    totalResources: 342,
    todayVisits: 1580
  }
}

const initUserChart = () => {
  const chart = echarts.init(userChart.value)
  chart.setOption({
    tooltip: { trigger: 'axis' },
    xAxis: {
      type: 'category',
      data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日']
    },
    yAxis: { type: 'value' },
    series: [
      {
        name: '新增用户',
        type: 'line',
        data: [12, 18, 25, 30, 28, 35, 42],
        smooth: true,
        itemStyle: { color: '#409eff' }
      }
    ]
  })
}

const initCourseChart = () => {
  const chart = echarts.init(courseChart.value)
  chart.setOption({
    tooltip: { trigger: 'item' },
    series: [
      {
        type: 'pie',
        radius: '60%',
        data: [
          { value: 35, name: '计算机类' },
          { value: 25, name: '数学类' },
          { value: 15, name: '物理类' },
          { value: 10, name: '其他' }
        ]
      }
    ]
  })
}

onMounted(() => {
  loadStats()
  setTimeout(() => {
    initUserChart()
    initCourseChart()
  }, 100)
})
</script>

<style scoped>
.admin-dashboard {
  padding: 24px;
  background-color: var(--bg-primary);
}

.stats-row {
  margin-bottom: 24px;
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
  padding: 12px 0;
}

.stat-icon {
  width: 70px;
  height: 70px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  margin-right: 20px;
  box-shadow: var(--shadow-sm);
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

.charts-row {
  margin-bottom: 24px;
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

:deep(.el-timeline-item__timestamp) {
  color: var(--text-primary);
}
</style>
