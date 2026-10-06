# 项目术语表（GLOSSARY）

本表给出领域概念的统一叫法。代码、提交说明、讨论都应使用这些词，避免同一概念多种叫法。

## 学科（Subject）

App 的七个学习学科：语文（chinese）、数学（math）、英语（english）、历史（history）、地理（geography）、政治（politics）、生物（biology）。

- 学科身份的唯一事实来源：前端 `SubjectCatalog`（id → 名称/颜色/图标/组织方式），后端 `ReciteSubject` 枚举（背诵四科的表名映射）。
- 新增学科时只改目录/枚举，不在页面里新写 switch 或裸字符串。

## 背诵点（RecitePoint）

一条可背诵的知识点：题干 `content` 中用 `{答案}` 占位符标注挖空；`isTable=1` 表示表格题（单元格用 `|` 分隔、行用换行分隔）。四学科（历史/地理/政治/生物）的背诵点结构完全一致，只是分表存储（`{subject}_recite_points`）。

## 背诵进度（ReciteRecord）

用户对某个背诵点的艾宾浩斯学习记录：stage（复习轮次，0=学了未掌握，1~轮数=复习中，>轮数 毕业）、dueDate（下次到期日）、firstLearnDate（首次学会日期，用于「今日新学」统计）。存储在 `{subject}_recite_records`。

## 背诵任务（ReciteTask）

背诵点的一次闯关流程，五步：学习 → 填空 → 背诵（语音识别）→ 默写 → 结果。三步得分均达阈值（`knowledge_recite_*` 设置，四科共用）才算通过；通过后按复习阶梯排期，走完阶梯全部轮数即毕业。

- 前端统一入口：`ReciteTaskPage(subjectId, pointId)`；后端统一接口：`SubjectReciteService`。
- 完成判分走防作弊保护路径：`ProtectedReciteCompletionService`（校验监考会话后委托判分）。

## 每日任务（DailyTask / Task）

首页任务列表中的每日学习任务（主线/练习/复习三类槽位），由后端 `TaskService` 按日生成；其中「艾宾浩斯复习」类任务聚合四学科的背诵到期数据。

## 排期算法（ReciteSchedule）

艾宾浩斯复习间隔与达标判定的纯静态算法（后端 `ReciteSchedule`，前端阈值展示一致）：四学科共用。默认阶梯 3-8-20 天、3 轮毕业（减负版），可由 `coin_settings` 的 `knowledge_recite_rounds` + `knowledge_recite_interval_N` 覆盖；配置缺失或非法时回退默认。阶梯缩短后，stage 已超过轮数的在途记录不再进入复习池，进度按已毕业计（不改库，轮数调回即恢复）。
