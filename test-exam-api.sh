#!/bin/bash
# 考试功能完整测试脚本

BASE_URL="http://localhost:8080"

echo "========== 前后端交互测试 =========="
echo ""

# 1. 测试登录
echo "1️⃣ 测试登录接口..."
LOGIN_RESP=$(curl -s -X POST "$BASE_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}')
echo "$LOGIN_RESP" | python3 -m json.tool 2>/dev/null || echo "$LOGIN_RESP"
echo ""

# 2. 测试获取试卷列表
echo "2️⃣ 测试获取试卷列表..."
PAPERS=$(curl -s "$BASE_URL/exam/paper/list/1")
echo "$PAPERS" | python3 -m json.tool 2>/dev/null | head -30 || echo "$PAPERS"
echo ""

# 3. 测试获取试卷题目
echo "3️⃣ 测试获取试卷题目 (ID=999)..."
QUESTIONS=$(curl -s "$BASE_URL/exam/questions/999")
echo "$QUESTIONS" | python3 -m json.tool 2>/dev/null | head -50 || echo "$QUESTIONS"
echo ""

# 4. 测试开始考试
echo "4️⃣ 测试开始考试..."
START_EXAM=$(curl -s -X POST "$BASE_URL/exam/start" \
  -H "Content-Type: application/json" \
  -d '{
    "examPaperId": 999,
    "studentId": 2,
    "studentName": "张三",
    "studentNumber": "20210001"
  }')
echo "$START_EXAM" | python3 -m json.tool 2>/dev/null || echo "$START_EXAM"

# 提取student_exam_id
STUDENT_EXAM_ID=$(echo "$START_EXAM" | python3 -c "import sys,json; print(json.load(sys.stdin).get('data',{}).get('id',''))" 2>/dev/null)
echo "学生考试ID: $STUDENT_EXAM_ID"
echo ""

# 5. 测试提交考试
if [ -n "$STUDENT_EXAM_ID" ]; then
  echo "5️⃣ 测试提交考试答案..."
  SUBMIT=$(curl -s -X POST "$BASE_URL/exam/submit" \
    -H "Content-Type: application/json" \
    -d "{
      \"studentExamId\": $STUDENT_EXAM_ID,
      \"answers\": [
        {\"questionId\": 9001, \"questionOrder\": 1, \"studentAnswer\": \"A\"},
        {\"questionId\": 9002, \"questionOrder\": 2, \"studentAnswer\": \"A\"},
        {\"questionId\": 9003, \"questionOrder\": 3, \"studentAnswer\": \"B\"},
        {\"questionId\": 9006, \"questionOrder\": 6, \"studentAnswer\": \"A,B,C,D\"},
        {\"questionId\": 9011, \"questionOrder\": 11, \"studentAnswer\": \"true\"},
        {\"questionId\": 9016, \"questionOrder\": 16, \"studentAnswer\": \"@SpringBootApplication\"}
      ]
    }")
  echo "$SUBMIT" | python3 -m json.tool 2>/dev/null || echo "$SUBMIT"
  echo ""
  
  # 6. 测试获取考试结果
  echo "6️⃣ 测试获取考试结果..."
  RESULT=$(curl -s "$BASE_URL/exam/result/$STUDENT_EXAM_ID")
  echo "$RESULT" | python3 -m json.tool 2>/dev/null || echo "$RESULT"
  echo ""
fi

# 7. 测试获取考试历史
echo "7️⃣ 测试获取考试历史..."
HISTORY=$(curl -s "$BASE_URL/exam/student/list?studentId=2")
echo "$HISTORY" | python3 -m json.tool 2>/dev/null | head -30 || echo "$HISTORY"
echo ""

# 8. 测试题库随机题目
echo "8️⃣ 测试获取随机题目..."
RANDOM=$(curl -s "$BASE_URL/exam/question/random?courseId=1&type=single_choice")
echo "$RANDOM" | python3 -m json.tool 2>/dev/null || echo "$RANDOM"
echo ""

echo "========== 测试完成 =========="
echo "✅ 如果所有接口都返回正常JSON，说明前后端交互正常"
echo "❌ 如果出现错误，请检查后端日志: tail -f /tmp/backend.log"
