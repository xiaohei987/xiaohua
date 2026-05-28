# 小桦补习班

一个补习类移动 APP — **第一阶段（登录页面 MVP）**。

| 模块 | 技术栈 |
|---|---|
| 前端 | **Flutter 3.24** · Material 3 · Dio · go_router · shared_preferences |
| 后端 | **Spring Boot 3.3** · MyBatis-Plus 3.5 · Spring Security（仅 BCrypt + JWT 过滤器） · jjwt 0.12 |
| 数据库 | **MySQL 8** |
| JDK | **17**（必须；JDK 21 + AGP 8.1 jlink 不兼容，构建 APK 会失败） |

---

## 目录结构

```
xiaohua/
├── README.md                              本文件
├── 9d74aa53334b8b97483801c368769ac9.png   logo 源文件（已复制到 frontend/assets/logo.png）
├── screenshots/                           各页面截图（v1 = 初版 / v2 = 美化后）
│   ├── login-v1.png   login-v2.png
│   ├── home-v1.png    home-v2.png
│   ├── register-v2.png
│   └── forgot-v2.png
│
├── database/
│   └── schema.sql                         建库 + users 表
│
├── backend/                               Spring Boot 后端
│   ├── pom.xml
│   ├── settings-aliyun.xml                Maven 阿里云镜像（解决依赖下载慢）
│   ├── .tools/apache-maven-3.9.15/        免装版 Maven（Windows 直接用）
│   └── src/main/...
│
└── frontend/                              Flutter 前端
    ├── pubspec.yaml
    ├── assets/logo.png
    ├── android/                           已配置阿里云 / 腾讯镜像
    └── lib/
        ├── main.dart                      入口 + 路由 + 主题
        ├── config/app_config.dart         API base、SP 键
        ├── models/                        数据模型
        │   ├── user.dart
        │   └── challenge/                 学习闯关模型
        │       ├── grade.dart
        │       ├── subject.dart
        │       ├── textbook.dart
        │       ├── unit.dart
        │       ├── lesson.dart
        │       ├── question.dart
        │       └── quiz_result.dart
        ├── data/                          数据层（纯前端）
        │   ├── grade_7/
        │   │   ├── textbook_7a.dart       七年级上册完整数据
        │   │   └── textbook_7b.dart       七年级下册完整数据
        │   └── repositories/
        │       └── lesson_repository.dart 数据访问层
        ├── services/                      服务层
        │   ├── api_client.dart
        │   ├── auth_service.dart
        │   ├── token_storage.dart
        │   └── challenge/
        │       └── quiz_storage.dart      答题记录本地存储
        ├── widgets/                       公共组件
        │   ├── brand_logo.dart
        │   ├── primary_button.dart
        │   └── gradient_background.dart
        └── pages/                         页面
            ├── login_page.dart
            ├── register_page.dart
            ├── forgot_password_page.dart
            ├── home_placeholder_page.dart
            └── challenge/                 学习闯关页面
                ├── grade_select_page.dart
                ├── subject_select_page.dart
                ├── book_select_page.dart
                ├── lesson_list_page.dart
                └── quiz_page.dart
```

---

## 端口速查

| 端口 | 服务 |
|---|---|
| **8080** | 后端 Spring Boot API（`/api/auth/*`） |
| **9100** | Flutter Web 开发服务器（用于 Edge / Chrome 调试） |
| **9101** | Flutter DevTools |
| **3306** | MySQL |

---

## 快速启动

### 1. 数据库

需要本机 MySQL 8 已运行：

```bash
mysql -u root -p < database/schema.sql
```

会创建库 `xiaohua_class` 和 `users` 表（**不写**测试账号——账号由后端启动时初始化）。

### 2. 后端（Spring Boot）

打开 `backend/src/main/resources/application.yml`，把 `spring.datasource.password` 改成你本机 MySQL 的密码。

```bash
cd backend
# 走阿里云镜像，第一次会下 ~80MB 依赖
.tools/apache-maven-3.9.15/bin/mvn -s settings-aliyun.xml spring-boot:run
```

> 已经全局装了 Maven 的话，直接 `mvn -s settings-aliyun.xml spring-boot:run` 即可。

启动成功的标志：

```
已初始化 3 个测试账号（admin / teacher1 / student1，密码均为 123456）
Started XiaohuaClassApplication ... on port(s): 8080
```

curl 验证：

```bash
curl -X POST http://localhost:8080/api/auth/login \
     -H "Content-Type: application/json" \
     -d "{\"username\":\"student1\",\"password\":\"123456\"}"
```

返回：

```json
{
  "code": 200,
  "msg": "登录成功",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiJ9...",
    "user": { "id": 3, "username": "student1", "role": "student", "realName": "王小桦" }
  }
}
```

### 3. 前端（Flutter）

需要 Flutter 3.22+，第一次进项目：

```bash
cd frontend
flutter pub get
```

#### 3a. 用 Edge 浏览器跑（最快验证）

```bash
flutter run -d edge --web-port 9100
```

打开 http://localhost:9100 即可看到登录页。

#### 3b. 用 Android 模拟器跑

把 `lib/config/app_config.dart` 里的 `apiBase` 改成：

```dart
static const String apiBase = 'http://10.0.2.2:8080/api';
```

然后：

```bash
flutter run
```

---

## API 地址配置

`lib/config/app_config.dart:10` 的 `apiBase`：

| 运行环境 | apiBase |
|---|---|
| Web（Edge / Chrome） | `http://localhost:8080/api` ← 当前默认 |
| Android 模拟器 | `http://10.0.2.2:8080/api` |
| iOS 模拟器 | `http://localhost:8080/api` |
| Android / iOS 真机 | `http://<电脑局域网 IP>:8080/api` |

真机调试时记得把 Windows 防火墙的 8080 端口对内网放行。

---

## 测试账号

| 用户名 | 密码 | 角色 |
|---|---|---|
| `admin` | `123456` | admin |
| `teacher1` | `123456` | teacher |
| `student1` | `123456` | student |

不想自动初始化？在 `backend/src/main/resources/application.yml` 里把 `xiaohua.init-test-users` 改成 `false`。

---

## 打 Android APK（已跑通）

环境（已 `setx` 持久化到当前用户）：

| 变量 | 值 |
|---|---|
| `JAVA_HOME` | `C:\Program Files\Java\jdk-17` |
| `ANDROID_HOME` | `C:\Users\xiaohei\android-sdk` |
| `ANDROID_SDK_ROOT` | `C:\Users\xiaohei\android-sdk` |

已经预装好的 SDK 组件：`platform-tools` · `platforms;android-34` · `build-tools;34.0.0`

工程内已经做的镜像替换（不用动）：

- `frontend/android/build.gradle:1-9` — 阿里云 Maven 镜像（google / central / gradle-plugin）
- `frontend/android/settings.gradle:12-20` — 同上，pluginManagement 仓库
- `frontend/android/gradle/wrapper/gradle-wrapper.properties:5` — 腾讯镜像 `gradle-8.7-all.zip`

构建命令（带 Flutter / Pub 国内镜像）：

```bash
cd frontend
FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn \
PUB_HOSTED_URL=https://pub.flutter-io.cn \
flutter build apk --release
```

成功后 APK 在：

```
frontend/build/app/outputs/flutter-apk/app-release.apk   （~22 MB）
```

把它发到手机安装即可。**注意**：装到真机后，前端默认 `apiBase=localhost` 是手机自己，需要先把 `app_config.dart` 改成电脑的局域网 IP（再 `flutter build apk --release` 一次）。

### 第一次踩过的坑（已全部解决）

| # | 问题 | 解决方案 |
|---|---|---|
| 1 | `dl.google.com` 下载 Android SDK 被墙 | 用 `mirrors.tencent.com/AndroidSDK/` |
| 2 | `storage.googleapis.com/download.flutter.io` 被墙 | `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` |
| 3 | `maven.google.com` 慢/超时 | `android/build.gradle` 加阿里云镜像 |
| 4 | Gradle wrapper 从 services.gradle.org 下载慢 | 切到 `mirrors.cloud.tencent.com/gradle/` |
| 5 | **JDK 21 + AGP 8.1** `jlink` 转换失败 | **必须用 JDK 17** |

---

## 截图

| 页面 | v1（初版） | v2（美化后） |
|---|---|---|
| 登录页 | `screenshots/login-v1.png` | `screenshots/login-v2.png` |
| 主页 | `screenshots/home-v1.png` | `screenshots/home-v2.png` |
| 注册页 | — | `screenshots/register-v2.png` |
| 忘记密码 | — | `screenshots/forgot-v2.png` |

视觉关键词：奶白渐变背景 + 橙绿双色光斑 + 毛玻璃卡片 + 品牌色渐变按钮（橙 `#E89A3D` / 深绿 `#3D5C40`）。

---

## 当前阶段已完成

- [x] 登录页（用户名 + 密码 + 记住我 + 登录）
- [x] 注册页（用户名 + 手机号 + 密码 + 确认密码 + 双密码可见性切换）
- [x] 忘记密码（占位）
- [x] 登录成功后的首页（用户头像 + 角色 chip + 退出登录）
- [x] **学习闯关功能**
  - 年级选择（七年级可用，八/九年级敬请期待）
  - 科目选择（语文可用，其他科目敬请期待）
  - 课本选择（七年级上册 24 篇课文 / 七年级下册 25 篇课文）
  - 课文列表（按单元分组，现代文/古诗文标签区分）
  - 答题页面（选择题 + 填空题 + 简答题 + 默写题）
  - 答题结果（正确率、星级评价、错题解析）
  - 本地记录答题进度（SharedPreferences）
- [x] 七年级语文上册完整题库（6 个单元 24 篇课文，每课 4-6 题）
- [x] 七年级语文下册完整题库（6 个单元 25 篇课文，每课 4-6 题）
- [x] JWT 鉴权 + BCrypt 密码加密
- [x] 自动初始化 3 个测试账号
- [x] Web（Edge）端到端联调通过
- [x] Android Release APK 可构建（22 MB）

## 学习闯关功能说明

### 数据内容

| 项目 | 上册 | 下册 |
|------|------|------|
| 单元数 | 6 个单元 | 6 个单元 |
| 课文总数 | 24 篇 | 25 篇 |
| 现代文 | 14 篇 | 15 篇 |
| 古诗文 | 10 篇 | 10 篇 |
| 题目总数 | ~110 道 | ~115 道 |

### 题型说明

- **现代文**：选择题、填空题、简答题（根据课后练习设计）
- **古诗文**：默写题（给出上句填写下句）、选择题、填空题

### 使用流程

登录后首页 → 点击"学习闯关" → 选择"七年级" → 选择"语文" → 选择上册/下册 → 选择课文 → 开始答题闯关

## 后续待办（OUT-OF-SCOPE）

- 角色路由分流（admin / teacher / student 进入不同首页）
- 真正的"忘记密码"流程（短信 / 邮件验证码）
- 个人资料编辑、年级 / 头像上传
- 其他年级（八/九年级）和科目（数学/英语/物理等）的题库扩充
- AI 出题、Dify 接入等业务模块
- iOS 构建 / App Store 上架
- CI/CD（GitHub Actions 自动出 APK）

---

## License

仅供小桦补习班内部学习使用。
