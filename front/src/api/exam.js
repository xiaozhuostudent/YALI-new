import request from '@/utils/request'

export default {
  // 获取课程的试卷列表(待考试列表)
  getUpcomingExams(courseId) {
    return request.get(`/exam/paper/list/${courseId}`)
  },

  // 获取学生考试历史
  getExamHistory(studentId) {
    return request.get(`/exam/student/list/${studentId}`)
  },

  // 开始考试
  startExam(examPaperId) {
    return request.post('/exam/start', {
      examPaperId,
      studentId: localStorage.getItem('userId'),
      studentName: localStorage.getItem('userName'),
      studentNumber: localStorage.getItem('userNumber')
    })
  },

  // 获取试卷题目
  getExamQuestions(examPaperId) {
    return request.get(`/exam/questions/${examPaperId}`)
  },

  // 提交考试
  submitExam(studentExamId, answers) {
    const answerList = Object.entries(answers).map(([questionId, answer]) => ({
      questionId: Number(questionId),
      questionOrder: 1,
      studentAnswer: Array.isArray(answer) ? answer.join(',') : String(answer)
    }))
    
    return request.post('/exam/submit', {
      studentExamId,
      answers: answerList
    })
  },

  // 获取考试结果
  getExamResult(studentExamId) {
    return request.get(`/exam/result/${studentExamId}`)
  },

  // 获取答题详情
  getAnswerDetails(studentExamId) {
    return request.get(`/exam/answers/${studentExamId}`)
  },

  // 教师相关
  // 创建试卷
  createExamPaper(data) {
    return request.post('/exam/paper/create', data)
  },

  // 获取课程试卷列表
  getCourseExamPapers(courseId) {
    return request.get(`/exam/paper/list/${courseId}`)
  },

  // 批改主观题
  gradeSubjective(data) {
    return request.post('/exam/grade/subjective', data)
  }
}
