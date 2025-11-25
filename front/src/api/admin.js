import request from '@/utils/request'

// 获取用户列表（管理员）
export const getUserList = (params) => {
  return request({
    url: '/admin/users',
    method: 'get',
    params
  })
}

// 创建用户（管理员）
export const createUser = (data) => {
  return request({
    url: '/admin/user/create',
    method: 'post',
    data
  })
}

// 更新用户信息（管理员）
export const updateUser = (id, data) => {
  return request({
    url: `/admin/user/update/${id}`,
    method: 'put',
    data
  })
}

// 删除用户（管理员）
export const deleteUser = (id) => {
  return request({
    url: `/admin/user/delete/${id}`,
    method: 'delete'
  })
}

// 重置用户密码（管理员）
export const resetUserPassword = (id) => {
  return request({
    url: `/admin/user/reset-password/${id}`,
    method: 'post'
  })
}

// 获取系统统计信息
export const getSystemStatistics = () => {
  return request({
    url: '/admin/statistics',
    method: 'get'
  })
}

// 获取课程统计信息
export const getCourseStatistics = (params) => {
  return request({
    url: '/admin/statistics/courses',
    method: 'get',
    params
  })
}

// 获取用户统计信息
export const getUserStatistics = () => {
  return request({
    url: '/admin/statistics/users',
    method: 'get'
  })
}

// 更新用户状态（启用/禁用）
export const updateUserStatus = (id, status) => {
  return request({
    url: `/admin/user/status/${id}`,
    method: 'put',
    data: { status }
  })
}

// 获取所有课程列表
export const getAllCourses = (params) => {
  return request({
    url: '/admin/courses',
    method: 'get',
    params
  })
}

// 审核课程
export const approveCourse = (id, data) => {
  return request({
    url: `/admin/course/approve/${id}`,
    method: 'post',
    data
  })
}

// 更新课程容量
export const updateCourseCapacity = (id, capacity) => {
  return request({
    url: `/admin/course/capacity/${id}`,
    method: 'put',
    data: { capacity }
  })
}

// 获取资源列表
export const getResourceList = (params) => {
  return request({
    url: '/admin/resources',
    method: 'get',
    params
  })
}

// 审核资源
export const approveResource = (id, data) => {
  return request({
    url: `/admin/resource/approve/${id}`,
    method: 'post',
    data
  })
}

// 删除资源
export const deleteResource = (id) => {
  return request({
    url: `/admin/resource/delete/${id}`,
    method: 'delete'
  })
}

// 批量删除资源
export const batchDeleteResources = (ids) => {
  return request({
    url: '/admin/resources/batch-delete',
    method: 'post',
    data: { ids }
  })
}

// 获取存储统计信息
export const getStorageStats = () => {
  return request({
    url: '/admin/storage/stats',
    method: 'get'
  })
}

// 获取综合统计信息
export const getStatistics = () => {
  return request({
    url: '/admin/statistics/all',
    method: 'get'
  })
}

// 获取课程排课列表
export const getScheduleList = (params) => {
  return request({
    url: '/admin/schedule/list',
    method: 'get',
    params
  })
}

// 创建课程排课
export const createSchedule = (data) => {
  return request({
    url: '/admin/schedule/create',
    method: 'post',
    data
  })
}

// 更新课程排课
export const updateSchedule = (id, data) => {
  return request({
    url: `/admin/schedule/update/${id}`,
    method: 'put',
    data
  })
}

// 删除课程排课
export const deleteSchedule = (id) => {
  return request({
    url: `/admin/schedule/delete/${id}`,
    method: 'delete'
  })
}

// 检查排课冲突
export const checkScheduleConflict = (data) => {
  return request({
    url: '/admin/schedule/check-conflict',
    method: 'post',
    data
  })
}
