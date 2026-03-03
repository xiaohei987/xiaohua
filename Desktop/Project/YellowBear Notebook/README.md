# YellowBear Notebook

一个基于 Vue 3 + Express 的全栈笔记应用，支持题目录入、查看、管理和每日提醒通知。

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
│   │   ├── api/       # API 请求
│   │   ├── components/# 组件
│   │   ├── router/    # 路由配置
│   │   ├── stores/    # Pinia 状态管理
│   │   └── views/     # 页面视图
│   └── dist/          # 构建产物
├── database/          # 数据库初始化脚本
└── README.md
```

## 功能特性

- **用户系统**：注册、登录、JWT 认证
- **题目管理**：创建、查看、编辑、删除题目
- **学科分类**：语文、数学、英语、物理、化学、生物、地理、历史、政治
- **答案笔记**：记录题目答案和笔记
- **每日提醒**：企业微信推送每日学习提醒
- **安全验证**：
  - 登录失败显示错误提示不刷新页面
  - 后端验证 token 时检查用户是否存在于数据库

## 技术栈

### 后端
- Node.js + Express
- MySQL + mysql2
- JWT 认证
- bcryptjs 密码加密
- node-cron 定时任务
- 企业微信 API

### 前端
- Vue 3 + Composition API
- Vite 构建工具
- Pinia 状态管理
- Vue Router
- Axios

## 环境要求

- **Node.js**: >= 18.0.0
- **MySQL**: >= 8.0
- **Java**: >= 17 (Android 构建需要)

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

# 企业微信配置（可选，用于每日提醒）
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

## 开发命令

### 后端
```bash
cd backend
npm install          # 安装依赖
npm start            # 生产模式运行
npm run dev          # 开发模式运行
```

### 前端
```bash
cd frontend
npm install          # 安装依赖
npm run dev          # 开发模式运行
npm run build        # 构建生产版本
npm run android      # 构建 Android APK
```

## API 接口

| 接口 | 方法 | 描述 |
|------|------|------|
| `/api/health` | GET | 健康检查 |
| `/api/auth/register` | POST | 用户注册 |
| `/api/auth/login` | POST | 用户登录 |
| `/api/auth/profile` | GET | 获取用户信息 |
| `/api/questions` | GET | 获取问题列表 |
| `/api/questions` | POST | 创建问题 |
| `/api/questions/:id` | GET | 获取问题详情 |
| `/api/questions/:id` | PUT | 更新问题 |
| `/api/questions/:id` | DELETE | 删除问题 |
| `/api/questions/today` | GET | 获取今日答题状态 |
| `/api/test/wechat` | GET | 测试企业微信通知 |

## Android 构建

```bash
cd frontend

# 配置 Android SDK 路径
# 编辑 android/local.properties:
# sdk.dir=C:\\Android\\Sdk

npm run android
```

APK 输出位置：`frontend/android/app/build/outputs/apk/debug/app-debug.apk`

## 常见问题

### 1. 数据库连接失败

- 确认 MySQL 服务已启动
- 检查 `backend/.env` 中的数据库配置是否正确

### 2. 企业微信通知不生效

- 检查企业微信配置是否正确
- 确认 WECHAT_CORP_ID、WECHAT_CORP_SECRET、WECHAT_AGENT_ID 都已配置
- 确认企业微信应用可见范围包含接收通知的用户

### 3. 登录失败但页面刷新

- 检查前端 `frontend/src/api/index.js` 中的响应拦截器配置
- 确保登录请求返回 401 时不会触发页面跳转

## 许可证

MIT
