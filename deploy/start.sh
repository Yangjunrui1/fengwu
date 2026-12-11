#!/usr/bin/env bash
# 一键启动：mysql + redis + app
set -euo pipefail
cd "$(dirname "$0")"

[ -f .env ] || { cp .env.example .env; echo "已生成 .env，请按需修改后重跑"; exit 1; }
[ -f fengwu-backend-1.0.0.jar ] || { echo "缺少 jar：请先执行 cd ../fengwu-backend && ./mvnw -DskipTests package 并复制到本目录"; exit 1; }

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
echo "接口示例: curl http://127.0.0.1:8080/api/public/overview"
echo "演示账号: admin/admin123  merchant1/merchant123  user1/user123"
