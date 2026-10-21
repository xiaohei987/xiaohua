# 后端联调测试索引（harness）

`harness/` 目录下是对运行中后端发真实 HTTP 请求的联调测试（Python 标准库实现），
覆盖全部 19 个业务模块。本文是**测试索引**：说明每个测试文件 / 每条用例验证什么、
打哪些端点、属于哪种风险级别，以及联调的安全红线与已知怪癖。

运行方式与前置条件见 [harness/README.md](../harness/README.md)。
与 `src/backend/src/test/`（不起 Spring 上下文的纯单测）互补：harness 验证的是
「真实服务 + 真实 MySQL」下的接口契约与链路行为。

## 风险级别说明

| 标记 | 含义 |
|------|------|
| 只读 | 纯查询，无任何副作用 |
| 写库 | 写联调测试账号自己的数据（进度/打卡/少量金币），不影响真实用户 |
| 错误分支 | 只打参数/权限校验失败路径，**不写库、不外呼** |
| 匿名 | 放行名单端点，无需登录 |

## 分类索引

### 冒烟（tests/test_00_smoke.py）

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_backend_alive | 后端已启动且响应契约正常 | GET /api/config/practice-thresholds | 匿名 |
| test_app_version_endpoint_reachable_anonymously | 版本端点匿名可达（无记录时 code=404 也算存活） | GET /api/app/version | 匿名 |

### auth — 认证与管理员越权

**tests/auth/test_auth.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_register_duplicate_username | 已有用户名注册 → 400「账号已存在」 | POST /api/auth/register | 错误分支 |
| test_register_rejects_weak_password | 纯数字密码不满足规则 → 400 | POST /api/auth/register | 错误分支 |
| test_login_success_returns_token_and_user | 正确账密登录返回 token 与用户信息 | POST /api/auth/login | 只读 |
| test_login_wrong_password | 密码错误 → 401「账号或密码错误」 | POST /api/auth/login | 错误分支 |
| test_protected_endpoint_rejects_missing_token | 无 token → Security 403（非 JSON） | GET /api/tasks/today | 错误分支 |
| test_protected_endpoint_rejects_garbage_token | 伪造 token → Security 403 | GET /api/tasks/today | 错误分支 |
| test_reset_password_full_flow | 三因子重置：名字不匹配 400 → 重置成功 → 旧密码 401/新密码可登录 → 恢复原密码 | POST /api/auth/reset-password、/api/auth/login | 写库（自恢复） |

**tests/auth/test_admin_guard.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_admin_coin_settings_rejects_normal_user | 普通用户进管理端 → 403「无权限访问」（controller 内 checkAdmin，JSON 响应） | GET /api/admin/coin-settings | 错误分支 |

### assets — 经济系统

**tests/assets/test_coin.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_balance | 余额为整数 | GET /api/coins/balance | 只读 |
| test_transactions_page | 流水分页结构（list/total/page/size） | GET /api/coins/transactions | 只读 |

**tests/assets/test_bank.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_account_overview | 账户概览键集（活期/定期余额、利息、总资产） | GET /api/bank/account | 只读 |
| test_transactions_page | 流水分页结构 | GET /api/bank/transactions | 只读 |

**tests/assets/test_store.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_inventory_and_active_effects | 库存与生效中效果均为列表 | GET /api/store/inventory、/api/store/active-effects | 只读 |

**tests/assets/test_loan.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_info_structure | 额度信息键集（creditLimit/usedLimit/available/activeLoans/canApply） | GET /api/loan/info | 只读 |
| test_loans_page | 借款列表分页 | GET /api/loan/loans | 只读 |
| test_apply_rejects_alipay_channel | 支付宝渠道未开放 → 400 | POST /api/loan/apply | 错误分支 |
| test_apply_rejects_invalid_term | 非法期限 → 400 | POST /api/loan/apply | 错误分支 |
| test_apply_rejects_zero_principal | 0 元借款 → 400 | POST /api/loan/apply | 错误分支 |

**tests/assets/test_withdraw.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_info_and_requests_readonly | 提现信息与申请记录可读 | GET /api/withdraw/info、/api/withdraw/requests | 只读 |
| test_apply_rejects_zero_amount | 0 金币申请 → 400 | POST /api/withdraw/apply | 错误分支 |
| test_apply_rejects_amount_over_balance | 先上传收款码（纯 DB 写）再申请超大整额 → 400「余额不足」（余额校验在收款码之后、扣币之前，不外呼） | POST /api/withdraw/qrcode、/api/withdraw/apply | 写库 + 错误分支 |
| test_notify_without_valid_signature_fails | 伪造签名的 Vmq 回调 → 纯文本 "fail" | POST /api/withdraw/notify | 错误分支 |

### interaction — 对话/语音/监考

**tests/interaction/test_chat.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_conversation_crud_and_message_guard | 会话增删查往返；空消息 200+code=400（已知怪癖）；不存在会话 404 | /api/chat/conversations/** | 写库 + 错误分支 |

**tests/interaction/test_speech.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_recognize_requires_audio_part | 缺 audio 参数被拒（不启动 Python 子进程） | POST /api/speech/recognize | 错误分支 |

**tests/interaction/test_anti_cheat.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_session_lifecycle | 非四科 400 → 建会话 → 非法事件 400 → 连续违规达上限 terminated → 终止后 409 → 放弃 → 不存在会话 404 | /api/anti-cheat/sessions/** | 写库（测试账号无监考人，零企微外呼） |

### learning — 学习核心

**tests/learning/test_task.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_today_structure | 任务总览含日/周任务、进度、艾宾浩斯板块 | GET /api/tasks/today | 只读 |
| test_checkin_today_both_types | 不带 type 返回 duolingo/beiwords 两个打卡位 | GET /api/tasks/checkin/today | 只读 |
| test_checkin_today_single_type | type=duolingo 单打卡位结构 | GET /api/tasks/checkin/today?type= | 只读 |
| test_report_study_time | study_time 正值记录、非正值静默忽略均 200 | POST /api/tasks/report | 写库 |
| test_screenshot_checkin_flow | 无效类型 400 → 上传 1x1 PNG 成功发奖 → 重复打卡 400 | POST /api/tasks/checkin/screenshot | 写库（测试账号无通知人，零企微外呼） |

**tests/learning/test_challenge.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_lesson_not_found_returns_200_with_code_404 | 课文不存在 → HTTP 200 + code 404（已知边界） | GET /api/challenge/lessons/{id} | 错误分支 |
| test_textbook_tree_drilldown | 7 年级语文 课本→单元→课文逐层下钻（无数据自动跳过） | GET /api/challenge/textbooks/7/chinese、/units/{bookId}、/lessons/unit/{unitId} | 只读 |

**tests/learning/test_recite.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_progress_settings_points_for_all_subjects | 历史/地理/政治/生物四科的进度、判分阈值设置、背诵点分页结构（subTest 逐科） | GET /api/{subject}-recite/progress、/settings、/points | 只读 |

**tests/learning/test_knowledge.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_catalog_browse | 学科→书本→知识点目录逐层可读 | GET /api/knowledge/subjects、/books、/points | 只读 |
| test_recite_pass_then_no_duplicate_reward | accuracy=90 达标首次发币；重复提交不再发币（防重复奖励） | POST /api/knowledge/recite | 写库（发币 ≤5，测试账号内） |

**tests/learning/test_poem_progress.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_poem_progress_roundtrip | 上报古诗进度后 sync 能读回同一首诗（往返一致，不发币） | POST /api/progress/poem、GET /api/progress/sync | 写库 |

**tests/learning/test_exam.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_subjects_history_ongoing | 学科列表 / 考试历史 / 进行中考试结构 | GET /api/exam/subjects、/history、/ongoing | 只读 |
| test_paper_not_found | 试卷不存在 → 404 | GET /api/exam/papers/{id} | 错误分支 |
| test_fixed_paper_start_submit_finish | 固定卷：开考 → 只答选择题（用自带正确答案验证判分）→ 交卷结算 → 历史与答题记录可查。零 AI 调用（见红线） | POST /api/exam/start、/submit、/finish；GET /history、/results/{id}/answers | 写库（发币默认 10 以内，测试账号内） |

**tests/learning/test_wrong_question.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_manual_crud_and_training_guard | 手工录入错题 → 统计/列表可见 → 零错题学科训练 400 → 不存在会话 404 → 删除并核对统计回落 | /api/wrong-questions（POST/GET stats/GET list/DELETE）、/training | 写库 + 错误分支 |

**tests/learning/test_math_calc.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_grade_semesters_and_problems | 学期列表与本地题库题目可读（可用学期下钻） | GET /api/math-calc/grade-semesters、/problems/{gs} | 只读 |
| test_generate_rejects_invalid_grade | 非法年级出题 → 400 | POST /api/math-calc/generate | 错误分支 |

### platform — 支撑模块

**tests/platform/test_app_version.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_version_endpoint | 版本信息结构；无记录时 code=404 | GET /api/app/version | 匿名 |

**tests/platform/test_wecom.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_my_wecom_profile_fields | 学生端企微信息字段（userId/username/realName/wecomUserid） | GET /api/user/wecom | 只读 |
| test_notifier_info_structure | 通知人信息结构（wecomNotifier/notifierCount/notifierList） | GET /api/user/wecom/notifier | 只读 |
| test_bind_empty_userid_rejected | 空 userid 绑定 → 400「不能为空」 | PUT /api/user/wecom | 错误分支 |

**tests/platform/test_public_config.py**

| 用例 | 验证什么 | 端点 | 级别 |
|------|----------|------|------|
| test_practice_thresholds_keys | 练习阈值键集（背诵/练习/数学/闯关阈值） | GET /api/config/practice-thresholds | 匿名 |
| test_math_calc_grades_switches | 7/8/9 年级开关为布尔 | GET /api/config/math-calc-grades | 匿名 |

## 外部服务红线（为什么有些端点只打错误分支）

以下端点在校验链**之后**会产生真实外呼或重资源消耗，联调只打「校验链前端」的错误
分支（参数/余额/额度校验在写库与外呼之前返回 400，因此安全）：

| 端点 | 涉及 | 联调策略 |
|------|------|----------|
| POST /api/exam/generate、/generate/{id}/** | 外部 AI 组卷 | 完全不打；用固定卷（paperType=1）覆盖答题流程 |
| POST /api/exam/finish（含主观题作答时） | 外部 AI 批改 | 只答选择题（questionType=1，本地比对），主观题不作答 → AI 批改队列为空 |
| GET /api/exam/papers/{id}（数学图形题） | 后台异步 AI 生图预热 | 固定卷流程只挑非数学学科 |
| POST /api/wrong-questions/training（有错题学科） | 外部 AI 出题 | 只用零错题学科打 400「该学科暂无错题」 |
| POST /api/math-calc/generate（合法年级） | 外部 AI 出题 | 只打非法年级 400 |
| POST /api/chat/conversations/{id}/messages（非空内容） | 外部 AI 对话 | 只打空消息（200+code=400）与不存在会话（404） |
| POST /api/speech/recognize、/api/anti-cheat/sessions/{id}/speech/recognize | Python SenseVoice 子进程 | 不发音频；只打缺参数分支 |
| POST /api/loan/apply（校验通过后） | Vmq 建单 + 企业微信通知 | 只打渠道/期限/金额参数错误（校验链最前端） |
| POST /api/withdraw/apply（校验通过后） | 真实扣币 + Vmq 建单 + 企业微信通知 | 只打 0 金额与超额（余额不足，扣币之前返回） |
| POST /api/anti-cheat/sessions/{id}/events（绑监考人时） | 企业微信逐事件通知 | 联调账号从不绑定监考人 → 通知 skipped |
| POST /api/tasks/checkin/screenshot（绑通知人时） | 企业微信打卡通知 | 同上，联调账号未绑定通知人 |

## 已知怪癖（断言口径）

联调把这些**现状行为**固化为断言，若后端刻意修正请同步更新测试与本文：

1. **Security 403 非 JSON**：无/伪造 token 访问受保护接口返回 HTTP 403、body 非 JSON
   （未配置自定义 AuthenticationEntryPoint）。
2. **chat 空消息**：`ApiResponse.fail(400)` 直返 → HTTP 200 + body `code=400`。
3. **课文/课本不存在**：`ApiResponse.fail(404)` 直返 → HTTP 200 + body `code=404`
   （`/api/challenge/lessons/{id}`、`/api/app/version` 无记录同理）。
4. **Vmq 回调**：`/api/withdraw/notify` 返回纯文本 `"success"/"fail"`，不是 ApiResponse。
5. **提现申请校验顺序**：「未上传收款码」在「余额不足」之前——未传收款码的账号申请任何金额都先报
   「请先上传微信收款码」；测「余额不足」需先调 `/api/withdraw/qrcode` 传收款码。
6. **监考事件 ID 无长度校验**：`eventId` 超过 `anti_cheat_events.event_id` 列宽会直接
   500（Data truncation），没有参数校验兜底；测试用短随机 ID，业务上前端用 UUID 正好不超限。
7. **限流**：按 `remoteAddr + 精确 URI` 计数（注册 5/分、登录 10/分、其余 50/秒），
   超限 HTTP 429。同 IP 一分钟内不要连跑多轮 harness。

## 数据残留

每轮运行会残留（均在联调账号名下，不影响真实用户）：

- 一个 `9`+时间戳命名的纯数字测试账号（`real_name` = 联调测试）及其金币流水、
  任务/打卡/考试/错题记录；
- 后端 `uploads/` 下 1~2 个 UUID 命名的 1x1 PNG 测试截图。

不做自动清理（避免误删真实数据）；如需清理，按 `real_name='联调测试'` 定位账号后
手动处理对应业务表。
