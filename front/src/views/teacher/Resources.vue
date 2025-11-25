<template>
  <div class="resources-page">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>教学资源</span>
          <el-button type="primary" @click="showUploadDialog">上传资源</el-button>
        </div>
      </template>

      <el-table :data="resources" style="width: 100%">
        <el-table-column prop="name" label="资源名称" width="250" />
        <el-table-column prop="courseName" label="所属课程" width="150" />
        <el-table-column prop="type" label="类型" width="100">
          <template #default="scope">
            <el-tag>{{ getTypeLabel(scope.row.type) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="size" label="大小" width="100" />
        <el-table-column prop="downloadCount" label="下载次数" width="100" />
        <el-table-column prop="uploadTime" label="上传时间" width="180" />
        <el-table-column label="操作" fixed="right" width="250">
          <template #default="scope">
            <el-button size="small" @click="previewResource(scope.row)">预览</el-button>
            <el-button size="small" type="primary" @click="editResource(scope.row)">编辑</el-button>
            <el-button size="small" type="danger" @click="deleteResource(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 上传资源对话框 -->
    <el-dialog v-model="uploadDialogVisible" title="上传资源" width="600px">
      <el-form :model="resourceForm" label-width="100px">
        <el-form-item label="课程">
          <el-select v-model="resourceForm.courseId" placeholder="请选择课程" style="width: 100%">
            <el-option
              v-for="course in myCourses"
              :key="course.id"
              :label="course.name"
              :value="course.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="资源名称">
          <el-input v-model="resourceForm.name" placeholder="请输入资源名称" />
        </el-form-item>
        <el-form-item label="资源类型">
          <el-select v-model="resourceForm.type" placeholder="请选择类型" style="width: 100%">
            <el-option label="文档课件" value="document" />
            <el-option label="视频教程" value="video" />
            <el-option label="示例代码" value="code" />
            <el-option label="其他资源" value="other" />
          </el-select>
        </el-form-item>
        <el-form-item label="资源描述">
          <el-input
            v-model="resourceForm.description"
            type="textarea"
            :rows="3"
            placeholder="请输入资源描述"
          />
        </el-form-item>
        <el-form-item label="标签">
          <el-input v-model="resourceForm.tags" placeholder="多个标签用逗号分隔" />
        </el-form-item>
        <el-form-item label="文件">
          <el-upload
            action="/api/resource/upload"
            :on-success="handleUploadSuccess"
            :before-upload="beforeUpload"
            :limit="1"
          >
            <el-button size="small">选择文件</el-button>
            <template #tip>
              <div class="el-upload__tip">
                支持上传文档、视频、压缩包等格式，单个文件不超过500MB
              </div>
            </template>
          </el-upload>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="uploadDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleUpload">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { 
  getResourceList, 
  uploadResource, 
  updateResource, 
  deleteResource as deleteResourceApi 
} from '@/api/resource'
import { getMyCourses } from '@/api/course'

const uploadDialogVisible = ref(false)
const resources = ref([])
const myCourses = ref([])

const resourceForm = ref({
  courseId: null,
  name: '',
  type: 'document',
  description: '',
  tags: '',
  file: null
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

const loadResources = async () => {
  try {
    const res = await getResourceList()
    resources.value = res.data.list
  } catch (error) {
    // 模拟数据
    resources.value = [
      {
        id: 1,
        name: 'Java基础语法.pdf',
        courseName: 'Java程序设计',
        type: 'document',
        size: '2.5MB',
        downloadCount: 150,
        uploadTime: '2025-11-01 10:00:00'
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

const showUploadDialog = () => {
  resourceForm.value = {
    courseId: null,
    name: '',
    type: 'document',
    description: '',
    tags: '',
    file: null
  }
  uploadDialogVisible.value = true
}

const beforeUpload = (file) => {
  const isLt500M = file.size / 1024 / 1024 < 500
  if (!isLt500M) {
    ElMessage.error('文件大小不能超过 500MB!')
    return false
  }
  return true
}

const handleUploadSuccess = (response, file) => {
  resourceForm.value.file = response.data
  ElMessage.success('文件上传成功')
}

const handleUpload = async () => {
  if (!resourceForm.value.file) {
    ElMessage.warning('请先上传文件')
    return
  }
  
  try {
    await uploadResource(resourceForm.value)
    ElMessage.success('资源上传成功')
    uploadDialogVisible.value = false
    loadResources()
  } catch (error) {
    console.error(error)
  }
}

const previewResource = (resource) => {
  ElMessage.info(`预览资源：${resource.name}`)
}

const editResource = (resource) => {
  ElMessage.info('编辑资源信息')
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

onMounted(() => {
  loadResources()
  loadMyCourses()
})
</script>

<style scoped>
.resources-page {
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

:deep(.el-upload__tip) {
  color: var(--text-primary);
}
</style>
