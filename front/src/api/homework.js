import request from '@/utils/request'

// 获取课程作业列表
export const getCourseHomeworks = (courseId) => {
  return request({
    url: `/homework/course/${courseId}`,
    method: 'get'
  })
}

// 教师创建作业
export const createHomework = (data, teacherId) => {
  return request({
    url: '/homework/create',
    method: 'post',
    params: { teacherId },
    data
  })
}

// 学生提交作业
export const submitHomework = (data, studentId) => {
  return request({
    url: '/homework/submit',
    method: 'post',
    params: { studentId },
    data
  })
}

// 教师批改作业
export const gradeHomework = (data) => {
  return request({
    url: '/homework/grade',
    method: 'post',
    data
  })
}

// 获取作业提交列表(教师用)
export const getHomeworkSubmissions = (homeworkId) => {
  return request({
    url: `/homework/submissions/${homeworkId}`,
    method: 'get'
  })
}

// 获取学生的作业提交记录
export const getStudentSubmissions = (studentId) => {
  return request({
    url: '/homework/my-submissions',
    method: 'get',
    params: { studentId }
  })
}
