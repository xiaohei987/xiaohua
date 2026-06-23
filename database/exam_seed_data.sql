-- ==========================================================
-- 考试试炼 — 示例数据
-- 用于验证前后端流程，实际数据需通过PDF提取脚本导入
-- ==========================================================

USE xiaohua_class;

-- 语文试卷
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, time_limit, difficulty, status)
VALUES ('exam-chinese-7a-001', 'chinese', '7', '上册', 1, '七年级语文上册期中测试卷', '七年级上册语文_题目与答案汇总.pdf', 5, 50, 60, 2, 1);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-001-q01', 'exam-chinese-7a-001', 1, 1, '《春》的作者是哪位现代著名散文家？', '["老舍", "朱自清", "鲁迅", "巴金"]', '朱自清', '《春》是现代著名散文家朱自清的经典作品。', 10, 0),
('exam-chinese-7a-001-q02', 'exam-chinese-7a-001', 2, 2, '盼望着，盼望着，东风来了，_________。', NULL, '春天的脚步近了', '这是文章开头的经典句子。', 10, 0),
('exam-chinese-7a-001-q03', 'exam-chinese-7a-001', 1, 3, '下列对课文内容理解不正确的一项是？', '["文章描绘了春草图、春花图、春风图、春雨图、迎春图五幅画面", "文章表达了对冬天的留恋之情", "吹面不寒杨柳风出自志南和尚的绝句", "红的像火，粉的像霞，白的像雪描写的是春花的颜色"]', '文章表达了对冬天的留恋之情', '文章表达的是对春天的热爱和赞美。', 10, 0),
('exam-chinese-7a-001-q04', 'exam-chinese-7a-001', 4, 4, '《济南的冬天》中，济南的冬天是温晴的。', NULL, '正确', '温晴是济南冬天最突出的特点。', 10, 0),
('exam-chinese-7a-001-q05', 'exam-chinese-7a-001', 3, 5, '请简要分析《春》中盼春、绘春、赞春的结构特点。', NULL, '文章采用总分总的结构，先盼春，再绘春（五幅图画），最后赞春。', '文章结构清晰，层次分明。', 10, 0);

-- 数学试卷
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, time_limit, difficulty, status)
VALUES ('exam-math-7b-001', 'math', '7', '下册', 1, '七年级数学下册期中考试', '七年级数学期中考试试卷.pdf', 5, 50, 60, 3, 1);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-math-7b-001-q01', 'exam-math-7b-001', 1, 1, '下列是二元一次方程的是（  ）', '["x+y=5", "x²+y=3", "x+y+z=1", "xy=2"]', 'x+y=5', '二元一次方程：两个未知数，每个未知数次数为1。x+y=5符合。', 10, 0),
('exam-math-7b-001-q02', 'exam-math-7b-001', 5, 2, '计算: (-3)^2 + √16 - |-5|', NULL, '8', '(-3)^2=9, √16=4, |-5|=5, 所以 9+4-5=8', 10, 0),
('exam-math-7b-001-q03', 'exam-math-7b-001', 2, 3, '解方程组 {y=3x, x+y=8}，得 x=______，y=______。', NULL, '2 6', '代入：x+3x=8 → 4x=8 → x=2, y=6。', 10, 0),
('exam-math-7b-001-q04', 'exam-math-7b-001', 1, 4, '下列各数中，是无理数的是？', '["0.5", "√9", "π", "-2"]', 'π', 'π是无限不循环小数，属于无理数。', 10, 0),
('exam-math-7b-001-q05', 'exam-math-7b-001', 5, 5, '解方程: 2x - 5 = 3(x - 2)', NULL, '1', '2x-5=3x-6, -5+6=3x-2x, x=1', 10, 0);

-- 历史试卷
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, time_limit, difficulty, status)
VALUES ('exam-history-7b-001', 'history', '7', '下册', 1, '七年级历史下册第一单元素养达标训练', '历史试卷_第一单元素养达标训练.pdf', 5, 50, 45, 2, 1);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-history-7b-001-q01', 'exam-history-7b-001', 1, 1, '隋朝大运河以哪个城市为中心？', '["长安", "洛阳", "开封", "杭州"]', '洛阳', '隋朝大运河以洛阳为中心。', 10, 0),
('exam-history-7b-001-q02', 'exam-history-7b-001', 2, 2, '唐朝的建立者是______，年号是______。', NULL, '李渊 武德', '李渊于618年建立唐朝，年号武德。', 10, 0),
('exam-history-7b-001-q03', 'exam-history-7b-001', 1, 3, '科举制度创立于哪个朝代？', '["秦朝", "汉朝", "隋朝", "唐朝"]', '隋朝', '隋文帝开始用分科考试选拔官员，隋炀帝设进士科。', 10, 0),
('exam-history-7b-001-q04', 'exam-history-7b-001', 4, 4, '武则天是中国历史上唯一的女皇帝。', NULL, '正确', '武则天于690年称帝，改国号为周。', 10, 0),
('exam-history-7b-001-q05', 'exam-history-7b-001', 3, 5, '简述贞观之治出现的原因。', NULL, '吸取隋亡教训，轻徭薄赋，善于纳谏，重用贤才。', '唐太宗励精图治，政治清明。', 10, 0);

-- 地理试卷
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, time_limit, difficulty, status)
VALUES ('exam-geography-7a-001', 'geography', '7', '上册', 1, '七年级地理上册综合测试', '七年级地理上册_全册题目与答案汇总.pdf', 5, 50, 45, 2, 1);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-geography-7a-001-q01', 'exam-geography-7a-001', 1, 1, '地球的平均半径约为多少千米？', '["6371", "40000", "6357", "6378"]', '6371', '地球平均半径约6371千米。', 10, 0),
('exam-geography-7a-001-q02', 'exam-geography-7a-001', 2, 2, '地球仪上，纬线指示______方向，经线指示______方向。', NULL, '东西 南北', '纬线平行于赤道，指示东西方向；经线连接南北两极。', 10, 0),
('exam-geography-7a-001-q03', 'exam-geography-7a-001', 1, 3, '下列比例尺中，最大的是？', '["1:1000", "1:10000", "1:100000", "1:1000000"]', '1:1000', '比例尺越大，分母越小。', 10, 0),
('exam-geography-7a-001-q04', 'exam-geography-7a-001', 4, 4, '等高线越密，表示坡度越陡。', NULL, '正确', '等高线密集表示坡度陡，稀疏表示坡度缓。', 10, 0),
('exam-geography-7a-001-q05', 'exam-geography-7a-001', 3, 5, '简述地图三要素。', NULL, '比例尺、方向、图例和注记', '地图三要素是比例尺、方向、图例和注记。', 10, 0);

-- 政治试卷
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, time_limit, difficulty, status)
VALUES ('exam-politics-7a-001', 'politics', '7', '上册', 1, '七年级政治上册综合测试', '题目与答案汇总.pdf', 5, 50, 45, 2, 1);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-politics-7a-001-q01', 'exam-politics-7a-001', 1, 1, '中学时代是人生发展的一个新阶段，它为我们的一生奠定重要基础。', '["正确", "错误"]', '正确', '中学时代见证着一个人从少年到青年的生命进阶。', 10, 0),
('exam-politics-7a-001-q02', 'exam-politics-7a-001', 2, 2, '梦想是对未来美好生活的愿望，它能不断激发我们生命的热情和勇气。少年的梦想应与______紧密相连，与______密不可分。', NULL, '个人的人生目标 时代的脉搏', '少年的梦想应与个人的人生目标、时代的脉搏紧密相连。', 10, 0),
('exam-politics-7a-001-q03', 'exam-politics-7a-001', 1, 3, '下列关于学习的说法正确的是？', '["学习只在学校进行", "学习需要自觉主动的态度", "学习只是接受知识", "学习是痛苦的"]', '学习需要自觉主动的态度', '学习不仅在学校进行，也不只是接受知识。', 10, 0),
('exam-politics-7a-001-q04', 'exam-politics-7a-001', 4, 4, '认识自己是一个过程，随着年龄的增长和生活阅历的增加，我们不断探索自己、发现自己。', NULL, '正确', '认识自己是一个长期的过程。', 10, 0),
('exam-politics-7a-001-q05', 'exam-politics-7a-001', 3, 5, '怎样学会学习？', NULL, '发现并保持对学习的兴趣，掌握科学的学习方法，善于运用不同的学习方式。', '学会学习需要兴趣、方法和方式的结合。', 10, 0);

-- 生物试卷
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, time_limit, difficulty, status)
VALUES ('exam-biology-7a-001', 'biology', '7', '上册', 1, '七年级生物上册综合测试', '生物习题集_题目与答案.pdf', 5, 50, 45, 2, 1);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-biology-7a-001-q01', 'exam-biology-7a-001', 1, 1, '除病毒外，生物体结构和功能的基本单位是？', '["细胞", "组织", "器官", "系统"]', '细胞', '细胞是生物体结构和功能的基本单位。', 10, 0),
('exam-biology-7a-001-q02', 'exam-biology-7a-001', 2, 2, '植物细胞特有的结构有______、______和______。', NULL, '细胞壁 叶绿体 液泡', '动物细胞没有细胞壁、叶绿体和液泡。', 10, 0),
('exam-biology-7a-001-q03', 'exam-biology-7a-001', 1, 3, '下列属于生物的是？', '["机器人", "珊瑚", "病毒", "钟乳石"]', '病毒', '病毒虽然没有细胞结构，但能繁殖，属于生物。', 10, 0),
('exam-biology-7a-001-q04', 'exam-biology-7a-001', 4, 4, '细胞膜具有控制物质进出细胞的作用。', NULL, '正确', '细胞膜能选择性地让有用物质进入，废物排出。', 10, 0),
('exam-biology-7a-001-q05', 'exam-biology-7a-001', 3, 5, '简述细胞分裂的过程。', NULL, '细胞核先分裂，然后细胞质分裂，最后形成新的细胞膜和细胞壁。', '细胞分裂是一个有序的过程。', 10, 0);

-- 题库示例（语文题库）
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, status)
VALUES ('exam-chinese-7a-qb001', 'chinese', '7', '上册', 2, '七年级上册语文题目与答案汇总', '七年级上册语文_题目与答案汇总.pdf', 3, 30, 1);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score)
VALUES
('exam-chinese-7a-qb001-q01', 'exam-chinese-7a-qb001', 1, 1, '《济南的冬天》的作者老舍，原名是什么？', '["周树人", "舒庆春", "沈德鸿", "李尧棠"]', '舒庆春', '老舍，原名舒庆春，字舍予。', 10),
('exam-chinese-7a-qb001-q02', 'exam-chinese-7a-qb001', 2, 2, '济南的冬天是_________的。', NULL, '温晴', '温晴是济南冬天最突出的特点。', 10),
('exam-chinese-7a-qb001-q03', 'exam-chinese-7a-qb001', 1, 3, '作者把济南比作什么，来表现其温暖安适的特点？', '["摇篮", "小摇篮", "母亲", "婴儿"]', '小摇篮', '作者把济南四周的小山比作小摇篮。', 10);

-- ==========================================================
-- AI语文题库（虚拟试卷，用于存储AI生成的题目）
-- ==========================================================
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, time_limit, difficulty, status)
VALUES ('ai-chinese-bank', 'chinese', '7', '上册', 2, 'AI语文题库', 'AI生成', 0, 0, 0, 2, 1);
