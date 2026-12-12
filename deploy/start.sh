#!/usr/bin/env bash
# 一键启动脚本：自动切 docker 组、检查 jar、构建前端、拉起容器并等待就绪
set -euo pipefail
cd "$(dirname "$0")"

# 当前会话可能还没加载 docker 组权限：自动用 sg 切组重跑自身
if ! docker info >/dev/null 2>&1; then
  if command -v sg >/dev/null 2>&1 &&      getent group docker 2>/dev/null | awk -F: '{print $4}' | tr ',' '\n' | grep -qx "$(id -un)"; then
    echo "==> 当前会话未加载 docker 组权限，自动切换后重试"
    exec sg docker -c "$(printf '%q ' "$0" "$@")"
  fi
  echo "无法访问 Docker（permission denied）：请重新登录，或执行 sg docker -c './start.sh'" >&2
  exit 1
fi

[ -f .env ] || { cp .env.example .env; echo "已生成 .env，请按需修改后重跑"; exit 1; }
[ -f fengwu-backend-1.0.0.jar ] || { echo "缺少 jar：请先执行 cd ../fengwu-backend && ./mvnw -DskipTests package 并复制到本目录"; exit 1; }

# 前端 dist 不存在时自动构建（首次）
if [ ! -f ../fengwu-frontend/dist/index.html ]; then
  echo "==> 未找到前端产物，开始构建"
  ( cd ../fengwu-frontend && { [ -d node_modules ] || npm install; } && npm run build ) \
    || { echo "前端构建失败，请手动执行 cd ../fengwu-frontend && npm install && npm run build"; exit 1; }
fi

# 静态资源需对容器内 nginx 用户可读，否则图片 403（破图）
chmod -R a+rX ../fengwu-frontend/dist 2>/dev/null || true

DC="docker compose"
command -v docker >/dev/null || { echo "未检测到 docker，请先安装 Docker"; exit 1; }
docker compose version >/dev/null 2>&1 || DC="docker-compose"

echo "==> 构建并启动容器"
$DC up -d --build

echo "==> 等待后端就绪"
for i in $(seq 1 40); do
  if curl -fsS http://127.0.0.1:8080/api/public/overview >/dev/null 2>&1; then
    echo "==> 后端已就绪"; break
  fi
  sleep 3
done

$DC ps
echo
echo "网页: http://127.0.0.1/          （前端 + 接口，80 端口）"
echo "接口: http://127.0.0.1:8080/api/public/overview"
echo "演示账号: admin/admin123  merchant1/merchant123  user1/user123"
