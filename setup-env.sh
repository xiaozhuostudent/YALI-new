#!/bin/bash
# 项目环境配置脚本 - 关闭代理,避免端口冲突

echo "🔧 正在配置项目环境..."

# 关闭所有代理设置
unset http_proxy
unset https_proxy
unset HTTP_PROXY
unset HTTPS_PROXY
unset all_proxy
unset ALL_PROXY
unset no_proxy
unset NO_PROXY







echo "✅ 代理已关闭"
echo ""
echo "📋 当前代理状态:"
echo "  http_proxy: ${http_proxy:-未设置}"
echo "  https_proxy: ${https_proxy:-未设置}"
echo ""

# 检查服务状态
echo "🔍 检查服务状态..."

# MySQL
if docker ps --filter "name=fts-mysql" --format "{{.Status}}" | grep -q "Up"; then
    echo "✅ MySQL: 运行中 (端口 3306)"
else
    echo "❌ MySQL: 未运行"
fi

# 后端
if lsof -iTCP:8080 -sTCP:LISTEN >/dev/null 2>&1; then
    echo "✅ 后端: 运行中 (端口 8080)"
else
    echo "❌ 后端: 未运行"
fi

# 前端
if lsof -iTCP:3000 -sTCP:LISTEN >/dev/null 2>&1; then
    echo "✅ 前端: 运行中 (端口 3000)"
else
    echo "❌ 前端: 未运行"
fi

echo ""
echo "💡 使用方式:"
echo "  source ./setup-env.sh    # 在当前shell生效"
echo ""
echo "🚀 快速启动:"
echo "  cd back && ./mvnw spring-boot:run &  # 启动后端"
echo "  cd front && npm run dev               # 启动前端"
echo ""
echo "🌐 访问地址:"
echo "  前端: http://localhost:3000"
echo "  后端: http://localhost:8080"
echo ""
