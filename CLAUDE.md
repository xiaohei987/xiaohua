# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

小桦补习班 — 补习类移动 APP。前端 Flutter，后端 Spring Boot 3.3，数据库 MySQL 8。

已实现模块：
- **学习闯关**：按年级→科目→课本→单元→课文逐级闯关答题（七年级语文上下册 ~225 道题，4 种题型）
- **针对练习**：古诗默写、数学计算专项练习入口
- **AI 老师**：基于 DeepSeek API 的多轮对话答疑
- **考试试炼**：试卷练习 + 随机组卷（支持语文六模块/普通三模块模板）+ 联网搜卷

## 常用命令

### 后端

```bash
# 启动（需要先确保 MySQL 8 运行中 + database/schema.sql 已导入）
cd backend
.tools/apache-maven-3.9.15/bin/mvn -s settings-aliyun.xml spring-boot:run
# 或全局 mvn：mvn -s settings-aliyun.xml spring-boot:run
```

### 前端

```bash
cd frontend
flutter pub get                    # 首次 / 依赖变更后
flutter run -d edge --web-port 9100   # 浏览器调试 (最快)
flutter run                        # Android 模拟器
# 构建 APK（需要 JDK 17 + 国内镜像）：
FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn \
PUB_HOSTED_URL=https://pub.flutter-io.cn \
flutter build apk --release
```

### 一键启动（仅 Windows）

双击根目录 `xiaohua.bat`，自动启动 MySQL → 初始化数据库 → 启动后端 → 启动前端。

### 测试

- 后端：`mvn test`（目前仅有 Spring Boot 默认冒烟测试）
- 前端：`flutter test`（目前仅有默认 widget_test.dart）

## 架构

### 后端分层

```
controller/  →  service/  →  mapper/ (MyBatis-Plus)
     ↓              ↓
  common/        entity/         security/
(ApiResponse,   (User, Lesson,   (JwtAuthFilter,
 Exception)      Question, ...)   JwtUtil)
```

- **Auth 流程**：`/api/auth/login` 和 `/api/auth/register` 公开访问，其他所有端点都需 JWT。`JwtAuthFilter` 从 `Authorization: Bearer <token>` 头解析出 userId+role，写入 SecurityContext。
- **统一响应**：所有接口返回 `ApiResponse<T> { code, msg, data }`，code=200 表示成功。
- **DataInitializer**：启动时若 `xiaohua.init-test-users=true` 且 users 表为空，自动插入 admin/teacher1/student1（密码 12345678）。
- **MyBatis-Plus**：实体用 Lombok `@Data`，mapper 继承 `BaseMapper<T>`，无需写 XML。驼峰自动映射下划线。
- **限流**：`RateLimitInterceptor` 内存限流，登录 10/min、注册 5/min、其余 50/s。
- **AI 老师**：`ChatService` 调用 DeepSeek API（配置在 `ai_teacher_config.json`），对话和消息持久化到 MySQL。
- **随机组卷**：`RandomPaperService` 支持语文六模块模板（积累/古诗词鉴赏/文言文阅读/现代文阅读/名著/默写，120 分 35 题）和普通三模块模板（积累/阅读/默写），可从题库抽题或调用 AI 生成新题。
- **联网搜卷**：`WebPaperSearchService` 通过百度搜索试卷资源，结果存入 `paper_sources` 表供后续导入。

### 前端分层

```
pages/  →  services/  →  data/repositories/
  (UI)      (AuthService,     (LessonRepository → API)
             ApiClient)
                ↕
           models/         config/
           (User,          (AppConfig)
            challenge/*)
```

- **GoRouter 路由**：`/login` → `/home` → 四大功能模块（见下）
- **单例模式**：`ApiClient.I`、`AuthService.I`、`TokenStorage.I`、`LessonRepository.I`、`QuizStorage.I`
- **Dio 拦截器**：请求自动注入 JWT Bearer token；响应中 code≠200 自动转为 `ApiException`；401/403 自动清 token 跳转登录页
- **Token 持久化**：`TokenStorage` 支持"记住我"——勾选则写入 SharedPreferences，否则仅内存保留
- **闯关数据**：年级/科目列表硬编码在 `LessonRepository`（仅七年级语文可用，其余显示"敬请期待"）。课本/单元/课文/题目通过 REST API 从后端获取
- **答题记录**：`QuizStorage` 将 `QuizResult` 以 JSON 存入 SharedPreferences，key 为 `quiz.result.{lessonId}`

### 路由结构

```
/home                    首页（四大功能入口）
/challenge/grade         年级选择
/challenge/grade/:gradeId/subject/:subjectId/book/:bookId/units  单元列表
/challenge/lesson/:lessonId/quiz     课文答题
/challenge/lesson/:lessonId/read     课文阅读（多科目有独立 read/knowledge 页面）
/practice                针对练习入口（古诗默写 / 数学计算）
/poem/grade → /poem/home/:gradeId → /poem/dictation/:poemId    古诗默写流程
/math-calc/grade → /math-calc/practice/:gradeSemester          数学计算流程
/chat/:conversationId    AI 老师对话页
/exam                    考试试炼首页
/exam/subject/:subjectId → /exam/papers → /exam/practice/:paperId → /exam/result/:resultId
/exam/search             联网搜卷
```

### 数据库

14 张核心表：
- `users` — 用户（JWT 登录）
- `textbooks` / `units` / `lessons` / `questions` — 闯关业务（49 篇课文、~225 题）
- `math_calc_problems` — 数学计算专项题
- `chat_conversations` / `chat_messages` — AI 老师对话
- `exam_papers` / `exam_questions` — 试卷/题库与题目
- `exam_random_papers` — 随机组卷实例
- `exam_user_results` / `exam_user_answers` — 考试作答记录与明细
- `poems` — 古诗（用于默写模块）
- `paper_sources` — 联网搜卷结果

### API 端点

| 方法 | 路径 | 说明 | 鉴权 |
|------|------|------|------|
| POST | `/api/auth/login` | 登录 | 否 |
| POST | `/api/auth/register` | 注册 | 否 |
| GET | `/api/auth/profile` | 当前用户信息 | 是 |
| GET | `/api/challenge/textbooks/{gradeId}/{subjectId}` | 课本列表 | 是 |
| GET | `/api/challenge/units/{bookId}` | 单元列表 | 是 |
| GET | `/api/challenge/lessons/unit/{unitId}` | 某单元课文 | 是 |
| GET | `/api/challenge/lessons/{lessonId}` | 课文详情 | 是 |
| GET | `/api/challenge/questions/{lessonId}` | 课文题目 | 是 |
| GET | `/api/math-calc/grade-semesters` | 数学计算年级学期列表 | 是 |
| GET | `/api/math-calc/problems/{gradeSemester}` | 数学计算题列表 | 是 |
| POST | `/api/chat/conversations` | 创建 AI 对话 | 是 |
| GET | `/api/chat/conversations` | 对话列表 | 是 |
| DELETE | `/api/chat/conversations/{id}` | 删除对话 | 是 |
| GET | `/api/chat/conversations/{id}/messages` | 消息列表 | 是 |
| POST | `/api/chat/conversations/{id}/messages` | 发送消息 | 是 |
| GET | `/api/exam/subjects` | 考试科目列表 | 是 |
| GET | `/api/exam/papers` | 试卷列表 | 是 |
| GET | `/api/exam/papers/{paperId}` | 试卷详情 | 是 |
| POST | `/api/exam/start` | 开始考试 | 是 |
| POST | `/api/exam/submit` | 提交答案 | 是 |
| POST | `/api/exam/finish` | 交卷 | 是 |
| GET | `/api/exam/history` | 考试历史 | 是 |
| GET | `/api/exam/results/{resultId}` | 成绩详情 | 是 |
| POST | `/api/exam/generate` | 随机组卷 | 是 |
| GET | `/api/exam/category-stats` | 题库分类统计 | 是 |
| GET | `/api/exam/ongoing` | 获取进行中考试 | 是 |
| POST | `/api/exam/abandon` | 放弃考试 | 是 |
| POST | `/api/file/upload` | 上传图片 | 是 |
| GET | `/api/file/download/**` | 下载/查看图片 | 否 |

## 重要约定 / 踩坑记录

- **JDK 必须 17**：JDK 21 + AGP 8.1 构建 APK 会 jlink 失败
- **`application.yml` 中的密码**：`spring.datasource.password` 和 `xiaohua.jwt.secret` 均含真实值，不要提交到公开仓库
- **前端 API 地址**：`lib/config/app_config.dart` 默认 `localhost:8080`（浏览器调试）。Android 模拟器需改为 `10.0.2.2:8080`，真机需改为局域网 IP
- **Maven 走阿里云镜像**：`settings-aliyun.xml` 配置了阿里云 central/google/gradle-plugin 仓库
- **Gradle 走腾讯镜像**：`frontend/android/` 下的 build.gradle、settings.gradle、gradle-wrapper.properties 均替换为国内镜像
- **答题时前端优先使用本地数据**：`textbook_7a.dart` / `textbook_7b.dart` 包含完整的课文+题目数据（~225 道），后端 API 可用于跨设备同步。修改题库时两处都需要更新
- **AI 老师配置**：`ai_teacher_config.json` 存放 DeepSeek API 密钥和端点，不要提交到公开仓库
- **端口**：后端 8080，Flutter Web 9100，Flutter DevTools 9101，MySQL 3306
- **文件上传**：后端 `uploads/` 目录存放试卷图片等静态资源，`/api/file/download/**` 允许匿名访问
