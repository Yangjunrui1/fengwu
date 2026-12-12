# 一键部署（Docker）

<!-- 部署说明：目录结构、启动步骤、访问地址、端口与常见问题 -->

`mysql + redis + app(jar)`，用于任务 5.3 的 Docker 化交付。

## 目录

```
deploy/
├── Dockerfile
├── docker-compose.yml
├── .env.example          # 复制为 .env
├── docker-compose.yml
├── start.sh / stop.sh
├── fengwu-backend-1.0.0.jar   # 由 mvnw package 产生（不入库）
└── mysql/init/
    ├── 01-schema.sql
    └── 02-data.sql
```

## 步骤

```bash
# 0. 构建 jar
cd ../fengwu-backend && ./mvnw -DskipTests clean package
cp target/fengwu-backend-1.0.0.jar ../deploy/

# 1. 准备环境变量
cd ../deploy && cp .env.example .env    # 按需改密码

# 2. 一键启动
./start.sh

# 3. 验证
docker compose ps
curl http://127.0.0.1:8080/api/public/overview
docker compose exec mysql mysql -ufengwu -pfengwu123 -e "use fengwu_site; show tables;"

# 4. 停止（加 -v 会删数据卷，重新初始化 SQL）
./stop.sh
```

## 访问地址

| 服务 | 地址 | 说明 |
|---|---|---|
| 前台网站 | http://127.0.0.1/ | nginx 托管前端 + 反向代理 /api |
| 后端接口 | http://127.0.0.1:8080/api | 直接访问 JSON |
| MySQL | 127.0.0.1:3307 | 用户 fengwu / fengwu123，库 fengwu_site |
| Redis | 127.0.0.1:6380 | 预留，当前业务未使用 |

局域网内其它设备访问：`http://<本机IP>/`（如 http://10.4.125.41/）。

演示账号：`admin/admin123`（管理后台）、`merchant1/merchant123`（商家）、`user1/user123`（用户）。

## 说明

- 宿主机端口：app `8080`、mysql `3307`（避免与本机 3306 冲突）、redis `6380`。
- 初始化 SQL 只在 mysql 数据卷为空时执行；改过脚本后需 `./stop.sh -v` 再启动。
- 后端当前**未使用 Redis**（无相关依赖），该服务按任务书形态纳入编排，预留作缓存/验证码。
- 生产环境请替换 `.env` 中的 `JWT_SECRET` 与数据库口令。
