# YellowBear Notebook

一个基于 Vue 3 + Express 的笔记应用，支持题目录入、查看和管理。

## 项目结构

```
YellowBear Notebook/
├── backend/           # 后端服务 (Express + MySQL)
│   ├── config/        # 配置文件
│   ├── controllers/   # 控制器
│   ├── middleware/    # 中间件
│   ├── models/        # 数据模型
│   ├── routes/        # 路由
│   ├── services/      # 服务层
│   └── app.js         # 入口文件
├── frontend/          # 前端应用 (Vue 3 + Vite)
│   ├── src/           # 源代码
│   └── dist/          # 构建产物
├── database/          # 数据库初始化脚本
├── server/            # 部署包 (已构建的前后端)
└── README.md
```

## 环境要求

- **Node.js**: >= 18.0.0
- **MySQL**: >= 8.0

## 功能特性

- 用户注册和登录
- 题目录入和管理（支持选择学科：语文、数学、英语、物理、化学、生物、地理、历史、政治）
- 问题答案和笔记记录
- 企业微信每日提醒通知

## 快速开始

### 1. 初始化数据库

```bash
mysql -u root -p < database/init.sql
```

### 2. 配置后端

编辑 `backend/.env` 文件：

```env
# 数据库配置
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=你的数据库密码
DB_NAME=yellowbear_notebook

# JWT 密钥
JWT_SECRET=你的JWT密钥

# 服务器端口
PORT=3000

# 企业微信配置
WECHAT_CORP_ID=你的企业ID
WECHAT_CORP_SECRET=你的应用Secret
WECHAT_AGENT_ID=你的应用AgentId
```

### 3. 启动服务

```bash
# 后端
cd backend
npm install
npm start

# 前端 (新终端)
cd frontend
npm install
npm run dev
```

访问 http://localhost:5173

## 打包部署

```bash
cd frontend
npm run build
```

构建产物在 `frontend/dist/`，可部署到任意静态托管服务。

后端使用 PM2 部署：

```bash
cd backend
npm install
pm2 start app.js
```

## API 接口

| 接口 | 方法 | 描述 |
|------|------|------|
| `/api/health` | GET | 健康检查 |
| `/api/auth/register` | POST | 用户注册 |
| `/api/auth/login` | POST | 用户登录 |
| `/api/questions` | GET | 获取问题列表 |
| `/api/questions` | POST | 创建问题 |
| `/api/questions/:id` | GET | 获取问题详情 |
| `/api/questions/:id` | PUT | 更新问题 |
| `/api/questions/:id` | DELETE | 删除问题 |
| `/api/test/wechat` | GET | 测试企业微信通知 |

## 常见问题

### 1. 数据库连接失败

- 确认 MySQL 服务已启动
- 检查 `.env` 中的数据库配置是否正确

### 2. 企业微信通知不生效

- 检查企业微信配置是否正确
- 确认 WECHAT_CORP_ID、WECHAT_CORP_SECRET、WECHAT_AGENT_ID 都已配置
