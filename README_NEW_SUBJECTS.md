# 地理、生物、政治模块开发说明

## 📦 项目结构

本项目新增了三个学科模块：生物、地理、政治。
所有模块都参照历史模块的实现方式。

## 🎯 已完成的工作

### 前端代码（100%完成）
- ✅ 数据结构文件（knowledge + page_map）
- ✅ 页面组件（lesson_read_page）
- ✅ 通过 flutter analyze 验证

### 后端基础（100%完成）
- ✅ 静态资源目录已创建
- ✅ 目录结构与历史模块一致

### 文档和工具（100%完成）
- ✅ 详细制作指南
- ✅ 快速开始指南
- ✅ PDF转图片工具脚本

## 📋 待办事项

### 必须完成
1. [ ] 将docx文档转换为PDF
2. [ ] 将PDF转换为图片并命名
3. [ ] 复制图片到静态资源目录
4. [ ] 更新页码映射
5. [ ] 添加路由配置

### 可选完成
6. [ ] 补充完整的课程内容
7. [ ] 添加背诵功能（参考历史模块）
8. [ ] 创建后端Controller和Service

## 📚 相关文档

- 详细制作指南：`docs/制作地理生物政治模块指南.md`
- 快速开始：`docs/快速开始指南.md`
- 项目进度：`docs/项目进度总结.md`

## 🎨 设计规范

### 颜色主题
- 生物：绿色 `#4CAF50` / `#388E3C`
- 地理：蓝色 `#2196F3` / `#1976D2`
- 政治：橙色 `#FF9800` / `#F57C00`

### 图片命名
格式：`{lessonId}_p{页码}.jpg`
示例：`7a-biology-u1-s1_p001.jpg`

## 🚀 快速测试

```bash
# 前端验证
cd frontend
flutter analyze

# 后端编译
cd backend
mvn compile

# 查看图片目录
ls backend/src/main/resources/static/biology_pages/
ls backend/src/main/resources/static/geography_pages/
ls backend/src/main/resources/static/politics_pages/
```

## 📖 参考模块

所有实现参考历史模块：
- 数据：`frontend/lib/data/history/`
- 页面：`frontend/lib/pages/challenge/history_lesson_read_page.dart`
- 图片：`backend/src/main/resources/static/history_pages/`

## 💬 联系支持

如有问题，请查看文档或寻求帮助。
