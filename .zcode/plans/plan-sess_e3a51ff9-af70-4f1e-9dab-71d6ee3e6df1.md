# 任务模块暂时不安排语文任务

## 范围确认

- **英语、语文模块本次不做**，现有开关保持现状（英语"敬请期待"、知识库两科"未开放"），不做任何模块开发。
- 本次只改**任务排程**：新生成的任务不再包含语文。
- 仅改后端一个文件：`backend/src/main/java/com/xiaohua/classapp/service/impl/TaskServiceImpl.java`，前端无需改动。

## 修改内容（4 处）

1. **今日课文只排数学**：`pickDailyLessonSubject()`（:899-901）由"偶数天语文、奇数天数学"暂时固定返回 `"math"`，并加注释说明是暂时行为；`createDailyTask`（:793）和 `applyTaskDefaults`（:400，管理员换任务用）两处调用自动生效，同步更新这两处描述轮换的注释。

2. **专项练习去掉古诗**：`applySpecialPracticeDefaults()`（:850-857）暂时固定 `practiceType = "math"`（古诗练习属语文），描述固定为"今日专项：完成一次数学计算"。

3. **每周试炼学科池排除语文**：`ensureWeeklyTask()`（:242-252）收集的学科池（闯关完成 + 考试记录）过滤掉 `"chinese"`；若过滤后为空则本周不出周试炼（维持"完成任意科目闯关后解锁"的锁定态）。

4. **切换当天存量任务自动替换**（仿照现有"旧类型任务当天重建"模式，:667-681 的先例）：
   - `ensureDailyTasks`：检测当天**未完成**的语文绑定任务（lesson_learning 且 subjectId=chinese、special_practice 且 practiceType=poem），删除后槽位按新逻辑重新生成（数学任务）；已完成的不动，避免重复派发。
   - `ensureWeeklyTask`：本周周试炼若是语文且未完成，删除并重新生成（新池不含语文）；已完成的不动。

## 不改的地方（说明）

- 艾宾浩斯背诵任务：本就硬编码四科，不含语文。
- 错题回炉：科目跟随学生自己的错题本，不属于"安排语文任务"。
- 已停用的旧任务类型（challenge、poem_random_* 等分支）：任务定义已停用、正常流程不可达，保持不动。
- 前端任务页跳转逻辑：对旧存量任务保持兼容，无需修改。

## 验证

- `cd backend && mvn compile` 通过。

## 后续恢复语文任务时

恢复 `pickDailyLessonSubject` 隔天轮换、专项练习 poem 选项、移除周试炼语文过滤和切换重建逻辑即可，改动均为局部小改，易回退。

## Git

工作区现有 `BankServiceImpl.java`、`bank_page.dart` 的未提交改动与本次任务无关，不会触碰、不会一并提交（如需提交我只会暂存 TaskServiceImpl.java）。