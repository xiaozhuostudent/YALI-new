<template>
  <div class="login-container container-center" style="position:relative; min-height:100vh;">
    <div class="bg-hero">
      <img src="@/assets/illustration-login.svg" class="hero-svg" alt="hero" />
    </div>
    <div class="login-box glass-card">
      <h2 class="title">教学管理系统</h2>
      <el-form :model="loginForm" :rules="rules" ref="loginFormRef" class="login-form">
        <el-form-item prop="username">
          <el-input 
            v-model="loginForm.username" 
            placeholder="请输入用户名" 
            prefix-icon="User"
            size="large"
          />
        </el-form-item>
        <el-form-item prop="password">
          <el-input 
            v-model="loginForm.password" 
            type="password" 
            placeholder="请输入密码" 
            prefix-icon="Lock"
            size="large"
            @keyup.enter="handleLogin"
          />
        </el-form-item>
        <el-form-item prop="role">
          <el-select v-model="loginForm.role" placeholder="请选择角色" size="large" style="width: 100%">
            <el-option label="学生" value="student" />
            <el-option label="教师" value="teacher" />
            <el-option label="管理员" value="admin" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button 
            class="btn-primary-cool" 
            size="large" 
            @click="handleLogin"
            :loading="loading"
          >
            登录
          </el-button>
        </el-form-item>
        <div class="links">
          <router-link to="/register">注册账号</router-link>
        </div>
      </el-form>

      <!-- 测试账号提示 -->
      <el-divider>测试账号</el-divider>
      <div class="test-accounts">
        <el-collapse accordion>
          <el-collapse-item title="👨‍🎓 学生账号" name="1">
            <div class="account-info">
              <p><strong>账号:</strong> student001 / student002 / student003</p>
              <p><strong>密码:</strong> 123456</p>
              <p><strong>角色:</strong> 学生</p>
            </div>
          </el-collapse-item>
          <el-collapse-item title="👨‍🏫 教师账号" name="2">
            <div class="account-info">
              <p><strong>账号:</strong> teacher001 / teacher002 / teacher003</p>
              <p><strong>密码:</strong> 123456</p>
              <p><strong>角色:</strong> 教师</p>
            </div>
          </el-collapse-item>
          <el-collapse-item title="👨‍💼 管理员账号" name="3">
            <div class="account-info">
              <p><strong>账号:</strong> admin001 / admin002</p>
              <p><strong>密码:</strong> 123456</p>
              <p><strong>角色:</strong> 管理员</p>
            </div>
          </el-collapse-item>
        </el-collapse>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const userStore = useUserStore()
const loginFormRef = ref(null)
const loading = ref(false)

const loginForm = reactive({
  username: '',
  password: '',
  role: 'student'
})

const rules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  role: [{ required: true, message: '请选择角色', trigger: 'change' }]
}

// 模拟测试账号数据
const testAccounts = {
  student: [
    { username: 'student001', password: '123456', realName: '张三', role: 'student' },
    { username: 'student002', password: '123456', realName: '李四', role: 'student' },
    { username: 'student003', password: '123456', realName: '王五', role: 'student' }
  ],
  teacher: [
    { username: 'teacher001', password: '123456', realName: '张教授', role: 'teacher' },
    { username: 'teacher002', password: '123456', realName: '李老师', role: 'teacher' },
    { username: 'teacher003', password: '123456', realName: '王讲师', role: 'teacher' }
  ],
  admin: [
    { username: 'admin001', password: '123456', realName: '系统管理员', role: 'admin' },
    { username: 'admin002', password: '123456', realName: '王管理', role: 'admin' }
  ]
}

const handleLogin = async () => {
  if (!loginFormRef.value) return
  
  await loginFormRef.value.validate(async (valid) => {
    if (valid) {
      loading.value = true
      
      // 前端模拟登录验证
      setTimeout(() => {
        const accounts = testAccounts[loginForm.role] || []
        const account = accounts.find(acc => 
          acc.username === loginForm.username && 
          acc.password === loginForm.password
        )
        
        if (account) {
          // 生成模拟token
          const token = 'mock_token_' + Date.now()
          
          // 设置用户信息
          const userInfo = {
            username: account.username,
            realName: account.realName,
            role: account.role,
            avatar: 'https://cube.elemecdn.com/0/88/03b0d39583f48206768a7534e55bcpng.png'
          }
          
          userStore.setToken(token)
          userStore.setUserInfo(userInfo)
          
          ElMessage.success(`欢迎 ${account.realName}`)
          
          // 根据角色跳转到对应页面
          const roleRoutes = {
            student: '/student/dashboard',
            teacher: '/teacher/dashboard',
            admin: '/admin/dashboard'
          }
          
          router.push(roleRoutes[loginForm.role])
        } else {
          ElMessage.error('用户名或密码错误,或角色选择不正确')
        }
        
        loading.value = false
      }, 800)
    }
  })
}
</script>

<style scoped>
.login-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: transparent;
}

.login-box {
  width: 420px;
  padding: 36px;
  border-radius: 14px;
}

.title {
  text-align: center;
  margin-bottom: 20px;
  color: var(--text-primary);
  font-size: 24px;
  font-weight: 700;
  letter-spacing: 0.5px;
}

.login-form { margin-top: 10px; }
.links { text-align: right; margin-top: 12px; }
.links a { color: var(--accent-cyan); text-decoration: none; transition: color 0.2s; }
.links a:hover { color: var(--accent-purple); }

.test-accounts { margin-top: 20px; font-size: 15px; }
.account-info { padding: 16px; background: var(--bg-secondary); border-radius: var(--radius-md); border: 1px solid var(--border); }
.account-info p { margin: 8px 0; color: var(--text-primary); font-size: 15px; font-weight: 500; }
.account-info strong { color: var(--accent-cyan); margin-right: 8px; font-weight: 600; }

/* Element Plus Tokyo Night 覆盖 */
.login-box ::v-deep .el-input__wrapper { background: var(--bg-secondary); border: 1px solid var(--border); box-shadow: none; }
.login-box ::v-deep .el-input__wrapper:hover { border-color: var(--primary); }
.login-box ::v-deep .el-input__wrapper.is-focus { border-color: var(--accent-cyan); box-shadow: 0 0 0 3px rgba(125, 207, 255, 0.1); }
.login-box ::v-deep .el-input__inner { color: var(--text-primary); font-size: 15px; }
.login-box ::v-deep .el-input__inner::placeholder { color: var(--text-primary); }
.login-box ::v-deep .el-select .el-input__wrapper { background: var(--bg-secondary); }
.login-box ::v-deep .el-button { width: 100%; height: 46px; border-radius: var(--radius-md); font-size: 16px; font-weight: 600; }
.login-box ::v-deep .el-divider__text { background: var(--bg-float); color: var(--text-primary); font-weight: 500; font-size: 14px; }
.login-box ::v-deep .el-collapse { border: none; }
.login-box ::v-deep .el-collapse-item__header { background: var(--bg-secondary); color: var(--text-primary); border: none; font-weight: 600; font-size: 15px; }
.login-box ::v-deep .el-collapse-item__wrap { background: var(--bg-secondary); border: none; }

/* 修复下拉菜单白色背景 */
.login-box ::v-deep .el-select-dropdown { background-color: var(--bg-float) !important; border-color: var(--border) !important; }
.login-box ::v-deep .el-select-dropdown__item { background-color: var(--bg-float) !important; color: var(--text-primary) !important; font-size: 15px; }
.login-box ::v-deep .el-select-dropdown__item:hover { background-color: var(--bg-highlight) !important; }
.login-box ::v-deep .el-select-dropdown__item.is-selected { background-color: var(--bg-highlight) !important; color: var(--accent-cyan) !important; font-weight: 600; }

</style>
