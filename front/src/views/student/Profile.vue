<template>
  <div class="profile-page">
    <el-card>
      <template #header>
        <span>个人信息</span>
      </template>

      <el-form :model="userInfo" label-width="120px" style="max-width: 600px">
        <el-form-item label="头像">
          <el-avatar :size="100" :src="userInfo.avatar" />
        </el-form-item>
        <el-form-item label="学号">
          <el-input v-model="userInfo.studentId" disabled />
        </el-form-item>
        <el-form-item label="姓名">
          <el-input v-model="userInfo.realName" />
        </el-form-item>
        <el-form-item label="性别">
          <el-radio-group v-model="userInfo.gender">
            <el-radio label="male">男</el-radio>
            <el-radio label="female">女</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="邮箱">
          <el-input v-model="userInfo.email" />
        </el-form-item>
        <el-form-item label="手机号">
          <el-input v-model="userInfo.phone" />
        </el-form-item>
        <el-form-item label="专业">
          <el-input v-model="userInfo.major" />
        </el-form-item>
        <el-form-item label="班级">
          <el-input v-model="userInfo.class" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="updateInfo">保存修改</el-button>
          <el-button @click="changePasswordVisible = true">修改密码</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 修改密码对话框 -->
    <el-dialog v-model="changePasswordVisible" title="修改密码" width="500px">
      <el-form :model="passwordForm" label-width="100px">
        <el-form-item label="原密码">
          <el-input v-model="passwordForm.oldPassword" type="password" />
        </el-form-item>
        <el-form-item label="新密码">
          <el-input v-model="passwordForm.newPassword" type="password" />
        </el-form-item>
        <el-form-item label="确认密码">
          <el-input v-model="passwordForm.confirmPassword" type="password" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="changePasswordVisible = false">取消</el-button>
        <el-button type="primary" @click="handleChangePassword">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getUserInfo, updateUserInfo, changePassword } from '@/api/user'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()

const changePasswordVisible = ref(false)
const userInfo = ref({
  studentId: '',
  realName: '',
  gender: 'male',
  email: '',
  phone: '',
  major: '',
  class: '',
  avatar: ''
})

const passwordForm = ref({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

const loadUserInfo = async () => {
  try {
    if (!userStore.userInfo?.id) {
      ElMessage.warning('请先登录')
      return
    }
    const res = await getUserInfo(userStore.userInfo.id)
    
    if (res.code === 200 && res.data) {
      userInfo.value = {
        studentId: res.data.username || '',
        realName: res.data.realName || res.data.real_name || '未设置',
        gender: res.data.gender || 'male',
        email: res.data.email || '',
        phone: res.data.phone || '',
        major: res.data.major || '',
        class: res.data.className || res.data.class || '',
        avatar: res.data.avatar || 'https://cube.elemecdn.com/0/88/03b0d39583f48206768a7534e55bcpng.png'
      }
    } else {
      ElMessage.error(res.message || '加载用户信息失败')
    }
  } catch (error) {
    console.error('加载用户信息失败:', error)
    ElMessage.error('加载用户信息失败,请重试')
  }
}

const updateInfo = async () => {
  try {
    const res = await updateUserInfo(userInfo.value)
    if (res.code === 200) {
      ElMessage.success('信息更新成功')
      userStore.userInfo = { ...userStore.userInfo, ...userInfo.value }
    } else {
      ElMessage.error(res.message || '更新失败')
    }
  } catch (error) {
    console.error('更新失败:', error)
    ElMessage.error('更新失败')
  }
}

const handleChangePassword = async () => {
  if (passwordForm.value.newPassword !== passwordForm.value.confirmPassword) {
    ElMessage.error('两次输入的密码不一致')
    return
  }
  
  if (!passwordForm.value.oldPassword || !passwordForm.value.newPassword) {
    ElMessage.error('请填写完整的密码信息')
    return
  }

  try {
    const res = await changePassword(passwordForm.value)
    if (res.code === 200) {
      ElMessage.success('密码修改成功')
      changePasswordVisible.value = false
      passwordForm.value = {
        oldPassword: '',
        newPassword: '',
        confirmPassword: ''
      }
    } else {
      ElMessage.error(res.message || '密码修改失败')
    }
  } catch (error) {
    console.error('密码修改失败:', error)
    ElMessage.error('密码修改失败')
  }
}

onMounted(() => {
  loadUserInfo()
})
</script>

<style scoped>
.profile-page {
  padding: 0;
}

.profile-page ::v-deep .el-card {
  background: var(--bg-float);
  border: 1px solid var(--border);
  box-shadow: var(--shadow-sm);
}

.profile-page ::v-deep .el-card__header {
  background: var(--bg-secondary);
  border-bottom: 1px solid var(--border);
  color: var(--text-primary);
}

.profile-page ::v-deep .el-form-item__label {
  color: var(--text-primary);
}

.profile-page ::v-deep .el-input__wrapper {
  background: var(--bg-secondary);
  border: 1px solid var(--border);
  box-shadow: none;
}

.profile-page ::v-deep .el-input__inner {
  color: var(--text-primary);
}

.profile-page ::v-deep .el-input.is-disabled .el-input__wrapper {
  background: var(--bg-primary);
}

.profile-page ::v-deep .el-radio__label {
  color: var(--text-primary);
}

.profile-page ::v-deep .el-radio__input.is-checked + .el-radio__label {
  color: var(--accent-cyan);
}

.profile-page ::v-deep .el-dialog {
  background: var(--bg-float);
  border: 1px solid var(--border);
}

.profile-page ::v-deep .el-dialog__title {
  color: var(--text-primary);
}
</style>
