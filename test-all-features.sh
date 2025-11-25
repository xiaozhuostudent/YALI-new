#!/bin/bash
# JavaEE 课程系统 - 全量 API 验证脚本
# 依据当前后端实现（Auth/Course/Homework/Exam/Discussion/Progress/File Preview）

set -o pipefail

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
BASE_URL="http://localhost:8080"
export NO_PROXY="${NO_PROXY:-*}"

PASS=0
FAIL=0
declare -a FAIL_STEPS

log_section() {
  echo ""
  echo "=========================================="
  echo "[模块] $1"
  echo "=========================================="
}

record_pass() {
  PASS=$((PASS + 1))
  echo "  ✅ $1"
}

record_fail() {
  FAIL=$((FAIL + 1))
  FAIL_STEPS+=("$1")
  echo "  ❌ $1"
  [ -n "$2" ] && echo "      👉 $2"
}

HTTP_CODE=0
BODY=""

call_api() {
  local method=$1
  local path=$2
  local payload=$3
  local response

  case "$method" in
    GET)
      response=$(curl --noproxy '*' -s -w "\n%{http_code}" "$BASE_URL$path")
      ;;
    DELETE)
      response=$(curl --noproxy '*' -s -w "\n%{http_code}" -X DELETE "$BASE_URL$path")
      ;;
    POST|PUT)
      if [ -n "$payload" ]; then
        response=$(curl --noproxy '*' -s -w "\n%{http_code}" -X "$method" -H "Content-Type: application/json" -d "$payload" "$BASE_URL$path")
      else
        response=$(curl --noproxy '*' -s -w "\n%{http_code}" -X "$method" "$BASE_URL$path")
      fi
      ;;
    *)
      echo "Unsupported method: $method" >&2
      return 1
      ;;
  esac

  HTTP_CODE=$(echo "$response" | tail -n1)
  BODY=$(echo "$response" | sed '$d')
}

extract_message() {
  local json="$1"
  if command -v jq >/dev/null 2>&1; then
    echo "$json" | jq -r 'try (.message // empty) catch ""' 2>/dev/null
  else
    echo ""
  fi
}

ensure_code_200() {
  echo "$1" | grep -q '"code":200'
}

pretty_count() {
  if command -v jq >/dev/null 2>&1; then
    echo "$1" | jq -r 'try (.data | if type=="array" then length elif type=="object" then length elif .==null then 0 else 1 end) catch 0' 2>/dev/null
  else
    echo 0
  fi
}

find_value_by_key() {
  local json="$1"
  local key="$2"
  local expect="$3"
  if command -v jq >/dev/null 2>&1; then
    echo "$json" | jq -r --arg key "$key" --arg expect "$expect" 'try (.data | (if type=="array" then . else [.] end) | map(select((.[$key]|tostring) == $expect)) | .[0].id) catch ""' 2>/dev/null | head -n1
  else
    echo ""
  fi
}

extract_field() {
  local json="$1"
  local expr="$2"
  if command -v jq >/dev/null 2>&1; then
    echo "$json" | jq -r "try ($expr // empty) catch \"\"" 2>/dev/null
  else
    echo ""
  fi
}

summary_line() {
  echo "- $1"
}

echo "=========================================="
echo "     JavaEE课程系统 - 全功能测试"
echo "=========================================="

# -------------------------------------------------
# 模块 1：认证
log_section "认证与授权"

test_login() {
  local role_label=$1
  local username=$2
  local password=$3
  call_api POST "/auth/login" "{\"username\":\"$username\",\"password\":\"$password\"}"
  if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
    local token=$(extract_field "$BODY" '.data.token')
    local preview=${token:0:16}
    record_pass "$role_label 登录成功 (token: ${preview}...)"
  else
    record_fail "$role_label 登录失败" "$(extract_message "$BODY")"
  fi
}

test_login "管理员" "admin" "password"
test_login "教师" "teacher001" "password"
test_login "学生" "student001" "password"

# -------------------------------------------------
# 模块 2：课程 & 选课
log_section "课程管理"

TIMESTAMP=$(date +%s)
COURSE_CODE="DEMO-$TIMESTAMP"
COURSE_NAME="JavaEE演示课程-$TIMESTAMP"
TEACHER_ID=2
STUDENT_ID=4

COURSE_PAYLOAD=$(cat <<EOF
{
  "courseName": "$COURSE_NAME",
  "courseCode": "$COURSE_CODE",
  "description": "自动化脚本创建的课程 $TIMESTAMP",
  "maxStudents": 60,
  "credit": 4,
  "semester": "2024-2025-1"
}
EOF
)

call_api POST "/course/create?teacherId=$TEACHER_ID" "$COURSE_PAYLOAD"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "创建演示课程"
else
  record_fail "创建演示课程" "$(extract_message "$BODY")"
fi

call_api GET "/course/all" ""
COURSE_ID=$(find_value_by_key "$BODY" "courseCode" "$COURSE_CODE")
COURSE_TOTAL=$(pretty_count "$BODY")
if [ -n "$COURSE_ID" ]; then
  record_pass "课程列表可见 (共 $COURSE_TOTAL 门，演示ID=$COURSE_ID)"
else
  record_fail "无法找到新课程 $COURSE_CODE" "课程总数 $COURSE_TOTAL"
fi

call_api POST "/course/enroll/$COURSE_ID?studentId=$STUDENT_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "学生ID $STUDENT_ID 选课成功"
else
  # 如果已选过，也视为通过
  if echo "$BODY" | grep -q "已选该课程"; then
    record_pass "学生ID $STUDENT_ID 已选该课程 (跳过)"
  else
    record_fail "学生选课失败" "$(extract_message "$BODY")"
  fi
fi

call_api GET "/course/my-courses?studentId=$STUDENT_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  if echo "$BODY" | grep -q "$COURSE_CODE"; then
    record_pass "学生课程列表包含演示课"
  else
    record_fail "学生课程列表未包含演示课" "$(extract_message "$BODY")"
  fi
else
  record_fail "学生课程列表接口异常" "HTTP $HTTP_CODE"
fi

call_api GET "/course/teacher-courses?teacherId=$TEACHER_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "教师课程列表返回 $(pretty_count "$BODY") 门"
else
  record_fail "教师课程列表失败" "HTTP $HTTP_CODE"
fi

# -------------------------------------------------
# 模块 3：作业
log_section "作业管理"

DEADLINE=$(date -u -v+7d +"%Y-%m-%dT%H:%M:%S")
HOMEWORK_PAYLOAD=$(cat <<EOF
{
  "courseId": $COURSE_ID,
  "title": "第1次自动化演练",
  "description": "请提交一段后端API自动化脚本",
  "deadline": "$DEADLINE",
  "totalScore": 100,
  "attachmentUrl": "storage/resources/documents/课件/demo.pdf"
}
EOF
)

call_api POST "/homework/create?teacherId=$TEACHER_ID" "$HOMEWORK_PAYLOAD"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "创建作业成功"
else
  record_fail "创建作业失败" "$(extract_message "$BODY")"
fi

call_api GET "/homework/course/$COURSE_ID" ""
HOMEWORK_ID=$(find_value_by_key "$BODY" "title" "第1次自动化演练")
if [ -n "$HOMEWORK_ID" ]; then
  record_pass "作业列表返回 $(pretty_count "$BODY") 条 (ID=$HOMEWORK_ID)"
else
  record_fail "无法获取新建作业ID" "HTTP $HTTP_CODE"
fi

SUBMIT_PAYLOAD=$(cat <<EOF
{
  "homeworkId": $HOMEWORK_ID,
  "content": "自动化测试脚本已提交",
  "attachmentUrl": "storage/resources/documents/作业/demo-homework.md"
}
EOF
)

call_api POST "/homework/submit?studentId=$STUDENT_ID" "$SUBMIT_PAYLOAD"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "学生提交作业成功"
else
  record_fail "学生提交作业失败" "$(extract_message "$BODY")"
fi

call_api GET "/homework/submissions/$HOMEWORK_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "作业提交列表返回 $(pretty_count "$BODY") 条"
else
  record_fail "查询作业提交失败" "HTTP $HTTP_CODE"
fi

# -------------------------------------------------
# 模块 4：考试全流程
log_section "考试系统"

reset_exam_demo() {
  local demo_sql="$BASE_DIR/back/src/main/resources/demo-exam-data.sql"
  if [ -f "$demo_sql" ] && command -v docker >/dev/null 2>&1 && docker ps --format '{{.Names}}' | grep -q '^fts-mysql$'; then
    if docker exec -i fts-mysql mysql -uroot -p@Xsz041211 < "$demo_sql" >/dev/null 2>&1; then
      echo "  ↺ 已重置 demo 考试数据"
    else
      echo "  ⚠️ 无法加载 demo 考试数据 (docker exec mysql 失败)"
    fi
  else
    echo "  ⚠️ 跳过考试数据重置 (缺少 docker/mysql 或 SQL 文件)"
  fi
}

reset_exam_demo

call_api GET "/exam/paper/list/1" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "试卷列表返回 $(pretty_count "$BODY") 份"
else
  record_fail "获取试卷列表失败" "HTTP $HTTP_CODE"
fi

EXAM_STUDENT=5
START_PAYLOAD='{"examPaperId":999,"studentId":5,"studentName":"演示学生","studentNumber":"20219999"}'
call_api POST "/exam/start" "$START_PAYLOAD"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  EXAM_ID=$(extract_field "$BODY" '.data.id')
  if [ -n "$EXAM_ID" ]; then
    record_pass "开始考试成功 (ID=$EXAM_ID)"
  else
    record_fail "开始考试成功但未返回ID" "$(extract_message "$BODY")"
  fi
else
  record_fail "开始考试失败" "$(extract_message "$BODY")"
fi

call_api GET "/exam/questions/999" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "试卷题目共 $(pretty_count "$BODY") 道"
else
  record_fail "获取试卷题目失败" "HTTP $HTTP_CODE"
fi

ANSWERS_JSON='{"studentExamId":'$EXAM_ID',"answers":[{"questionId":9001,"questionOrder":1,"studentAnswer":"A"},{"questionId":9002,"questionOrder":2,"studentAnswer":"A"},{"questionId":9003,"questionOrder":3,"studentAnswer":"B"},{"questionId":9004,"questionOrder":4,"studentAnswer":"A"},{"questionId":9005,"questionOrder":5,"studentAnswer":"A"},{"questionId":9006,"questionOrder":6,"studentAnswer":"A,B,C,D"},{"questionId":9007,"questionOrder":7,"studentAnswer":"A,B,C,D,E"},{"questionId":9008,"questionOrder":8,"studentAnswer":"A,B,C,D"},{"questionId":9009,"questionOrder":9,"studentAnswer":"A,B,C,D"},{"questionId":9010,"questionOrder":10,"studentAnswer":"A,B,C,D"},{"questionId":9011,"questionOrder":11,"studentAnswer":"true"},{"questionId":9012,"questionOrder":12,"studentAnswer":"false"},{"questionId":9013,"questionOrder":13,"studentAnswer":"true"},{"questionId":9014,"questionOrder":14,"studentAnswer":"false"},{"questionId":9015,"questionOrder":15,"studentAnswer":"false"}]}'

call_api POST "/exam/submit" "$ANSWERS_JSON"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "考试答案提交成功"
else
  record_fail "考试答案提交失败" "$(extract_message "$BODY")"
fi

call_api GET "/exam/result/$EXAM_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  SCORE=$(extract_field "$BODY" '.data.objectiveScore')
  record_pass "考试成绩查询成功 (客观题: ${SCORE})"
else
  record_fail "考试成绩查询失败" "HTTP $HTTP_CODE"
fi

call_api GET "/exam/student/list/$EXAM_STUDENT" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "考试历史记录返回 $(pretty_count "$BODY") 条"
else
  record_fail "考试历史查询失败" "HTTP $HTTP_CODE"
fi

# -------------------------------------------------
# 模块 5：讨论区
log_section "讨论区"

call_api GET "/discussion/list/1" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "当前课程讨论条数 $(pretty_count "$BODY")"
else
  record_fail "获取讨论列表失败" "HTTP $HTTP_CODE"
fi

DISC_PAYLOAD='{"courseId":1,"courseName":"Java企业级开发","title":"[自动化] Spring Boot 问题","content":"自动化脚本示例提问","topicType":"question","authorId":'$STUDENT_ID',"authorName":"脚本学生","authorRole":"STUDENT"}'
call_api POST "/discussion/create" "$DISC_PAYLOAD"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  DISCUSSION_ID=$(extract_field "$BODY" '.data.id')
  if [ -n "$DISCUSSION_ID" ]; then
    record_pass "创建讨论成功 (ID=$DISCUSSION_ID)"
  else
    record_fail "创建讨论成功但无ID" "$(extract_message "$BODY")"
  fi
else
  record_fail "创建讨论失败" "$(extract_message "$BODY")"
fi

REPLY_PAYLOAD='{"discussionId":'$DISCUSSION_ID',"content":"这里是自动化脚本的回答","authorId":2,"authorName":"教师账号","authorRole":"TEACHER"}'
if [ -n "$DISCUSSION_ID" ]; then
  call_api POST "/discussion/reply/create" "$REPLY_PAYLOAD"
  if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
    record_pass "讨论回复成功"
  else
    record_fail "讨论回复失败" "$(extract_message "$BODY")"
  fi

  call_api GET "/discussion/reply/list/$DISCUSSION_ID" ""
  if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
    record_pass "讨论回复列表返回 $(pretty_count "$BODY") 条"
  else
    record_fail "获取讨论回复失败" "HTTP $HTTP_CODE"
  fi
else
  record_fail "讨论回复跳过" "未获取讨论ID"
fi

# -------------------------------------------------
# 模块 6：学习进度
log_section "学习进度"

PROGRESS_PAYLOAD='{"studentId":'$STUDENT_ID',"courseId":'$COURSE_ID',"resourceId":1001,"resourceType":"video","progressPercent":85,"durationSeconds":600,"lastPosition":"00:10:00"}'
call_api POST "/progress/update" "$PROGRESS_PAYLOAD"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "记录学习进度成功"
else
  record_fail "记录学习进度失败" "$(extract_message "$BODY")"
fi

call_api GET "/progress/course/$STUDENT_ID/$COURSE_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "课程学习进度返回 $(pretty_count "$BODY") 条"
else
  record_fail "查询课程进度失败" "HTTP $HTTP_CODE"
fi

call_api GET "/progress/resource/$STUDENT_ID/1001" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "资源学习进度查询成功"
else
  record_fail "资源进度查询失败" "HTTP $HTTP_CODE"
fi

# -------------------------------------------------
# 模块 7：文件预览
log_section "文件预览"

PREVIEW_PAYLOAD='{"viewerId":'$STUDENT_ID',"viewerName":"脚本学生","resourceId":2001,"resourceType":"resource","fileUrl":"storage/resources/documents/课件/demo.pdf","fileType":"pdf","fileSize":2048576,"previewType":"online"}'
call_api POST "/file/preview" "$PREVIEW_PAYLOAD"
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  PREVIEW_ID=$(extract_field "$BODY" '.data.id')
  if [ -n "$PREVIEW_ID" ]; then
    record_pass "记录预览成功 (ID=$PREVIEW_ID)"
  else
    record_fail "记录预览成功但无ID" "$(extract_message "$BODY")"
  fi
else
  record_fail "记录文件预览失败" "$(extract_message "$BODY")"
fi

if [ -n "$PREVIEW_ID" ]; then
  call_api POST "/file/conversion/status" "{\"id\":$PREVIEW_ID,\"status\":\"success\",\"previewUrl\":\"/preview/demo.pdf\"}"
  if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
    record_pass "更新转换状态成功"
  else
    record_fail "更新转换状态失败" "$(extract_message "$BODY")"
  fi
else
  record_fail "更新转换状态跳过" "未获取预览ID"
fi

call_api GET "/file/previews/$STUDENT_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "个人预览记录返回 $(pretty_count "$BODY") 条"
else
  record_fail "查询预览记录失败" "HTTP $HTTP_CODE"
fi

# -------------------------------------------------
# 模块 8：用户信息
log_section "用户信息"

call_api GET "/user/info?userId=$STUDENT_ID" ""
if [ "$HTTP_CODE" = "200" ] && ensure_code_200 "$BODY"; then
  record_pass "用户信息接口可用"
else
  record_fail "用户信息获取失败" "HTTP $HTTP_CODE"
fi

# -------------------------------------------------
# 总结
echo ""
echo "=========================================="
echo "           测试结果汇总"
echo "=========================================="
echo "通过用例: $PASS"
echo "失败用例: $FAIL"
if [ "$FAIL" -gt 0 ]; then
  echo ""
  echo "需要关注的失败步骤:"
  for item in "${FAIL_STEPS[@]}"; do
    summary_line "$item"
  done
  exit 1
else
  echo "🎉 所有自动化步骤执行完成"
  exit 0
fi
