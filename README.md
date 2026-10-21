# 小桦补习班 📱

中小学学习辅导应用，覆盖语文、数学、英语、生物、地理、历史、政治等多学科。

## 项目简介

- **应用名称**：小桦补习班（xiaohua_class）
- **当前版本**：1.0.141+4143
- **架构**：Flutter 移动端（Android） + Spring Boot 后端

## 技术栈

### 前端（src/frontend/）
- **框架**：Flutter 3.22+ / Dart 3.4+
- **网络**：dio
- **路由**：go_router
- **图表**：fl_chart
- **核心特性**：
  - 自研屏幕内输入法（拼音 QWERTY、T9 九宫格、数字键盘、手写识别）
  - 手写识别基于 HanziLookup 算法，覆盖 9507 个汉字
  - 语音听写（speech_service，录音上传后端识别）
  - 默写/背诵智能匹配（基于 LCS 的 text_matcher）

### 后端（src/backend/）
- **框架**：Spring Boot + MyBatis-Plus
- **数据库**：MySQL（数据库名 `xiaohua_class`）
- **认证**：Spring Security + JWT
- **AI 能力**：DeepSeek 大模型（题目批改、综合题评分、AI 随机组卷）
- **语音识别**：SenseVoice（Python 脚本），用于背诵任务的语音判分
- **企业微信**：应用消息推送（任务完成通知、每日报告、家长提醒）

## 功能模块

| 模块 | 说明 |
|------|------|
| 📅 每日任务 | 主线/练习/复习三类任务按日生成，含艾宾浩斯复习聚合 |
| 📚 错题本 | 错题收集、智能训练、AI 批改、金币奖励 |
| 📝 题库与考试 | 多学科题库，选择/填空/简答/综合题型，AI 随机组卷，防作弊监考 |
| 🎯 挑战 | 课文阅读、知识点闯关 |
| 📖 背诵与复习 | 四学科背诵点闯关（学习→填空→语音背诵→默写→结果），艾宾浩斯复习阶梯排期直至毕业 |
| 🎮 小游戏 | 小游戏中心、恐龙跑酷 |
| 🏦 银行与商店 | 金币体系、存取/贷款、奖励兑换 |
| 📊 分析 | 学习数据可视化、薄弱点分析 |
| 💬 企业微信通知 | 家长接收孩子学习报告、任务完成提醒 |

## 目录结构

```
xiaohua/
├── src/                    # 源码根目录
│   ├── frontend/           # Flutter 前端
│   │   ├── lib/
│   │   │   ├── pages/      # 各功能页面
│   │   │   ├── widgets/    # 可复用组件（含自研输入法）
│   │   │   ├── services/   # API/存储/语音服务
│   │   │   ├── data/       # 各学科静态内容
│   │   │   ├── models/     # 数据模型
│   │   │   ├── config/     # 全局配置（API 地址、学科目录、主题色）
│   │   │   └── utils/      # 工具类（文本匹配、拼音）
│   │   ├── assets/         # 手写识别字典、拼音字典
│   │   └── android/        # Android 配置
│   └── backend/            # Spring Boot 后端
│       └── src/main/java/com/xiaohua/classapp/
│           ├── controller/ # REST 接口
│           ├── service/    # 业务逻辑
│           ├── entity/     # 数据实体
│           ├── mapper/     # MyBatis-Plus Mapper
│           ├── dto/        # 传输对象
│           ├── common/     # 通用响应、异常处理
│           └── config/     # 配置（含企业微信）
├── database/               # 建表与种子数据 SQL
├── docs/                   # 模块规格文档（如登录模块 login-spec.md）
├── scripts/                # 数据生成脚本与本地开发启停脚本
└── tools/                  # 题库数据导入工具
```

## 快速开始

### 后端
```bash
cd src/backend
# 必需环境变量（不提供则启动失败，无默认值）
# export DB_PASSWORD=你的数据库密码
# export JWT_SECRET=你的JWT密钥
mvn spring-boot:run
# 默认运行在 http://localhost:8080
```

> 可选：`INIT_TEST_USERS=true` + `INIT_TEST_PASSWORD` 仅用于本地初始化测试账号，生产环境不得设置。
> 可选：如需企业微信推送，在 `src/backend/config/` 下放置 `wecom_config.json` / `wecom_accounts.json`（不入库）。

### 前端
```bash
cd src/frontend
flutter pub get
flutter run
# 默认连接 http://localhost:8080/api
# 模拟器调试依赖 adb reverse tcp:8080 tcp:8080（VSCode F5 任务会自动执行）
# 真机/生产环境用 --dart-define 注入后端地址：
# flutter run --dart-define=API_BASE_URL=http://<服务器地址>:8080/api
```

> ⚠️ `application.yml` 中的数据库密码已脱敏为占位符，运行前必须通过 `DB_PASSWORD` 环境变量配置真实密码。

### 后端联调测试（harness）
```bash
# 前置：后端已按上文启动（默认 http://127.0.0.1:8080）
python harness/run_all.py
# 或指定地址：python harness/run_all.py --base-url http://<地址>:8080
```
覆盖全部业务模块的 HTTP 联调测试（Python 标准库实现，零依赖），自动注册一次性测试账号。
每条测试的用途与安全红线见 [docs/harness-tests.md](docs/harness-tests.md)。

## 下载

APK 下载请访问：[Releases](https://gitee.com/xiaoheiyaya/xiaohua/releases)

## 技术说明

- 后端企业微信消息推送不阻塞主流程（`@Async` + 异常内部捕获）
- access_token 采用双重检查锁缓存，提前 5 分钟刷新，过期自动重试
- 前端自研输入法避免系统键盘弹出，保证练习场景的一致性
- 题目选项支持 AI 生成后自动打乱顺序，避免位置偏差
- 背诵完成判分走防作弊保护路径（校验监考会话后委托判分）
- 限流按 `remoteAddr` 维度计数：生产部署在 nginx 反代之后，若 nginx 未设置 `X-Forwarded-For`，所有用户会共享同一限流桶；启用转发头需同时在 nginx 配置 `proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;` 并在后端开启 `server.forward-headers-strategy: framework`
