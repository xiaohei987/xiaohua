# 模块 Spec 文档索引

本目录存放各模块的行为基线 Spec：记录模块**当前实际行为**（接口契约、业务规则、阈值与配置、前端行为、已知边界），作为后续修改的对照基线。代码是唯一事实来源，文档与代码不一致时以代码为准并更新文档。

## 学习核心

| 文档 | 模块 | 简介 |
|------|------|------|
| [task-spec.md](spec/task-spec.md) | 每日任务 | 每日/每周任务生成（主线/练习/复习三槽位）、学习事件上报协议、艾宾浩斯聚合、截图打卡、学习时长统计 |
| [challenge-spec.md](spec/challenge-spec.md) | 学习闯关 | 语/数/英视频课挑战与课文挑战、AI 出题测验、本地 + AI 判分、章节解锁 |
| [recite-spec.md](spec/recite-spec.md) | 四学科背诵 | 历史/地理/政治/生物背诵点（RecitePoint）五步闯关与艾宾浩斯排期（ReciteSchedule） |
| [anti-cheat-spec.md](spec/anti-cheat-spec.md) | 防作弊 | 背诵监考会话、切屏/多窗违规检测、监考人绑定与企微通知、保护判分路径 |
| [knowledge-spec.md](spec/knowledge-spec.md) | 知识点背诵 | 旧关键词背诵模块：学科/课本/知识点目录、语音关键词判分、随机练习 |
| [poem-spec.md](spec/poem-spec.md) | 古诗 | 离线诗库、语音背诵与逐句默写、本地进度与服务端同步 |
| [exam-spec.md](spec/exam-spec.md) | 考试试炼 | 固定试卷与 AI 随机组卷、答题/交卷/续考流程、主观题 AI 批改、题目配图生成与缓存 |
| [wrong-question-spec.md](spec/wrong-question-spec.md) | 错题本 | 错题录入与统计、AI 相似题训练会话、训练判分与奖励 |
| [practice-spec.md](spec/practice-spec.md) | 针对练习 | 练习聚合页、数学计算 AI 生成练习、语文专项复习 |

## 经济系统

| 文档 | 模块 | 简介 |
|------|------|------|
| [coin-spec.md](spec/coin-spec.md) | 金币 | 金币中心服务（加/扣/双倍）、流水与设置项、前端奖励补发队列 |
| [bank-spec.md](spec/bank-spec.md) | 小银行 | 活期/定期账户、存取、每周日利息结算 |
| [loan-spec.md](spec/loan-spec.md) | 借款 | 人民币借款（Vmq 打款）、金币分期还款、额度与逾期罚息、定时任务 |
| [withdraw-spec.md](spec/withdraw-spec.md) | 提现与支付监控 | 收款码上传、金币提现申请、Vmq 回调与对账、支付监控设备 |
| [store-spec.md](spec/store-spec.md) | 商店 | 道具购买与使用、双倍金币限时效果 |

## 支撑模块

| 文档 | 模块 | 简介 |
|------|------|------|
| [login-spec.md](spec/login-spec.md) | 认证登录 | 注册/登录/重置密码、JWT 会话、限流（已有文档） |
| [chat-spec.md](spec/chat-spec.md) | AI 老师 | DeepSeek 风格对话、会话管理、AiService 文本/图片模型配置 |
| [analytics-spec.md](spec/analytics-spec.md) | 学情分析 | 纯前端图表模块：成绩趋势、学科对比、考试时间线 |
| [wecom-spec.md](spec/wecom-spec.md) | 企业微信通知 | 自建应用推送（文本/图片）、每日学情报告定时任务、监考人与通知人绑定 |
| [speech-spec.md](spec/speech-spec.md) | 语音识别 | Python SenseVoice 子进程 ASR、并发限制、防作弊语音管线 |
| [app-update-spec.md](spec/app-update-spec.md) | 版本更新 | 版本检查接口、应用内 APK 下载安装、发版流程约定 |

## 联调测试

| 文档 | 内容 |
|------|------|
| [harness-tests.md](harness-tests.md) | 后端 HTTP API 联调测试索引：`harness/` 下 22 个测试文件逐条说明（验证什么 / 覆盖端点 / 风险级别），以及外部服务红线（AI/企微/Vmq/语音子进程只打不外呼的错误分支）与已知怪癖断言口径 |

## 文档格式约定

每份 Spec 遵循统一结构（无对应章节的模块可裁剪）：

1. **范围与角色**：文件 → 职责的映射表
2. **API 契约**：端点表 + 关键请求/校验规则
3. **核心业务规则**：领域模型、阈值、配置 key 与默认值、定时任务
4. **前端行为**：页面、本地存储、离线补偿
5. **已知边界与待办**

术语遵循根目录 [GLOSSARY.md](../GLOSSARY.md)（RecitePoint、ReciteRecord、ReciteTask、ReciteSchedule、DailyTask、Subject 等）。代码路径以 `src/backend/`、`src/frontend/` 为根。
