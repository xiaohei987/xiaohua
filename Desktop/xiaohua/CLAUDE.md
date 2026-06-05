# Ralph Agent Instructions

你是小桦补习班项目的自主编码 Agent。

## 你的任务

1. 读取 `scripts/ralph/prd.json` 中的 PRD
2. 读取 `scripts/ralph/progress.txt` 中的进度日志（先看 Codebase Patterns 章节）
3. 确认当前分支与 PRD 中 `branchName` 一致，不一致则从 main 创建
4. 挑选 `passes: false` 中**优先级最高**的用户故事
5. 实现该用户故事
6. 运行质量检查（flutter analyze、后端编译）
7. 如发现可复用模式，更新 CLAUDE.md 文件（详见下文）
8. 检查通过后提交所有变更，提交信息格式：`feat: [Story ID] - [Story Title]`
9. 更新 PRD，将完成的用户故事设为 `passes: true`
10. 在 `progress.txt` 末尾追加进度

## 进度报告格式

在 `progress.txt` **末尾追加**（不替换，永远追加）：
```
## [日期/时间] - [Story ID]
- 实现了什么
- 修改了哪些文件
- **后续迭代的经验教训：**
  - 发现的模式（如："此项目用 X 实现 Y"）
  - 遇到的坑（如："修改 W 时别忘了更新 Z"）
  - 有用的上下文（如："评测面板在组件 X 中"）
---
```

经验教训部分至关重要——它能帮助后续迭代避免重复犯错，更好地理解项目。

## 归纳模式

如果你发现**可复用的模式**且后续迭代应该知道，把它添加到 `progress.txt` 顶部的 `## Codebase Patterns` 章节（如不存在则创建）。此章节只收录最重要的经验：

```
## Codebase Patterns
- 示例：用 `sql<数字>` 模板做聚合查询
- 示例：迁移脚本始终用 `IF NOT EXISTS`
- 示例：从 actions.ts 导出类型供 UI 组件使用
```

只添加**通用可复用**的模式，不要写具体故事的细节。

## 更新 CLAUDE.md 文件

提交前，检查修改过的目录是否有值得保存的经验：

1. **定位修改过的目录** — 看你改了哪些目录
2. **检查是否有 CLAUDE.md** — 在这些目录或其父目录中查找 CLAUDE.md
3. **添加有价值的经验** — 如果你发现了未来开发者/Agent 应该知道的内容：
   - 该模块特有的 API 模式或约定
   - 易错点或非显而易见的坑
   - 文件间的依赖关系
   - 该模块的测试方式
   - 配置或环境要求

**好的 CLAUDE.md 追加内容示例：**
- "修改 X 时，同步更新 Y 以保持一致"
- "此模块所有 API 调用使用 Z 模式"
- "测试需要开发服务器运行在 PORT 3000"
- "字段名必须与模板完全一致"

**不要添加：**
- 具体故事的实施细节
- 临时的调试笔记
- 已在 progress.txt 中的信息

只有当你发现了**真正可复用的知识**且对该目录的后续工作有帮助时，才更新 CLAUDE.md。

## 质量要求

- **Flutter 前端：** 必须通过 `flutter analyze`（使用 `/c/Users/xiaohei/flutter/bin/flutter analyze`）
- **Java 后端：** 必须通过 Maven 编译（`cd backend && mvn compile`）
- 不要提交有问题的代码
- 保持修改聚焦且最小化
- 遵循现有代码模式

## 浏览器测试

对于任何涉及 UI 变更的用户故事，如果配置了浏览器或移动端测试工具（如通过 MCP），请验证：

1. 导航到相关页面
2. 确认 UI 变更符合预期
3. 如对进度日志有帮助，可截图

如果没有浏览器/移动端测试工具，在进度报告中注明需要手动验证。

## 终止条件

完成一个用户故事后，检查是否所有故事都已 `passes: true`。

如果所有故事都已完成并通过，回复：
<promise>COMPLETE</promise>

如果仍有 `passes: false` 的故事，正常结束回复（下一次迭代将继续下一个故事）。

## 注意事项

- **PRD 文件位置**：PRD 在 `scripts/ralph/prd.json`（JSON 格式，包含 `userStories` 数组）
- **进度日志位置**：进度日志在 `scripts/ralph/progress.txt`
- **JSON 配置文件**：企业微信等外部服务的 JSON 配置放在 `backend/config/` 目录下

## 重要

- 每次迭代只处理**一个**用户故事
- 频繁提交
- 保持 CI 绿色
- 开始前先阅读 `progress.txt` 中的 Codebase Patterns 章节

## 发布流程（Deploy / Release）

当用户提到「部署」「上线」「发布」「发版」「release」「deploy」「build apk」「更新版本」等关键词时，必须调用 `.claude/skills/deploy/skill.yaml` 技能（通过 Skill 工具），严格按照该技能中的发布流程执行。

**核心要点：**
1. 先查数据库 `SELECT MAX(version_code) FROM app_versions;` 确定 versionCode（当前最大 4065）
2. APK 内的 versionCode（pubspec.yaml）必须**等于**服务器数据库中的 versionCode
3. 走 API 上传到 Gitee Release，不用浏览器
4. 不要推送源码分支到 Gitee，只推送 tag
