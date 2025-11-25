<template>
  <div class="admin-resources-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>资源管理</span>
          <el-button @click="showStats">存储统计</el-button>
        </div>
      </template>

      <!-- 分类管理 -->
      <el-row :gutter="20" class="category-row">
        <el-col :span="6" v-for="cat in categories" :key="cat.type">
          <el-card shadow="hover" class="category-card" @click="filterByCategory(cat.type)">
            <div class="category-content">
              <div class="category-count">{{ cat.count }}</div>
              <div class="category-label">{{ cat.label }}</div>
            </div>
          </el-card>
        </el-col>
      </el-row>

      <!-- 资源列表 -->
      <el-table :data="resources" style="width: 100%; margin-top: 20px">
        <el-table-column type="selection" width="55" />
        <el-table-column prop="name" label="资源名称" width="250" />
        <el-table-column prop="type" label="类型" width="100">
          <template #default="scope">
            <el-tag>{{ getTypeLabel(scope.row.type) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="courseName" label="所属课程" width="150" />
        <el-table-column prop="uploaderName" label="上传者" width="100" />
        <el-table-column prop="size" label="大小" width="100" />
        <el-table-column prop="downloadCount" label="下载次数" width="100" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="scope">
            <el-tag :type="scope.row.status === 'approved' ? 'success' : 'warning'">
              {{ scope.row.status === 'approved' ? '已审核' : '待审核' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" fixed="right" width="200">
          <template #default="scope">
            <el-button size="small" @click="previewResource(scope.row)">预览</el-button>
            <el-button 
              v-if="scope.row.status === 'pending'"
              size="small" 
              type="success" 
              @click="approveResource(scope.row)"
            >
              审核
            </el-button>
            <el-button size="small" type="danger" @click="deleteResource(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 批量操作 -->
      <div class="batch-actions">
        <el-button @click="batchApprove">批量审核</el-button>
        <el-button type="danger" @click="batchDelete">批量删除</el-button>
      </div>
    </el-card>

    <!-- 存储统计对话框 -->
    <el-dialog v-model="statsDialogVisible" title="存储统计" width="600px">
      <div class="storage-stats">
        <el-progress :percentage="storageUsage" :color="getProgressColor()" />
        <div class="stats-info">
          <div>总容量：{{ totalStorage }} GB</div>
          <div>已使用：{{ usedStorage }} GB</div>
          <div>剩余：{{ totalStorage - usedStorage }} GB</div>
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { 
  getResourceList, 
  approveResource as approveResourceApi, 
  deleteResource as deleteResourceApi,
  getStorageStats
} from '@/api/admin'

const statsDialogVisible = ref(false)
const resources = ref([])
const selectedCategory = ref('')

const categories = ref([
  { type: 'document', label: '文档资料', count: 120 },
  { type: 'video', label: '视频教程', count: 45 },
  { type: 'code', label: '示例代码', count: 80 },
  { type: 'other', label: '其他资源', count: 30 }
])

const totalStorage = ref(1000)
const usedStorage = ref(650)

const storageUsage = computed(() => {
  return Math.round((usedStorage.value / totalStorage.value) * 100)
})

const getTypeLabel = (type) => {
  const labels = { document: '文档', video: '视频', code: '代码', other: '其他' }
  return labels[type] || type
}

const getProgressColor = () => {
  const usage = storageUsage.value
  if (usage < 60) return '#67c23a'
  if (usage < 80) return '#e6a23c'
  return '#f56c6c'
}

const loadResources = async () => {
  try {
    const res = await getResourceList({ category: selectedCategory.value })
    resources.value = res.data.list
  } catch (error) {
    resources.value = [
      {
        id: 1,
        name: 'Java基础教程.pdf',
        type: 'document',
        courseName: 'Java程序设计',
        uploaderName: '张老师',
        size: '2.5MB',
        downloadCount: 150,
        status: 'approved'
      }
    ]
  }
}

const filterByCategory = (type) => {
  selectedCategory.value = type
  loadResources()
}

const showStats = async () => {
  try {
    const res = await getStorageStats()
    totalStorage.value = res.data.total
    usedStorage.value = res.data.used
  } catch (error) {
    console.error(error)
  }
  statsDialogVisible.value = true
}

const previewResource = (resource) => {
  ElMessage.info('预览资源')
}

const approveResource = async (resource) => {
  try {
    await approveResourceApi(resource.id)
    ElMessage.success('审核通过')
    loadResources()
  } catch (error) {
    console.error(error)
  }
}

const deleteResource = (resource) => {
  ElMessageBox.confirm(`确定要删除资源《${resource.name}》吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    try {
      await deleteResourceApi(resource.id)
      ElMessage.success('删除成功')
      loadResources()
    } catch (error) {
      console.error(error)
    }
  })
}

const batchApprove = () => {
  ElMessage.info('批量审核')
}

const batchDelete = () => {
  ElMessage.info('批量删除')
}

onMounted(() => {
  loadResources()
})
</script>

<style scoped>
.admin-resources-page {
  padding: 24px;
  background-color: var(--bg-primary);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.category-row {
  margin-bottom: 24px;
}

.category-card {
  cursor: pointer;
  transition: all 0.3s ease;
  background-color: var(--bg-float);
  border: 1px solid var(--border);
}

.category-card:hover {
  transform: translateY(-4px);
  box-shadow: var(--shadow-md);
  border-color: var(--accent-cyan);
}

.category-content {
  text-align: center;
  padding: 24px 0;
}

.category-count {
  font-size: 36px;
  font-weight: 700;
  color: var(--accent-cyan);
  margin-bottom: 12px;
  letter-spacing: -0.02em;
}

.category-label {
  font-size: 15px;
  color: var(--text-primary);
  font-weight: 500;
}

.batch-actions {
  margin-top: 24px;
}

.storage-stats {
  padding: 24px;
}

.stats-info {
  margin-top: 24px;
  display: flex;
  justify-content: space-around;
  font-size: 16px;
  color: var(--text-primary);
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

:deep(.el-dialog) {
  background-color: var(--bg-float);
}

:deep(.el-dialog__header) {
  background-color: var(--bg-secondary);
}

:deep(.el-progress__text) {
  color: var(--text-primary);
}
</style>
