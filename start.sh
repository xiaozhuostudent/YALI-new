#!/bin/bash

# JavaEE课程管理系统 - 一键启动脚本

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

PROJECT_DIR=$(cd "$(dirname "$0")" && pwd)
cd "$PROJECT_DIR"

echo -e "${BLUE}🚀 JavaEE课程管理系统 - 一键启动${NC}"
echo "=================================="
echo ""

# 关闭代理(避免端口冲突)
echo -e "${YELLOW}[0/4] 关闭代理设置...${NC}"
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
export NO_PROXY="localhost,127.0.0.1"
echo "✅ 代理已关闭"

# 1. 启动MySQL
echo ""
echo -e "${YELLOW}[1/4] 启动MySQL容器...${NC}"
if docker ps --filter "name=fts-mysql" --format "{{.Status}}" | grep -q "Up"; then
    echo "✅ MySQL已运行"
else
    if docker ps -a --filter "name=fts-mysql" --format "{{.Names}}" | grep -q "fts-mysql"; then
        docker start fts-mysql
        echo "✅ MySQL容器已启动"
    else
        echo -e "${RED}❌ MySQL容器不存在,请先创建${NC}"
        echo "   docker run -d --name fts-mysql -p 3306:3306 -e MYSQL_ROOT_PASSWORD=@Xsz041211 mysql:8.0"
        exit 1
    fi
fi

# 等待MySQL就绪
echo "⏳ 等待MySQL就绪..."
sleep 3

# 2. 启动后端
echo ""
echo -e "${YELLOW}[2/4] 启动后端服务 (Spring Boot)...${NC}"
if lsof -i:8080 > /dev/null 2>&1; then
    echo "⚠️  端口8080已被占用,跳过后端启动"
else
    cd "$PROJECT_DIR/back"
    echo "📦 编译后端项目..."
    ./mvnw clean package -DskipTests -q
    
    echo "🚀 启动Spring Boot..."
    nohup ./mvnw spring-boot:run > "$PROJECT_DIR/backend.log" 2>&1 &
    BACKEND_PID=$!
    echo "✅ 后端已启动 (PID: $BACKEND_PID, 日志: backend.log)"
    
    # 等待后端启动
    echo "⏳ 等待后端就绪..."
    for i in {1..30}; do
        if curl --noproxy '*' -s http://localhost:8080/course/all > /dev/null 2>&1; then
            echo "✅ 后端服务就绪"
            break
        fi
        if [ $i -eq 30 ]; then
            echo -e "${RED}⚠️  后端启动超时,请检查 backend.log${NC}"
        fi
        sleep 2
    done
fi

cd "$PROJECT_DIR"

# 3. 启动前端
echo ""
echo -e "${YELLOW}[3/4] 启动前端服务 (Vite)...${NC}"
if lsof -i:3000 > /dev/null 2>&1; then
    echo "⚠️  端口3000已被占用,跳过前端启动"
else
    cd "$PROJECT_DIR/front"
    
    # 检查依赖
    if [ ! -d "node_modules" ]; then
        echo "📦 安装前端依赖..."
        npm install
    fi
    
    echo "🚀 启动Vite开发服务器..."
    nohup npm run dev > "$PROJECT_DIR/frontend.log" 2>&1 &
    FRONTEND_PID=$!
    echo "✅ 前端已启动 (PID: $FRONTEND_PID, 日志: frontend.log)"
    
    # 等待前端启动
    echo "⏳ 等待前端就绪..."
    for i in {1..20}; do
        if curl -s http://localhost:3000 > /dev/null 2>&1; then
            echo "✅ 前端服务就绪"
            break
        fi
        if [ $i -eq 20 ]; then
            echo -e "${RED}⚠️  前端启动超时,请检查 frontend.log${NC}"
        fi
        sleep 2
    done
fi

cd "$PROJECT_DIR"

# 4. 验证Piston API
echo ""
echo -e "${YELLOW}[4/4] 验证Piston代码执行API...${NC}"
PISTON_COUNT=$(curl -s https://emkc.org/api/v2/piston/runtimes 2>/dev/null | jq -r 'length' 2>/dev/null)
if [ "$PISTON_COUNT" -gt 0 ]; then
    echo "✅ Piston API正常 (支持 $PISTON_COUNT 种语言)"
else
    echo -e "${YELLOW}⚠️  Piston API响应异常,但不影响其他功能${NC}"
fi

echo ""
echo "=================================="
echo -e "${GREEN}✅ 系统启动完成!${NC}"
echo "=================================="
echo ""
echo -e "${BLUE}📱 访问地址:${NC}"
echo "   🌐 前端: http://localhost:3000"
echo "   🔌 后端: http://localhost:8080/api"
echo ""
echo -e "${BLUE}👤 测试账号:${NC}"
echo "   🔑 管理员: admin / password"
echo "   👨‍🏫 教师:   teacher / password"
echo "   🎓 学生:   student / password"
echo "   🎓 学生2:  student001 / password"
echo ""
echo -e "${BLUE}💻 功能模块:${NC}"
echo "   • 课程管理: 选课、退课、课程列表"
echo "   • 作业系统: 发布作业、提交作业、批改"
echo "   • 在线考试: 题库练习、模拟考试、自动评分"
echo "   • 实验环境: 在线代码编辑器 (87种语言)"
echo "   • 讨论区:   课程讨论、问答互动"
echo "   • 资源库:   课件、视频、文档管理"
echo ""
echo -e "${BLUE}🧪 快速体验代码执行:${NC}"
echo "   1. 访问 http://localhost:3000"
echo "   2. 登录: student / password"
echo "   3. 导航: 实验管理 → 开始实验"
echo "   4. 选择语言: Python/Java/C++/C 等87种"
echo "   5. 编写代码 → 点击运行 → 查看结果"
echo ""
echo -e "${BLUE}📊 服务状态:${NC}"
echo -n "   MySQL:  "
docker ps --filter "name=fts-mysql" --format "{{.Status}}" | head -1
echo -n "   后端:   "
if lsof -i:8080 > /dev/null 2>&1; then echo -e "${GREEN}运行中${NC}"; else echo -e "${RED}未运行${NC}"; fi
echo -n "   前端:   "
if lsof -i:3000 > /dev/null 2>&1; then echo -e "${GREEN}运行中${NC}"; else echo -e "${RED}未运行${NC}"; fi
echo ""
echo -e "${BLUE}📝 日志文件:${NC}"
echo "   后端日志: tail -f $PROJECT_DIR/backend.log"
echo "   前端日志: tail -f $PROJECT_DIR/frontend.log"
echo ""
echo -e "${BLUE}🛑 停止服务:${NC}"
echo "   pkill -f 'spring-boot:run' && pkill -f 'vite'"
echo ""
echo "=================================="
