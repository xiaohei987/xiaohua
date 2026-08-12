# 小桦补习班 📱

中小学学习辅导应用，覆盖语文、数学、英语、生物、地理、历史、政治等多学科。

## 项目简介

- **应用名称**：小桦补习班（xiaohua_class）
- **当前版本**：1.0.108+4110
- **架构**：Flutter 移动端（Android） + Spring Boot 后端

## 技术栈

### 前端（frontend/）
- **框架**：Flutter 3.22+ / Dart 3.4+
- **网络**：dio
- **路由**：go_router
- **图表**：fl_chart
- **核心特性**：
  - 自研屏幕内输入法（拼音 QWERTY、T9 九宫格、数字键盘、手写识别）
  - 手写识别基于 HanziLookup 算法，覆盖 9507 个汉字
  - 语音朗读 / 听写（speech_service）
  - 默写/背诵智能匹配（基于 LCS 的 text_matcher）

### 后端（backend/）
- **框架**：Spring Boot + MyBatis-Plus
- **数据库**：MySQL（数据库名 `xiaohua_class`）
- **认证**：Spring Security + JWT
- **AI 能力**：DeepSeek 大模型（题目批改、综合题评分）
- **企业微信**：应用消息推送（任务完成通知、每日报告、家长提醒）

## 功能模块

| 模块 | 说明 |
|------|------|
| 📚 错题本 | 错题收集、智能训练、AI 批改、金币奖励 |
| 📝 题库 | 多学科题库，选择/填空/简答/综合题型 |
| 🎯 挑战 | 课文阅读、知识点闯关 |
| 📖 背诵 | 古诗词/课文默写，智能匹配判分 |
| 📊 分析 | 学习数据可视化、薄弱点分析 |
| 💰 商店 | 金币兑换奖励机制 |
| 💬 企业微信通知 | 家长接收孩子学习报告、任务完成提醒 |

## 目录结构

```
xiaohua/
├── frontend/               # Flutter 前端
│   ├── lib/
│   │   ├── pages/          # 各功能页面
│   │   ├── widgets/        # 可复用组件（含自研输入法）
│   │   ├── services/       # API/存储/语音服务
│   │   ├── data/           # 各学科静态内容
│   │   ├── models/         # 数据模型
│   │   └── utils/          # 工具类（文本匹配、拼音）
│   ├── assets/             # 手写识别字典、拼音字典
│   └── android/            # Android 配置
├── backend/                # Spring Boot 后端
│   └── src/main/java/com/xiaohua/classapp/
│       ├── controller/     # REST 接口
│       ├── service/        # 业务逻辑
│       ├── entity/         # 数据实体
│       ├── mapper/         # MyBatis-Plus Mapper
│       └── config/         # 配置（含企业微信）
├── database/               # 建表与种子数据 SQL
├── tools/                  # 数据导入工具
└── tasks/                  # 产品需求文档（PRD）
```

## 快速开始

### 后端
```bash
cd backend
# 配置数据库（修改 application.yml 或设置环境变量）
# export DB_PASSWORD=你的数据库密码
# export JWT_SECRET=你的JWT密钥
mvn spring-boot:run
# 默认运行在 http://localhost:8080
```

### 前端
```bash
cd frontend
flutter pub get
flutter run
```

> ⚠️ `application.yml` 中的数据库密码已脱敏为占位符，运行前必须通过 `DB_PASSWORD` 环境变量配置真实密码。

## 下载

APK 下载请访问：[Releases](https://gitee.com/xiaoheiyaya/xiaohua/releases)

## 技术说明

- 后端企业微信消息推送不阻塞主流程（`@Async` + 异常内部捕获）
- access_token 采用双重检查锁缓存，提前 5 分钟刷新，过期自动重试
- 前端自研输入法避免系统键盘弹出，保证练习场景的一致性
- 题目选项支持 AI 生成后自动打乱顺序，避免位置偏差
