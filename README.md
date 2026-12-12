# 汴京风物集 · 开封特色产品交易平台

<!-- README：项目简介、技术栈、功能清单、数据库说明、快速开始与演示账号 -->

> 一城宋韵，半城烟火。把开封的非遗手作、宋韵文创与市井甜香，装进一个可以逛、可以买、可以细看产地的线上风物市集。

基于 **Spring Boot + Vue 3** 的前后端分离项目，包含游客 / 用户 / 商家 / 管理员四类角色，
覆盖「浏览 → 收藏 → 购物车 → 下单 → 支付 → 发货 → 收货 → 评价 → 回复」的完整交易闭环。

![首页 · 白日](docs/screenshots/home-day.jpg)

## 目录

- [项目特色](#项目特色)
- [界面一览](#界面一览)
- [技术栈](#技术栈)
- [功能清单](#功能清单)
- [数据库设计](#数据库设计)
- [快速开始](#快速开始)
- [演示账号](#演示账号)
- [目录结构](#目录结构)
- [说明](#说明)

## 项目特色

**① 宋版书式的视觉语言**
楷体题写标题、宋体正文，绢纸颗粒底纹、四周双边书框、鱼尾分隔与窗棂檐口；
墨色夜版（州桥夜市）与米绢日版（白日）可随时切换。

**② 汴河手绘地图**
首页纯手写 SVG 的汴河两岸地图：黄河、城墙、街巷、舟柳俱全，
点「龙亭」「铁塔」「朱仙镇」等地标，即可筛出那一片产地的风物。

**③ 有来处的商品**
每件商品都带产地、工艺、包装说明与「风物记」长文，
卡片左下角盖一枚的产地小印（朱仙 / 龙亭 / 鼓楼 / 书店 / 顺河 / 汴梁）。

**④ 真实可追溯的评价**
评价与已完成订单绑定（`reviews.order_item_id` 唯一约束），
详情页给出评分总览与 1–5 星分布条，部分评价带掌柜回复。

## 界面一览

| 风物市集 | 商品详情 |
|---|---|
| ![市集](docs/screenshots/products.jpg) | ![详情](docs/screenshots/detail.jpg) |

| 汴河地图 | 夜间模式 |
|---|---|
| ![地图](docs/screenshots/city-map.jpg) | ![夜色](docs/screenshots/home-night.jpg) |

| 评价区 |
|---|
| ![评价](docs/screenshots/reviews.jpg) |

## 技术栈

| 层 | 选型 |
|---|---|
| 后端 | Java 17、Spring Boot 4.2（Web MVC）、Spring JDBC（JdbcTemplate）、Bean Validation |
| 鉴权 | 自研 JWT + 拦截器（无状态），BCrypt 密码哈希 |
| 数据库 | MySQL 8（14 张表，utf8mb4） |
| 前端 | Vue 3（`<script setup>`）、Vue Router、Pinia、Axios、Vite |
| 样式 | 原生 CSS + CSS 变量双主题，无 UI 框架依赖 |
| 图形 | 手写 SVG（印章、汴河地图、窗棂、节气卡） |

## 功能清单

**游客**

- 首页：轮播、分类、汴河地图、今日节气与时令推荐
- 市集：关键词 / 分类 / 五种排序筛选，分页
- 商品详情：产地、工艺、包装、评价与评分分布
- 白日 / 夜市主题切换

**注册用户（USER）**

- 注册、登录、个人资料
- 收藏、购物车（增删改查）
- 收货地址管理
- 下单、支付（模拟）、取消、确认收货
- 对已购买商品发表评价（一单一评）

**商家（MERCHANT）**

- 商家入驻申请（管理员审核）
- 店铺信息维护
- 商品发布、编辑、提交审核
- 订单发货
- 评价回复

**管理员（ADMIN）**

- 平台看板（商品 / 订单 / 用户 / 评价统计）
- 商家入驻审核、商品审核
- 用户管理（启用 / 禁用）
- 评价管理（显示 / 隐藏）
- 分类管理

## 数据库设计

14 张表：

`users` `categories` `shops` `merchant_applies` `products` `cart_items`
`favorites` `addresses` `orders` `order_items` `payment_records` `reviews`
`banners` `operation_logs`

关系主线：

```
users ─┬─ shops ── products ── order_items ── reviews
       ├─ cart_items / favorites / addresses
       └─ orders ── payment_records
```

## 快速开始

### 环境要求

- JDK 17+
- Maven 3.9+（仓库自带 `mvnw`）
- Node.js 18+
- MySQL 8+

### 1. 建库并导入结构与种子数据

```bash
mysql -u root -p -e "CREATE DATABASE fengwu_site DEFAULT CHARSET utf8mb4;"
mysql -u root -p fengwu_site < fengwu-backend/src/main/resources/db/schema.sql
mysql -u root -p fengwu_site < fengwu-backend/src/main/resources/db/data.sql
```

种子数据包含 **25 件商品、5 家店铺、74 条评价**（对应已完成订单）与 5 个分类。

### 2. 启动后端

默认连接 `127.0.0.1:3306/fengwu_site`，账号密码可用环境变量覆盖：

```bash
cd fengwu-backend
DB_USERNAME=fengwu DB_PASSWORD=fengwu123 ./mvnw spring-boot:run
```

服务地址 `http://127.0.0.1:8080`，接口统一前缀 `/api`。

### 3. 启动前端

```bash
cd fengwu-frontend
npm install
npm run dev
```

访问 `http://127.0.0.1:5173`（`/api` 已代理到 8080）。

首次启动时后端会初始化演示账号（已存在则跳过）。

## 演示账号

| 角色 | 用户名 | 密码 | 说明 |
|---|---|---|---|
| 管理员 | `admin` | `admin123` | 平台管理后台 |
| 商家 | `merchant1` | `merchant123` | 汴绣山房 |
| 商家 | `merchant2` | `merchant123` | 朱仙镇年画铺 |
| 商家 | `merchant3` | `merchant123` | 东京食礼局 |
| 商家 | `guanci` | `merchant123` | 官瓷坊 |
| 用户 | `user1` | `user123` | 普通用户 |
| 用户 | `user3` … `user12` | `user123` | 评价数据中的买家 |

## 目录结构

```
fengwu/
├── fengwu-backend/             # Spring Boot 服务端
│   ├── src/main/java/com/kaifeng/fengwu/
│   │   ├── common/             # 统一响应、异常、分页
│   │   ├── config/             # Web 配置、密码编码器
│   │   ├── controller/         # 认证、商品、购物车、订单、商家、管理
│   │   ├── security/           # JWT 与登录拦截器
│   │   └── DemoDataInitializer.java
│   └── src/main/resources/
│       ├── application.yaml
│       └── db/{schema.sql,data.sql}
├── fengwu-frontend/            # Vue 3 客户端
│   └── src/
│       ├── api/                # Axios 封装与拦截器
│       ├── components/         # 站头、卡片、地图、节气、窗棂
│       ├── views/              # 首页、市集、详情、购物车、订单、后台…
│       ├── stores/             # Pinia
│       ├── utils/              # 年画色板
│       └── style.css           # 双主题与宋版书版式
├── docs/screenshots/           # README 截图
└── README.md
```

## 说明

- **数据为课程演示数据**：支付、物流、商家审核均为模拟流程，不构成真实交易。
- **图片来源**：商品与店铺图片来自公开网络素材，仅用于课程演示，来源清单见
  `fengwu-frontend/public/assets/photos/SOURCES.tsv`；如需商用请替换为自有素材。
- **配置**：`application.yaml` 中的数据库口令与 JWT 密钥为本地开发默认值，
  生产环境请通过 `DB_USERNAME` / `DB_PASSWORD` / `JWT_SECRET` 环境变量覆盖。
- 本项目为课程设计实习作品（Java Web 应用开发），不作商业用途。
