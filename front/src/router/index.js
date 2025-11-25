import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '@/stores/user'

const routes = [
  {
    path: '/',
    redirect: '/login'
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/auth/Login.vue')
  },
  {
    path: '/register',
    name: 'Register',
    component: () => import('@/views/auth/Register.vue')
  },
  // 学生端路由
  {
    path: '/student',
    name: 'StudentLayout',
    component: () => import('@/layouts/StudentLayout.vue'),
    meta: { requiresAuth: true, role: 'student' },
    children: [
      {
        path: 'dashboard',
        name: 'StudentDashboard',
        component: () => import('@/views/student/Dashboard.vue')
      },
      {
        path: 'courses',
        name: 'StudentCourses',
        component: () => import('@/views/student/Courses.vue')
      },
      {
        path: 'homework',
        name: 'StudentHomework',
        component: () => import('@/views/student/Homework.vue')
      },
      {
        path: 'experiment',
        name: 'StudentExperiment',
        component: () => import('@/views/student/Experiment.vue')
      },
      {
        path: 'resources',
        name: 'StudentResources',
        component: () => import('@/views/student/Resources.vue')
      },
      {
        path: 'exam',
        name: 'StudentExam',
        component: () => import('@/views/student/Exam.vue')
      },
      {
        path: 'practice',
        name: 'StudentPractice',
        component: () => import('@/views/student/Practice.vue')
      },
      {
        path: 'discussion',
        name: 'StudentDiscussion',
        component: () => import('@/views/student/Discussion.vue')
      },
      {
        path: 'profile',
        name: 'StudentProfile',
        component: () => import('@/views/student/Profile.vue')
      }
    ]
  },
  // 教师端路由
  {
    path: '/teacher',
    name: 'TeacherLayout',
    component: () => import('@/layouts/TeacherLayout.vue'),
    meta: { requiresAuth: true, role: 'teacher' },
    children: [
      {
        path: 'dashboard',
        name: 'TeacherDashboard',
        component: () => import('@/views/teacher/Dashboard.vue')
      },
      {
        path: 'courses',
        name: 'TeacherCourses',
        component: () => import('@/views/teacher/Courses.vue')
      },
      {
        path: 'homework',
        name: 'TeacherHomework',
        component: () => import('@/views/teacher/Homework.vue')
      },
      {
        path: 'experiment',
        name: 'TeacherExperiment',
        component: () => import('@/views/teacher/Experiment.vue')
      },
      {
        path: 'resources',
        name: 'TeacherResources',
        component: () => import('@/views/teacher/Resources.vue')
      },
      {
        path: 'exam',
        name: 'TeacherExam',
        component: () => import('@/views/teacher/Exam.vue')
      },
      {
        path: 'question-bank',
        name: 'TeacherQuestionBank',
        component: () => import('@/views/teacher/QuestionBank.vue')
      },
      {
        path: 'discussion',
        name: 'TeacherDiscussion',
        component: () => import('@/views/teacher/Discussion.vue')
      },
      {
        path: 'profile',
        name: 'TeacherProfile',
        component: () => import('@/views/teacher/Profile.vue')
      }
    ]
  },
  // 管理员端路由
  {
    path: '/admin',
    name: 'AdminLayout',
    component: () => import('@/layouts/AdminLayout.vue'),
    meta: { requiresAuth: true, role: 'admin' },
    children: [
      {
        path: 'dashboard',
        name: 'AdminDashboard',
        component: () => import('@/views/admin/Dashboard.vue')
      },
      {
        path: 'users',
        name: 'AdminUsers',
        component: () => import('@/views/admin/Users.vue')
      },
      {
        path: 'courses',
        name: 'AdminCourses',
        component: () => import('@/views/admin/Courses.vue')
      },
      {
        path: 'schedule',
        name: 'AdminSchedule',
        component: () => import('@/views/admin/Schedule.vue')
      },
      {
        path: 'resources',
        name: 'AdminResources',
        component: () => import('@/views/admin/Resources.vue')
      },
      {
        path: 'statistics',
        name: 'AdminStatistics',
        component: () => import('@/views/admin/Statistics.vue')
      },
      {
        path: 'profile',
        name: 'AdminProfile',
        component: () => import('@/views/admin/Profile.vue')
      }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// 路由守卫
router.beforeEach((to, from, next) => {
  const userStore = useUserStore()
  
  if (to.meta.requiresAuth) {
    if (!userStore.token) {
      next('/login')
    } else if (to.meta.role && to.meta.role !== userStore.userInfo.role) {
      next('/login')
    } else {
      next()
    }
  } else {
    next()
  }
})

export default router
