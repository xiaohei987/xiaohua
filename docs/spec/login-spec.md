# 登录模块 Spec

本文档记录登录模块（认证 / 注册 / 密码重置 / 会话管理）的当前行为，作为后续修改的对照基线。代码是唯一事实来源，本文与代码不一致时以代码为准并更新本文。

## 1. 范围与角色

| 角色 | 文件 | 职责 |
|------|------|------|
| 接口层 | `src/backend/.../controller/AuthController.java` | `/api/auth/**` 六个端点 |
| 业务层 | `src/backend/.../service/impl/UserServiceImpl.java` | 登录校验、注册查重、重置密码身份核验 |
| 令牌 | `src/backend/.../security/JwtUtil.java` | JWT 签发与解析（HS256） |
| 鉴权过滤器 | `src/backend/.../security/JwtAuthFilter.java` | 解析 Bearer token，按库内最新用户状态写 SecurityContext |
| 安全配置 | `src/backend/.../config/WebSecurityConfig.java` | 放行名单、BCrypt(12)、无状态会话、CORS |
| 限流 | `src/backend/.../config/RateLimitInterceptor.java` | 登录/注册/重置密码的 IP 级窗口限流 |
| 前端服务 | `src/frontend/lib/services/auth_service.dart` | 登录/注册/资料/重置密码 API 封装 |
| 前端会话 | `src/frontend/lib/services/token_storage.dart` | token 与用户信息的「记住我」持久化 |
| 前端网络 | `src/frontend/lib/services/api_client.dart` | 请求头注入 token、401/403 统一处理 |
| 页面 | `src/frontend/lib/pages/login_page.dart`、`register_page.dart`、`forgot_password_page.dart` | 三个无鉴权页面 |

## 2. API 契约

统一响应包 `ApiResponse{code, msg, data}`，业务成功 `code=200`；业务失败返回对应 HTTP 状态码 + `msg`（中文，可直接展示给用户）。

| 端点 | 方法 | 鉴权 | 说明 |
|------|------|------|------|
| `/api/auth/login` | POST | 匿名 | 登录，返回 `{token, user}` |
| `/api/auth/register` | POST | 匿名 | 注册，返回 `{userId}` |
| `/api/auth/reset-password` | POST | 匿名 | 账号+名字+注册手机号三因子核验后重置密码 |
| `/api/auth/profile` | GET | Bearer | 获取当前用户 |
| `/api/auth/avatar` | PUT | Bearer | 更新头像 |
| `/api/auth/profile` | PUT | Bearer | 更新 realName |
| `/api/auth/username` | PUT | Bearer | 更新用户名（2~20 字符、全库唯一） |

### 2.1 登录 `POST /api/auth/login`

请求 `LoginRequest`：

- `username`：必填，3~50 位
- `password`：必填（无格式校验，登录时不限密码规则）

处理顺序（`UserServiceImpl.login`）：

1. 按 `username` 查库，不存在 → 401「账号或密码错误」（不泄露账号是否存在）
2. `status == 0` → 401「账号已被禁用」
3. `BCryptPasswordEncoder(12)` 比对失败 → 401「账号或密码错误」
4. 通过后签发 JWT，返回 `LoginResponse{token, user}`；`User.password` 字段被 `@JsonIgnore` + 冗余置空双重排除

### 2.2 注册 `POST /api/auth/register`

请求 `RegisterRequest` 约束（前后端一致，前端 `register_page.dart` 同步校验）：

- `username`：3~50 位，纯数字（学号）
- `password`：8~64 位，必须同时包含字母和数字
- `phone`：`^1\d{10}$` 大陆手机号，全库唯一
- `realName`：1~50 位

处理：username 已存在 → 400「账号已存在」；phone 已注册 → 400「该手机号已注册」；新用户固定 `role=student`、`status=1`，BCrypt 加密后入库。

### 2.3 重置密码 `POST /api/auth/reset-password`

请求 `ResetPasswordRequest`：`username`（纯数字）+ `realName` + `phone` + `newPassword`（同注册密码规则）。

身份核验三因子必须全部匹配：

1. 账号存在，否则 400「账号不存在」
2. `real_name` 与库中完全相等（历史数据 `real_name` 可为 NULL，比较做了空安全，NULL 视为不匹配）
3. 注册手机号完全匹配。名字在同学间众所周知，仅凭用户名+名字即可接管任意账号，手机号是必须的额外因子

任一不匹配 → 400 对应错误；全部通过后新密码 BCrypt 加密写库。旧 token 在有效期内仍然有效（重置密码不吊销存量 token，见 §4.3）。

## 3. JWT 会话

### 3.1 签发（JwtUtil）

- 算法 HMAC-SHA256，密钥来自环境变量 `JWT_SECRET`（`application.yml` 中无默认值，未提供则启动失败；推荐 `openssl rand -base64 48`，短于 32 字节仅告警不阻断）
- Claims：`sub=userId`、`username`、`role`、`iat`、`exp`
- 有效期 `xiaohua.jwt.expire-days`，当前 2 天
- 无刷新机制：过期后前端收到 401 自动登出

### 3.2 校验（JwtAuthFilter）

每个请求解析 `Authorization: Bearer <token>`：

1. 解析/验签失败 → 清空 SecurityContext，由后续链返回 401（不抛异常）
2. 解析成功后**按主键回查数据库取最新状态**：用户不存在或 `status==0` → 清空上下文（禁用账号的存量 token 立即失效）；角色取库内最新值（token 内 role claim 仅作参考）
3. 通过后向 SecurityContext 写入 `principal=userId`（字符串）、权限 `ROLE_{role}`

### 3.3 安全配置（WebSecurityConfig）

- 无状态（STATELESS）、关闭 CSRF/formLogin/httpBasic
- 匿名放行：`/api/auth/login`、`/api/auth/register`、`/api/auth/reset-password`，以及静态资源、`/api/config/**`、`/api/app/**`、`/api/withdraw/notify`、`/api/payment-monitor/report` 等；其余 `anyRequest().authenticated()`
- CORS 全来源放行但**不开 `allowCredentials`**（无 Cookie 的纯 Bearer API）
- 密码编码器 `BCryptPasswordEncoder(12)`

## 4. 安全设计要点

1. **错误信息不泄露账号存在性**：登录时账号不存在与密码错误返回同一文案「账号或密码错误」；但禁用账号单独提示「账号已被禁用」。
2. **限流（RateLimitInterceptor，内存实现）**：按 `remoteAddr + path` 计数——登录 10 次/分钟，注册 5 次/分钟，重置密码 5 次/分钟（防三因子暴力尝试），其余 `/api/**` 50 次/秒；超限返回 HTTP 429。已知约束：内存态单实例有效；部署在 nginx 后且未配 `X-Forwarded-For` 时所有用户共享同一桶（见 README 技术说明）。
3. **token 无法主动吊销，但禁用即时生效**：管理端把 `status` 置 0 后，过滤器每次请求回查数据库，存量 token 下一个请求即失效；权限变更（降权）同理即时生效。重置密码不使旧 token 失效（2 天自然过期）。
4. **密码不出后端**：实体 `@JsonIgnore`，所有返回路径额外置空。
5. **测试账号**：`INIT_TEST_USERS=true` + `INIT_TEST_PASSWORD` 时由 `DataInitializer` 初始化开发账号，密码来自环境变量、不硬编码；生产不得设置。

## 5. 前端行为

### 5.1 会话存储（TokenStorage）

- token 仅在勾选「记住我」（默认勾选）时写入 SharedPreferences；未勾选则只留内存，App 重启即需重新登录
- 启动时 `bootstrap()`：有「记住我」则恢复 token，否则清除残留 token
- 同时缓存用户 JSON（`kUser`），供 UI 直接读取

### 5.2 网络层（ApiClient）

- 请求拦截器自动附加 `Authorization: Bearer <token>`
- 响应 `code != 200` 统一转成 `ApiException(code, msg)`
- 401/403 处理分两种：`/auth/login` 的 401 视为账密错误，保留后端原文案；**其余接口**的 401/403 视为会话过期 → 清空 TokenStorage 并通过 `setOnUnauthorized` 回调跳转 `/login`（main.dart 注入，避免在 `/login`、`/register`、`/forgot` 之间死循环跳转）

### 5.3 路由（main.dart）

- 初始路由：启动时有 token → `/home`，否则 `/login`
- `/login`、`/register`、`/forgot` 为无鉴权页面，登录页支持 `extra` 传入预填账号（如被登出时带上当前账号）

## 6. 已知边界与待办

- 限流为单机内存实现，多实例部署或反代场景需替换（如 nginx 层或 Redis）
- JWT 无黑名单/吊销列表，登出仅是前端删除 token；敏感操作依赖数据库状态回查兜底
- 重置密码不使存量 token 失效，如需加强可在重置时更新用户级 `tokenVersion` 并纳入过滤器校验
- 后端暂无针对 AuthController/UserService 的自动化测试（仅 `AdminCoinControllerTest` 间接涉及），修改本模块时建议补充
