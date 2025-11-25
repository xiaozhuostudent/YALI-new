<template>
  <div class="resources-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>学习资源</span>
          <el-input
            v-model="searchKeyword"
            placeholder="搜索资源"
            prefix-icon="Search"
            style="width: 300px"
          />
        </div>
      </template>

      <el-row :gutter="20">
        <el-col :span="4">
          <el-menu :default-active="activeCategory" @select="handleCategoryChange">
            <el-menu-item index="all">
              <el-icon><Folder /></el-icon>
              <span>全部资源</span>
            </el-menu-item>
            <el-menu-item index="document">
              <el-icon><Document /></el-icon>
              <span>文档课件</span>
            </el-menu-item>
            <el-menu-item index="video">
              <el-icon><VideoPlay /></el-icon>
              <span>视频教程</span>
            </el-menu-item>
            <el-menu-item index="code">
              <el-icon><Tickets /></el-icon>
              <span>示例代码</span>
            </el-menu-item>
            <el-menu-item index="other">
              <el-icon><Files /></el-icon>
              <span>其他资源</span>
            </el-menu-item>
          </el-menu>
        </el-col>

        <el-col :span="20">
          <el-table :data="filteredResources" style="width: 100%">
            <el-table-column prop="name" label="资源名称" width="250" />
            <el-table-column prop="courseName" label="所属课程" width="150" />
            <el-table-column prop="type" label="类型" width="100">
              <template #default="scope">
                <el-tag>{{ getTypeLabel(scope.row.type) }}</el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="size" label="大小" width="100" />
            <el-table-column prop="uploadTime" label="上传时间" width="180" />
            <el-table-column label="操作" width="200">
              <template #default="scope">
                <el-button size="small" @click="previewResource(scope.row)">预览</el-button>
                <el-button size="small" type="primary" @click="downloadResource(scope.row)">
                  下载
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-col>
      </el-row>
    </el-card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage } from 'element-plus'

const searchKeyword = ref('')
const activeCategory = ref('all')
const resources = ref([])

const filteredResources = computed(() => {
  let result = resources.value
  
  if (activeCategory.value !== 'all') {
    result = result.filter(r => r.type === activeCategory.value)
  }
  
  if (searchKeyword.value) {
    result = result.filter(r => 
      r.name.includes(searchKeyword.value) || r.courseName.includes(searchKeyword.value)
    )
  }
  
  return result
})

const getTypeLabel = (type) => {
  const labels = {
    document: '文档',
    video: '视频',
    code: '代码',
    other: '其他'
  }
  return labels[type] || '未知'
}

const loadResources = () => {
  // 模拟数据
  resources.value = [
    {
      id: 1,
      name: 'Java基础语法.pdf',
      courseName: 'Java程序设计',
      type: 'document',
      size: '2.5MB',
      uploadTime: '2025-11-01 10:00'
    },
    {
      id: 2,
      name: '面向对象编程视频教程.mp4',
      courseName: 'Java程序设计',
      type: 'video',
      size: '125MB',
      uploadTime: '2025-11-03 14:30'
    },
    {
      id: 3,
      name: 'SQL查询示例代码.zip',
      courseName: '数据库原理',
      type: 'code',
      size: '500KB',
      uploadTime: '2025-11-05 09:15'
    }
  ]
}

const handleCategoryChange = (key) => {
  activeCategory.value = key
}

const previewResource = (resource) => {
  ElMessage.info(`预览资源：${resource.name}`)
}

const downloadResource = (resource) => {
  ElMessage.success(`开始下载：${resource.name}`)
}

onMounted(() => {
  loadResources()
})
</script>

<style scoped>
.resources-page {
  padding: 0;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.resources-page ::v-deep .el-card {
  background: var(--bg-float);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
}

.resources-page ::v-deep .el-card__header {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  color: var(--text-primary);
}

.resources-page ::v-deep .el-menu {
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  border-radius: var(--radius-md);
}

.resources-page ::v-deep .el-menu-item {
  color: var(--text-primary);
}

.resources-page ::v-deep .el-menu-item:hover {
  background: var(--bg-highlight);
  color: var(--accent-cyan);
}

.resources-page ::v-deep .el-menu-item.is-active {
  background: var(--bg-highlight);
  color: var(--accent-cyan);
}

.resources-page ::v-deep .el-table {
  background: transparent;
  color: var(--text-primary);
}

.resources-page ::v-deep .el-table th {
  background: var(--bg-secondary);
  color: var(--text-primary);
  border-color: var(--border);
}

.resources-page ::v-deep .el-table td {
  border-color: var(--border);
}

.resources-page ::v-deep .el-table tr:hover > td {
  background: var(--bg-highlight) !important;
}

.resources-page ::v-deep .el-input__wrapper {
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  box-shadow: none;
}

.resources-page ::v-deep .el-input__inner {
  color: var(--text-primary);
}
</style>
