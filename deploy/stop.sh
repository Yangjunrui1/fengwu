#!/usr/bin/env bash
# 停止脚本：docker compose down（可传 -v 同时删除数据卷）
set -euo pipefail
cd "$(dirname "$0")"
DC="docker compose"
docker compose version >/dev/null 2>&1 || DC="docker-compose"
$DC down "$@"
