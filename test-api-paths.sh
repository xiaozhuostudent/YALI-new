#!/bin/bash

# API路径验证脚本 - 测试所有前后端接口
BASE_URL="http://localhost:8080"

echo "========================================="
echo "  前后端API路径验证测试"
echo "========================================="
echo ""

# 测试结果统计
PASSED=0
FAILED=0

# 测试函数
test_api() {
    local method=$1
    local path=$2
    local data=$3
    local expected_code=$4
    local description=$5
    
    echo "测试: $description"
    echo "路径: $method $path"
    
    if [ "$method" == "GET" ]; then
        response=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL$path")
    else
        response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL$path" \
            -H "Content-Type: application/json" \
            -d "$data")
    fi
    
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')
    
    if [ "$http_code" == "$expected_code" ] || [ "$http_code" == "200" ] || [ "$http_code" == "201" ]; then
        echo "✅ 通过 (HTTP $http_code)"
        ((PASSED++))
    else
        echo "❌ 失败 (HTTP $http_code, 期望: $expected_code)"
        echo "响应: $body"
        ((FAILED++))
    fi
    echo ""
}

echo "=== 1. 课程相关接口 ==="
test_api "GET" "/course/all" "" "200" "获取所有课程"
test_api "GET" "/course/my-courses?studentId=1" "" "200" "学生获取我的课程"
test_api "GET" "/course/teacher-courses?teacherId=1" "" "200" "教师获取课程"

echo "=== 2. 作业相关接口 ==="
test_api "GET" "/homework/course/1" "" "200" "获取课程作业列表"
test_api "GET" "/homework/my-submissions?studentId=1" "" "200" "获取学生作业提交"
test_api "GET" "/homework/submissions/1" "" "200" "获取作业提交列表"

echo "=== 3. 考试相关接口 ==="
test_api "GET" "/exam/paper/list/1" "" "200" "获取课程试卷列表"
test_api "GET" "/exam/student/list/1" "" "200" "获取学生考试记录"
test_api "GET" "/exam/questions/999" "" "200" "获取考试题目(demo)"
test_api "GET" "/exam/question/list/1" "" "200" "获取课程题库"

echo "=== 4. 讨论区接口 ==="
test_api "GET" "/discussion/list/1" "" "200" "获取课程讨论列表"
test_api "GET" "/discussion/reply/list/1" "" "200" "获取讨论回复"

echo "=== 5. 学习进度接口 ==="
test_api "GET" "/progress/course/1/1" "" "200" "获取课程学习进度"
test_api "GET" "/progress/resource/1/1" "" "200" "获取资源学习进度"

echo "=== 6. 用户相关接口 ==="
test_api "GET" "/user/info?userId=1" "" "200" "获取用户信息"

echo "========================================="
echo "  测试结果汇总"
echo "========================================="
echo "通过: $PASSED"
echo "失败: $FAILED"
echo "总计: $((PASSED + FAILED))"
echo ""

if [ $FAILED -eq 0 ]; then
    echo "🎉 所有接口测试通过！"
    exit 0
else
    echo "⚠️  有 $FAILED 个接口测试失败，请检查后端实现"
    exit 1
fi
