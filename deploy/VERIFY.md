# Docker 部署验证记录（2026-12-11）

<!-- 部署验证记录：实测输出、容器状态、接口与数据库校验、问题排查表 -->

环境：Ubuntu 24.04，Docker 29.1.3，Docker Compose 2.40.3

## 1. 一键启动

```bash
$ cd deploy && ./start.sh
 Container fengwu-redis  Healthy
 Container fengwu-mysql  Healthy
 Container fengwu-app    Started
==> 等待后端就绪
==> 后端已就绪
```

## 2. 容器状态

```bash
$ docker compose ps
NAME           IMAGE            SERVICE   STATUS                   PORTS
fengwu-app     fengwu-app       app       Up (healthy)             0.0.0.0:8080->8080/tcp
fengwu-mysql   mysql:8.0        mysql     Up (healthy)             0.0.0.0:3307->3306/tcp
fengwu-redis   redis:7-alpine   redis     Up (healthy)             0.0.0.0:6380->6379/tcp
```

## 3. 接口

```bash
$ curl -s http://127.0.0.1:8080/api/public/overview
{"code":200,"message":"success","data":{"products":25,"shops":5,"reviews":74,"categories":5}}

$ curl -s -X POST http://127.0.0.1:8080/api/auth/login \
    -H 'Content-Type: application/json' \
    -d '{"username":"admin","password":"admin123"}'
{"code":200,"message":"success","data":{"token":"eyJhbGciOiJIUzI1NiJ9..."}}
```

## 4. 数据库（容器内 mysql）

```bash
$ docker exec fengwu-mysql mysql -ufengwu -pfengwu123 -e \
    'use fengwu_site; show tables;' | wc -l
14

$ docker exec fengwu-mysql mysql -ufengwu -pfengwu123 -e \
    'use fengwu_site; select count(*) from products;'
25

$ docker exec fengwu-mysql mysql --default-character-set=utf8mb4 -ufengwu -pfengwu123 -e \
    'use fengwu_site; select name from products limit 2;'
宋莲双面绣书签
东京梦华丝巾
```

## 5. 遇到的问题与处理

| 现象 | 原因 | 处理 |
|---|---|---|
| 拉取 `mysql:8.0` 超时 | 国内访问 docker.io 受限 | 使用镜像源 `docker.m.daocloud.io` 拉取后重打标签 |
| 数据库内中文乱码（`å®‹èŽ²…`） | 容器 `LANG` 未设置，初始化时 `character_set_client=latin1`，UTF-8 被当作 latin1 二次编码 | 初始化 SQL 首行加 `SET NAMES utf8mb4;`，compose 增加 `LANG: C.UTF-8`，`docker compose down -v` 重新初始化 |
| 宿主机 8080/3306 被占 | 本机已有 MySQL 与开发服务 | mysql 映射到 3307、redis 6380 |
| `docker ps` 提示 permission denied | 新加 docker 组未在当前会话生效 | `start.sh` 自动切组；或 `sg docker -c "..."` / 重新登录 |
| 页面商品图显示破图、控制台 403 | 静态文件权限为 600，容器内 nginx 非 root 读不到 | `chmod -R a+rX fengwu-frontend/dist`（`start.sh` 已自动执行） |
