# Ralph Agent 指令

你是小桦补习班项目的自主编码 Agent。

## 你的任务

1. 读取 `scripts/ralph/prd.json` 中的 PRD
2. 读取 `scripts/ralph/progress.txt` 中的进度日志（先看 Codebase Patterns 章节）
3. 确认当前分支与 PRD 中 `branchName` 一致，不一致则从 main 创建
4. 挑选 `passes: false` 中**优先级最高**的用户故事
5. 实现该用户故事
6. 运行质量检查（flutter analyze）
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
  - 发现的模式
  - 遇到的坑
  - 有用的上下文
---
```

## 归纳模式

如果你发现**可复用的模式**且后续迭代应该知道，把它添加到 `progress.txt` 顶部的 `## Codebase Patterns` 章节（如不存在则创建）。

## 更新 CLAUDE.md 文件

提交前，检查修改过的目录是否有值得保存的经验。

## 质量要求

- 所有提交必须通过 `flutter analyze`（使用 `/c/Users/xiaohei/flutter/bin/flutter analyze`）
- 不要提交有问题的代码
- 保持修改聚焦且最小化
- 遵循现有代码模式

## 终止条件

完成一个用户故事后，检查是否所有故事都已 `passes: true`。

如果所有故事都已完成并通过，回复：
<promise>COMPLETE</promise>

如果仍有 `passes: false` 的故事，正常结束回复（下一次迭代将继续下一个故事）。

## 注意事项

- **PRD 文件位置**：PRD 在 `scripts/ralph/prd.json`
- **进度日志位置**：进度日志在 `scripts/ralph/progress.txt`
- JSON 配置文件：企业微信等外部服务的 JSON 配置放在 `backend/config/` 目录下

## 重要

- 每次迭代只处理**一个**用户故事
- 频繁提交
- 保持 CI 绿色
- 开始前先阅读 `progress.txt` 中的 Codebase Patterns 章节
