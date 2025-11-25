#!/bin/bash

# 在线代码编辑器功能演示脚本
# 测试Piston API和前端集成

set -e

echo "============================================"
echo "  在线代码编辑器 - Piston API 测试"
echo "============================================"
echo ""

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 测试1: Piston API连通性
echo -e "${BLUE}[1/5] 测试Piston API连通性...${NC}"
PISTON_RESPONSE=$(curl -s https://emkc.org/api/v2/piston/runtimes | jq -r 'length')
if [ "$PISTON_RESPONSE" -gt 0 ]; then
    echo -e "${GREEN}✓ Piston API正常 (支持 $PISTON_RESPONSE 种语言)${NC}"
else
    echo -e "${YELLOW}✗ Piston API不可用${NC}"
fi
echo ""

# 测试2: Python代码执行
echo -e "${BLUE}[2/5] 测试Python代码执行...${NC}"
PYTHON_RESULT=$(curl -s -X POST https://emkc.org/api/v2/piston/execute \
  -H "Content-Type: application/json" \
  -d '{
    "language": "python",
    "version": "*",
    "files": [{"content": "print(\"Hello from Piston!\")"}]
  }' | jq -r '.run.output')

if [ -n "$PYTHON_RESULT" ]; then
    echo -e "${GREEN}✓ Python执行成功${NC}"
    echo "输出: $PYTHON_RESULT"
else
    echo -e "${YELLOW}✗ Python执行失败${NC}"
fi
echo ""

# 测试3: Java代码执行
echo -e "${BLUE}[3/5] 测试Java代码执行...${NC}"
JAVA_CODE='public class Main { public static void main(String[] args) { System.out.println("Hello Java!"); } }'
JAVA_RESULT=$(curl -s -X POST https://emkc.org/api/v2/piston/execute \
  -H "Content-Type: application/json" \
  -d "{
    \"language\": \"java\",
    \"version\": \"*\",
    \"files\": [{\"content\": \"$JAVA_CODE\"}]
  }" | jq -r '.run.output')

if [ -n "$JAVA_RESULT" ]; then
    echo -e "${GREEN}✓ Java执行成功${NC}"
    echo "输出: $JAVA_RESULT"
else
    echo -e "${YELLOW}✗ Java执行失败${NC}"
fi
echo ""

# 测试4: C++代码执行
echo -e "${BLUE}[4/5] 测试C++代码执行...${NC}"
CPP_RESULT=$(curl -s -X POST https://emkc.org/api/v2/piston/execute \
  -H "Content-Type: application/json" \
  -d '{
    "language": "cpp",
    "version": "*",
    "files": [{"content": "#include <iostream>\nint main() { std::cout << \"Hello C++!\" << std::endl; return 0; }"}]
  }' | jq -r '.run.output')

if [ -n "$CPP_RESULT" ]; then
    echo -e "${GREEN}✓ C++执行成功${NC}"
    echo "输出: $CPP_RESULT"
else
    echo -e "${YELLOW}✗ C++执行失败${NC}"
fi
echo ""

# 测试5: 前端服务检查
echo -e "${BLUE}[5/5] 检查前端服务状态...${NC}"
if curl -s http://localhost:3000 > /dev/null; then
    echo -e "${GREEN}✓ 前端服务运行中 (http://localhost:3000)${NC}"
else
    echo -e "${YELLOW}✗ 前端服务未启动${NC}"
    echo "  请运行: cd front && npm run dev"
fi
echo ""

# 显示支持的语言
echo -e "${BLUE}支持的编程语言 (部分):${NC}"
curl -s https://emkc.org/api/v2/piston/runtimes | jq -r '.[:15] | .[] | "  - \(.language) \(.version)"'
echo ""

# 使用说明
echo "============================================"
echo -e "${GREEN}使用说明:${NC}"
echo "1. 访问: http://localhost:3000"
echo "2. 登录: student / password"
echo "3. 导航: 实验管理 → 开始实验"
echo "4. 选择语言,编写代码,点击'运行代码'"
echo ""
echo -e "${GREEN}API端点:${NC}"
echo "  - Piston API: https://emkc.org/api/v2/piston"
echo "  - 提交代码: POST /execute"
echo "  - 语言列表: GET /runtimes"
echo ""
echo -e "${GREEN}技术特性:${NC}"
echo "  ✓ 50+编程语言支持"
echo "  ✓ 完全免费,无需注册"
echo "  ✓ macOS完美兼容"
echo "  ✓ 智能降级机制"
echo "============================================"
