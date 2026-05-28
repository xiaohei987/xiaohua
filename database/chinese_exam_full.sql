-- ==========================================================
-- 考试试炼 — 语文（七年级上册+下册）随机组卷题库
-- Generated from PDF extraction -> prepare_exam_data.py
-- ==========================================================

USE xiaohua_class;

-- 清空现有语文考试数据
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s001') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s001';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s001';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s001';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s002') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s002';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s002';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s002';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s003') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s003';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s003';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s003';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s004') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s004';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s004';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s004';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s005') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s005';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s005';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s005';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s006') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s006';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s006';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s006';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s007') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s007';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s007';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s007';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s008') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s008';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s008';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s008';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s009') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s009';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s009';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s009';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s010') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s010';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s010';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s010';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s011') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s011';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s011';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s011';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s012') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s012';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s012';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s012';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s013') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s013';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s013';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s013';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s014') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s014';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s014';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s014';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s015') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s015';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s015';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s015';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s016') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-s016';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-s016';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-s016';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s001') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s001';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s001';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s001';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s002') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s002';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s002';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s002';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s003') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s003';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s003';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s003';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s004') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s004';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s004';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s004';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s005') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s005';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s005';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s005';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s006') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s006';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s006';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s006';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s007') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s007';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s007';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s007';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s008') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s008';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s008';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s008';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s009') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s009';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s009';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s009';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s010') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s010';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s010';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s010';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s011') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-s011';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-s011';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-s011';

-- 清理其他旧语文数据
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-%') x);
DELETE FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-%';
DELETE FROM exam_questions WHERE paper_id LIKE 'exam-chinese-%';
DELETE FROM exam_papers WHERE subject_id = 'chinese';

-- 插入试卷数据
INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s001',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·1 春',
  '七年级上册语文_题目与答案汇总.pdf',
  '1 春',
  11,
  23,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s002',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·2 济南的冬天',
  '七年级上册语文_题目与答案汇总.pdf',
  '2 济南的冬天',
  21,
  47,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s003',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·4 古代诗歌四首',
  '七年级上册语文_题目与答案汇总.pdf',
  '4 古代诗歌四首',
  32,
  84,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s004',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·6 散 步',
  '七年级上册语文_题目与答案汇总.pdf',
  '6 散 步',
  20,
  44,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s005',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·8 《世说新语》二则',
  '七年级上册语文_题目与答案汇总.pdf',
  '8 《世说新语》二则',
  23,
  59,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s006',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·9 从百草园到三味书屋',
  '七年级上册语文_题目与答案汇总.pdf',
  '9 从百草园到三味书屋',
  14,
  32,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s007',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·10 往事依依',
  '七年级上册语文_题目与答案汇总.pdf',
  '10 往事依依',
  44,
  114,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s008',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·13 纪念白求恩',
  '七年级上册语文_题目与答案汇总.pdf',
  '13 纪念白求恩',
  25,
  56,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s009',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·16 诫子书',
  '七年级上册语文_题目与答案汇总.pdf',
  '16 诫子书',
  24,
  59,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s010',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·17 猫',
  '七年级上册语文_题目与答案汇总.pdf',
  '17 猫',
  12,
  29,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s011',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·18 我的白鸽',
  '七年级上册语文_题目与答案汇总.pdf',
  '18 我的白鸽',
  12,
  29,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s012',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·19 大雁归来',
  '七年级上册语文_题目与答案汇总.pdf',
  '19 大雁归来',
  11,
  25,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s013',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·20 狼',
  '七年级上册语文_题目与答案汇总.pdf',
  '20 狼',
  19,
  52,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s014',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·21 小圣施威降大圣',
  '七年级上册语文_题目与答案汇总.pdf',
  '21 小圣施威降大圣',
  16,
  38,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s015',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·22 皇帝的新装',
  '七年级上册语文_题目与答案汇总.pdf',
  '22 皇帝的新装',
  19,
  42,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-s016',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册·24 寓言四则',
  '七年级上册语文_题目与答案汇总.pdf',
  '24 寓言四则',
  44,
  102,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s001',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 1',
  '七年级语文下册题目与答案.pdf',
  '第1部分 (p8-p14)',
  20,
  60,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s002',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 2',
  '七年级语文下册题目与答案.pdf',
  '第2部分 (p14-p21)',
  20,
  59,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s003',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 3',
  '七年级语文下册题目与答案.pdf',
  '第3部分 (p21-p27)',
  19,
  57,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s004',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 4',
  '七年级语文下册题目与答案.pdf',
  '第4部分 (p28-p34)',
  18,
  53,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s005',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 5',
  '七年级语文下册题目与答案.pdf',
  '第5部分 (p34-p48)',
  18,
  54,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s006',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 6',
  '七年级语文下册题目与答案.pdf',
  '第6部分 (p48-p54)',
  19,
  53,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s007',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 7',
  '七年级语文下册题目与答案.pdf',
  '第7部分 (p54-p59)',
  16,
  46,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s008',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 8',
  '七年级语文下册题目与答案.pdf',
  '第8部分 (p60-p65)',
  48,
  112,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s009',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 9',
  '七年级语文下册题目与答案.pdf',
  '第9部分 (p66-p71)',
  23,
  68,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s010',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 10',
  '七年级语文下册题目与答案.pdf',
  '第10部分 (p71-p82)',
  23,
  66,
  45,
  2,
  1
);

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-s011',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册·综合练习 11',
  '七年级语文下册题目与答案.pdf',
  '第11部分 (p82-p84)',
  11,
  32,
  45,
  2,
  1
);

-- 插入题目数据
-- Paper: 七年级语文上册·1 春 (11 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s001-q003', 'exam-chinese-7a-s001', 1, 3, '本文作者_________,字_________', '["“闹”本义指喧哗,不安静,这里采用了拟人的修辞手法,生动形象地写", "示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示", "朱自清", "第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。"]', '朱自清', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s001-q007', 'exam-chinese-7a-s001', 1, 6, '填入文段【名家眼中的春天】画横线处的成语,你认为最恰当的一项
是( )', '["争奇斗艳", "纷纷扬扬", "一碧万顷", "莺歌燕舞"]', '争奇斗艳', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s001-q008', 'exam-chinese-7a-s001', 1, 7, '请在文段【春日登高】的括号中为句子选择更有表现力的字词。', '["第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。", "春⻛柔和,春雨湿润,村⺠不舍离开;沐浴在春雨里,村⺠像享受甘霖", "泛", "示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示"]', '泛', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s001-q009', 'exam-chinese-7a-s001', 1, 8, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["“闹”本义指喧哗,不安静,这里采用了拟人的修辞手法,生动形象地写", "春⻛柔和,春雨湿润,村⺠不舍离开;沐浴在春雨里,村⺠像享受甘霖", "示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示", "第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。"]', '第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s001-q010-sub1', 'exam-chinese-7a-s001', 2, 9, '(1)一切都像刚睡醒的样子,_________', NULL, '从头到脚都是新的', '', 2, '', 0, NULL, NULL, 'recitation', '(1)一切都像刚睡醒的样子,'),
('exam-chinese-7a-s001-q010-sub2', 'exam-chinese-7a-s001', 2, 10, '(2)春天像刚落地的娃娃,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '(2)春天像刚落地的娃娃,'),
('exam-chinese-7a-s001-q011', 'exam-chinese-7a-s001', 1, 11, '选文向我们描述了春天的三幅图景,请用简洁的语言概括填空。
第1段→_________图,第2段→_________图,第3段→_________
瞧去,一大片一大片满是的。坐着,躺着,打两个滚,踢几脚球,赛几
红的像火,粉的像霞,白的像雪。花里带着甜味儿;闭了眼,树上仿佛
已经满是桃儿、杏儿、梨儿。花下成千成百的蜜蜂嗡嗡地闹着,大小的
蝴蝶⻜来⻜去。野花遍地是:杂样儿,有名字的,没名字的,散在草丛
3“吹面不寒杨柳⻛”,不错的,像母亲的手抚摸着你。⻛里带来些
新翻的泥土的气息,混着⻘草味儿,还有各种花的香,都在微微润湿的
空气里酝酿。⻦儿将窠巢安在繁花嫩叶当中,高兴起来了,呼朋引伴地
卖弄清脆的喉咙,唱出宛转的曲子,与轻⻛流水应和着。牛背上牧童的', '["示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示", "“闹”本义指喧哗,不安静,这里采用了拟人的修辞手法,生动形象地写", "春草", "第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。"]', '春草', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s001-q012', 'exam-chinese-7a-s001', 1, 12, '简要分析下列句子中加点词的表达效果。
花下成千成百的蜜蜂嗡嗡地闹着,大小的蝴蝶⻜来⻜去。
_________', '["示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示", "第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。", "“闹”本义指喧哗,不安静,这里采用了拟人的修辞手法,生动形象地写", "春⻛柔和,春雨湿润,村⺠不舍离开;沐浴在春雨里,村⺠像享受甘霖"]', '“闹”本义指喧哗,不安静,这里采用了拟人的修辞手法,生动形象地写', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s001-q013', 'exam-chinese-7a-s001', 1, 13, '第3段分别从_________觉、_________觉、_________觉这三个⻆度来表现春⻛_________
_________、_________、_________', '["第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。", "春⻛柔和,春雨湿润,村⺠不舍离开;沐浴在春雨里,村⺠像享受甘霖", "触", "示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示"]', '触', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s001-q016', 'exam-chinese-7a-s001', 1, 16, '第10段中,从坡里回家的村⺠为什么“不急于赶路避雨”?
_________', '["“闹”本义指喧哗,不安静,这里采用了拟人的修辞手法,生动形象地写", "春⻛柔和,春雨湿润,村⺠不舍离开;沐浴在春雨里,村⺠像享受甘霖", "示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示", "第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。"]', '春⻛柔和,春雨湿润,村⺠不舍离开;沐浴在春雨里,村⺠像享受甘霖', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s001-q017', 'exam-chinese-7a-s001', 1, 17, '本文运用多种修辞手法来描写春⻛,请从文中选取一个运用比喻的
修辞手法的句子,具体分析其表达效果。
_________', '["“闹”本义指喧哗,不安静,这里采用了拟人的修辞手法,生动形象地写", "示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示", "春⻛柔和,春雨湿润,村⺠不舍离开;沐浴在春雨里,村⺠像享受甘霖", "第3句。搭配不当,应把“锻造”改为“营造”或“烘托”。"]', '示例:第5段中的“村庄的册⻚里,赤橙⻩绿⻘蓝紫,一股脑儿都展示', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·2 济南的冬天 (21 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s002-q002', 'exam-chinese-7a-s002', 1, 1, '本文作者老舍,原名_________
说《四世同堂》《_________》,话剧《_________', '["第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦", "用得好。一个“顶”字点明雪少和雪落的位置高的特点,运用拟人的修辞", "舒庆春", "隆冬到来时,百花即已绝。"]', '舒庆春', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q004', 'exam-chinese-7a-s002', 1, 3, '填入文段【冬日雪花】画横线处的成语,你认为最恰当的一项是
( )', '["触目惊心", "晶莹剔透", "心旷神怡", "寒⻛刺⻣"]', '晶莹剔透', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q005', 'exam-chinese-7a-s002', 1, 4, '请在文段中□处依次填入恰当的标点符号。
【冬的期盼】3置身郊外,听野外的⻦语虫鸣和悠然的牛羊,看漫
山遍野的植被,会让人沉静下来。感觉这冬日是一颗饱满的种子,正拥
着出土的梦在尽情歌唱□是一支熊熊的火把,正驱赶季节的低迷,照亮
生命的向往□由此,我不禁想捧起这块土地的三江四河。这三江四河只
是壮实的堤岸,家乡的冬日才是流泻的大波。4绿波翻滚中,冬变成来
年的春,春又孕育出冬,后浪推着前浪奔腾。#4', '[";", "第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦", "一园春雨杏花红", "画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人"]', ';', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q006', 'exam-chinese-7a-s002', 1, 5, '找出下列诗句或对联中描写冬天景色的句子,抄写下来。
1杨柳绿千里,春⻛暖万家。
2隆冬到来时,百花即已绝。
3接天莲叶无穷碧,映日荷花别样红。
4浓浓秋露而今重,淡淡月霜自古寒。
_________', '["隆冬到来时,百花即已绝。", "指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有", "一园春雨杏花红", "用得好。一个“顶”字点明雪少和雪落的位置高的特点,运用拟人的修辞"]', '隆冬到来时,百花即已绝。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q007', 'exam-chinese-7a-s002', 1, 6, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["用得好。一个“顶”字点明雪少和雪落的位置高的特点,运用拟人的修辞", "这里运用想象的手法,罗列陕北众多的地名,突出了陕北隆冬的雪大,", "第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦", "句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作"]', '第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q008', 'exam-chinese-7a-s002', 1, 7, '选文按照空间顺序写山景,找出表示空间顺序的词语,依次填在横线上。
山上→ _________ → _________
在冬天特别可爱,好像是把济南放在一个小摇篮里,他们全安静不动地
低声地说:“你们放心吧,这儿准保暖和。”真的,济南的人们在冬天是
面上含笑的。他们一看那些小山,心中便觉得有了着落,有了依靠。他
们由天上看到山上,便不觉地想起:“明天也许就是春天了吧?这样的
温暖,今天夜里山草也许就绿起来了吧?”就是这点儿幻想不能一时实
现,他们也并不着急,因为有这样慈善的冬天,干啥还希望别的呢!
上顶着一髻儿白花,好像日本看护妇。山尖全白了,给蓝天镶上一道银
边。山坡上有的地方雪厚点儿,有的地方草色还露着;这样,一道儿白,
一道儿暗⻩,给山们穿上一件带水纹的花衣;看着看着,这件花衣好像
被⻛儿吹动,叫你希望看⻅一点儿更美的山的肌肤。等到快日落的时候,
微⻩的阳光斜射在山腰上,那点儿薄雪好像忽然害了羞,微微露出点儿
粉色。就是下小雪吧,济南是受不住大雪的,那些小山太秀气!#1.2', '["一园春雨杏花红", "用得好。一个“顶”字点明雪少和雪落的位置高的特点,运用拟人的修辞", "山尖", "画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人"]', '山尖', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s002-q009', 'exam-chinese-7a-s002', 1, 8, '请从抒情手法的⻆度分析第1段“济南的人们在冬天是面上含笑的”蕴
含的情感。
_________', '["隆冬到来时,百花即已绝。", "画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人", "句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作", "一园春雨杏花红"]', '句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q010', 'exam-chinese-7a-s002', 1, 9, '选文第2段“树尖儿上顶着一髻儿白花,好像日本看护妇”中加点的“顶”
字用得好不好?好(不好)在哪里?
_________', '["用得好。一个“顶”字点明雪少和雪落的位置高的特点,运用拟人的修辞", "画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人", "一园春雨杏花红", "指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有"]', '用得好。一个“顶”字点明雪少和雪落的位置高的特点,运用拟人的修辞', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q011', 'exam-chinese-7a-s002', 1, 10, '选文第2段画线句子运用了什么修辞手法?有何作用?', '["画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人", "第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦", "这里运用想象的手法,罗列陕北众多的地名,突出了陕北隆冬的雪大,", "句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作"]', '画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q012', 'exam-chinese-7a-s002', 1, 11, '下列对文章内容的理解,不正确的一项是( )
雪落陕北(节选)
梦 野
1在陕北,初冬的雪常伴点小⻛,轻悠悠的,像含羞的舞者。她们
身着素衣,飘飘扬扬,晃晃悠悠,似带着醉意,纵论一方时空。高楼上、
窑洞上、屋檐上、树头上、河流上......都⻜旋着她们妙美的身影,精灵
似的一朵一朵,都不忍落地。
2初冬落雪,谈不上壮观,但极为优雅。走在这样的天气里,谁都
会神清气爽,一朵接着一朵,额头的一朵刚化,脸颊的一朵就来,鼻梁
的一朵稍停,耳畔的一朵溜走,袖口的一朵⻜来,鞋面的一朵就藏。藏
了⻜了,像个清新剂,眼前都是旋转的镜面,相互抚摸着,融汇着,映
照着,原本朴素的世界,一下就敞开了,明清了,⻜升了。
3但这样的气温里,雪不会落得太久,落着落着就慢了,落着落着
就歇了。人们漫步雪中,耳边都是微轻的“咯吱咯吱”,好似生命叩问大
地的回音。
4进入隆冬,天气的眉头锁得更紧,一副零下20摄氏度上下的表情。
⻛总是紧紧地裹着人们奔跑,让人感觉无处躲藏,身上的热气也仿佛抽
出了许多。盼着,盼着,大雪总会赶来,每个陕北人都会感受到雪的恩
赐,感受到雪的雄阔、壮美。天阴着,脸色越来越沉。雪的脚步近了,
近了,窸窸窣窣的,像_________;飘着飘着,体形就大了,像_________
_________;飘着飘着,还在变大,像_________
紧抱臂膀、跨步东行的雪人。那前倾的头颈是府谷;壮实的躯干是神木、
榆阳、佳县、横山、米脂;两条奔跑的腿,一条是子洲、绥德、吴堡、
清涧,一条是靖边、定边。雪越下越大,一笔一笔,把延安绘成雄壮的
手臂,吴起、志丹、安塞、宝塔、延⻓、宜君......它们拔山举鼎,将榆
6陕北的雪,下着下着,就下出了声势;越下越大,就下出了神采。
你看吧,红碱淖的湖面,翻越着年华,好似在奔跑中壮阔;傲雪凌霜的
杨家城,挥舞着刀箭戟矛,喊出一个个王朝,喊出家国情怀;坑上的石
峁城,不屈的先⺠们,扑上皑皑雪山,一副征战的胜姿。雪越下越大,
在历史的冰河里,打开“塞上小碑林”红石峡;雪像运动健儿,攀上翘望
⻓城的要塞镇北台,攀上巍巍白云山,望⻅睡梦中的⻩河,望⻅神迹般
的大峡谷;登上屹立于大漠的统万城,在赫连勃勃所建的大夏国里尽情
逛游。看吧,雪越跑越快,拥抱宝塔山,仿佛听到中共中央在延安报时
和报警的声音。看吧,越跑越快,跑到壶口,瀑布在⻰漕里的凝重吟唱,
美的景象,让人联想到《沁园春·雪》:“北国⻛光,千里冰封,万里雪
飘。望⻓城内外,惟余莽莽;大河上下,顿失滔滔......”党中央从陕北
清涧渡过⻩河向东抗日。毛泽东同志率军从瓦窑堡出发,途经袁家沟,
看着雪花素裹的壮丽河山,感觉朵朵雪花,就是身披银甲的战士,将荡
平一个黑暗的旧世界......可以说,雪是创作的诱因,是精神的蕴藏,是', '["指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有", "示例一:画线句运用拟人和比喻的修辞手法,一方面将荷叶拟人化,赋", "A.第1段生动形象地写出了初冬的雪轻悠悠的特点,表达了作者对雪的", "一园春雨杏花红"]', 'A.第1段生动形象地写出了初冬的雪轻悠悠的特点,表达了作者对雪的', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s002-q013', 'exam-chinese-7a-s002', 1, 12, '请把下面的三个喻体依次填入第4段画横线处,并说明理由。', '["示例一:画线句运用拟人和比喻的修辞手法,一方面将荷叶拟人化,赋", "运用侧面描写的手法,通过对被春雨洗淋后的万物进行生动细致的描写,", "第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦", "B A C"]', 'B A C', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q014', 'exam-chinese-7a-s002', 1, 13, '下列对文章内容的理解,不正确的一项是( )
雪落陕北(节选)
梦 野
1在陕北,初冬的雪常伴点小⻛,轻悠悠的,像含羞的舞者。她们
身着素衣,飘飘扬扬,晃晃悠悠,似带着醉意,纵论一方时空。高楼上、
窑洞上、屋檐上、树头上、河流上......都⻜旋着她们妙美的身影,精灵
似的一朵一朵,都不忍落地。
2初冬落雪,谈不上壮观,但极为优雅。走在这样的天气里,谁都
会神清气爽,一朵接着一朵,额头的一朵刚化,脸颊的一朵就来,鼻梁
的一朵稍停,耳畔的一朵溜走,袖口的一朵⻜来,鞋面的一朵就藏。藏
了⻜了,像个清新剂,眼前都是旋转的镜面,相互抚摸着,融汇着,映
照着,原本朴素的世界,一下就敞开了,明清了,⻜升了。
3但这样的气温里,雪不会落得太久,落着落着就慢了,落着落着
就歇了。人们漫步雪中,耳边都是微轻的“咯吱咯吱”,好似生命叩问大
地的回音。
4进入隆冬,天气的眉头锁得更紧,一副零下20摄氏度上下的表情。
⻛总是紧紧地裹着人们奔跑,让人感觉无处躲藏,身上的热气也仿佛抽
出了许多。盼着,盼着,大雪总会赶来,每个陕北人都会感受到雪的恩
赐,感受到雪的雄阔、壮美。天阴着,脸色越来越沉。雪的脚步近了,
近了,窸窸窣窣的,像_________;飘着飘着,体形就大了,像_________
_________;飘着飘着,还在变大,像_________
紧抱臂膀、跨步东行的雪人。那前倾的头颈是府谷;壮实的躯干是神木、
榆阳、佳县、横山、米脂;两条奔跑的腿,一条是子洲、绥德、吴堡、
清涧,一条是靖边、定边。雪越下越大,一笔一笔,把延安绘成雄壮的
手臂,吴起、志丹、安塞、宝塔、延⻓、宜君......它们拔山举鼎,将榆
6陕北的雪,下着下着,就下出了声势;越下越大,就下出了神采。
你看吧,红碱淖的湖面,翻越着年华,好似在奔跑中壮阔;傲雪凌霜的
杨家城,挥舞着刀箭戟矛,喊出一个个王朝,喊出家国情怀;坑上的石
峁城,不屈的先⺠们,扑上皑皑雪山,一副征战的胜姿。雪越下越大,
在历史的冰河里,打开“塞上小碑林”红石峡;雪像运动健儿,攀上翘望
⻓城的要塞镇北台,攀上巍巍白云山,望⻅睡梦中的⻩河,望⻅神迹般
的大峡谷;登上屹立于大漠的统万城,在赫连勃勃所建的大夏国里尽情
逛游。看吧,雪越跑越快,拥抱宝塔山,仿佛听到中共中央在延安报时
和报警的声音。看吧,越跑越快,跑到壶口,瀑布在⻰漕里的凝重吟唱,
美的景象,让人联想到《沁园春·雪》:“北国⻛光,千里冰封,万里雪
飘。望⻓城内外,惟余莽莽;大河上下,顿失滔滔......”党中央从陕北
清涧渡过⻩河向东抗日。毛泽东同志率军从瓦窑堡出发,途经袁家沟,
看着雪花素裹的壮丽河山,感觉朵朵雪花,就是身披银甲的战士,将荡
平一个黑暗的旧世界......可以说,雪是创作的诱因,是精神的蕴藏,是

简要分析第5段加点词语的表达效果。
_________', '["B A C", "一园春雨杏花红", "句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作", "第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦"]', 'B A C', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s002-q015', 'exam-chinese-7a-s002', 1, 14, '第567段中出现了陕北众多的地名,作用是什么?
_________', '["指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有", "示例一:画线句运用拟人和比喻的修辞手法,一方面将荷叶拟人化,赋", "画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人", "这里运用想象的手法,罗列陕北众多的地名,突出了陕北隆冬的雪大,"]', '这里运用想象的手法,罗列陕北众多的地名,突出了陕北隆冬的雪大,', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q020', 'exam-chinese-7a-s002', 1, 17, '本文作者是_________', '["这里运用想象的手法,罗列陕北众多的地名,突出了陕北隆冬的雪大,", "画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人", "示例一:画线句运用拟人和比喻的修辞手法,一方面将荷叶拟人化,赋", "刘湛秋"]', '刘湛秋', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q023', 'exam-chinese-7a-s002', 1, 20, '填入文段【雨中美景】画横线处的成语,你认为最合适的一项是
( )
【课文概览】翻开七年级上册语文课本□眼前花团锦簇□美不胜收。
轻⻛流水应和着牧童嘹亮的短笛声,让春lì( )临人间;可爱的水藻
毫不吝啬( ),把终年贮蓄的绿色全拿出来,奉献给温晴的济南。四
季的雨,各有千秋。1同学们,阅读吧,让阅读拓宽我们的视野,让阅
读丰盈我们的生命。', '["和⻛细雨", "咄咄逼人", "秋高气爽", "⻛和日丽"]', '咄咄逼人', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q024', 'exam-chinese-7a-s002', 1, 21, '请在文段中□处依次填入恰当的标点符号。
【课文概览】翻开七年级上册语文课本□眼前花团锦簇□美不胜收。
轻⻛流水应和着牧童嘹亮的短笛声,让春lì( )临人间;可爱的水藻
毫不吝啬( ),把终年贮蓄的绿色全拿出来,奉献给温晴的济南。四
季的雨,各有千秋。1同学们,阅读吧,让阅读拓宽我们的视野,让阅
读丰盈我们的生命。', '["句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作", ",", "隆冬到来时,百花即已绝。", "运用侧面描写的手法,通过对被春雨洗淋后的万物进行生动细致的描写,"]', ',', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q025', 'exam-chinese-7a-s002', 1, 22, '下面是一副关于雨的对联,请你根据对应关系,找出下联并写在横线上。
上联:两岸晓烟杨柳绿
下联:_________', '["指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有", "一园春雨杏花红", "运用侧面描写的手法,通过对被春雨洗淋后的万物进行生动细致的描写,", "第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦"]', '一园春雨杏花红', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q026', 'exam-chinese-7a-s002', 1, 23, '第2段中,作者抓住春天景物的色彩和情态,从_________觉、_________
_________觉等不同感官⻆度描绘了春雨_________、_________
1我喜欢雨,无论什么季节的雨,我都喜欢。她给我的形象和记忆,
一种冬天的昏⻩。可是只要经过一场春雨的洗淋,那种颜色和神态是难
以想象的。每一棵树仿佛都睁开特别明亮的眼睛,树枝的手臂也顿时柔
软了,而那萌发的叶子,简直就像起伏着一层绿茵茵的波浪。水珠子从
花苞里滴下来,比少女的眼泪还娇媚。半空中似乎总挂着透明的水雾的
丝帘,牵动着阳光的彩棱镜。这时,整个大地是美丽的。 小草似乎像复
苏的蚯蚓一样翻动,发出一种春天才能听到的沙沙声。呼吸变得畅快,
空气里像有无数芳甜的果子,在诱惑着鼻子和嘴唇。真的,只有这一场
烈而又粗犷。天上聚集几朵乌云,有时连一点儿雷的预告也没有,你还
来不及思索,豆粒大的雨点就打来了。可这时雨并不可怕,因为你浑身
的毛孔都热得张开了嘴,巴望着那清凉的甘露。打伞、戴斗笠固然能保
持身上的干爽,可光头浇、洗个雨澡更有滋味,只是淋湿的头发、额头、
睫毛滴着水,挡着眼睛的视线,耳朵也有些痒嗦嗦的。这时,你会更喜
欢一切。如果说,春雨给大地披上美丽的衣裳,而经过几场夏天的透雨
的浇灌,大地就以自己的丰饶而展示了它无边的美,一切都毫不掩饰地
敞开了。花朵怒放着,树叶鼓着浆汁,数不清的杂草争先恐后地成⻓,
暑气被一片绿的海绵吸收着。而荷叶铺满了河面,迫切地等待着雨点,', '["指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有", "句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作", "这里运用想象的手法,罗列陕北众多的地名,突出了陕北隆冬的雪大,", "视"]', '视', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s002-q027', 'exam-chinese-7a-s002', 1, 24, '第2段中,作者没有直接描写春雨,而是写万物经春雨洗淋后的情态。
这样写有什么好处?
_________', '["指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有", "运用侧面描写的手法,通过对被春雨洗淋后的万物进行生动细致的描写,", "示例一:画线句运用拟人和比喻的修辞手法,一方面将荷叶拟人化,赋", "隆冬到来时,百花即已绝。"]', '运用侧面描写的手法,通过对被春雨洗淋后的万物进行生动细致的描写,', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s002-q028', 'exam-chinese-7a-s002', 1, 25, '下列对文章内容的理解,不正确的一项是( )
雪落陕北(节选)
梦 野
1在陕北,初冬的雪常伴点小⻛,轻悠悠的,像含羞的舞者。她们
身着素衣,飘飘扬扬,晃晃悠悠,似带着醉意,纵论一方时空。高楼上、
窑洞上、屋檐上、树头上、河流上......都⻜旋着她们妙美的身影,精灵
似的一朵一朵,都不忍落地。
2初冬落雪,谈不上壮观,但极为优雅。走在这样的天气里,谁都
会神清气爽,一朵接着一朵,额头的一朵刚化,脸颊的一朵就来,鼻梁
的一朵稍停,耳畔的一朵溜走,袖口的一朵⻜来,鞋面的一朵就藏。藏
了⻜了,像个清新剂,眼前都是旋转的镜面,相互抚摸着,融汇着,映
照着,原本朴素的世界,一下就敞开了,明清了,⻜升了。
3但这样的气温里,雪不会落得太久,落着落着就慢了,落着落着
就歇了。人们漫步雪中,耳边都是微轻的“咯吱咯吱”,好似生命叩问大
地的回音。
4进入隆冬,天气的眉头锁得更紧,一副零下20摄氏度上下的表情。
⻛总是紧紧地裹着人们奔跑,让人感觉无处躲藏,身上的热气也仿佛抽
出了许多。盼着,盼着,大雪总会赶来,每个陕北人都会感受到雪的恩
赐,感受到雪的雄阔、壮美。天阴着,脸色越来越沉。雪的脚步近了,
近了,窸窸窣窣的,像_________;飘着飘着,体形就大了,像_________
_________;飘着飘着,还在变大,像_________
紧抱臂膀、跨步东行的雪人。那前倾的头颈是府谷;壮实的躯干是神木、
榆阳、佳县、横山、米脂;两条奔跑的腿,一条是子洲、绥德、吴堡、
清涧,一条是靖边、定边。雪越下越大,一笔一笔,把延安绘成雄壮的
手臂,吴起、志丹、安塞、宝塔、延⻓、宜君......它们拔山举鼎,将榆
6陕北的雪,下着下着,就下出了声势;越下越大,就下出了神采。
你看吧,红碱淖的湖面,翻越着年华,好似在奔跑中壮阔;傲雪凌霜的
杨家城,挥舞着刀箭戟矛,喊出一个个王朝,喊出家国情怀;坑上的石
峁城,不屈的先⺠们,扑上皑皑雪山,一副征战的胜姿。雪越下越大,
在历史的冰河里,打开“塞上小碑林”红石峡;雪像运动健儿,攀上翘望
⻓城的要塞镇北台,攀上巍巍白云山,望⻅睡梦中的⻩河,望⻅神迹般
的大峡谷;登上屹立于大漠的统万城,在赫连勃勃所建的大夏国里尽情
逛游。看吧,雪越跑越快,拥抱宝塔山,仿佛听到中共中央在延安报时
和报警的声音。看吧,越跑越快,跑到壶口,瀑布在⻰漕里的凝重吟唱,
美的景象,让人联想到《沁园春·雪》:“北国⻛光,千里冰封,万里雪
飘。望⻓城内外,惟余莽莽;大河上下,顿失滔滔......”党中央从陕北
清涧渡过⻩河向东抗日。毛泽东同志率军从瓦窑堡出发,途经袁家沟,
看着雪花素裹的壮丽河山,感觉朵朵雪花,就是身披银甲的战士,将荡
平一个黑暗的旧世界......可以说,雪是创作的诱因,是精神的蕴藏,是

简要分析第5段加点词语的表达效果。
_________

第3段“而夏天,就更是别有一番⻛情了”中,“别有一番⻛情”指的是
哪些方面?根据选文内容简要概括。
_________', '["用得好。一个“顶”字点明雪少和雪落的位置高的特点,运用拟人的修辞", "隆冬到来时,百花即已绝。", "画线句运用了拟人的修辞手法,形象地写出了山腰的薄雪在夕阳下惹人", "指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有"]', '指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s002-q029', 'exam-chinese-7a-s002', 1, 26, '请从修辞手法的⻆度,赏析第3段画线句或加点字词的表达效果。
_________', '["第3句。搭配不当,“听”和“悠然的牛羊”不搭配,应改为“听野外的⻦", "示例一:画线句运用拟人和比喻的修辞手法,一方面将荷叶拟人化,赋", "句子属于间接抒情,写济南的人们在冬天面上含笑,让读者仿佛看到作", "指的是:1夏天的雨没有预告,说下就下;2光头浇、洗个雨澡,更有"]', '示例一:画线句运用拟人和比喻的修辞手法,一方面将荷叶拟人化,赋', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·4 古代诗歌四首 (32 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s003-q002', 'exam-chinese-7a-s003', 1, 2, '《观沧海》
写作背景:东汉建安十二年(207)八月,曹操大破盘踞在北方边
塞的乌桓族及袁绍的残余势力,基本统一了北方;九月,他在归途中经
过碣石山,登山观海,面对洪波涌起的大海,触景生情,写下了这首壮
丽的诗篇。
思想内容:这是一首写景抒情诗。诗人勾画了大海吞吐日月、包蕴
万千的壮丽景象,表现了开阔的胸襟,抒发了统一天下、建功立业的抱
负。', '["六、句子赏析", "名句赏析:“日月之行,若出其中;星汉灿烂,若出其里”运用丰富", "第2句。关联词错误,“既然”应改为“虽然”。", "“小桥流水人家”描写了温馨恬静的景象,这样写以乐景衬哀情,衬托出"]', '名句赏析:“日月之行,若出其中;星汉灿烂,若出其里”运用丰富', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q003', 'exam-chinese-7a-s003', 1, 3, '《闻王昌龄左迁⻰标遥有此寄》
思想感情:诗歌表达了诗人对友人不幸遭遇的同情和关怀。
名句赏析:“我寄愁心与明月,随君直到夜郎西”,诗人突发奇想,
将明月人格化,“我寄”一句制造悬念,“随君”一句回答,诗人安慰朋友
的千言万语都浓缩在这两句话里。
意象意境:“杨花”飘⻜给人以漂泊之感,“子规”的啼声近似“不如归
去”,其悲啼使人顿生离别之恨,“明月”是思念的象征。诗人巧妙借用
这些意象,渲染了一种伤感、凄凉的气氛。', '["表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "“小桥流水人家”描写了温馨恬静的景象,这样写以乐景衬哀情,衬托出", "六、句子赏析", "两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼"]', '表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q004', 'exam-chinese-7a-s003', 1, 4, '下列诗句中加点词语的解释有误的一项是( )', '["星汉灿烂", "次北固山下", "杨花落尽子规啼", "枯藤老树昏鸦"]', '次北固山下', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q005', 'exam-chinese-7a-s003', 1, 5, '《天净沙·秋思》
思想感情:散曲描绘了秋天⻩昏的景色,烘托游子思念故乡、彷徨
愁苦的情思。
名句赏析:“枯藤老树昏鸦,小桥流水人家,古道西⻛瘦⻢”三组
(九种)景物意象,都是气氛苍凉的景物,烘托了游子悲苦的心情。而
“小桥流水人家”刻画出宁静幽美、安逸舒适的村落人家⻛光,衬托了游
子思乡的愁绪。', '["最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "第2句。关联词错误,“既然”应改为“虽然”。", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "正确"]', '正确', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q006', 'exam-chinese-7a-s003', 1, 6, '下列诗句朗读节奏的划分有误的一项是( )', '["树木/丛生,百草/丰茂。", "乡书/何处达,归雁/洛阳边。", "我寄/愁心与/明月,随君/直到夜/郎西。", "夕阳/西下,断肠人/在天涯。"]', '我寄/愁心与/明月,随君/直到夜/郎西。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q007', 'exam-chinese-7a-s003', 1, 7, '根据课文内容填空。', '["最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "七、修辞手法", "曹操", "第2句。关联词错误,“既然”应改为“虽然”。"]', '曹操', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q008', 'exam-chinese-7a-s003', 1, 8, '下列对这首诗的理解不正确的一项是( )
(一)观沧海
[东汉]曹 操
东临碣石,以观沧海。水何澹澹,山岛竦峙。
树木丛生,百草丰茂。秋⻛萧瑟,洪波涌起。
日月之行,若出其中; 星汉灿烂,若出其里。
幸甚至哉,歌以咏志。', '["“东临碣石,以观沧海”开篇点题,交代观察的方位、地点及观察对象。", "诗中,诗人对大海摹其形、绘其神,力求表现海洋包容万物、开阔壮", "诗人借景抒情,把大海的壮阔景象和自己的雄心壮志巧妙地融合在一起。", "全诗虚写、实写结合,最能反映作者博大胸怀的当是实写大海的句子。"]', '全诗虚写、实写结合,最能反映作者博大胸怀的当是实写大海的句子。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q009', 'exam-chinese-7a-s003', 1, 9, '请你展开合理的想象,用生动形象的语言将“秋⻛萧瑟,洪波涌起”所
表现的画面描绘出来。
_________', '["在萧瑟的秋⻛中,在荒凉的古道上,饱尝乡愁的游子骑着一匹瘦⻢,在", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "名句赏析:“日月之行,若出其中;星汉灿烂,若出其里”运用丰富", "示例:秋⻛呼啸而过,带着萧瑟的寒意,诗人站在海边,看到汹涌澎湃"]', '示例:秋⻛呼啸而过,带着萧瑟的寒意,诗人站在海边,看到汹涌澎湃', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q010', 'exam-chinese-7a-s003', 1, 10, '等到快日落的时候,微⻩的阳光斜射在山腰上,那点儿薄雪好像
忽然害了羞,微微露出点儿粉色。(句子运用拟人的修辞手法,将阳光
下的薄雪当作人来写,写薄雪害羞得红了脸,表现了薄雪的可爱,表达
了作者的喜爱之情)#3
比喻是一种常用的修辞手法,根据事物之间的相似点,把某一事物
比作另一事物,将抽象的事物变得具体,把深奥的道理变得浅显,从而
达到形象、深刻的表达效果。比喻由本体、喻体以及比喻词构成。其中,
本体指的是被比喻的事物或情境,喻体则是用来比喻的事物或情境,例
如在“春天像小姑娘,花枝招展的,笑着,走着”中,“春天”是本体,“小
姑娘”是喻体。比喻词是表示比喻关系的词语,常⻅的有“像”“好像”“仿
佛”“犹如”“似的”等,有的比喻句没有明显的比喻词,如“春天,大山成
了花的海洋”,将春天的大山比作花的海洋,中间通过“成了”连接本体和
喻体,比喻关系更含蓄。
比喻可以分为明喻、暗喻和借喻。明喻指的是本体、喻体以及比喻
词都出现,例如“‘吹面不寒杨柳⻛’,不错的,像母亲的手抚摸着你”。暗
喻也叫隐喻,本体和喻体都出现,常用“是”“就是”“成为”“变成”等词连接
本体和喻体,例如“一望无垠的稻子成熟了,成了一片⻩色的海洋”。借
喻则是不出现本体,直接用喻体代替本体,例如“他心里的‘石头’终于落
地了”,这里的石头指“担心或压力”,用喻体代替了本体,本体未出现。#1.1

下列对这首诗的理解与分析,不恰当的一项是( )', '["首联开篇点题。首先写“客路”,然后写“行舟”,寓漂泊羁旅之情于字", "颔联写所⻅景色。江水浩渺,两岸开阔,⻛帆高悬, 舟船平顺,令", "颈联中“生”和“入”二字化静为动,写出了红日西沉、春色渐浓的江南", "尾联紧承上联,遥应首联故乡遥遥, 书信难达,借鸿雁传书寄托思"]', '颈联中“生”和“入”二字化静为动,写出了红日西沉、春色渐浓的江南', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q011', 'exam-chinese-7a-s003', 1, 11, '等到快日落的时候,微⻩的阳光斜射在山腰上,那点儿薄雪好像
忽然害了羞,微微露出点儿粉色。(句子运用拟人的修辞手法,将阳光
下的薄雪当作人来写,写薄雪害羞得红了脸,表现了薄雪的可爱,表达
了作者的喜爱之情)#3
比喻是一种常用的修辞手法,根据事物之间的相似点,把某一事物
比作另一事物,将抽象的事物变得具体,把深奥的道理变得浅显,从而
达到形象、深刻的表达效果。比喻由本体、喻体以及比喻词构成。其中,
本体指的是被比喻的事物或情境,喻体则是用来比喻的事物或情境,例
如在“春天像小姑娘,花枝招展的,笑着,走着”中,“春天”是本体,“小
姑娘”是喻体。比喻词是表示比喻关系的词语,常⻅的有“像”“好像”“仿
佛”“犹如”“似的”等,有的比喻句没有明显的比喻词,如“春天,大山成
了花的海洋”,将春天的大山比作花的海洋,中间通过“成了”连接本体和
喻体,比喻关系更含蓄。
比喻可以分为明喻、暗喻和借喻。明喻指的是本体、喻体以及比喻
词都出现,例如“‘吹面不寒杨柳⻛’,不错的,像母亲的手抚摸着你”。暗
喻也叫隐喻,本体和喻体都出现,常用“是”“就是”“成为”“变成”等词连接
本体和喻体,例如“一望无垠的稻子成熟了,成了一片⻩色的海洋”。借
喻则是不出现本体,直接用喻体代替本体,例如“他心里的‘石头’终于落
地了”,这里的石头指“担心或压力”,用喻体代替了本体,本体未出现。#1.1

下列对这首诗的理解与分析,不恰当的一项是( )

“⻛正一帆悬”的“悬”字用得极妙,请简要赏析。
_________', '["七、修辞手法", "最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "“悬”是端端直直地高挂着的样子。说明此时船帆没有收起,而是迎⻛展", "在萧瑟的秋⻛中,在荒凉的古道上,饱尝乡愁的游子骑着一匹瘦⻢,在"]', '“悬”是端端直直地高挂着的样子。说明此时船帆没有收起,而是迎⻛展', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q012', 'exam-chinese-7a-s003', 1, 12, '等到快日落的时候,微⻩的阳光斜射在山腰上,那点儿薄雪好像
忽然害了羞,微微露出点儿粉色。(句子运用拟人的修辞手法,将阳光
下的薄雪当作人来写,写薄雪害羞得红了脸,表现了薄雪的可爱,表达
了作者的喜爱之情)#3
比喻是一种常用的修辞手法,根据事物之间的相似点,把某一事物
比作另一事物,将抽象的事物变得具体,把深奥的道理变得浅显,从而
达到形象、深刻的表达效果。比喻由本体、喻体以及比喻词构成。其中,
本体指的是被比喻的事物或情境,喻体则是用来比喻的事物或情境,例
如在“春天像小姑娘,花枝招展的,笑着,走着”中,“春天”是本体,“小
姑娘”是喻体。比喻词是表示比喻关系的词语,常⻅的有“像”“好像”“仿
佛”“犹如”“似的”等,有的比喻句没有明显的比喻词,如“春天,大山成
了花的海洋”,将春天的大山比作花的海洋,中间通过“成了”连接本体和
喻体,比喻关系更含蓄。
比喻可以分为明喻、暗喻和借喻。明喻指的是本体、喻体以及比喻
词都出现,例如“‘吹面不寒杨柳⻛’,不错的,像母亲的手抚摸着你”。暗
喻也叫隐喻,本体和喻体都出现,常用“是”“就是”“成为”“变成”等词连接
本体和喻体,例如“一望无垠的稻子成熟了,成了一片⻩色的海洋”。借
喻则是不出现本体,直接用喻体代替本体,例如“他心里的‘石头’终于落
地了”,这里的石头指“担心或压力”,用喻体代替了本体,本体未出现。#1.1

下列对这首诗的理解与分析,不恰当的一项是( )

“⻛正一帆悬”的“悬”字用得极妙,请简要赏析。
_________

下列对这首诗的赏析,不恰当的一项是( )', '["最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "C", "画线句运用了动作、神态和语言描写,体现了母亲对“我”的关心和爱护,", "二、品味汉语遣词造句之美"]', 'C', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q013', 'exam-chinese-7a-s003', 1, 13, '清代宋宗元评价最后两句“奇思深情”,请从修辞的⻆度,说说这一评
价的精当之处。
_________', '["最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "1母亲提议去看菊花,是想让“我”从菊花傲雪凌霜的精神气质中得到启", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼"]', '最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q014', 'exam-chinese-7a-s003', 1, 14, '等到快日落的时候,微⻩的阳光斜射在山腰上,那点儿薄雪好像
忽然害了羞,微微露出点儿粉色。(句子运用拟人的修辞手法,将阳光
下的薄雪当作人来写,写薄雪害羞得红了脸,表现了薄雪的可爱,表达
了作者的喜爱之情)#3
比喻是一种常用的修辞手法,根据事物之间的相似点,把某一事物
比作另一事物,将抽象的事物变得具体,把深奥的道理变得浅显,从而
达到形象、深刻的表达效果。比喻由本体、喻体以及比喻词构成。其中,
本体指的是被比喻的事物或情境,喻体则是用来比喻的事物或情境,例
如在“春天像小姑娘,花枝招展的,笑着,走着”中,“春天”是本体,“小
姑娘”是喻体。比喻词是表示比喻关系的词语,常⻅的有“像”“好像”“仿
佛”“犹如”“似的”等,有的比喻句没有明显的比喻词,如“春天,大山成
了花的海洋”,将春天的大山比作花的海洋,中间通过“成了”连接本体和
喻体,比喻关系更含蓄。
比喻可以分为明喻、暗喻和借喻。明喻指的是本体、喻体以及比喻
词都出现,例如“‘吹面不寒杨柳⻛’,不错的,像母亲的手抚摸着你”。暗
喻也叫隐喻,本体和喻体都出现,常用“是”“就是”“成为”“变成”等词连接
本体和喻体,例如“一望无垠的稻子成熟了,成了一片⻩色的海洋”。借
喻则是不出现本体,直接用喻体代替本体,例如“他心里的‘石头’终于落
地了”,这里的石头指“担心或压力”,用喻体代替了本体,本体未出现。#1.1

下列对这首诗的理解与分析,不恰当的一项是( )

“⻛正一帆悬”的“悬”字用得极妙,请简要赏析。
_________

下列对这首诗的赏析,不恰当的一项是( )

下列对这首散曲的赏析有误的一项是( )', '["这是一首元曲,“天净沙”是曲牌名,与内容没有直接关系。", "“夕阳西下”点明了特定的时间,与首句的“昏”相呼应。", "“小桥流水人家”呈现出一派热闹、聒噪的景象,成为使“断肠人”心碎", "这首曲运用景物烘托的写法,将抒情主人公置于特定的画面中,使主"]', '“小桥流水人家”呈现出一派热闹、聒噪的景象,成为使“断肠人”心碎', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q015', 'exam-chinese-7a-s003', 1, 15, '请用生动的语言描述“古道西⻛瘦⻢”所展现的画面。
_________', '["七、修辞手法", "六、句子赏析", "名句赏析:“日月之行,若出其中;星汉灿烂,若出其里”运用丰富", "在萧瑟的秋⻛中,在荒凉的古道上,饱尝乡愁的游子骑着一匹瘦⻢,在"]', '在萧瑟的秋⻛中,在荒凉的古道上,饱尝乡愁的游子骑着一匹瘦⻢,在', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q016', 'exam-chinese-7a-s003', 1, 16, '“小桥流水人家”表现了作者怎样的感情?
_________', '["表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "“小桥流水人家”描写了温馨恬静的景象,这样写以乐景衬哀情,衬托出", "两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼"]', '“小桥流水人家”描写了温馨恬静的景象,这样写以乐景衬哀情,衬托出', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q017', 'exam-chinese-7a-s003', 1, 17, '学了课文,小宇很喜欢《次北固山下》的意境,想为这首诗制作一
小段动画,请你帮助他完成下面的视频脚本。', '["1母亲提议去看菊花,是想让“我”从菊花傲雪凌霜的精神气质中得到启", "远景", "示例:秋⻛呼啸而过,带着萧瑟的寒意,诗人站在海边,看到汹涌澎湃", "两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼"]', '远景', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q018', 'exam-chinese-7a-s003', 1, 18, '观句式安排。例如,“乡下去,小路上,石桥边,有撑起伞慢慢走
着的人;还有地里工作的农夫,披着蓑,戴着笠的”,先以短促的三字
短语“乡下去,小路上,石桥边”快速切换空间场景,继而用“有......的
人”“还有......农夫”等⻓句将镜头缓慢推移。⻓短句的交错犹如电影中
推拉摇移的运镜,使静态的乡村图景产生流动的韵律美。', '["“悄悄地”一词体现了母亲动作的轻、小,母亲体谅“我”的敏感与难过,", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "六、句子赏析", "二、品味汉语遣词造句之美"]', '二、品味汉语遣词造句之美', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q019', 'exam-chinese-7a-s003', 1, 19, '请给下列句子设计重音,并简要说明理由。
“盼望着,盼望着,东⻛来了,春天的脚步近了。”
_________', '["两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼", "最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "示例:秋⻛呼啸而过,带着萧瑟的寒意,诗人站在海边,看到汹涌澎湃"]', '两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q020', 'exam-chinese-7a-s003', 1, 20, '选择特定意象进行情感投射。例如,读到“呼朋引伴的⻦儿”时,
想象呼唤好友的雀跃,声音宜清亮短促。', '["两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼", "巩固训练", "名句赏析:“日月之行,若出其中;星汉灿烂,若出其里”运用丰富", "最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达"]', '巩固训练', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q021', 'exam-chinese-7a-s003', 1, 21, '争先恐后:争着向前,唯恐落后。#13', '["六、句子赏析", "七、修辞手法", "两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼", "在萧瑟的秋⻛中,在荒凉的古道上,饱尝乡愁的游子骑着一匹瘦⻢,在"]', '六、句子赏析', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q022', 'exam-chinese-7a-s003', 1, 22, '等到快日落的时候,微⻩的阳光斜射在山腰上,那点儿薄雪好像
忽然害了羞,微微露出点儿粉色。(句子运用拟人的修辞手法,将阳光
下的薄雪当作人来写,写薄雪害羞得红了脸,表现了薄雪的可爱,表达
了作者的喜爱之情)#3
比喻是一种常用的修辞手法,根据事物之间的相似点,把某一事物
比作另一事物,将抽象的事物变得具体,把深奥的道理变得浅显,从而
达到形象、深刻的表达效果。比喻由本体、喻体以及比喻词构成。其中,
本体指的是被比喻的事物或情境,喻体则是用来比喻的事物或情境,例
如在“春天像小姑娘,花枝招展的,笑着,走着”中,“春天”是本体,“小
姑娘”是喻体。比喻词是表示比喻关系的词语,常⻅的有“像”“好像”“仿
佛”“犹如”“似的”等,有的比喻句没有明显的比喻词,如“春天,大山成
了花的海洋”,将春天的大山比作花的海洋,中间通过“成了”连接本体和
喻体,比喻关系更含蓄。
比喻可以分为明喻、暗喻和借喻。明喻指的是本体、喻体以及比喻
词都出现,例如“‘吹面不寒杨柳⻛’,不错的,像母亲的手抚摸着你”。暗
喻也叫隐喻,本体和喻体都出现,常用“是”“就是”“成为”“变成”等词连接
本体和喻体,例如“一望无垠的稻子成熟了,成了一片⻩色的海洋”。借
喻则是不出现本体,直接用喻体代替本体,例如“他心里的‘石头’终于落
地了”,这里的石头指“担心或压力”,用喻体代替了本体,本体未出现。#1.1', '["在萧瑟的秋⻛中,在荒凉的古道上,饱尝乡愁的游子骑着一匹瘦⻢,在", "最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "七、修辞手法", "示例:秋⻛呼啸而过,带着萧瑟的寒意,诗人站在海边,看到汹涌澎湃"]', '七、修辞手法', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q024', 'exam-chinese-7a-s003', 1, 23, '圈出下列词语中的错别字并改正。
决别( ) 烂曼( )
碗豆( ) 沉际( )', '["“小桥流水人家”描写了温馨恬静的景象,这样写以乐景衬哀情,衬托出", "诀", "名句赏析:“日月之行,若出其中;星汉灿烂,若出其里”运用丰富", "第2句。关联词错误,“既然”应改为“虽然”。"]', '诀', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q028', 'exam-chinese-7a-s003', 1, 27, '本文作者史铁生,作家,代表作有小说《_________
琴弦》《务虚笔记》,散文《_________
作者的母亲是一位面对苦难依然慈爱、包容、细心、无私、坚忍、睿智
的母亲。她慈爱,深深理解儿子的痛苦,能够包容儿子的暴怒,她想方
设法宽慰儿子,多次央求儿子出去散散心;她细心,几次“悄悄”地出去
和进来;她坚忍,身患绝症,却从未向儿子提及,默默承受着病痛的折
磨,承受着儿子双腿瘫痪的残酷现实,承受着儿子痛苦绝望的心情;她
睿智,认为人生无论遭遇什么厄运,都要“好好儿活”,要活得坚强,找
到一条通往幸福的路。这位母亲让我们感到心疼,更让我们心生敬意。', '["表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "七、修辞手法", "我的遥远的清平湾", "名句赏析:“日月之行,若出其中;星汉灿烂,若出其里”运用丰富"]', '我的遥远的清平湾', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q029', 'exam-chinese-7a-s003', 1, 28, '填入文段【读后感】画横线处的成语,你认为最恰当的一项是( )', '["无可奈何", "咄咄逼人", "无所不能", "无微不至"]', '无微不至', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q030', 'exam-chinese-7a-s003', 1, 29, '文段中带序号的句子有一句存在语病,请指出并修改。
_________
【读后感】1读史铁生的《秋天的怀念》,我不禁感慨母爱的深沉。
这是怎样一位_________
躲出去,偷偷地听着他的动静。这是怎样一位坚忍的母亲□2既然自己
常常肝疼得整宿( )整宿翻来覆去地睡不了觉,但她仍想方设法让儿
子重新振作起来,憔悴的脸上写满坚毅。这是怎样一位无私忘我的母亲□', '["表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "第2句。关联词错误,“既然”应改为“虽然”。", "两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼", "最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达"]', '第2句。关联词错误,“既然”应改为“虽然”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q031', 'exam-chinese-7a-s003', 1, 30, '请在文段中□处依次填入恰当的标点符号。
【读后感】1读史铁生的《秋天的怀念》,我不禁感慨母爱的深沉。
这是怎样一位_________
躲出去,偷偷地听着他的动静。这是怎样一位坚忍的母亲□2既然自己
常常肝疼得整宿( )整宿翻来覆去地睡不了觉,但她仍想方设法让儿
子重新振作起来,憔悴的脸上写满坚毅。这是怎样一位无私忘我的母亲□', '["两个“盼望着”应读重音,属于强调重音,突出作者对春天到来的急切盼", "?", "第2句。关联词错误,“既然”应改为“虽然”。", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人"]', '?', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q032', 'exam-chinese-7a-s003', 1, 31, '下列对联适用于赞颂母亲的一项是( )', '["家乡山水美如画 故土⻛景暖人心", "慈母线游子衣 寸草春晖千古韵 哺鸦心跪羊意 庭萱晚景万福情", "⻓城北踞,颐和园直通后海 紫气东来,八大处径奔香山", "愿乘⻛破万里浪 甘面壁读十年书"]', '慈母线游子衣 寸草春晖千古韵 哺鸦心跪羊意 庭萱晚景万福情', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p057_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q033', 'exam-chinese-7a-s003', 1, 32, '梳理文章情节,在方框内填空。
1那天我又独自坐在屋里,看着窗外的树叶“唰唰啦啦”地飘落。母
亲进来了,挡在窗前:“北海的菊花开了,我推着你去看看吧。”她憔悴
的脸上现出央求般的神色。“什么时候?”“你要是愿意,就明天?”她说。
我的回答已经让她喜出望外了。“好吧,就明天。”我说。她高兴得一会
儿坐下,一会儿站起:“那就赶紧准备准备。”“哎呀,烦不烦?几步路,
有什么好准备的!”她也笑了,坐在我身边,絮絮叨叨地说着:“看完菊
花,咱们就去‘仿膳’,你小时候最爱吃那儿的豌豆⻩儿。还记得那回我
带你去北海吗?你偏说那杨树花是毛毛虫,跑着,一脚踩扁一个......”
她忽然不说了。对于“跑”和“踩”一类的字眼儿,她比我还敏感。她又悄
悄地出去了。
2她出去了,就再也没回来。
............
3又是秋天,妹妹推我去北海看了菊花。⻩色的花淡雅,白色的花
高洁,紫红色的花热烈而深沉,泼泼洒洒,秋⻛中正开得烂漫。我懂得
母亲没有说完的话。妹妹也懂。我俩在一块儿,要好好儿活......#1.4', '["最后两句运用拟人的修辞手法,将明月人格化,把明月看作知人意、达", "1母亲提议去看菊花,是想让“我”从菊花傲雪凌霜的精神气质中得到启", "母亲去世", "在萧瑟的秋⻛中,在荒凉的古道上,饱尝乡愁的游子骑着一匹瘦⻢,在"]', '母亲去世', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p057_0.png"]', NULL, 'reading', NULL),
('exam-chinese-7a-s003-q034', 'exam-chinese-7a-s003', 1, 33, '等到快日落的时候,微⻩的阳光斜射在山腰上,那点儿薄雪好像
忽然害了羞,微微露出点儿粉色。(句子运用拟人的修辞手法,将阳光
下的薄雪当作人来写,写薄雪害羞得红了脸,表现了薄雪的可爱,表达
了作者的喜爱之情)#3
比喻是一种常用的修辞手法,根据事物之间的相似点,把某一事物
比作另一事物,将抽象的事物变得具体,把深奥的道理变得浅显,从而
达到形象、深刻的表达效果。比喻由本体、喻体以及比喻词构成。其中,
本体指的是被比喻的事物或情境,喻体则是用来比喻的事物或情境,例
如在“春天像小姑娘,花枝招展的,笑着,走着”中,“春天”是本体,“小
姑娘”是喻体。比喻词是表示比喻关系的词语,常⻅的有“像”“好像”“仿
佛”“犹如”“似的”等,有的比喻句没有明显的比喻词,如“春天,大山成
了花的海洋”,将春天的大山比作花的海洋,中间通过“成了”连接本体和
喻体,比喻关系更含蓄。
比喻可以分为明喻、暗喻和借喻。明喻指的是本体、喻体以及比喻
词都出现,例如“‘吹面不寒杨柳⻛’,不错的,像母亲的手抚摸着你”。暗
喻也叫隐喻,本体和喻体都出现,常用“是”“就是”“成为”“变成”等词连接
本体和喻体,例如“一望无垠的稻子成熟了,成了一片⻩色的海洋”。借
喻则是不出现本体,直接用喻体代替本体,例如“他心里的‘石头’终于落
地了”,这里的石头指“担心或压力”,用喻体代替了本体,本体未出现。#1.1

下列对这首诗的理解与分析,不恰当的一项是( )

“⻛正一帆悬”的“悬”字用得极妙,请简要赏析。
_________

下列对这首诗的赏析,不恰当的一项是( )

下列对这首散曲的赏析有误的一项是( )

根据上下文,体会下面的句子中加点词语蕴含的情感。
她又悄悄地出去了。
_________', '["“小桥流水人家”描写了温馨恬静的景象,这样写以乐景衬哀情,衬托出", "六、句子赏析", "二、品味汉语遣词造句之美", "“悄悄地”一词体现了母亲动作的轻、小,母亲体谅“我”的敏感与难过,"]', '“悄悄地”一词体现了母亲动作的轻、小,母亲体谅“我”的敏感与难过,', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p058_0.png"]', NULL, 'reading', NULL),
('exam-chinese-7a-s003-q035', 'exam-chinese-7a-s003', 1, 34, '结合全文,谈谈母亲提议去北海看菊花有何用意。
_________', '["1母亲提议去看菊花,是想让“我”从菊花傲雪凌霜的精神气质中得到启", "七、修辞手法", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "第2句。关联词错误,“既然”应改为“虽然”。"]', '1母亲提议去看菊花,是想让“我”从菊花傲雪凌霜的精神气质中得到启', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p058_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7a-s003-q037', 'exam-chinese-7a-s003', 1, 36, '等到快日落的时候,微⻩的阳光斜射在山腰上,那点儿薄雪好像
忽然害了羞,微微露出点儿粉色。(句子运用拟人的修辞手法,将阳光
下的薄雪当作人来写,写薄雪害羞得红了脸,表现了薄雪的可爱,表达
了作者的喜爱之情)#3
比喻是一种常用的修辞手法,根据事物之间的相似点,把某一事物
比作另一事物,将抽象的事物变得具体,把深奥的道理变得浅显,从而
达到形象、深刻的表达效果。比喻由本体、喻体以及比喻词构成。其中,
本体指的是被比喻的事物或情境,喻体则是用来比喻的事物或情境,例
如在“春天像小姑娘,花枝招展的,笑着,走着”中,“春天”是本体,“小
姑娘”是喻体。比喻词是表示比喻关系的词语,常⻅的有“像”“好像”“仿
佛”“犹如”“似的”等,有的比喻句没有明显的比喻词,如“春天,大山成
了花的海洋”,将春天的大山比作花的海洋,中间通过“成了”连接本体和
喻体,比喻关系更含蓄。
比喻可以分为明喻、暗喻和借喻。明喻指的是本体、喻体以及比喻
词都出现,例如“‘吹面不寒杨柳⻛’,不错的,像母亲的手抚摸着你”。暗
喻也叫隐喻,本体和喻体都出现,常用“是”“就是”“成为”“变成”等词连接
本体和喻体,例如“一望无垠的稻子成熟了,成了一片⻩色的海洋”。借
喻则是不出现本体,直接用喻体代替本体,例如“他心里的‘石头’终于落
地了”,这里的石头指“担心或压力”,用喻体代替了本体,本体未出现。#1.1

下列对这首诗的理解与分析,不恰当的一项是( )

“⻛正一帆悬”的“悬”字用得极妙,请简要赏析。
_________

下列对这首诗的赏析,不恰当的一项是( )

下列对这首散曲的赏析有误的一项是( )

根据上下文,体会下面的句子中加点词语蕴含的情感。
她又悄悄地出去了。
_________

文中的画线句采用了什么描写方法?表现了什么思想感情?请加以赏析。
_________', '["画线句运用了动作、神态和语言描写,体现了母亲对“我”的关心和爱护,", "“小桥流水人家”描写了温馨恬静的景象,这样写以乐景衬哀情,衬托出", "表现手法:诗人通过想象,将月亮看成友好的使者,月亮了解诗人", "示例:秋⻛呼啸而过,带着萧瑟的寒意,诗人站在海边,看到汹涌澎湃"]', '画线句运用了动作、神态和语言描写,体现了母亲对“我”的关心和爱护,', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s003-q039', 'exam-chinese-7a-s003', 1, 37, '圈出下列词语中的错别字并改正。
取诀( ) 折散( )
遵下( ) 水搪( )', '["示例:秋⻛呼啸而过,带着萧瑟的寒意,诗人站在海边,看到汹涌澎湃", "决", "七、修辞手法", "六、句子赏析"]', '决', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·6 散 步 (20 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s004-q003', 'exam-chinese-7a-s004', 1, 3, '简析第4段画横线的句子。
_________
蒙蒙亮,我和父亲便步行到村东头的路口等⻓途汽⻋。当时我刚16岁,
袋子走在前面,我低着头斜挎着一个红色的背包跟在他身后,却不知为
何有一种莫名的恐惧,似乎只有跟在父亲身后才能获得一丝安全感。那
时的父亲正值不惑之年,和我今日的年龄相仿,但作为“面朝⻩土背朝天,
一身力气百身汗”的农⺠,他每天日出而作,日入而息,很少进县城。
苇荡,额头则被岁月用无情的刻刀刻满皱纹,脸颊变得更加黧黑和清瘦。
三年后,我到济南上大学。从未去过济南的父亲依旧和我在村东头坐上
了开往济南的⻓途汽⻋。在省城生活、学习了几年的我,变得自以为是,
对父亲的言语或行为颇有微词,常常打断他的言语,然后理直气壮地反
驳。而父亲总是默默地将无奈的目光从我的视线中移开,然后低下头缄
旧的三轮⻋到村东头,站在瑟瑟的秋⻛中等我。我不知道她等了多久,
只是依稀记得她⻅到我时脸上洋溢着幸福的笑容。我把行李放到三轮⻋
上,然后和母亲走在乡间的小路上,抬头望去,故乡已在眼前,未来的
路却一片迷茫。转身望着渐行渐远的⻓途汽⻋,心想,再次远行不知道
脚步早已沿着村口的⻓途汽⻋走遍了大江南北,而生命的根脉仍在故乡
的笑容。我从未在意,为何每次都是父亲送行,母亲接我?多年过去,
我终于明白,父亲默默地带我走上更远、更广阔的路,母亲则迎接我回
也没机会坐⻓途汽⻋,她的生命植根在故乡的院落,植根在故乡的土地
里,她把生命中大部分的灿烂时光留给了子女,留给了庄稼,她生命活
动的半径在方圆十几里的范围内。我苦思冥想很久,母亲几次较远的⻋
程便是去附近的舅妈家、伯父家和姨妈家,这里安放着她的亲情与牵挂。
10时光如⻓途汽⻋一去不返,只留下蹉跎的岁月。今天,我有了自
己的汽⻋,想带父母出去转转,却发现二老如故乡那株斑驳衰老的榆树,
已经没有力气前往更远的地方了,而仅存不多的时间都留给了儿孙,他
(选自《散文选刊》,有删改)

本文的作者是_________', '["选段通过描写祖孙三代人在散步时产生的一个小分歧,生动地展现出一", "莫怀戚", "“不”同“否”,用于疑问句句末", "内容上,反映了母亲为家庭付出了全部心血,表现了母亲无私付出、重"]', '莫怀戚', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s004-q006', 'exam-chinese-7a-s004', 1, 6, '填入文段(二)画横线处的成语,你认为最恰当的一项是( )', '["司空⻅惯", "喜出望外", "莫名其妙", "大惊小怪"]', '司空⻅惯', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q007', 'exam-chinese-7a-s004', 1, 7, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["第3句。句子缺少成分,“碰撞”后面应加上“产生的”。", "父母温暖的怀抱是我们的港湾", "“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:", "第4句。缺少主语,应删去“通过”或“使”。"]', '第4句。缺少主语,应删去“通过”或“使”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q008', 'exam-chinese-7a-s004', 1, 8, '在文段画横线处补写恰当的语句,使整段文字语意完整连贯,内容贴
切,逻辑严密,每处不超过15个字。
亲情,是人生中极珍贵的情感之一。小时候,1_________
嘱是对我们的牵挂,2_________
人的鼓励如同一盏明灯,3_________
家人的笑容和赞美,又像那绽放的花朵,让我们的内心充满喜悦。亲情,
就是这样,无论何时何地,都围绕在我们身边,给予我们力量和支持。', '["父母温暖的怀抱是我们的港湾", "“不”同“否”,用于疑问句句末", "从“寒雪日内集,与儿女讲论文义”可以看出,谢安一家的家庭氛围很好,", "“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:"]', '父母温暖的怀抱是我们的港湾', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q009', 'exam-chinese-7a-s004', 1, 9, '用简洁的语言归纳选段的主旨。
_________
在清明将到的时候去世了。但是春天总算来了。我的母亲又熬过了一个
2这南方的初春的田野!大块儿小块儿的新绿随意地铺着,有的浓,
有的淡;树枝上的嫩芽儿也密了;田里的冬水也咕咕地起着水泡儿......
小路,小路有意思......不过,一切都取决于我。我的母亲老了,她早已
习惯听从她强壮的儿子;我的儿子还小,他还习惯听从他高大的父亲;
妻子呢,在外面,她总是听我的。一霎时,我感到了责任的重大,就像
领袖人物在严重关头时那样。我想找一个两全的办法,找不出;我想拆
散一家人,分成两路,各得其所,终不愿意。我决定委屈儿子了,因为
我伴同他的时日还⻓,我伴同母亲的时日已短。我说:“走大路。”
4但是母亲摸摸孙儿的小脑瓜,变了主意:“还是走小路吧!”她的
眼睛顺小路望过去:那里有金色的菜花、两行整⻬的桑树,尽头一口水
一处,我蹲下来,背起了我的母亲,妻子也蹲下来,背起了我们的儿子。
我的母亲虽然高大,然而很瘦,自然不算重;儿子虽然很胖,毕竟幼小,
自然也很轻。但我和妻子都是慢慢地,稳稳地,走得很仔细,好像我背', '["选段通过描写祖孙三代人在散步时产生的一个小分歧,生动地展现出一", "第3句。句子缺少成分,“碰撞”后面应加上“产生的”。", "内容上,反映了母亲为家庭付出了全部心血,表现了母亲无私付出、重", "“总算”既写出了“我”对春天的急切盼望,又写出了“我”对经历了漫⻓严"]', '选段通过描写祖孙三代人在散步时产生的一个小分歧,生动地展现出一', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s004-q010', 'exam-chinese-7a-s004', 1, 10, '简析第4段画横线的句子。
_________
蒙蒙亮,我和父亲便步行到村东头的路口等⻓途汽⻋。当时我刚16岁,
袋子走在前面,我低着头斜挎着一个红色的背包跟在他身后,却不知为
何有一种莫名的恐惧,似乎只有跟在父亲身后才能获得一丝安全感。那
时的父亲正值不惑之年,和我今日的年龄相仿,但作为“面朝⻩土背朝天,
一身力气百身汗”的农⺠,他每天日出而作,日入而息,很少进县城。
苇荡,额头则被岁月用无情的刻刀刻满皱纹,脸颊变得更加黧黑和清瘦。
三年后,我到济南上大学。从未去过济南的父亲依旧和我在村东头坐上
了开往济南的⻓途汽⻋。在省城生活、学习了几年的我,变得自以为是,
对父亲的言语或行为颇有微词,常常打断他的言语,然后理直气壮地反
驳。而父亲总是默默地将无奈的目光从我的视线中移开,然后低下头缄
旧的三轮⻋到村东头,站在瑟瑟的秋⻛中等我。我不知道她等了多久,
只是依稀记得她⻅到我时脸上洋溢着幸福的笑容。我把行李放到三轮⻋
上,然后和母亲走在乡间的小路上,抬头望去,故乡已在眼前,未来的
路却一片迷茫。转身望着渐行渐远的⻓途汽⻋,心想,再次远行不知道
脚步早已沿着村口的⻓途汽⻋走遍了大江南北,而生命的根脉仍在故乡
的笑容。我从未在意,为何每次都是父亲送行,母亲接我?多年过去,
我终于明白,父亲默默地带我走上更远、更广阔的路,母亲则迎接我回
也没机会坐⻓途汽⻋,她的生命植根在故乡的院落,植根在故乡的土地
里,她把生命中大部分的灿烂时光留给了子女,留给了庄稼,她生命活
动的半径在方圆十几里的范围内。我苦思冥想很久,母亲几次较远的⻋
程便是去附近的舅妈家、伯父家和姨妈家,这里安放着她的亲情与牵挂。
10时光如⻓途汽⻋一去不返,只留下蹉跎的岁月。今天,我有了自
己的汽⻋,想带父母出去转转,却发现二老如故乡那株斑驳衰老的榆树,
已经没有力气前往更远的地方了,而仅存不多的时间都留给了儿孙,他
(选自《散文选刊》,有删改)

本文的作者是_________

简要分析加点词语的表达效果。
但是春天总算来了。
_________', '["第4句。缺少主语,应删去“通过”或“使”。", "“总算”既写出了“我”对春天的急切盼望,又写出了“我”对经历了漫⻓严", "“我”是一个天真活泼、可爱机灵、关爱妈妈的孩子。当妈妈呼唤“我”时,", "父母温暖的怀抱是我们的港湾"]', '“总算”既写出了“我”对春天的急切盼望,又写出了“我”对经历了漫⻓严', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s004-q011', 'exam-chinese-7a-s004', 1, 11, '简析第4段画横线的句子。
_________
蒙蒙亮,我和父亲便步行到村东头的路口等⻓途汽⻋。当时我刚16岁,
袋子走在前面,我低着头斜挎着一个红色的背包跟在他身后,却不知为
何有一种莫名的恐惧,似乎只有跟在父亲身后才能获得一丝安全感。那
时的父亲正值不惑之年,和我今日的年龄相仿,但作为“面朝⻩土背朝天,
一身力气百身汗”的农⺠,他每天日出而作,日入而息,很少进县城。
苇荡,额头则被岁月用无情的刻刀刻满皱纹,脸颊变得更加黧黑和清瘦。
三年后,我到济南上大学。从未去过济南的父亲依旧和我在村东头坐上
了开往济南的⻓途汽⻋。在省城生活、学习了几年的我,变得自以为是,
对父亲的言语或行为颇有微词,常常打断他的言语,然后理直气壮地反
驳。而父亲总是默默地将无奈的目光从我的视线中移开,然后低下头缄
旧的三轮⻋到村东头,站在瑟瑟的秋⻛中等我。我不知道她等了多久,
只是依稀记得她⻅到我时脸上洋溢着幸福的笑容。我把行李放到三轮⻋
上,然后和母亲走在乡间的小路上,抬头望去,故乡已在眼前,未来的
路却一片迷茫。转身望着渐行渐远的⻓途汽⻋,心想,再次远行不知道
脚步早已沿着村口的⻓途汽⻋走遍了大江南北,而生命的根脉仍在故乡
的笑容。我从未在意,为何每次都是父亲送行,母亲接我?多年过去,
我终于明白,父亲默默地带我走上更远、更广阔的路,母亲则迎接我回
也没机会坐⻓途汽⻋,她的生命植根在故乡的院落,植根在故乡的土地
里,她把生命中大部分的灿烂时光留给了子女,留给了庄稼,她生命活
动的半径在方圆十几里的范围内。我苦思冥想很久,母亲几次较远的⻋
程便是去附近的舅妈家、伯父家和姨妈家,这里安放着她的亲情与牵挂。
10时光如⻓途汽⻋一去不返,只留下蹉跎的岁月。今天,我有了自
己的汽⻋,想带父母出去转转,却发现二老如故乡那株斑驳衰老的榆树,
已经没有力气前往更远的地方了,而仅存不多的时间都留给了儿孙,他
(选自《散文选刊》,有删改)

本文的作者是_________

简要分析加点词语的表达效果。
但是春天总算来了。
_________

阅读第5段,说说画线句有什么特点,这样写有什么好处。
_________', '["上大学后,“我”对父亲的言语和行为颇有微词,还常常自以为是地打断", "第4句。缺少主语,应删去“通过”或“使”。", "因为母亲、妻子、儿子都听“我”的,一切都取决于“我”,如果“我”处理", "“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:"]', '因为母亲、妻子、儿子都听“我”的,一切都取决于“我”,如果“我”处理', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s004-q012', 'exam-chinese-7a-s004', 1, 12, '简析第4段画横线的句子。
_________
蒙蒙亮,我和父亲便步行到村东头的路口等⻓途汽⻋。当时我刚16岁,
袋子走在前面,我低着头斜挎着一个红色的背包跟在他身后,却不知为
何有一种莫名的恐惧,似乎只有跟在父亲身后才能获得一丝安全感。那
时的父亲正值不惑之年,和我今日的年龄相仿,但作为“面朝⻩土背朝天,
一身力气百身汗”的农⺠,他每天日出而作,日入而息,很少进县城。
苇荡,额头则被岁月用无情的刻刀刻满皱纹,脸颊变得更加黧黑和清瘦。
三年后,我到济南上大学。从未去过济南的父亲依旧和我在村东头坐上
了开往济南的⻓途汽⻋。在省城生活、学习了几年的我,变得自以为是,
对父亲的言语或行为颇有微词,常常打断他的言语,然后理直气壮地反
驳。而父亲总是默默地将无奈的目光从我的视线中移开,然后低下头缄
旧的三轮⻋到村东头,站在瑟瑟的秋⻛中等我。我不知道她等了多久,
只是依稀记得她⻅到我时脸上洋溢着幸福的笑容。我把行李放到三轮⻋
上,然后和母亲走在乡间的小路上,抬头望去,故乡已在眼前,未来的
路却一片迷茫。转身望着渐行渐远的⻓途汽⻋,心想,再次远行不知道
脚步早已沿着村口的⻓途汽⻋走遍了大江南北,而生命的根脉仍在故乡
的笑容。我从未在意,为何每次都是父亲送行,母亲接我?多年过去,
我终于明白,父亲默默地带我走上更远、更广阔的路,母亲则迎接我回
也没机会坐⻓途汽⻋,她的生命植根在故乡的院落,植根在故乡的土地
里,她把生命中大部分的灿烂时光留给了子女,留给了庄稼,她生命活
动的半径在方圆十几里的范围内。我苦思冥想很久,母亲几次较远的⻋
程便是去附近的舅妈家、伯父家和姨妈家,这里安放着她的亲情与牵挂。
10时光如⻓途汽⻋一去不返,只留下蹉跎的岁月。今天,我有了自
己的汽⻋,想带父母出去转转,却发现二老如故乡那株斑驳衰老的榆树,
已经没有力气前往更远的地方了,而仅存不多的时间都留给了儿孙,他
(选自《散文选刊》,有删改)', '["“不”同“否”,用于疑问句句末", "“总算”既写出了“我”对春天的急切盼望,又写出了“我”对经历了漫⻓严", "荷叶象征为儿女遮⻛避雨、无私奉献的母亲。红莲象征在母亲的关爱、", "正确"]', '正确', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s004-q013', 'exam-chinese-7a-s004', 1, 13, '文章第5段中说“我”“常常自责自己的幼稚和无知”,请结合上文,说
说“我”的“幼稚和无知”表现在哪里。
_________', '["第3句。句子缺少成分,“碰撞”后面应加上“产生的”。", "上大学后,“我”对父亲的言语和行为颇有微词,还常常自以为是地打断", "作者写母亲,使用了象征的手法,托物言情。作者看到雨中的荷叶遮蔽", "第4句。缺少主语,应删去“通过”或“使”。"]', '上大学后,“我”对父亲的言语和行为颇有微词,还常常自以为是地打断', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q014', 'exam-chinese-7a-s004', 1, 14, '简析第4段画横线的句子。
_________
蒙蒙亮,我和父亲便步行到村东头的路口等⻓途汽⻋。当时我刚16岁,
袋子走在前面,我低着头斜挎着一个红色的背包跟在他身后,却不知为
何有一种莫名的恐惧,似乎只有跟在父亲身后才能获得一丝安全感。那
时的父亲正值不惑之年,和我今日的年龄相仿,但作为“面朝⻩土背朝天,
一身力气百身汗”的农⺠,他每天日出而作,日入而息,很少进县城。
苇荡,额头则被岁月用无情的刻刀刻满皱纹,脸颊变得更加黧黑和清瘦。
三年后,我到济南上大学。从未去过济南的父亲依旧和我在村东头坐上
了开往济南的⻓途汽⻋。在省城生活、学习了几年的我,变得自以为是,
对父亲的言语或行为颇有微词,常常打断他的言语,然后理直气壮地反
驳。而父亲总是默默地将无奈的目光从我的视线中移开,然后低下头缄
旧的三轮⻋到村东头,站在瑟瑟的秋⻛中等我。我不知道她等了多久,
只是依稀记得她⻅到我时脸上洋溢着幸福的笑容。我把行李放到三轮⻋
上,然后和母亲走在乡间的小路上,抬头望去,故乡已在眼前,未来的
路却一片迷茫。转身望着渐行渐远的⻓途汽⻋,心想,再次远行不知道
脚步早已沿着村口的⻓途汽⻋走遍了大江南北,而生命的根脉仍在故乡
的笑容。我从未在意,为何每次都是父亲送行,母亲接我?多年过去,
我终于明白,父亲默默地带我走上更远、更广阔的路,母亲则迎接我回
也没机会坐⻓途汽⻋,她的生命植根在故乡的院落,植根在故乡的土地
里,她把生命中大部分的灿烂时光留给了子女,留给了庄稼,她生命活
动的半径在方圆十几里的范围内。我苦思冥想很久,母亲几次较远的⻋
程便是去附近的舅妈家、伯父家和姨妈家,这里安放着她的亲情与牵挂。
10时光如⻓途汽⻋一去不返,只留下蹉跎的岁月。今天,我有了自
己的汽⻋,想带父母出去转转,却发现二老如故乡那株斑驳衰老的榆树,
已经没有力气前往更远的地方了,而仅存不多的时间都留给了儿孙,他
(选自《散文选刊》,有删改)

本文的作者是_________

简要分析加点词语的表达效果。
但是春天总算来了。
_________

阅读第5段,说说画线句有什么特点,这样写有什么好处。
_________

结合文章,探究题目《开往春天的生命之⻋》的含义。
_________', '["第4句。缺少主语,应删去“通过”或“使”。", "内容上,反映了母亲为家庭付出了全部心血,表现了母亲无私付出、重", "荷叶象征为儿女遮⻛避雨、无私奉献的母亲。红莲象征在母亲的关爱、", "上大学后,“我”对父亲的言语和行为颇有微词,还常常自以为是地打断"]', '内容上,反映了母亲为家庭付出了全部心血,表现了母亲无私付出、重', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s004-q016', 'exam-chinese-7a-s004', 1, 15, '圈出下列词语中的错别字并改正。
莲篷( ) 心续( )
遮弊( ) 笑嬉嬉( )
沐裕( ) 婷婷玉立( )', '["“不”同“否”,用于疑问句句末", "第3句。句子缺少成分,“碰撞”后面应加上“产生的”。", "“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:", "蓬"]', '蓬', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q022', 'exam-chinese-7a-s004', 1, 21, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["“我”是一个天真活泼、可爱机灵、关爱妈妈的孩子。当妈妈呼唤“我”时,", "作者写母亲,使用了象征的手法,托物言情。作者看到雨中的荷叶遮蔽", "第3句。句子缺少成分,“碰撞”后面应加上“产生的”。", "上大学后,“我”对父亲的言语和行为颇有微词,还常常自以为是地打断"]', '第3句。句子缺少成分,“碰撞”后面应加上“产生的”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q023', 'exam-chinese-7a-s004', 1, 22, '简析第4段画横线的句子。
_________
蒙蒙亮,我和父亲便步行到村东头的路口等⻓途汽⻋。当时我刚16岁,
袋子走在前面,我低着头斜挎着一个红色的背包跟在他身后,却不知为
何有一种莫名的恐惧,似乎只有跟在父亲身后才能获得一丝安全感。那
时的父亲正值不惑之年,和我今日的年龄相仿,但作为“面朝⻩土背朝天,
一身力气百身汗”的农⺠,他每天日出而作,日入而息,很少进县城。
苇荡,额头则被岁月用无情的刻刀刻满皱纹,脸颊变得更加黧黑和清瘦。
三年后,我到济南上大学。从未去过济南的父亲依旧和我在村东头坐上
了开往济南的⻓途汽⻋。在省城生活、学习了几年的我,变得自以为是,
对父亲的言语或行为颇有微词,常常打断他的言语,然后理直气壮地反
驳。而父亲总是默默地将无奈的目光从我的视线中移开,然后低下头缄
旧的三轮⻋到村东头,站在瑟瑟的秋⻛中等我。我不知道她等了多久,
只是依稀记得她⻅到我时脸上洋溢着幸福的笑容。我把行李放到三轮⻋
上,然后和母亲走在乡间的小路上,抬头望去,故乡已在眼前,未来的
路却一片迷茫。转身望着渐行渐远的⻓途汽⻋,心想,再次远行不知道
脚步早已沿着村口的⻓途汽⻋走遍了大江南北,而生命的根脉仍在故乡
的笑容。我从未在意,为何每次都是父亲送行,母亲接我?多年过去,
我终于明白,父亲默默地带我走上更远、更广阔的路,母亲则迎接我回
也没机会坐⻓途汽⻋,她的生命植根在故乡的院落,植根在故乡的土地
里,她把生命中大部分的灿烂时光留给了子女,留给了庄稼,她生命活
动的半径在方圆十几里的范围内。我苦思冥想很久,母亲几次较远的⻋
程便是去附近的舅妈家、伯父家和姨妈家,这里安放着她的亲情与牵挂。
10时光如⻓途汽⻋一去不返,只留下蹉跎的岁月。今天,我有了自
己的汽⻋,想带父母出去转转,却发现二老如故乡那株斑驳衰老的榆树,
已经没有力气前往更远的地方了,而仅存不多的时间都留给了儿孙,他
(选自《散文选刊》,有删改)

本文的作者是_________

简要分析加点词语的表达效果。
但是春天总算来了。
_________

阅读第5段,说说画线句有什么特点,这样写有什么好处。
_________

结合文章,探究题目《开往春天的生命之⻋》的含义。
_________

(传统文化)请你根据以下资料夹中的信息,为汉字做介绍。要求:
以汉字的口吻来介绍,说明顺序合理,信息完整。#5
_________', '["“总算”既写出了“我”对春天的急切盼望,又写出了“我”对经历了漫⻓严", "示例:我是汉字。我源远流⻓,始于甲⻣文,历经金、篆、隶、楷、行、", "第4句。缺少主语,应删去“通过”或“使”。", "上大学后,“我”对父亲的言语和行为颇有微词,还常常自以为是地打断"]', '示例:我是汉字。我源远流⻓,始于甲⻣文,历经金、篆、隶、楷、行、', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s004-q024', 'exam-chinese-7a-s004', 1, 23, '孩子为什么想变成一朵金色花,而且一再不让妈妈知道?
_________', '["上大学后,“我”对父亲的言语和行为颇有微词,还常常自以为是地打断", "作者写母亲,使用了象征的手法,托物言情。作者看到雨中的荷叶遮蔽", "“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:", "“我”是一个天真活泼、可爱机灵、关爱妈妈的孩子。当妈妈呼唤“我”时,"]', '“我”是一个天真活泼、可爱机灵、关爱妈妈的孩子。当妈妈呼唤“我”时,', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q026', 'exam-chinese-7a-s004', 1, 25, '文段中“我”是在什么时候、什么状态下看到红莲和荷叶的?心情如何?
_________', '["“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:", "第3句。句子缺少成分,“碰撞”后面应加上“产生的”。", "“不”同“否”,用于疑问句句末", "父母温暖的怀抱是我们的港湾"]', '“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q027', 'exam-chinese-7a-s004', 1, 26, '文中的荷叶和红莲分别有什么象征意义?
_________', '["荷叶象征为儿女遮⻛避雨、无私奉献的母亲。红莲象征在母亲的关爱、", "从“寒雪日内集,与儿女讲论文义”可以看出,谢安一家的家庭氛围很好,", "第4句。缺少主语,应删去“通过”或“使”。", "第3句。句子缺少成分,“碰撞”后面应加上“产生的”。"]', '荷叶象征为儿女遮⻛避雨、无私奉献的母亲。红莲象征在母亲的关爱、', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q028', 'exam-chinese-7a-s004', 1, 27, '作者写母亲,母亲却几乎没有正面出场,作者是怎样表达自己的情感的?
_________', '["作者写母亲,使用了象征的手法,托物言情。作者看到雨中的荷叶遮蔽", "荷叶象征为儿女遮⻛避雨、无私奉献的母亲。红莲象征在母亲的关爱、", "“我”是一个天真活泼、可爱机灵、关爱妈妈的孩子。当妈妈呼唤“我”时,", "父母温暖的怀抱是我们的港湾"]', '作者写母亲,使用了象征的手法,托物言情。作者看到雨中的荷叶遮蔽', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q031', 'exam-chinese-7a-s004', 1, 29, '找出下列句子中的通假字并解释。
尊君在不( )', '["“我”是在母亲唤“我”,“我”走过去坐在母亲身边时看⻅荷叶的。心情:", "第4句。缺少主语,应删去“通过”或“使”。", "从“寒雪日内集,与儿女讲论文义”可以看出,谢安一家的家庭氛围很好,", "“不”同“否”,用于疑问句句末"]', '“不”同“否”,用于疑问句句末', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q032', 'exam-chinese-7a-s004', 1, 30, '《咏雪》中,哪些地方透露出古代文人的家庭生活情趣?', '["从“寒雪日内集,与儿女讲论文义”可以看出,谢安一家的家庭氛围很好,", "第4句。缺少主语,应删去“通过”或“使”。", "“我”是一个天真活泼、可爱机灵、关爱妈妈的孩子。当妈妈呼唤“我”时,", "作者写母亲,使用了象征的手法,托物言情。作者看到雨中的荷叶遮蔽"]', '从“寒雪日内集,与儿女讲论文义”可以看出,谢安一家的家庭氛围很好,', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s004-q034', 'exam-chinese-7a-s004', 1, 32, '《世说新语》是由_________(朝代)临川王_________(人名)组织编写
的一部_________', '["荷叶象征为儿女遮⻛避雨、无私奉献的母亲。红莲象征在母亲的关爱、", "南朝宋", "“不”同“否”,用于疑问句句末", "父母温暖的怀抱是我们的港湾"]', '南朝宋', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·8 《世说新语》二则 (23 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s005-q001', 'exam-chinese-7a-s005', 1, 1, '《陈太丘与友期行》出自《世说新语》中的《方正》篇,结合课文内
容说说哪些地方能够体现出元方的“方正”。', '["示例:上联中提到“择朋友”,就是要对朋友进行选择,要选择对自己有", "七、句子赏析", "兄⻓的儿子谢朗说:“把盐撒到空中大体可以(和这种情形)相比。”", "陈太丘的朋友言而无信,失了约却不自省,反而怒骂别人,元方据礼抗"]', '陈太丘的朋友言而无信,失了约却不自省,反而怒骂别人,元方据礼抗', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q004', 'exam-chinese-7a-s005', 1, 3, '请在文段中□处填入恰当的标点符号。', '["《", "示例:上联中提到“择朋友”,就是要对朋友进行选择,要选择对自己有", "兄⻓的儿子谢朗说:“把盐撒到空中大体可以(和这种情形)相比。”", "六、古代常⻅的敬辞与谦辞"]', '《', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q005', 'exam-chinese-7a-s005', 1, 4, '下列各句中加点字的解释有误的一项是( )', '["撒盐空中差可拟", "未若柳絮因⻛起", "下⻋引之", "元方入⻔不顾"]', '未若柳絮因⻛起', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q006', 'exam-chinese-7a-s005', 1, 5, '下列各句中加点字的意思不同的一项是( )', '["俄而雪骤 暴⻛骤雨", "公欣然曰 不以为然", "差可拟 差强人意", "期日中 不期而遇"]', '公欣然曰 不以为然', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q007', 'exam-chinese-7a-s005', 1, 6, '下列句子朗读节奏的划分有误的一项是( )', '["谢太傅/寒雪日内集", "撒盐空中/差可拟", "左将军王凝/之妻也", "元方/入⻔不顾"]', '左将军王凝/之妻也', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q009', 'exam-chinese-7a-s005', 1, 8, '下列对加点字的解释有误的一项是( )
(一)咏 雪
谢太傅寒雪日内集,与儿女讲论文义。俄而雪骤,公欣然曰:“白
雪纷纷何所似?”兄子胡儿曰:“撒盐空中差可拟。”兄女曰:“未若柳絮
因⻛起。”公大笑乐。即公大兄无奕女,左将军王凝之妻也。', '["与儿女讲论文义", "俄而雪骤", "白雪纷纷何所似", "未若柳絮因⻛起"]', '俄而雪骤', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q010', 'exam-chinese-7a-s005', 1, 9, '阅读下列材料,说说你从中获得的交友启示。
【材料一】北宋的范仲淹因主张改革,惹怒了朝廷,被贬去颍州。
当范仲淹离京时,一些平日与他往来甚密的官员生怕被说成他的朋党,
纷纷避而远之。有个叫王质的官员则不然,此时他正生病在家,闻讯后,
立即抱病前去,大大方方地将范仲淹送到城⻔外。对范仲淹来说,谁是
真朋友,谁是假朋友,此时此刻,也就一清二楚了。
【材料二】以金相交,金耗则忘;以利相交,利尽则散;以势相交,
势去则倾......唯以心相交,方能成其久远。
交友启示:_________

下列对短文内容的理解和分析有误的一项是( )', '["开头短短的十五个字就交代了咏雪的时间、地点、主要人物和事件。", "“与儿女讲论文义”体现了谢家作为诗礼之家的清雅和对教育的重视。", "“公欣然”和“大笑乐”,让读者感受到谢安是一个个性洒脱、放荡不羁", "最后一句对谢道韫身份的补充,间接表明作者对谢道韫才华的欣赏。"]', '“公欣然”和“大笑乐”,让读者感受到谢安是一个个性洒脱、放荡不羁', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s005-q011', 'exam-chinese-7a-s005', 1, 10, '将文中画线的句子翻译成现代汉语。
兄子胡儿曰:“撒盐空中差可拟。”
_________', '["兄⻓的儿子谢朗说:“把盐撒到空中大体可以(和这种情形)相比。”", "交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利", "示例:上联中提到“择朋友”,就是要对朋友进行选择,要选择对自己有", "正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。"]', '兄⻓的儿子谢朗说:“把盐撒到空中大体可以(和这种情形)相比。”', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q012', 'exam-chinese-7a-s005', 1, 11, '阅读下列材料,说说你从中获得的交友启示。
【材料一】北宋的范仲淹因主张改革,惹怒了朝廷,被贬去颍州。
当范仲淹离京时,一些平日与他往来甚密的官员生怕被说成他的朋党,
纷纷避而远之。有个叫王质的官员则不然,此时他正生病在家,闻讯后,
立即抱病前去,大大方方地将范仲淹送到城⻔外。对范仲淹来说,谁是
真朋友,谁是假朋友,此时此刻,也就一清二楚了。
【材料二】以金相交,金耗则忘;以利相交,利尽则散;以势相交,
势去则倾......唯以心相交,方能成其久远。
交友启示:_________

下列对短文内容的理解和分析有误的一项是( )

简要说说“未若柳絮因⻛起”的表述好在何处。
_________', '["六、古代常⻅的敬辞与谦辞", "“不失礼”的理由示例:我认为元方这一行为不失礼。友人失信又失礼,", "示例一:我认为好在联想——柳絮飘⻜是在春暖花开之时,冬季之冷景", "示例:上联中提到“择朋友”,就是要对朋友进行选择,要选择对自己有"]', '示例一:我认为好在联想——柳絮飘⻜是在春暖花开之时,冬季之冷景', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s005-q014', 'exam-chinese-7a-s005', 1, 13, '将文中画线的句子翻译成现代汉语。
日中不至,则是无信;对子骂父,则是无礼。
_________', '["示例:元方说话有理有据,机智,善于辩论;品行刚正,不怕因坚持做", "正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。", "交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利", "七、句子赏析"]', '正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q015', 'exam-chinese-7a-s005', 1, 14, '根据课文内容,说说元方是一个什么样的人。
_________', '["示例:元方说话有理有据,机智,善于辩论;品行刚正,不怕因坚持做", "示例:上联中提到“择朋友”,就是要对朋友进行选择,要选择对自己有", "交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利", "“不失礼”的理由示例:我认为元方这一行为不失礼。友人失信又失礼,"]', '示例:元方说话有理有据,机智,善于辩论;品行刚正,不怕因坚持做', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q016', 'exam-chinese-7a-s005', 1, 15, '元方“入⻔不顾”是否失礼?请谈谈你对元方这一行为的看法。
_________', '["“不失礼”的理由示例:我认为元方这一行为不失礼。友人失信又失礼,", "“北海的菊花开了,我推着你去看看吧。”这里用的是商量的语气,“吧”", "交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利", "为人要讲诚信。"]', '“不失礼”的理由示例:我认为元方这一行为不失礼。友人失信又失礼,', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q017', 'exam-chinese-7a-s005', 1, 16, '下列各组句子中加点词的意思和用法相同的一项是( )
家君期日中。日中不至,则是无信;对子骂父,则是无礼。”友人惭,
下⻋引之。元方入⻔不顾。
(选自《陈太丘与友期行》)
【注】1虞人:掌管山泽、田猎的官员。2焉之:到哪里去。#3', '["吾与虞人期猎 陈太丘与友期行", "乃往,身自罢之 去后乃至", "太丘舍去 日始出时去人近", "下⻋引之 左将军王凝之妻也"]', '吾与虞人期猎 陈太丘与友期行', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q018', 'exam-chinese-7a-s005', 1, 17, '下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一
项是( )', '["是/日饮/酒乐天雨", "是日/饮酒乐/天雨", "是日饮/酒乐/天雨", "是/日饮酒/乐天雨"]', '是日/饮酒乐/天雨', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q019', 'exam-chinese-7a-s005', 1, 18, '阅读下列材料,说说你从中获得的交友启示。
【材料一】北宋的范仲淹因主张改革,惹怒了朝廷,被贬去颍州。
当范仲淹离京时,一些平日与他往来甚密的官员生怕被说成他的朋党,
纷纷避而远之。有个叫王质的官员则不然,此时他正生病在家,闻讯后,
立即抱病前去,大大方方地将范仲淹送到城⻔外。对范仲淹来说,谁是
真朋友,谁是假朋友,此时此刻,也就一清二楚了。
【材料二】以金相交,金耗则忘;以利相交,利尽则散;以势相交,
势去则倾......唯以心相交,方能成其久远。
交友启示:_________

下列对短文内容的理解和分析有误的一项是( )

简要说说“未若柳絮因⻛起”的表述好在何处。
_________

下列对【甲】【乙】两文的理解与分析,不恰当的一项是( )', '["C", "交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利", "兄⻓的儿子谢朗说:“把盐撒到空中大体可以(和这种情形)相比。”", "正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。"]', 'C', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s005-q020', 'exam-chinese-7a-s005', 1, 19, '【甲】【乙】两文表现的共同主题是什么?魏文侯、陈太丘的朋友
分别是怎样对待承诺的?这给你怎样的启示?
主题:_________
魏文侯:_________
陈太丘的朋友:_________
启示:_________', '["“不失礼”的理由示例:我认为元方这一行为不失礼。友人失信又失礼,", "示例:元方说话有理有据,机智,善于辩论;品行刚正,不怕因坚持做", "为人要讲诚信。", "兄⻓的儿子谢朗说:“把盐撒到空中大体可以(和这种情形)相比。”"]', '为人要讲诚信。', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s005-q021', 'exam-chinese-7a-s005', 1, 20, '请运用细节描写给大家分享你的家庭生活中的一个温馨的瞬间,150
字左右。
_________
翻阅记录家庭生活的照片或者视频,选择一个美好的瞬间,分享其
背后的故事。分享的时候,要注意借鉴课文运用细节表达情感的手法。
例如,《散步》中“我”背母亲、妻子背儿子,慢走的动作细节,体现出', '["陈太丘的朋友言而无信,失了约却不自省,反而怒骂别人,元方据礼抗", "[示例]暖⻩的灯光下,妈妈端上一盘热气腾腾的饺子,笑着说:“快尝", "交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利", "示例:元方说话有理有据,机智,善于辩论;品行刚正,不怕因坚持做"]', '[示例]暖⻩的灯光下,妈妈端上一盘热气腾腾的饺子,笑着说:“快尝', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s005-q022', 'exam-chinese-7a-s005', 1, 21, '阅读《秋天的怀念》选段,揣摩母亲说话的语气,结合具体词句分析
母亲的心理。
母亲进来了,挡在窗前:“北海的菊花开了,我推着你去看看吧。”
她憔悴的脸上现出央求般的神色。“什么时候?”“你要是愿意,就明天?”
她说。我的回答已经让她喜出望外了。“好吧,就明天。”我说。她高兴
得一会儿坐下,一会儿站起:“那就赶紧准备准备。”
_________', '["“北海的菊花开了,我推着你去看看吧。”这里用的是商量的语气,“吧”", "六、古代常⻅的敬辞与谦辞", "七、句子赏析", "示例:元方说话有理有据,机智,善于辩论;品行刚正,不怕因坚持做"]', '“北海的菊花开了,我推着你去看看吧。”这里用的是商量的语气,“吧”', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s005-q024', 'exam-chinese-7a-s005', 1, 23, '下面是一副曾悬挂在山东曲阜孔府内的对联。这副对联可以让我们从
多方面了解孔子的思想。请结合对联的内容,说说孔子在交朋友方面的
主张。
上联 居家当思:清内外、别尊卑、重勤俭、择朋友,有益于己。
下联 处世尤宜:慎言语、守礼法、远小人、亲君子,无愧于心。
_________', '["正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。", "陈太丘的朋友言而无信,失了约却不自省,反而怒骂别人,元方据礼抗", "示例:元方说话有理有据,机智,善于辩论;品行刚正,不怕因坚持做", "示例:上联中提到“择朋友”,就是要对朋友进行选择,要选择对自己有"]', '示例:上联中提到“择朋友”,就是要对朋友进行选择,要选择对自己有', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q025', 'exam-chinese-7a-s005', 1, 24, '阅读下列材料,说说你从中获得的交友启示。
【材料一】北宋的范仲淹因主张改革,惹怒了朝廷,被贬去颍州。
当范仲淹离京时,一些平日与他往来甚密的官员生怕被说成他的朋党,
纷纷避而远之。有个叫王质的官员则不然,此时他正生病在家,闻讯后,
立即抱病前去,大大方方地将范仲淹送到城⻔外。对范仲淹来说,谁是
真朋友,谁是假朋友,此时此刻,也就一清二楚了。
【材料二】以金相交,金耗则忘;以利相交,利尽则散;以势相交,
势去则倾......唯以心相交,方能成其久远。
交友启示:_________', '["正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。", "七、句子赏析", "为人要讲诚信。", "交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利"]', '交朋友不能以金钱、利益和权势等为标准,真诚用心才能交到⻓久的朋友;应多交品德高尚的朋友,不与势利', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s005-q026', 'exam-chinese-7a-s005', 1, 25, '翻来覆去:来回翻身。也形容一次又一次,多次重复。#13', '["六、古代常⻅的敬辞与谦辞", "兄⻓的儿子谢朗说:“把盐撒到空中大体可以(和这种情形)相比。”", "为人要讲诚信。", "正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。"]', '六、古代常⻅的敬辞与谦辞', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q027', 'exam-chinese-7a-s005', 1, 26, '谦辞类
家:家父、家严、家君、家母、家慈
舍:舍弟、舍妹
小:小弟、小儿、小女、小店
愚:愚兄、愚⻅
拙:拙作、拙著、拙⻅
敝:敝人、敝姓、敝校
鄙:鄙人、鄙⻅
其他:寒舍、⻅教、⻅谅', '["七、句子赏析", "为人要讲诚信。", "“北海的菊花开了,我推着你去看看吧。”这里用的是商量的语气,“吧”", "[示例]暖⻩的灯光下,妈妈端上一盘热气腾腾的饺子,笑着说:“快尝"]', '七、句子赏析', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s005-q029', 'exam-chinese-7a-s005', 1, 27, '圈出下列词语中的错别字并在括号里改正。
云宵 ( ) 和霭 ( ) 渊搏 ( )', '["“北海的菊花开了,我推着你去看看吧。”这里用的是商量的语气,“吧”", "正午时分(友人您)不到,就是不守信用;对着别人的儿子骂他的父亲,就是没有礼貌。", "霄", "七、句子赏析"]', '霄', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·9 从百草园到三味书屋 (14 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s006-q001', 'exam-chinese-7a-s006', 1, 1, '鲁迅,原名_________,字_________,浙江绍兴人,我国伟大的_________
_________、_________', '["周树人", "本文表达了作者对大自然的热爱,对童年生活的怀念,对故乡浓浓的思", "这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;"]', '周树人', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q002', 'exam-chinese-7a-s006', 1, 2, '阅读文章,理清文脉,在下列横线上依次填写相关内容。
读《从百草园到三味书屋》,回忆起童年自家的“百草园”→_________
_________→具体写“百草园”:_________
的尘屑在阳光下轻盈⻜舞,带我走回那花果飘香、笑语盈盈的童年......
桃树、核桃树,还有数不清的奇花异草,堪称一处妙趣横生的“百草园”。
不必说碧绿的菜畦,光滑的辘轳;也不必说⻦儿在枝叶间婉转啼鸣,蝴
蝶在花丛里嬉戏,孩子们在果树下垂涎;单是那些叫不出名字的花花草
游有诗曰:“小楼一夜听春雨,深巷明朝卖杏花。”昨天还是光秃秃的树
枝,似乎一夜之间,枝头密密麻麻的,像挂满了晶莹的雪花。再瞅,朵
朵杏花又像一只只粉蝶展翅欲⻜,待开的花蕾也如娇羞的女孩般,透着
绒绒的粉色。细看,却是粉中透红,一簇一簇的,像抹了胭脂一般漂亮。
4“春色满园关不住,一枝红杏出墙来。”当杏花飘落,杏儿一天天
⻓大,对孩子们的诱惑便与日俱增了。记得园里有六七棵杏树,品种各
异,有一种大杏,成熟时足有鸡蛋那么大,绵甜多汁,甚是诱人。作为
小主人的我“守园”的任务更加艰巨了。......外边的觊觎者声东击西,战
5瞧,东南⻆的桃花也开了,远远望去,就像天上落下的片片朝霞,
有粉红的、深红的、浅紫的,在绿叶的映衬下,更显鲜艳和妩媚。也有
花⻣朵儿,看起来饱胀得就要破裂似的,露出了红嘴,像极了抿嘴含笑
的姑娘。和煦的春⻛把桃花打扮成一只只花蝴蝶,扑打着翅膀,翩翩起
6到了农历七八月,园子里的枣树渐渐成为“主⻆”。淡绿色的枣儿
推推搡搡挤满了枝头,也许是哪个开了玩笑吧,便有几枚枣儿率先羞红
了脸颊。枣儿有⻓枣,有圆枣,在开始成熟之际,大人会专选模样周正
的,小心地采摘下来,放进随身携带的布兜里。然后清洗晾干,在白酒
里浸泡一下,再放进瓷罐里密封,就制成了醉枣。⻛味独特的醉枣,一
般要等到春节时才能享用,那可是让所有孩子垂涎欲滴的奢侈品哦!等
到枣儿全部成熟了,吆喝一声:收枣啦!便有成群结队的孩子雀跃而来,
“枣雨”倾泻而下,落在孩子们的头上,“梆梆”响,孩子们疯闹着,品尝
720世纪70年代,农村的日子还是艰难的,但整日欢呼雀跃在园子
里的我,却无时无刻不浸润在五彩缤纷的富足里。光阴荏苒,如今,童
年的老园子早已不⻅,原来已经移植到我的梦乡中来。它就像一幅油画,
我小心翼翼地展开,生机犹在,美丽依旧。那“百草园”中的一草一木,
(选自《⻓春日报》,有删改)#1.8.1

写作背景:本文选自回忆性散文集《_________
扰中寻出一点闲静来”的鲁迅把目光投向了旧事,希望借旧事的回忆来', '["朝花夕拾", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不", "这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿"]', '朝花夕拾', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s006-q005', 'exam-chinese-7a-s006', 1, 4, '填入文段【百草园与三味书屋】画横线处的成语,你认为最恰当的一
项是( )', '["一模一样", "人迹罕至", "截然不同", "一板一眼"]', '截然不同', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q006', 'exam-chinese-7a-s006', 1, 5, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不", "本文表达了作者对大自然的热爱,对童年生活的怀念,对故乡浓浓的思", "从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百"]', '第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q007', 'exam-chinese-7a-s006', 1, 6, '请在文段中□处填入恰当的标点符号。', '[";", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不", "从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;"]', ';', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q008', 'exam-chinese-7a-s006', 1, 7, '下面是根据课文写的一副对联,请根据课文内容,补充下联。
上联:百草园里,赏景捕⻦听故事
下联:_________', '["第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不", "三味书屋", "本文表达了作者对大自然的热爱,对童年生活的怀念,对故乡浓浓的思", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;"]', '三味书屋', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q009', 'exam-chinese-7a-s006', 1, 8, '下列对文章内容的理解,不正确的一项是( )
1我家的后面有一个很大的园,相传叫作百草园。现在是早已并屋
子一起卖给朱文公的子孙了,连那最末次的相⻅也已经隔了七八年,其
中似乎确凿只有一些野草;但那时却是我的乐园。
2不必说碧绿的菜畦,光滑的石井栏,高大的皂荚树,紫红的桑椹;
也不必说鸣蝉在树叶里⻓吟,肥胖的⻩蜂伏在菜花上,轻捷的叫天子
(云雀)忽然从草间直窜向云霄里去了。单是周围的短短的泥墙根一带,
就有无限趣味。油蛉在这里低唱,蟋蟀们在这里弹琴。翻开断砖来,有
时会遇⻅蜈蚣;还有斑蝥,倘若用手指按住它的脊梁,便会拍的一声,
从后窍喷出一阵烟雾。何首乌藤和木莲藤缠络着,木莲有莲房一般的果
实,何首乌有拥肿的根。有人说,何首乌根是有像人形的,吃了便可以
成仙,我于是常常拔它起来,牵连不断地拔起来,也曾因此弄坏了泥墙,
却从来没有⻅过有一块根像人样。如果不怕刺,还可以摘到覆盆子,像
小珊瑚珠攒成的小球,又酸又甜,色味都比桑椹要好得远。#1.1.1', '["第1段中,“我”家的后面原有一个很大的园,叫作百草园,虽然后来卖给", "第2段通过列举百草园中的多种景物和动物", "文段中对百草园的景物和动物的描写,严格按照由远及近、由静到动的顺", "文段主要表达了“我”对百草园的深深怀念之情,以及对童年生活的无限向"]', '第1段中,“我”家的后面原有一个很大的园,叫作百草园,虽然后来卖给', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s006-q010', 'exam-chinese-7a-s006', 1, 9, '阅读文章,理清文脉,在下列横线上依次填写相关内容。
读《从百草园到三味书屋》,回忆起童年自家的“百草园”→_________
_________→具体写“百草园”:_________
的尘屑在阳光下轻盈⻜舞,带我走回那花果飘香、笑语盈盈的童年......
桃树、核桃树,还有数不清的奇花异草,堪称一处妙趣横生的“百草园”。
不必说碧绿的菜畦,光滑的辘轳;也不必说⻦儿在枝叶间婉转啼鸣,蝴
蝶在花丛里嬉戏,孩子们在果树下垂涎;单是那些叫不出名字的花花草
游有诗曰:“小楼一夜听春雨,深巷明朝卖杏花。”昨天还是光秃秃的树
枝,似乎一夜之间,枝头密密麻麻的,像挂满了晶莹的雪花。再瞅,朵
朵杏花又像一只只粉蝶展翅欲⻜,待开的花蕾也如娇羞的女孩般,透着
绒绒的粉色。细看,却是粉中透红,一簇一簇的,像抹了胭脂一般漂亮。
4“春色满园关不住,一枝红杏出墙来。”当杏花飘落,杏儿一天天
⻓大,对孩子们的诱惑便与日俱增了。记得园里有六七棵杏树,品种各
异,有一种大杏,成熟时足有鸡蛋那么大,绵甜多汁,甚是诱人。作为
小主人的我“守园”的任务更加艰巨了。......外边的觊觎者声东击西,战
5瞧,东南⻆的桃花也开了,远远望去,就像天上落下的片片朝霞,
有粉红的、深红的、浅紫的,在绿叶的映衬下,更显鲜艳和妩媚。也有
花⻣朵儿,看起来饱胀得就要破裂似的,露出了红嘴,像极了抿嘴含笑
的姑娘。和煦的春⻛把桃花打扮成一只只花蝴蝶,扑打着翅膀,翩翩起
6到了农历七八月,园子里的枣树渐渐成为“主⻆”。淡绿色的枣儿
推推搡搡挤满了枝头,也许是哪个开了玩笑吧,便有几枚枣儿率先羞红
了脸颊。枣儿有⻓枣,有圆枣,在开始成熟之际,大人会专选模样周正
的,小心地采摘下来,放进随身携带的布兜里。然后清洗晾干,在白酒
里浸泡一下,再放进瓷罐里密封,就制成了醉枣。⻛味独特的醉枣,一
般要等到春节时才能享用,那可是让所有孩子垂涎欲滴的奢侈品哦!等
到枣儿全部成熟了,吆喝一声:收枣啦!便有成群结队的孩子雀跃而来,
“枣雨”倾泻而下,落在孩子们的头上,“梆梆”响,孩子们疯闹着,品尝
720世纪70年代,农村的日子还是艰难的,但整日欢呼雀跃在园子
里的我,却无时无刻不浸润在五彩缤纷的富足里。光阴荏苒,如今,童
年的老园子早已不⻅,原来已经移植到我的梦乡中来。它就像一幅油画,
我小心翼翼地展开,生机犹在,美丽依旧。那“百草园”中的一草一木,
(选自《⻓春日报》,有删改)#1.8.1

写作背景:本文选自回忆性散文集《_________
扰中寻出一点闲静来”的鲁迅把目光投向了旧事,希望借旧事的回忆来

第2段写泥墙根一带有趣味的事有哪几件?请简要概括。(每件事不
超过5个字)
1_________;2_________
3_________;4_________', '["从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百", "本文表达了作者对大自然的热爱,对童年生活的怀念,对故乡浓浓的思", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;", "找蜈蚣"]', '找蜈蚣', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s006-q011', 'exam-chinese-7a-s006', 1, 10, '第2段中,作者调动了哪些感官来描写百草园中的景物?这样写有什
么好处?
_________', '["这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;", "从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不"]', '从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q012', 'exam-chinese-7a-s006', 1, 11, '阅读文章,理清文脉,在下列横线上依次填写相关内容。
读《从百草园到三味书屋》,回忆起童年自家的“百草园”→_________
_________→具体写“百草园”:_________
的尘屑在阳光下轻盈⻜舞,带我走回那花果飘香、笑语盈盈的童年......
桃树、核桃树,还有数不清的奇花异草,堪称一处妙趣横生的“百草园”。
不必说碧绿的菜畦,光滑的辘轳;也不必说⻦儿在枝叶间婉转啼鸣,蝴
蝶在花丛里嬉戏,孩子们在果树下垂涎;单是那些叫不出名字的花花草
游有诗曰:“小楼一夜听春雨,深巷明朝卖杏花。”昨天还是光秃秃的树
枝,似乎一夜之间,枝头密密麻麻的,像挂满了晶莹的雪花。再瞅,朵
朵杏花又像一只只粉蝶展翅欲⻜,待开的花蕾也如娇羞的女孩般,透着
绒绒的粉色。细看,却是粉中透红,一簇一簇的,像抹了胭脂一般漂亮。
4“春色满园关不住,一枝红杏出墙来。”当杏花飘落,杏儿一天天
⻓大,对孩子们的诱惑便与日俱增了。记得园里有六七棵杏树,品种各
异,有一种大杏,成熟时足有鸡蛋那么大,绵甜多汁,甚是诱人。作为
小主人的我“守园”的任务更加艰巨了。......外边的觊觎者声东击西,战
5瞧,东南⻆的桃花也开了,远远望去,就像天上落下的片片朝霞,
有粉红的、深红的、浅紫的,在绿叶的映衬下,更显鲜艳和妩媚。也有
花⻣朵儿,看起来饱胀得就要破裂似的,露出了红嘴,像极了抿嘴含笑
的姑娘。和煦的春⻛把桃花打扮成一只只花蝴蝶,扑打着翅膀,翩翩起
6到了农历七八月,园子里的枣树渐渐成为“主⻆”。淡绿色的枣儿
推推搡搡挤满了枝头,也许是哪个开了玩笑吧,便有几枚枣儿率先羞红
了脸颊。枣儿有⻓枣,有圆枣,在开始成熟之际,大人会专选模样周正
的,小心地采摘下来,放进随身携带的布兜里。然后清洗晾干,在白酒
里浸泡一下,再放进瓷罐里密封,就制成了醉枣。⻛味独特的醉枣,一
般要等到春节时才能享用,那可是让所有孩子垂涎欲滴的奢侈品哦!等
到枣儿全部成熟了,吆喝一声:收枣啦!便有成群结队的孩子雀跃而来,
“枣雨”倾泻而下,落在孩子们的头上,“梆梆”响,孩子们疯闹着,品尝
720世纪70年代,农村的日子还是艰难的,但整日欢呼雀跃在园子
里的我,却无时无刻不浸润在五彩缤纷的富足里。光阴荏苒,如今,童
年的老园子早已不⻅,原来已经移植到我的梦乡中来。它就像一幅油画,
我小心翼翼地展开,生机犹在,美丽依旧。那“百草园”中的一草一木,
(选自《⻓春日报》,有删改)#1.8.1', '["总写", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;", "本文表达了作者对大自然的热爱,对童年生活的怀念,对故乡浓浓的思", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不"]', '总写', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s006-q013', 'exam-chinese-7a-s006', 1, 12, '从修辞手法的⻆度赏析第6段的画线句。
淡绿色的枣儿推推搡搡挤满了枝头,也许是哪个开了玩笑吧,便有
几枚枣儿率先羞红了脸颊。
_________', '["标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不", "从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百", "这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿"]', '这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q014', 'exam-chinese-7a-s006', 1, 13, '阅读文章,理清文脉,在下列横线上依次填写相关内容。
读《从百草园到三味书屋》,回忆起童年自家的“百草园”→_________
_________→具体写“百草园”:_________
的尘屑在阳光下轻盈⻜舞,带我走回那花果飘香、笑语盈盈的童年......
桃树、核桃树,还有数不清的奇花异草,堪称一处妙趣横生的“百草园”。
不必说碧绿的菜畦,光滑的辘轳;也不必说⻦儿在枝叶间婉转啼鸣,蝴
蝶在花丛里嬉戏,孩子们在果树下垂涎;单是那些叫不出名字的花花草
游有诗曰:“小楼一夜听春雨,深巷明朝卖杏花。”昨天还是光秃秃的树
枝,似乎一夜之间,枝头密密麻麻的,像挂满了晶莹的雪花。再瞅,朵
朵杏花又像一只只粉蝶展翅欲⻜,待开的花蕾也如娇羞的女孩般,透着
绒绒的粉色。细看,却是粉中透红,一簇一簇的,像抹了胭脂一般漂亮。
4“春色满园关不住,一枝红杏出墙来。”当杏花飘落,杏儿一天天
⻓大,对孩子们的诱惑便与日俱增了。记得园里有六七棵杏树,品种各
异,有一种大杏,成熟时足有鸡蛋那么大,绵甜多汁,甚是诱人。作为
小主人的我“守园”的任务更加艰巨了。......外边的觊觎者声东击西,战
5瞧,东南⻆的桃花也开了,远远望去,就像天上落下的片片朝霞,
有粉红的、深红的、浅紫的,在绿叶的映衬下,更显鲜艳和妩媚。也有
花⻣朵儿,看起来饱胀得就要破裂似的,露出了红嘴,像极了抿嘴含笑
的姑娘。和煦的春⻛把桃花打扮成一只只花蝴蝶,扑打着翅膀,翩翩起
6到了农历七八月,园子里的枣树渐渐成为“主⻆”。淡绿色的枣儿
推推搡搡挤满了枝头,也许是哪个开了玩笑吧,便有几枚枣儿率先羞红
了脸颊。枣儿有⻓枣,有圆枣,在开始成熟之际,大人会专选模样周正
的,小心地采摘下来,放进随身携带的布兜里。然后清洗晾干,在白酒
里浸泡一下,再放进瓷罐里密封,就制成了醉枣。⻛味独特的醉枣,一
般要等到春节时才能享用,那可是让所有孩子垂涎欲滴的奢侈品哦!等
到枣儿全部成熟了,吆喝一声:收枣啦!便有成群结队的孩子雀跃而来,
“枣雨”倾泻而下,落在孩子们的头上,“梆梆”响,孩子们疯闹着,品尝
720世纪70年代,农村的日子还是艰难的,但整日欢呼雀跃在园子
里的我,却无时无刻不浸润在五彩缤纷的富足里。光阴荏苒,如今,童
年的老园子早已不⻅,原来已经移植到我的梦乡中来。它就像一幅油画,
我小心翼翼地展开,生机犹在,美丽依旧。那“百草园”中的一草一木,
(选自《⻓春日报》,有删改)#1.8.1

写作背景:本文选自回忆性散文集《_________
扰中寻出一点闲静来”的鲁迅把目光投向了旧事,希望借旧事的回忆来

第2段写泥墙根一带有趣味的事有哪几件?请简要概括。(每件事不
超过5个字)
1_________;2_________
3_________;4_________

本文以《童年的“百草园”》为标题有何作用?
_________', '["这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;", "从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不"]', '标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s006-q015', 'exam-chinese-7a-s006', 1, 14, '通读全文,本文表达了作者什么样的思想感情?
_________', '["这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿", "第4句。句子缺少成分,“表现了儿童不可压抑”应改为“表现了儿童不", "本文表达了作者对大自然的热爱,对童年生活的怀念,对故乡浓浓的思", "从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百"]', '本文表达了作者对大自然的热爱,对童年生活的怀念,对故乡浓浓的思', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s006-q017', 'exam-chinese-7a-s006', 1, 15, '用“○”圈出下列词语中的错别字,并在括号里改正。
险俊( ) 泞注( )
名刻( ) 目堵( )
尊尊教导( ) 燎乱( )
心旷神贻( ) 红紫芳非( )
记忆尤新( ) 走头无路( )', '["峻", "从观察的⻆度来看,作者调动了视觉、听觉、味觉等多种感官来描绘百", "这句话运用了拟人的修辞手法,把枣儿人格化,生动形象地写出了枣儿", "标题概括了文章的主要内容;“百草园”是文章的行文线索,贯穿全文;"]', '峻', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·10 往事依依 (44 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s007-q001', 'exam-chinese-7a-s007', 1, 1, '少年的往事那么多,作者为什么要选择这几件来写?这几件往事的顺
序能否调换?', '["峨眉山巍峨耸立,半轮淡淡的秋月悄然悬挂山头,月亮的影子倒映在平", "这篇课文首尾呼应,开篇(第1段)点题,篇末(第7段)归题。第3段", "老师入情入理的讲课也在我心上雕镂", "这几件往事都是围绕“读书”展开的,因此作者选择了这几件事来写。这"]', '这几件往事都是围绕“读书”展开的,因此作者选择了这几件事来写。这', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q002', 'exam-chinese-7a-s007', 1, 2, '本文既然回忆往事,那么应以往事为重点,为什么要写第1、3、7段
的内容?它们的作用是什么?', '["这几件往事都是围绕“读书”展开的,因此作者选择了这几件事来写。这", "第1句。搭配不当,“开导”应改为“引导”。", "这篇课文首尾呼应,开篇(第1段)点题,篇末(第7段)归题。第3段", "老师入情入理的讲课也在我心上雕镂"]', '这篇课文首尾呼应,开篇(第1段)点题,篇末(第7段)归题。第3段', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q006', 'exam-chinese-7a-s007', 1, 4, '填入文段(二)画横线处的成语,你认为最恰当的一项是( )', '["乐而忘返", "美不胜收", "不知所措", "鸦雀无声"]', '美不胜收', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q007', 'exam-chinese-7a-s007', 1, 5, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深", "第1句。搭配不当,“开导”应改为“引导”。", "莎莉文循循善诱", "七、文言知识积累"]', '第1句。搭配不当,“开导”应改为“引导”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q008', 'exam-chinese-7a-s007', 1, 6, '下列对文章内容的理解,不正确的一项是( )
老师入情入理的讲课也在我心上雕镂下深刻的印象,培养了我课外
阅读的兴趣。国文教师教古文喜欢大声朗诵。记得一次教辛弃疾的词
《南乡子·登京口北固亭有怀》,老师朗诵时头与肩膀左右摇摆着,真
是悲歌慷慨,我们这些做学生的,爱国情怀油然而生。此后,我每次登
上满眼⻛光的北固楼,望着滚滚⻓江水,回顾千古兴亡事,总是感慨万
端。不用说,这首词我至今还能背得滚瓜烂熟。我就是从那时开始爱读
辛弃疾词的。也是在初中读书时,来了一位代课的国文老师,是年轻的
新派人,他喜欢教白话文。有一次,教到田汉《南归》中的诗:#1
模糊的村庄迎在面前,
礼拜堂的塔尖高耸昂然,
依稀还辨得出五年前的园柳,
屋顶上寂寞地飘着炊烟。#1.1.3
老师朗诵着,进入了⻆色,那深深感动的神情凝注在眼睛里。这种感情
传染了整个教室,一堂鸦雀无声,大家都被深深感动了。这几句诗
镌刻在我心上,几十年过去,至今还能信口背出。此后,我对新文学更
有兴趣,读了许多有名的中外小说,开阔了眼界,使自己的心与时代更
加贴近了。如今只要稍一回忆,就仿佛看到国文老师那左右摇晃的身子
和那注满情思的眼睛。', '["老师的讲课方式生动,给学生留下了深刻的印象。", "老师朗诵辛弃疾的词时,学生们的爱国情怀被激发出来。", "代课的国文老师喜欢教白话文,但不喜欢古文。", "文段表达了“我”对老师的感激之情,因为老师培养了“我”对文学的兴趣。"]', '代课的国文老师喜欢教白话文,但不喜欢古文。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q009', 'exam-chinese-7a-s007', 1, 7, '能概括文段内容的中心句是:_________', '["影入平羌江水流", "老师入情入理的讲课也在我心上雕镂", "七、文言知识积累", "“扑面而来”把白石老师的作品中蕴含的气息和力量写活了,写出了“我”"]', '老师入情入理的讲课也在我心上雕镂', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q010', 'exam-chinese-7a-s007', 1, 8, '文中加点的“这种感情”指的内容是什么?
_________', '["老师入情入理的讲课也在我心上雕镂", "在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”", "白石老师平时作画,是细致观察后,胸中有万象,“一挥”而就的。这体", "“这种感情”指的是老师通过朗诵进入⻆色,体会到的文章里所要表达的"]', '“这种感情”指的是老师通过朗诵进入⻆色,体会到的文章里所要表达的', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q011', 'exam-chinese-7a-s007', 1, 9, '简要分析文段中画横线句的作用。
_________', '["六、句子赏析", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满", "画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深", "在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”"]', '画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q012', 'exam-chinese-7a-s007', 1, 10, '作者认为白石老师的“一挥”并不是有些人理解的“大画家作画,信笔
草草,一挥而就”。结合全文,说说你对白石老师的“一挥”有哪些理解。
_________', '["七、文言知识积累", "在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”", "老师入情入理的讲课也在我心上雕镂", "白石老师平时作画,是细致观察后,胸中有万象,“一挥”而就的。这体"]', '白石老师平时作画,是细致观察后,胸中有万象,“一挥”而就的。这体', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q013', 'exam-chinese-7a-s007', 1, 11, '结合上下文,简要分析第7段中加点的“扑面而来”的表达效果。
_________', '["诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,", "学而时习之,不亦说乎?", "“扑面而来”把白石老师的作品中蕴含的气息和力量写活了,写出了“我”", "第1句。搭配不当,“开导”应改为“引导”。"]', '“扑面而来”把白石老师的作品中蕴含的气息和力量写活了,写出了“我”', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q014', 'exam-chinese-7a-s007', 1, 12, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________', '["1对生活观察细致,认识深刻。白石老师的作品取法生活,作画前仔细", "影入平羌江水流", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满", "老师入情入理的讲课也在我心上雕镂"]', '1对生活观察细致,认识深刻。白石老师的作品取法生活,作画前仔细', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q016', 'exam-chinese-7a-s007', 1, 13, '圈出下列词语中的错别字并改正。
勿忙( ) 模索( )
嶂碍( ) 自毫( )
皙时( ) 焕醒( )', '["匆", "“这种感情”指的是老师通过朗诵进入⻆色,体会到的文章里所要表达的", "画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满"]', '匆', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q019', 'exam-chinese-7a-s007', 1, 16, '海伦·凯勒(1880—1968),_________
的顽强毅力,掌握了英、法、德等多种语言,完成了一系列著作,主要
著作有《_________', '["二、积累成语", "莎莉文循循善诱", "美", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满"]', '美', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q022', 'exam-chinese-7a-s007', 1, 19, '填入文段画横线处的成语,你认为最恰当的一项是( )', '["微乎其微", "沧海桑田", "翻天覆地", "一成不变"]', '翻天覆地', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q023', 'exam-chinese-7a-s007', 1, 20, '根据课文内容将上联补充完整。
上联:_________', '["莎莉文循循善诱", "莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,", "影入平羌江水流", "“扑面而来”把白石老师的作品中蕴含的气息和力量写活了,写出了“我”"]', '莎莉文循循善诱', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q024', 'exam-chinese-7a-s007', 1, 21, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3', '["莎莉文小姐通过拼写“娃娃”这个词,试图让“我”理解这个词适用于两", "莎莉文小姐为了教“我”区分“水杯”和“水”这两个词,尝试了很多次。", "“我”摔碎娃娃后立即感到后悔和难过,因为“我”意识到自己做错了。", "“我”在学会“水”这个词后,感受到了光明、希望和快乐。"]', '“我”摔碎娃娃后立即感到后悔和难过,因为“我”意识到自己做错了。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q025', 'exam-chinese-7a-s007', 1, 22, '莎莉文小姐是如何尝试让“我”理解“娃娃”这个词的?
_________', '["峨眉山巍峨耸立,半轮淡淡的秋月悄然悬挂山头,月亮的影子倒映在平", "学而时习之", "莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,", "这几件往事都是围绕“读书”展开的,因此作者选择了这几件事来写。这"]', '莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q026', 'exam-chinese-7a-s007', 1, 23, '“我”在理解“水”这个词后,为什么会产生悔恨和悲伤?
_________', '["在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”", "莎莉文循循善诱", "白石老师平时作画,是细致观察后,胸中有万象,“一挥”而就的。这体", "学而时习之,不亦说乎?"]', '在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q033', 'exam-chinese-7a-s007', 1, 29, '作者作品简介:孔子,名_________,_________(填历史时期)思想家、
政治家、教育家。《论语》是_________
其再传弟子编撰而成。它以_________', '["峨眉山巍峨耸立,半轮淡淡的秋月悄然悬挂山头,月亮的影子倒映在平", "这几件往事都是围绕“读书”展开的,因此作者选择了这几件事来写。这", "丘", "诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,"]', '丘', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q034', 'exam-chinese-7a-s007', 1, 30, '文体常识:语录体是中国古代散文文体,直接记录讲学、论政及
交际等的问答口语,又称记言体。语录体一般短章简论,词约义丰,是
先秦诸子“立言”的常⻅方式。形式灵活生动,平易晓畅,对后世“立言”
者影响很大。
对话体是中国先秦时期的散文文体。以对话方式记录师生之间的问答
或时人的论辩,是先秦诸子散文由语录体向专题论文过渡的一种散文体式。
对话体用问答的方式来逐步深入问题,在论辩中体现逻辑思维特点,体现
当时教学或论辩的片段现场,给人身临其境、聆听先哲教诲的感觉。
首先,《论语》中包含着许多超越特定时代的内容,例如本课所选的各
章,有的谈学习态度和学习方法,有的提出个人修养的要求,这些内容
在今天都是可以借鉴的,对我们的学习、成⻓有重要的意义。其次,
《论语》在中国历史上⻓期占据重要的位置,是中国文化的核心典籍之
一。阅读《论语》,有助于我们理解中华文化传统。当然也要注意,不
能像封建时代那样,将《论语》当作绝对真理来信奉,要独立思考,用
现代人的眼光来选择、取用。', '["《论语》是两千多年前的典籍,今天学习它,有怎样的现实意义?", "诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,", "影入平羌江水流", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满"]', '《论语》是两千多年前的典籍,今天学习它,有怎样的现实意义?', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q037', 'exam-chinese-7a-s007', 1, 33, '根据所学内容,将下表补充完整。#3', '["影入平羌江水流", "这几件往事都是围绕“读书”展开的,因此作者选择了这几件事来写。这", "峨眉山巍峨耸立,半轮淡淡的秋月悄然悬挂山头,月亮的影子倒映在平", "学而时习之"]', '学而时习之', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q038', 'exam-chinese-7a-s007', 1, 34, '下列句子中,加点词的含义相同的一项是( )
1子曰:“学而时习之,不亦说乎?有朋自远方来,不亦乐乎?人
不知而不愠,不亦君子乎?(”《学而》)
2曾子曰:“吾日三省吾身:为人谋而不忠乎?与朋友交而不信乎?
传不习乎?(”《学而》)
3子曰:“吾十有五而志于学,三十而立,四十而不惑,五十而知
天命,六十而耳顺,七十而从心所欲,不逾矩。(”《为政》)
4子曰:“温故而知新,可以为师矣。(”《为政》)
5子曰:“学而不思则罔,思而不学则殆。(”《为政》)
6子曰:“贤哉,回也!一箪⻝,一瓢饮,在陋巷,人不堪其忧,
回也不改其乐。贤哉,回也!(”《雍也》)
7子曰:“知之者不如好之者,好之者不如乐之者。(”《雍也》)
8子曰:“饭疏⻝,饮水,曲肱而枕之,乐亦在其中矣。不义而富
且贵,于我如浮云。(”《述而》)
9子曰:“三人行,必有我师焉。择其善者而从之,其不善者而改
之。(”《述而》)
10子在川上曰:“逝者如斯夫,不舍昼夜。(”《子罕》)
11子曰:“三军可夺帅也,匹夫不可夺志也。(”《子罕》)
12子夏曰:“博学而笃志,切问而近思,仁在其中矣。”
(《子张》)#1.12', '["人不知而不愠 温故而知新", "不亦乐乎 好之者不如乐之者", "为人谋而不忠乎 可以为师矣", "博学而笃志 匹夫不可夺志也"]', '博学而笃志 匹夫不可夺志也', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q039', 'exam-chinese-7a-s007', 1, 35, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )', '["“知之者不如好之者,好之者不如乐之者”,强调了兴趣对学习的重要性。", "“人不知而不愠,不亦君子乎”旨在教育弟子,想要交朋友就要懂得多", "“博学而笃志,切问而近思”讲的是提升个人修养的方法,这也是求仁", "课文中的十二章论述不但阐述了学习态度和学习方法,还阐述了如何"]', '“知之者不如好之者,好之者不如乐之者”,强调了兴趣对学习的重要性。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q040', 'exam-chinese-7a-s007', 1, 36, '选文有些谈到学习方法,有些谈到学习态度,有些谈到品德修养,请
从文中找出来,各填写一句。
学习方法:_________
学习态度:_________
品德修养:_________', '["学而时习之,不亦说乎?", "莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,", "二、积累成语", "“扑面而来”把白石老师的作品中蕴含的气息和力量写活了,写出了“我”"]', '学而时习之,不亦说乎?', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q041', 'exam-chinese-7a-s007', 1, 37, '下列各组句子中加点词的意思和用法相同的一项是( )
【注】1鲜(xiǎn):少。2就:靠近。3有道:指有道德的人。
4正:纠正,匡正。5云尔:如此而已。
【乙】
子曰:“学而时习之,不亦说乎?有朋自远方来,不亦乐乎?人不
知而不愠,不亦君子乎?(”《学而》)
曾子曰:“吾日三省吾身:为人谋而不忠乎?与朋友交而不信乎?
传不习乎?(”《学而》)
子曰:“吾十有五而志于学,三十而立,四十而不惑,五十而知天
命,六十而耳顺,七十而从心所欲,不逾矩。(”《为政》)
(以上内容皆选自《论语》)', '["不患人之不己知 人不知而不愠", "叶公问孔子于子路 于我如浮云", "学而时习之 日始出时去人近", "人不知而不愠 敏于事而慎于言"]', '不患人之不己知 人不知而不愠', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q042', 'exam-chinese-7a-s007', 1, 38, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )

下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一项
是( )', '["女奚不/曰其为人也/发愤忘⻝/乐以忘忧", "女奚不曰/其为人也/发愤忘⻝/乐以忘忧", "女奚/不曰其/为人也/发愤忘⻝乐以忘忧", "女奚不/曰其为人/也发愤忘⻝乐以忘忧"]', '女奚不/曰其为人也/发愤忘⻝/乐以忘忧', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q043', 'exam-chinese-7a-s007', 1, 39, '下列对【甲】【乙】两文的理解与分析,不恰当的一项是( )', '["C", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满", "在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”", "诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,"]', 'C', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q044', 'exam-chinese-7a-s007', 1, 40, '梳理本单元课文中的学习之道。', '["七、文言知识积累", "莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,", "续表", "莎莉文循循善诱"]', '续表', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q045', 'exam-chinese-7a-s007', 1, 41, '请从以下成语中,选择恰当的填写在文段的括号里。
人迹罕至 人满为患 扶摇直上 一落千丈
小心翼翼 大摇大摆 津津有味 索然无味
周末,我和爸爸妈妈、小伙伴们来到了一个( )的小公园。
这里绿树成荫,空气清新。我们打破了公园的静谧,在草地上尽情地玩
耍:有的在放⻛筝,⻛筝在空中( );有的在捉迷藏,大家
( )地寻找着藏身之处,生怕发出一点声音。不远处,一位老
人正坐在⻓椅上, ( )地看着书,仿佛周围的喧闹都与他无关。', '["老师入情入理的讲课也在我心上雕镂", "画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满", "在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”"]', '(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q046', 'exam-chinese-7a-s007', 1, 42, '与同学分享交流。', '["诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,", "莎莉文循循善诱", "莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,", "二、积累成语"]', '二、积累成语', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q047', 'exam-chinese-7a-s007', 1, 43, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )

下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一项
是( )

作者在散文中常用对比手法。例如,《五猖会》通过“我”前后心
境的对比,表达了对封建教育的反感和批判;《狗·猫·鼠》中,作者对
小隐鼠的爱和对猫的强烈憎恨也形成了鲜明的对比。#4', '["“扑面而来”把白石老师的作品中蕴含的气息和力量写活了,写出了“我”", "画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深", "(五)阅读指导", "学而时习之"]', '(五)阅读指导', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q049', 'exam-chinese-7a-s007', 1, 45, '请把下列诗句补充完整。', '["莎莉文循循善诱", "影入平羌江水流", "六、句子赏析", "这篇课文首尾呼应,开篇(第1段)点题,篇末(第7段)归题。第3段"]', '影入平羌江水流', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q050', 'exam-chinese-7a-s007', 1, 46, '根据语境填写文学常识和古诗文名句。
1_________(人名)以“峨眉山月半轮秋,2_________
(《峨眉山月歌》)描绘清亮月影秀丽秋色;杜甫以“3_________
_________,4_________
友;岑参以“遥怜故园菊,5_________(”《行军九日思⻓安故园》),
遥想故园的菊花,表达对和平的渴望;李益以“6_________
夜征人尽望乡”(《夜上受降城闻笛》)描绘芦管声声,征人思乡。', '["李白", "这几件往事都是围绕“读书”展开的,因此作者选择了这几件事来写。这", "影入平羌江水流", "老师入情入理的讲课也在我心上雕镂"]', '李白', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q052', 'exam-chinese-7a-s007', 1, 48, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )

下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一项
是( )

作者在散文中常用对比手法。例如,《五猖会》通过“我”前后心
境的对比,表达了对封建教育的反感和批判;《狗·猫·鼠》中,作者对
小隐鼠的爱和对猫的强烈憎恨也形成了鲜明的对比。#4

下列对这首诗的理解和分析,不正确的一项是( )', '["诗句“峨眉山月半轮秋”点明诗人远游的时令是在秋天。", "诗中连续使用了五个地名,给人空间迅速转换之感,让人感觉到行船", "诗人即将离开故乡外出闯荡,内心对未来的憧憬和不安自然地流露在", "诗歌采用寓情于景的写法,山、月、江水等景致,衬托出诗人即将离"]', '诗人即将离开故乡外出闯荡,内心对未来的憧憬和不安自然地流露在', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q053', 'exam-chinese-7a-s007', 1, 49, '试用生动的语言描述诗中“峨眉山月半轮秋,影入平羌江水流”的画面。
_________', '["画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深", "在理解“水”这个词后,“我”开始用新的眼光看待周围的一切,包括“我”", "二、积累成语", "峨眉山巍峨耸立,半轮淡淡的秋月悄然悬挂山头,月亮的影子倒映在平"]', '峨眉山巍峨耸立,半轮淡淡的秋月悄然悬挂山头,月亮的影子倒映在平', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q054', 'exam-chinese-7a-s007', 1, 50, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )

下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一项
是( )

作者在散文中常用对比手法。例如,《五猖会》通过“我”前后心
境的对比,表达了对封建教育的反感和批判;《狗·猫·鼠》中,作者对
小隐鼠的爱和对猫的强烈憎恨也形成了鲜明的对比。#4

下列对这首诗的理解和分析,不正确的一项是( )

下列对杜甫的《江南逢李龟年》一诗分析有误的一项是( )', '["诗的前两句回忆了诗人当年与李龟年的交往。", "诗的后两句描绘江南春天的美丽景色,主要是为了表达诗人对江南美", "诗的最后一句中,“落花时节”比喻诗人和李龟年潦倒凄凉的处境,以", "全诗既流露出对开元盛世的留恋,又流露出“⻛景依旧,人事全非”的"]', '诗的前两句回忆了诗人当年与李龟年的交往。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q055', 'exam-chinese-7a-s007', 1, 51, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )

下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一项
是( )

作者在散文中常用对比手法。例如,《五猖会》通过“我”前后心
境的对比,表达了对封建教育的反感和批判;《狗·猫·鼠》中,作者对
小隐鼠的爱和对猫的强烈憎恨也形成了鲜明的对比。#4

下列对这首诗的理解和分析,不正确的一项是( )

下列对杜甫的《江南逢李龟年》一诗分析有误的一项是( )

诗中“寻常⻅”和“几度闻”表明什么?在诗中起到怎样的表达效果?
_________', '["老师入情入理的讲课也在我心上雕镂", "第1句。搭配不当,“开导”应改为“引导”。", "“寻常⻅”“几度闻”既表明当年杜甫与李龟年交往甚密,也从侧面展现当", "学而时习之,不亦说乎?"]', '“寻常⻅”“几度闻”既表明当年杜甫与李龟年交往甚密,也从侧面展现当', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q056', 'exam-chinese-7a-s007', 1, 52, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )

下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一项
是( )

作者在散文中常用对比手法。例如,《五猖会》通过“我”前后心
境的对比,表达了对封建教育的反感和批判;《狗·猫·鼠》中,作者对
小隐鼠的爱和对猫的强烈憎恨也形成了鲜明的对比。#4

下列对这首诗的理解和分析,不正确的一项是( )

下列对杜甫的《江南逢李龟年》一诗分析有误的一项是( )

诗中“寻常⻅”和“几度闻”表明什么?在诗中起到怎样的表达效果?
_________

下列对诗歌的理解和分析,有误的一项是( )', '["诗歌以“强”字开头,表示力量不足而强行做出某一行为,表现了诗人", "第二句化用了陶渊明的典故。这里反用其意,说自己虽也想勉强地按", "此诗以重阳登高为主题,语言朴实,构思精巧,是一首耐人寻味的抒", "从诗句中的“故园菊”来看,此诗主要是一首惜花、思乡之作。"]', '从诗句中的“故园菊”来看,此诗主要是一首惜花、思乡之作。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q057', 'exam-chinese-7a-s007', 1, 53, '这首诗的体裁是_________,写了过_________
场景,从诗中的“_________”“_________', '["“这种感情”指的是老师通过朗诵进入⻆色,体会到的文章里所要表达的", "七、文言知识积累", "莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,", "五言绝句"]', '五言绝句', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q058', 'exam-chinese-7a-s007', 1, 54, '下列对文章内容的理解,不正确的一项是( )
1有一天,我正在和新娃娃玩的时候,莎莉文小姐把我原来玩旧了
的大号娃娃也放到了我的膝上,并且拼写了“娃娃”这个词,她努力想使
我明白“娃娃”这个词对两个娃娃都适用。那天早些时候,我们为“水杯”
和“水”两个词争论了好久。莎莉文小姐试图让我记住,“m-u-ɡ”是水杯,
而“水”则是“w-a-t-e-r”,可是我却总是分不清,总把两个词混在一起。她
实在是没有办法了,就只好暂时把这个问题先搁置一下,不过一逮到机
会,就又开始旧事重提。她这种无休无止尝试的劲头让我感到厌烦,于
是我猛地抓起那个新娃娃,一下子把它摔在地上。我感觉到了脚下娃娃
的碎片,内心掠过一阵强烈的快感。我发了脾气之后一点儿也没有后悔
和难过的感觉。我没有爱过这个娃娃。我生活在寂静、黑暗的世界中,
那里没有强烈的感情,也没有动人的温柔。我凭着感觉知道老师把碎片
扫到了壁炉的一侧,我心中涌起了一种满足感,因为引起我不适的东西
被清除掉了。老师给我拿来了帽子,我知道要到外面温暖的阳光下晒太
阳了。这个念头使我开心得跳了起来——如果无法用言语表述的感觉可
以被称作念头的话。
2爬满水井房的金银花的香气吸引着我们沿着小路一直向那里走去。
有人在那里打水,于是老师把我的手放在了出水口下面。当沁凉的水流
涌过我的一只手时,她在我的另一只手上拼写出“水”这个词,先是慢慢
地写下,然后就加快了速度。我一动不动地站在那里,全部注意力都集
中在她手指的动作上。突然之间我感觉到一种模糊的意识——好像有什
么被忘记的东西突然之间又被想起的感觉,那是令人激动的记忆的回归。
神秘的语言就这样神奇地被阐释清楚了。就在那个时候,我明白了“水”
的意思,那就是流过我手心的那种美妙沁凉的东西。这个有生命的词唤
醒了我的灵魂,给我的灵魂带来了光明、希望和快乐,我的灵魂获得了
自由!的确,障碍依然存在,可是这些障碍总会一步步被消灭的。
3离开水井房的时候,我内心充满了学习的渴望。所有的东西都有
名字,伴随着每一个名字都会诞生一个新的想法。在回家的路上,我觉
得我触摸到的每一样东西似乎都充满了活力,那是因为我已经学会用新
的奇异的眼光来看待一切。进⻔的时候,我想起了被我摔坏的娃娃,于
是我摸索着走到壁炉前,把碎片拾了起来。我拼命想把碎片拼起来,可
一切只是徒劳。我的眼睛充满了泪水,因为这时我才意识到自己都干了
些什么,我第一次感受到了深深的悔恨和悲伤。#3

作者笔下的白石老师有哪些值得你学习的品质?结合文章内容列举
两点。
_________

下列对文段内容的理解和分析,不正确的一项是( )

下列用“/”给【甲】文中画波浪线的句子标出的朗读停顿,正确的一项
是( )

作者在散文中常用对比手法。例如,《五猖会》通过“我”前后心
境的对比,表达了对封建教育的反感和批判;《狗·猫·鼠》中,作者对
小隐鼠的爱和对猫的强烈憎恨也形成了鲜明的对比。#4

下列对这首诗的理解和分析,不正确的一项是( )

下列对杜甫的《江南逢李龟年》一诗分析有误的一项是( )

诗中“寻常⻅”和“几度闻”表明什么?在诗中起到怎样的表达效果?
_________

下列对诗歌的理解和分析,有误的一项是( )

下列对这首古诗的理解和分析,不正确的一项是( )', '["诗的前两句形象地描绘出边塞的荒凉、凄冷,这是征人思乡的典型环境。", "“一夜征人尽望乡”,“尽”字写出了征人浓重的、绵绵不绝的乡愁。", "诗的前两句写景色,第三句写声音,末句抒心中所感,写情。前三句", "诗歌以简洁的笔触勾勒出边城夜景,借凄凉笛声抒发戍边将士的思乡"]', '诗的前两句写景色,第三句写声音,末句抒心中所感,写情。前三句', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s007-q059', 'exam-chinese-7a-s007', 1, 55, '诗歌的前两句描绘了怎样的画面?诗人用“沙似雪”“月如霜”营造了怎
样的氛围?
_________', '["诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满", "六、句子赏析", "“扑面而来”把白石老师的作品中蕴含的气息和力量写活了,写出了“我”"]', '诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q060', 'exam-chinese-7a-s007', 1, 56, '无休无止:没有止境,没完没了。#14', '["莎莉文小姐把“我”原来玩旧了的大号娃娃和新娃娃一起放到“我”的膝上,", "七、文言知识积累", "(“人迹罕至”形容很少有人到的地方,与小公园的安静氛围相符,“人满", "六、句子赏析"]', '六、句子赏析', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q061', 'exam-chinese-7a-s007', 1, 57, '子曰:“学而不思则罔,思而不学则殆。”(指出学与思的辩证关
系:在学习的过程中,学和思不能偏废。孔子指出了学而不思的局限,
也道出了思而不学的弊端,主张学与思相结合)#5', '["白石老师平时作画,是细致观察后,胸中有万象,“一挥”而就的。这体", "六、句子赏析", "莎莉文循循善诱", "七、文言知识积累"]', '七、文言知识积累', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s007-q063', 'exam-chinese-7a-s007', 1, 58, '选字填空。
谴 遣 殉 徇 忱 耽
派( ) ( )职 热( )
( )责 ( )私枉法 ( )误', '["诗歌的前两句描写了回乐烽前的沙地在月光下泛着白光,如同覆盖白雪,", "第1句。搭配不当,“开导”应改为“引导”。", "遣", "画线句再次强调当年两位国文老师讲课的情态在“我”的脑海中留下的深"]', '遣', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·13 纪念白求恩 (25 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s008-q001', 'exam-chinese-7a-s008', 1, 1, '本文是_________(人名)为悼念白求恩的逝世而写的一篇纪念性文章。
作者对白求恩同志逝世表示沉痛悼念,高度赞扬了白求恩的国际主义精
神和共产主义精神,号召全党向白求恩同志学习。全文以说理为主,兼
有叙述和抒情,是纪念文章的典范之作。本文的主人公白求恩是国际主
义战士、_________(国籍)共产党党员、医生。', '["信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好", "不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会", "在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "毛泽东"]', '毛泽东', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p168_0.png"]', NULL, 'reading', NULL),
('exam-chinese-7a-s008-q003', 'exam-chinese-7a-s008', 1, 3, '填入文段(二)横线处的成语,你认为最恰当的一项是( )
(A.“废寝忘⻝”意思是顾不得睡觉和吃饭,形容非常专心努力。它通常
用来赞扬那些为了工作、学习或追求某个目标而全身心投入,不顾个人
休息和饮⻝的人,用来形容白求恩很合适,与语境也相符。B.“漠不关心”
形容对人或事态度冷淡,一点儿也不关心,不能用于形容白求恩。C.“拈
轻怕重”指接受工作时挑拣轻松的,害怕繁重的,不能用于形容白求恩。
D.“冷冷清清”用来形容环境寂静、冷清,没有生气或活力,不能用于形
容白求恩)', '["废寝忘⻝", "漠不关心", "拈轻怕重", "冷冷清清"]', '废寝忘⻝', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q005', 'exam-chinese-7a-s008', 1, 4, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["表达献身革命、死不足惧的壮志。作者在“断头”威胁面前,依然保有浩", "示例:“熬”字在我看来,不仅仅是一个简单的烹饪术语,更是一种生活", "第1句。缺少成分,应改为:白求恩以毫不利己、专⻔利人的无私奉献", "信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好"]', '第1句。缺少成分,应改为:白求恩以毫不利己、专⻔利人的无私奉献', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q008', 'exam-chinese-7a-s008', 1, 7, '作者交代了自己和白求恩同志的交往,运用了什么表达方式?表达了
怎样的情感?
_________', '["示例:“熬”字在我看来,不仅仅是一个简单的烹饪术语,更是一种生活", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作", "不能。这一句是在写实的基础上进行的想象,表达作者乐观的革命主义", "信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好"]', '作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q009', 'exam-chinese-7a-s008', 1, 8, '第2段画线句“一个人能力......有益于人⺠的人”运用了什么修辞手法?
请简要赏析。
_________', '["在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "运用了排比的修辞手法,收束全文,气势磅礴,铿锵有力,既热情赞扬", "第1句。关联词不当,“既然”应改为“虽然”。", "陈毅诗词选集"]', '运用了排比的修辞手法,收束全文,气势磅礴,铿锵有力,既热情赞扬', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q011', 'exam-chinese-7a-s008', 1, 10, '根据文章,“熬”字在人文领域有哪些引申意义?
_________
【解析】(“重点阐释了如何才能在‘熬’中提升修养”有误,第4段的重', '["在人文领域,“熬”字有“艰苦修行、持久忍耐、终成正果”的引申意义。", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作", "运用了排比的修辞手法,收束全文,气势磅礴,铿锵有力,既热情赞扬", "第1句。缺少成分,应改为:白求恩以毫不利己、专⻔利人的无私奉献"]', '在人文领域,“熬”字有“艰苦修行、持久忍耐、终成正果”的引申意义。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q012', 'exam-chinese-7a-s008', 1, 11, '文章中提到,“熬”在不同情境下有不同的境界。请结合文中内容,分
析“熬”字在竞技场上和日常生活中的不同体现,并探讨其影响。
_________', '["在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "写了大⻢哈⻥产子的艰难过程,与母亲无私地奉献呼应,突出了母爱的", "信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作"]', '在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q013', 'exam-chinese-7a-s008', 1, 12, '结合个人经历或社会现象,谈谈你对“熬”字的理解以及它在实际生活
中的应用。
_________', '["陈毅诗词选集", "示例:“熬”字在我看来,不仅仅是一个简单的烹饪术语,更是一种生活", "在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会"]', '示例:“熬”字在我看来,不仅仅是一个简单的烹饪术语,更是一种生活', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q015', 'exam-chinese-7a-s008', 1, 13, '用“○”圈出下列词语中的错别字,并在括号里改正。
祖藉( ) 劳录( )
红署( ) 毫绅( )
尉勉( ) 鼓厉( )', '["籍", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作", "第4句。语序不当,调换“疼痛”与“一些”的位置。", "不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会"]', '籍', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q024', 'exam-chinese-7a-s008', 1, 21, '填入文段(二)横线处的成语,你认为最恰当的一项是( )', '["小心翼翼", "天⻢行空", "变本加厉", "专心致志"]', '变本加厉', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q025', 'exam-chinese-7a-s008', 1, 22, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["在人文领域,“熬”字有“艰苦修行、持久忍耐、终成正果”的引申意义。", "第1句。缺少成分,应改为:白求恩以毫不利己、专⻔利人的无私奉献", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作", "第4句。语序不当,调换“疼痛”与“一些”的位置。"]', '第4句。语序不当,调换“疼痛”与“一些”的位置。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q026', 'exam-chinese-7a-s008', 1, 23, '结合选文内容,说说“我”从母亲身上得到了哪些教益。
_________
经饱尝艰苦,这使我在三十多年的军事生活和革命生活中再没感到过困
难,没被困难吓倒。母亲又给我一个强健的身体,一个勤劳的习惯,使
后走上革命的道路。在这条路上,我一天比一天更加认识:只有这种知
法补救的。母亲是一个平凡的人,她只是中国千百万劳动人⺠中的一员,
但是,正是这千百万人创造了和创造着中国的历史。我用什么方法来报
答母亲的深恩呢?我将继续尽忠于我们的⺠族和人⺠,尽忠于我们的⺠
族和人⺠的希望——中国共产党,使和母亲同样生活着的人能够过快乐', '["1给“我”一个强健的身体,一个勤劳的习惯。2教给“我”与困难做斗争", "表达献身革命、死不足惧的壮志。作者在“断头”威胁面前,依然保有浩", "不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作"]', '1给“我”一个强健的身体,一个勤劳的习惯。2教给“我”与困难做斗争', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s008-q028', 'exam-chinese-7a-s008', 1, 25, '第3段中,“这是我能做到的,一定能做到的”这两句话能不能并作一
句“这是我一定能做到的”,为什么?
_________', '["不能。这两句话用“能”“一定能”表达自己无比坚定的信心,收束有力。", "信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好", "在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "运用了排比的修辞手法,收束全文,气势磅礴,铿锵有力,既热情赞扬"]', '不能。这两句话用“能”“一定能”表达自己无比坚定的信心,收束有力。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q030', 'exam-chinese-7a-s008', 1, 27, '联系上下文,简析文章第9~10段中插叙内容的作用。
_________', '["写了大⻢哈⻥产子的艰难过程,与母亲无私地奉献呼应,突出了母爱的", "不能。这两句话用“能”“一定能”表达自己无比坚定的信心,收束有力。", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作", "示例:“熬”字在我看来,不仅仅是一个简单的烹饪术语,更是一种生活"]', '写了大⻢哈⻥产子的艰难过程,与母亲无私地奉献呼应,突出了母爱的', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q035', 'exam-chinese-7a-s008', 1, 31, '本文选自《_________
四川乐至人,中国人⺠解放军创建人和领导人之一,无产阶级革命家、', '["陈毅诗词选集", "运用了排比的修辞手法,收束全文,气势磅礴,铿锵有力,既热情赞扬", "第1句。关联词不当,“既然”应改为“虽然”。", "作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作"]', '陈毅诗词选集', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q036', 'exam-chinese-7a-s008', 1, 32, '小序对这组诗起什么作用?', '["第1句。关联词不当,“既然”应改为“虽然”。", "第4句。语序不当,调换“疼痛”与“一些”的位置。", "在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "小序是全诗的重要组成部分,告诉我们这三首诗写作的时间、地点、缘"]', '小序是全诗的重要组成部分,告诉我们这三首诗写作的时间、地点、缘', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q040', 'exam-chinese-7a-s008', 1, 35, '填入文段画横线处的成语,你认为最恰当的一项是( )', '["任劳任怨", "不闻不问", "拈轻怕重", "废寝忘⻝"]', '拈轻怕重', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q041', 'exam-chinese-7a-s008', 1, 36, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好", "示例:“熬”字在我看来,不仅仅是一个简单的烹饪术语,更是一种生活", "第1句。关联词不当,“既然”应改为“虽然”。"]', '第1句。关联词不当,“既然”应改为“虽然”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q042', 'exam-chinese-7a-s008', 1, 37, '下列诗句中,与画线诗句意境相同的一项是( )', '["生当作人杰,死亦为⻤雄。", "王师北定中原日,家祭无忘告乃翁。", "生命诚可贵,爱情价更高,若为自由故,二者皆可抛。", "烽火连三月,家书抵万金。"]', '生当作人杰,死亦为⻤雄。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q044', 'exam-chinese-7a-s008', 1, 39, '“此头须向国⻔悬”表达了作者怎样的情感?
_________', '["不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会", "表达献身革命、死不足惧的壮志。作者在“断头”威胁面前,依然保有浩", "小序是全诗的重要组成部分,告诉我们这三首诗写作的时间、地点、缘", "写了大⻢哈⻥产子的艰难过程,与母亲无私地奉献呼应,突出了母爱的"]', '表达献身革命、死不足惧的壮志。作者在“断头”威胁面前,依然保有浩', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q045', 'exam-chinese-7a-s008', 1, 40, '“捷报⻜来当纸钱”中的“⻜”能否换成“飘”或“传”?为什么?
_________', '["不能。这一句是在写实的基础上进行的想象,表达作者乐观的革命主义", "在人文领域,“熬”字有“艰苦修行、持久忍耐、终成正果”的引申意义。", "写了大⻢哈⻥产子的艰难过程,与母亲无私地奉献呼应,突出了母爱的", "示例:“熬”字在我看来,不仅仅是一个简单的烹饪术语,更是一种生活"]', '不能。这一句是在写实的基础上进行的想象,表达作者乐观的革命主义', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q047', 'exam-chinese-7a-s008', 1, 42, '将“血雨腥⻛应有涯”中的“应”换成“该”可以吗?为什么?
_________', '["表达献身革命、死不足惧的壮志。作者在“断头”威胁面前,依然保有浩", "不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会", "在人文领域,“熬”字有“艰苦修行、持久忍耐、终成正果”的引申意义。", "第1句。缺少成分,应改为:白求恩以毫不利己、专⻔利人的无私奉献"]', '不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q048', 'exam-chinese-7a-s008', 1, 43, '“取义成仁今日事,人间遍种自由花”表达了怎样的信念?运用了什么
表现手法?有什么作用?
_________', '["不能换。此句中“应”这个副词表明诗人坚信反动镇压必定会有尽头,会", "在竞技场上,“熬”体现为双方势均力敌时的持久战,关键在于心理强大", "信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好", "不能。这两句话用“能”“一定能”表达自己无比坚定的信心,收束有力。"]', '信念:今天为正义的事业牺牲生命,反动派必将失败,自由幸福的美好', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q051', 'exam-chinese-7a-s008', 1, 45, '解释下面加点的词语。
非学无以广才
_________词用作_________词,意思是_________', '["不能。这两句话用“能”“一定能”表达自己无比坚定的信心,收束有力。", "形容", "运用了排比的修辞手法,收束全文,气势磅礴,铿锵有力,既热情赞扬", "第1句。关联词不当,“既然”应改为“虽然”。"]', '形容', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s008-q052', 'exam-chinese-7a-s008', 1, 46, '本文的作者是_________,字_________,_________', '["作者运用记叙的表达方式,交代了自己和白求恩同志的交往,表达了作", "在人文领域,“熬”字有“艰苦修行、持久忍耐、终成正果”的引申意义。", "不能。这一句是在写实的基础上进行的想象,表达作者乐观的革命主义", "诸葛亮"]', '诸葛亮', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·16 诫子书 (24 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s009-q001', 'exam-chinese-7a-s009', 1, 1, '诸葛亮认为如何才能修身养德呢?', '["诸葛亮认为,要想修身养德,方法是“静”和“俭”。“静”指屏除杂念和干", "七、文言知识积累", "示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃", "成才的条件:立志、学习、惜时。作者写这封信的用意是劝勉儿子淡泊"]', '诸葛亮认为,要想修身养德,方法是“静”和“俭”。“静”指屏除杂念和干', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q002', 'exam-chinese-7a-s009', 1, 2, '诸葛亮告诫儿子,要成才需具备几个条件?这几个条件之间有什么关系?
成才要具备三个条件:第一个条件是立志,“非淡泊无以明志,非宁静
无以致远”“非学无以广才,非志无以成学”;第二个条件是学习,“夫学
须静也,才须学也”;第三个条件是惜时,“年与时驰,意与日去,遂成
枯落,多不接世,悲守穷庐,将复何及”。三者的关系:诸葛亮主张以
俭养德,以静求学,以学广才,这三者是互相联系、缺一不可的。立志
是成才的前提和基础,志向的培养又必须砥砺品德。在立志和学习的过
程中要惜时。', '["(正方示例)大家好!我支持正方观点。碎片化阅读利大于弊。碎片化", "七、文言知识积累", "正确", "示例一:少壮不努力,老大徒伤悲。"]', '正确', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q003', 'exam-chinese-7a-s009', 1, 3, '《诫子书》选自《诸葛亮集·文集》。“诫”是指_________
般认为是指诸葛亮的儿子诸葛瞻,“书”是指_________', '["示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃", "告诫、劝勉", "成才的条件:立志、学习、惜时。作者写这封信的用意是劝勉儿子淡泊", "六、句子赏析"]', '告诫、劝勉', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q006', 'exam-chinese-7a-s009', 1, 6, '下列句子中加点词的解释有误的一项是( )', '["险躁则不能治性", "年与时驰", "淫慢则不能励精", "非宁静无以致远"]', '淫慢则不能励精', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q007', 'exam-chinese-7a-s009', 1, 7, '下列各句中加点的“之”与“夫君子之行”中“之”的用法相同的一项是
( )', '["下⻋引之", "左将军王凝之妻也", "学而时习之", "日月之行"]', '日月之行', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q008', 'exam-chinese-7a-s009', 1, 8, '下列句子朗读停顿划分不正确的一项是( )', '["静以/修身,俭以/养德", "非淡泊/无以明志,非宁静/无以致远", "非学/无以广才,非志/无以成学", "淫慢/则不能/励精,险躁/则不能/治性"]', '静以/修身,俭以/养德', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q010-sub1', 'exam-chinese-7a-s009', 2, 10, '(1)本文的中心观点是“_________,（略）', NULL, '俭以养德', '', 2, '', 0, NULL, NULL, 'recitation', '(1)本文的中心观点是“'),
('exam-chinese-7a-s009-q010-sub2', 'exam-chinese-7a-s009', 2, 11, '(1)本文的中心观点是“（略）,_________', NULL, '非宁静无以致远', '', 2, '', 0, NULL, NULL, 'recitation', '(1)本文的中心观点是“_________,'),
('exam-chinese-7a-s009-q010-sub3', 'exam-chinese-7a-s009', 2, 12, '淡然之心去对待,正如诸葛亮在《诫子书》中说的“_________', NULL, '非学无以广才', '', 2, '', 0, NULL, NULL, 'recitation', '淡然之心去对待,正如诸葛亮在《诫子书》中说的“'),
('exam-chinese-7a-s009-q010-sub4', 'exam-chinese-7a-s009', 2, 13, '(3)《诫子书》中强调学习、成才、立志三者关系的句子是“_________', NULL, '非志无以成学', '', 2, '', 0, NULL, NULL, 'recitation', '(3)《诫子书》中强调学习、成才、立志三者关系的句子是“'),
('exam-chinese-7a-s009-q010-sub5', 'exam-chinese-7a-s009', 2, 14, '___,_________,（略）', NULL, '淫慢则不能励精', '', 2, '', 0, NULL, NULL, 'recitation', '___,'),
('exam-chinese-7a-s009-q010-sub6', 'exam-chinese-7a-s009', 2, 15, '___,（略）,_________', NULL, '险躁则不能治性', '', 2, '', 0, NULL, NULL, 'recitation', '___,_________,'),
('exam-chinese-7a-s009-q010-sub7', 'exam-chinese-7a-s009', 2, 16, '的句子是“_________,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '的句子是“'),
('exam-chinese-7a-s009-q010-sub8', 'exam-chinese-7a-s009', 2, 17, '的句子是“（略）,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '的句子是“_________,'),
('exam-chinese-7a-s009-q011', 'exam-chinese-7a-s009', 1, 18, '下列加点的字词有误的一项是( )
夫君子之行,静以修身,俭以养德。非淡泊无以明志,非宁静无以
致远。夫学须静也,才须学也,非学无以广才,非志无以成学。淫慢则
不能励精,险躁则不能治性。年与时驰,意与日去,遂成枯落,多不接
世,悲守穷庐,将复何及!', '["夫君子之行", "静以修身", "非淡泊无以明志", "非学无以广才"]', '非学无以广才', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q013', 'exam-chinese-7a-s009', 1, 20, '选用文中的词语填空。
文中指出,修身养德的方法就是“_________”和“_________
还是“成学”,作者强调获得成就取决于“_________”,而“_________', '["静", "告诫、劝勉", "示例一:少壮不努力,老大徒伤悲。", "成才的条件:立志、学习、惜时。作者写这封信的用意是劝勉儿子淡泊"]', '静', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q014', 'exam-chinese-7a-s009', 1, 21, '从本文看,作者认为成才的条件是什么?作者写这封信的用意是什么?
_________', '["示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃", "诸葛亮认为,要想修身养德,方法是“静”和“俭”。“静”指屏除杂念和干", "成才的条件:立志、学习、惜时。作者写这封信的用意是劝勉儿子淡泊", "七、文言知识积累"]', '成才的条件:立志、学习、惜时。作者写这封信的用意是劝勉儿子淡泊', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q015', 'exam-chinese-7a-s009', 1, 22, '你还积累了哪些珍惜时间的诗句或名言警句?请写出两例。(每例写
出两句即可)
_________', '["示例一:少壮不努力,老大徒伤悲。", "六、句子赏析", "成才的条件:立志、学习、惜时。作者写这封信的用意是劝勉儿子淡泊", "示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃"]', '示例一:少壮不努力,老大徒伤悲。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q016', 'exam-chinese-7a-s009', 1, 23, '下列句子中加点字词的意思和用法完全相同的一项是( )
【乙】夫君子之行,静以修身,俭以养德。非淡泊无以明志,非宁
静无以致远。夫学须静也,才须学也,非学无以广才,非志无以成学。
淫慢则不能励精,险躁则不能治性。年与时驰,意与日去,遂成枯落,
多不接世,悲守穷庐,将复何及!
(选自诸葛亮《诫子书》)
【注】1相:辅佐。2宽裕:宽大,宽容。3恭:肃敬,谦逊有礼。
4荣:光荣,荣耀。5俭:俭省,行为约束而有节制,不放纵。6尊盛:
位高势盛。7哲:明智,聪明。8由:奉行,遵从。9慎:谨慎,慎重。
(选自韩婴《周公诫子》)', '["子无以鲁国骄士 非学无以广才", "犹恐失天下之士 下⻋引之", "守之以恭者 悲守穷庐", "非淡泊无以明志 匹夫不可夺志也"]', '非淡泊无以明志 匹夫不可夺志也', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q017', 'exam-chinese-7a-s009', 1, 24, '下列对【甲】【乙】两文的分析,不正确的一项是( )', '["D", "告诫、劝勉", "成才的条件:立志、学习、惜时。作者写这封信的用意是劝勉儿子淡泊", "(正方示例)大家好!我支持正方观点。碎片化阅读利大于弊。碎片化"]', 'D', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q020', 'exam-chinese-7a-s009', 1, 27, '熟悉内容:反复熟悉演讲稿,做到脱稿演讲时自然流畅,可对着
镜子或家人练习,根据反馈进行调整。', '["示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃", "告诫、劝勉", "诸葛亮认为,要想修身养德,方法是“静”和“俭”。“静”指屏除杂念和干", "示例一:少壮不努力,老大徒伤悲。"]', '示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q025', 'exam-chinese-7a-s009', 1, 32, '随着各种社交平台的迅速发展,人们可以通过手机等移动终端随时随
地地获取海量的碎片化信息。进入碎片化阅读时代,一切信息似乎唾手
可得,阅读显得如此轻松、便捷。针对这一现状,某班级准备就碎片化
阅读的利弊展开辩论,请你选择一方,在辩论会上陈述观点。
正方:碎片化阅读利大于弊
反方:碎片化阅读弊大于利
_________', '["示例一:少壮不努力,老大徒伤悲。", "(正方示例)大家好!我支持正方观点。碎片化阅读利大于弊。碎片化", "七、文言知识积累", "六、句子赏析"]', '(正方示例)大家好!我支持正方观点。碎片化阅读利大于弊。碎片化', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s009-q026', 'exam-chinese-7a-s009', 1, 33, '取义成仁:为了成全仁义,不惜牺牲生命。课文中指为了人⺠
的解放事业而勇于牺牲。#13', '["七、文言知识积累", "告诫、劝勉", "六、句子赏析", "示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃"]', '六、句子赏析', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s009-q028', 'exam-chinese-7a-s009', 1, 35, '非志无以成学。(阐述有明确的志向是成就学业的前提,在“志”
与“学”的关系中,“志”很重要,有了明确的志向,再加上刻苦学习,最
终才能学有所成)#6', '["诸葛亮认为,要想修身养德,方法是“静”和“俭”。“静”指屏除杂念和干", "示例一:少壮不努力,老大徒伤悲。", "示例:钱学森爷爷,感谢您,用一生诠释了什么是爱国和奉献。您放弃", "七、文言知识积累"]', '七、文言知识积累', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·17 猫 (12 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s010-q001', 'exam-chinese-7a-s010', 1, 1, '本文作者_________(1898—1958),笔名西谛,福建⻓乐人,作家、
翻译家、文学史家。《猫》是作者从事文学创作的早期作品,适逢五四
运动引发要求自由平等、个性解放的思潮,他这一时期的作品表现出新
1“我”的忏悔出于良心的自责。在“我”看来,“我”和猫在这件事中的区
别在于“我”能说话,它却不能;“我”是强势的,它处于弱势;“我”是施
暴者,它是受虐者。一个弱小的生命就这样在“我”的强权下含冤死去。
“我”的忏悔,体现了“我”的内疚和自责。2“我”的忏悔体现了“我”勇于
自我反思的自省意识以及知识分子悲天悯人的宽厚情怀。中国知识分子
的自省意识和悲天悯人的宽厚情怀,使得“我”由一只猫的死引出深切的', '["这句话运用了比喻的修辞手法,把“我”对第三只猫的暴怒虐待比作“针”,生动地表现了“我”对冤枉了第三只猫", "猫的神情是安详的,这与“我”的暴怒形成鲜明的对比,更能体现猫的无", "示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "郑振铎"]', '郑振铎', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s010-q004', 'exam-chinese-7a-s010', 1, 4, '填入文段(二)横线处的成语,你认为最恰当的一项是( )', '["栩栩如生", "截然不同", "巧夺天工", "一鸣惊人"]', '栩栩如生', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s010-q005', 'exam-chinese-7a-s010', 1, 5, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["个体是孤独而自由的,花花和我们相识即是美好,即使它选择离开那也", "猫的神情是安详的,这与“我”的暴怒形成鲜明的对比,更能体现猫的无", "示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "第3句。缺少主语,“通过”前面应补充“此文”或《“ 猫》”。"]', '第3句。缺少主语,“通过”前面应补充“此文”或《“ 猫》”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s010-q006', 'exam-chinese-7a-s010', 1, 6, '诗句“执鼠无功元不劾,一箪⻥饭以时来”写的是( )', '["猫", "老虎", "狗", "鸬鹚"]', '猫', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s010-q007', 'exam-chinese-7a-s010', 1, 7, '下列对文章的理解不正确的一项是( )
1我匆匆跑下去看,果然一只⻦是死了,羽毛松散着,好像曾与它
的敌人挣扎了许久。
2我很愤怒,叫道:“一定是猫,一定是猫!”于是立刻便去找它。
............
3三妹在楼上叫道:“猫在这里了。”
4它躺在露台板上晒太阳,态度很安详,嘴里好像还在吃着什么。
我想,它一定是在吃着这可怜的⻦的腿了,一时怒气冲天,拿起楼⻔旁
倚着的一根木棒,追过去打了一下。它很悲楚地叫了一声“咪呜”,便逃
到屋瓦上了。
5我心里还愤愤的,以为惩戒得还没有快意。
6隔了几天,李妈在楼下叫道:“猫,猫!又来吃⻦了!”同时我看
⻅一只黑猫⻜快地逃过露台,嘴里衔着一只⻩⻦。我开始觉得我是错了!
7我心里十分地难过,真的,我的良心受伤了,我没有判断明白,
便妄下断语,冤枉了一只不能说话辩诉的动物。想到它的无抵抗的逃避,
益使我感到我的暴怒、我的虐待,都是针,刺我良心的针!
8我很想补救我的过失,但它是不能说话的,我将怎样地对它表白
我的误解呢?
9两个月后,我们的猫忽然死在邻家的屋脊上,我对于它的亡失,
比以前的两只猫的亡失,更难过得多。
10我永无改正我的过失的机会了!
11自此,我家永不养猫。#12', '["“我”因为误会而打了一只猫,后来发现自己错了,对此感到难过和自责。", "“我”在发现第一只⻦被吃时,立刻断定是猫所为,表现出对猫的不信", "“我”最终意识到自己的过失是无法补救的,因此决定永不养猫。", "选文中,三妹的话误导了“我”,导致“我”以为是猫吃了⻦,一时怒气"]', '选文中,三妹的话误导了“我”,导致“我”以为是猫吃了⻦,一时怒气', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s010-q008', 'exam-chinese-7a-s010', 1, 8, '第7段画线句运用了什么修辞手法?起到了怎样的表达效果?
_________', '["个体是孤独而自由的,花花和我们相识即是美好,即使它选择离开那也", "示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "第3句。缺少主语,“通过”前面应补充“此文”或《“ 猫》”。", "这句话运用了比喻的修辞手法,把“我”对第三只猫的暴怒虐待比作“针”,生动地表现了“我”对冤枉了第三只猫"]', '这句话运用了比喻的修辞手法,把“我”对第三只猫的暴怒虐待比作“针”,生动地表现了“我”对冤枉了第三只猫', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s010-q009', 'exam-chinese-7a-s010', 1, 9, '以“野猫”为陈述对象,概括相关情节。
没有一只野猫不是孤独的(节选)
⻢思源
1我对身边的家禽、家畜从来不怎么注意,习惯了它们的自由存在,
任它们在身边窜来窜去,撒泼打滚,不撞到眼睛上我是看不到的。天天
存在的事物我们未必上眼、上心。
2那天它确实慌里慌张撞到了我的小腿上,迎面⻣被狠狠击打了一
下,冷汗从后脊梁冒起。我下意识抬起脚想踢它,它被扬起到半空,支
撑不住,从我的脚面滑出,摔落到地上,翻了一个滚,“喵呜”一声⻜也
似的逃,我才发现那是一只刚到我家附近不久的野猫。
3它是一只雌猫,看起来三四个月大小。白色的腹,⻩白相间的脊
背,猫瘦毛也⻓,“喵呜”叫一声,背弓起来,整个身子看起来像条放大
的细瘦毛虫。
4那时正是冬天,它萧索着身子,
身上粘了不少苍耳,像一个携了剑戟的
落魄侠女,在院子大⻔外伸头探脑,似
乎想寻找吃的。
_________
券。婆沿袭对猫的传统称呼,唤它“花花”。她从火锅里舀出鲫⻥,专挑
碗里,舀点汤汁。随后把碗小心地放在客厅⻔外的走廊上,唤声“花花”,
轻轻掩⻔,怕惊了它。婆端碗出来时,它还是受到小惊吓,像离弦的箭
镞一样窜向院子的大⻔,站在大⻔外沿小心翼翼往里看。许是感受到了
婆的善意,或者鲫⻥的鲜香诱惑了它,它慢慢靠近,轻轻地嗅,确定了
可以吃之后,伸出舌头去舔汤。一下,两下,小巧甜美的嘴巴终于忍不
时我才能看到一只在旷野里疯跑、在自然天地里独行的猫,面对⻝物时
展现出来的贪婪和爱恋。但它表现出的更多的是对这个世界的敌意。我
蹲下身,用温柔的语调低唤它:“花花,花花,咪咪。”它还是警惕,抬
起眼睛偷看我,匆忙逃离我的“势力范围”。它更多时候表现出高冷的姿
态,我悄悄瞄它,它发现了就会⻜快窜走;有时它跟我对视,眼睛瞪得
溜圆,⻩⻩的眼珠里面似乎有一团火——它在发怒,想用怒让我害怕,
用怒来降服我。大概看我面无表情,又掉头迅速跑掉,跑到院⻔外去。
8一到晚上,花花就不⻅了踪影,婆发愁它的歇息处,自言自语说:
“这能跑哪里去,会不会被祸害了呀。”每天晚上婆担心地念叨一遍,第
二天早饭时还准能看到花花。没有人知道它到底夜宿在哪里,都说猫狗
识恩情,这野猫可不是,真是一个没良心的!婆担心多了,也会埋怨。
限制;灵魂自由,可以不被情感牵绊,或思念或爱恨,均跟它无关。寄
(选自《意林》,有删改)#1.1.10

“我”在露台板发现猫时,猫的神情是怎样的?作者在这里写猫的神情
有何作用?
_________', '["这句话运用了比喻的修辞手法,把“我”对第三只猫的暴怒虐待比作“针”,生动地表现了“我”对冤枉了第三只猫", "示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "第3句。缺少主语,“通过”前面应补充“此文”或《“ 猫》”。", "猫的神情是安详的,这与“我”的暴怒形成鲜明的对比,更能体现猫的无"]', '猫的神情是安详的,这与“我”的暴怒形成鲜明的对比,更能体现猫的无', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s010-q010', 'exam-chinese-7a-s010', 1, 10, '联系全文,说说结尾句“自此,我家永不养猫”在结构和内容上各有什
么作用。
_________', '["这句话运用了比喻的修辞手法,把“我”对第三只猫的暴怒虐待比作“针”,生动地表现了“我”对冤枉了第三只猫", "个体是孤独而自由的,花花和我们相识即是美好,即使它选择离开那也", "示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "结构上,照应文章开头;内容上,总结全文,“我”造成了第三只猫的死"]', '结构上,照应文章开头;内容上,总结全文,“我”造成了第三只猫的死', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s010-q011', 'exam-chinese-7a-s010', 1, 11, '以“野猫”为陈述对象,概括相关情节。
没有一只野猫不是孤独的(节选)
⻢思源
1我对身边的家禽、家畜从来不怎么注意,习惯了它们的自由存在,
任它们在身边窜来窜去,撒泼打滚,不撞到眼睛上我是看不到的。天天
存在的事物我们未必上眼、上心。
2那天它确实慌里慌张撞到了我的小腿上,迎面⻣被狠狠击打了一
下,冷汗从后脊梁冒起。我下意识抬起脚想踢它,它被扬起到半空,支
撑不住,从我的脚面滑出,摔落到地上,翻了一个滚,“喵呜”一声⻜也
似的逃,我才发现那是一只刚到我家附近不久的野猫。
3它是一只雌猫,看起来三四个月大小。白色的腹,⻩白相间的脊
背,猫瘦毛也⻓,“喵呜”叫一声,背弓起来,整个身子看起来像条放大
的细瘦毛虫。
4那时正是冬天,它萧索着身子,
身上粘了不少苍耳,像一个携了剑戟的
落魄侠女,在院子大⻔外伸头探脑,似
乎想寻找吃的。
_________
券。婆沿袭对猫的传统称呼,唤它“花花”。她从火锅里舀出鲫⻥,专挑
碗里,舀点汤汁。随后把碗小心地放在客厅⻔外的走廊上,唤声“花花”,
轻轻掩⻔,怕惊了它。婆端碗出来时,它还是受到小惊吓,像离弦的箭
镞一样窜向院子的大⻔,站在大⻔外沿小心翼翼往里看。许是感受到了
婆的善意,或者鲫⻥的鲜香诱惑了它,它慢慢靠近,轻轻地嗅,确定了
可以吃之后,伸出舌头去舔汤。一下,两下,小巧甜美的嘴巴终于忍不
时我才能看到一只在旷野里疯跑、在自然天地里独行的猫,面对⻝物时
展现出来的贪婪和爱恋。但它表现出的更多的是对这个世界的敌意。我
蹲下身,用温柔的语调低唤它:“花花,花花,咪咪。”它还是警惕,抬
起眼睛偷看我,匆忙逃离我的“势力范围”。它更多时候表现出高冷的姿
态,我悄悄瞄它,它发现了就会⻜快窜走;有时它跟我对视,眼睛瞪得
溜圆,⻩⻩的眼珠里面似乎有一团火——它在发怒,想用怒让我害怕,
用怒来降服我。大概看我面无表情,又掉头迅速跑掉,跑到院⻔外去。
8一到晚上,花花就不⻅了踪影,婆发愁它的歇息处,自言自语说:
“这能跑哪里去,会不会被祸害了呀。”每天晚上婆担心地念叨一遍,第
二天早饭时还准能看到花花。没有人知道它到底夜宿在哪里,都说猫狗
识恩情,这野猫可不是,真是一个没良心的!婆担心多了,也会埋怨。
限制;灵魂自由,可以不被情感牵绊,或思念或爱恨,均跟它无关。寄
(选自《意林》,有删改)#1.1.10', '["个体是孤独而自由的,花花和我们相识即是美好,即使它选择离开那也", "野猫感受到善意后才敢吃。", "第3句。缺少主语,“通过”前面应补充“此文”或《“ 猫》”。", "结构上,照应文章开头;内容上,总结全文,“我”造成了第三只猫的死"]', '野猫感受到善意后才敢吃。', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s010-q012', 'exam-chinese-7a-s010', 1, 12, '选一个⻆度,为第4段中画横线的句子作批注。(提示:可以分析词
语、修辞手法的运用等)', '["个体是孤独而自由的,花花和我们相识即是美好,即使它选择离开那也", "猫的神情是安详的,这与“我”的暴怒形成鲜明的对比,更能体现猫的无", "示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "这句话运用了比喻的修辞手法,把“我”对第三只猫的暴怒虐待比作“针”,生动地表现了“我”对冤枉了第三只猫"]', '示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s010-q013', 'exam-chinese-7a-s010', 1, 13, '本文和郑振铎的《猫》都给我们呈现了人与猫之间发生的一些故事。
本文中,作者由花花不愿意跟我们过多接触产生了什么感悟?简要谈谈。
_________', '["猫的神情是安详的,这与“我”的暴怒形成鲜明的对比,更能体现猫的无", "个体是孤独而自由的,花花和我们相识即是美好,即使它选择离开那也", "示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "第3句。缺少主语,“通过”前面应补充“此文”或《“ 猫》”。"]', '个体是孤独而自由的,花花和我们相识即是美好,即使它选择离开那也', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s010-q015', 'exam-chinese-7a-s010', 1, 14, '用“○”圈出下列词语中的错别字,并在括号里改正。
自毫( ) 纯碎( )
檀动( ) 信懒( )
胆却( ) 婉蜒( )', '["示例一:运用比喻的修辞手法,将野猫比作落魄侠女,写出猫可怜、", "豪", "这句话运用了比喻的修辞手法,把“我”对第三只猫的暴怒虐待比作“针”,生动地表现了“我”对冤枉了第三只猫", "结构上,照应文章开头;内容上,总结全文,“我”造成了第三只猫的死"]', '豪', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·18 我的白鸽 (12 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s011-q001', 'exam-chinese-7a-s011', 1, 1, '陈忠实(1942—2016),作家,《_________
他作品主要有短篇小说集《乡村》《到老白杨树背后去》,中篇小说集
《初夏》《四妹子》《陈忠实小说自选集》《陈忠实文集》,散文集《告
别白鸽》,以及文论集《创作感受谈》。1997年,陈忠实获茅盾文学奖。', '["老舅讲述驯养鸽子的事,勾起“我”对白鸽的兴趣,引出下文“我”与白鸽", "“⻜落”“跳弹”“挤着”“抢着”这几个动词,生动形象地描绘了“我”喂⻝时", "目睹白鸽在家乡的山水田园上空⻜翔,“我”感到自身与白鸽融为一体,", "白鹿原"]', '白鹿原', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p230_0.jpeg"]', NULL, 'reading', NULL),
('exam-chinese-7a-s011-q004', 'exam-chinese-7a-s011', 1, 3, '填入文段(二)横线处的成语,你认为最恰当的一项是( )', '["心惊胆战", "为所欲为", "唯唯诺诺", "相得益彰"]', '为所欲为', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s011-q005', 'exam-chinese-7a-s011', 1, 4, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["第4句。语序不当,将“仰面”和“像婴儿那样”互换位置。", "这句话是母亲看到孩子脸色不好时对孩子关心地询问,从侧面表现出", "目睹白鸽在家乡的山水田园上空⻜翔,“我”感到自身与白鸽融为一体,", "第1至2段写有关动物的内容,表明了要关爱动物的观点,开宗明义,"]', '第4句。语序不当,将“仰面”和“像婴儿那样”互换位置。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s011-q006', 'exam-chinese-7a-s011', 1, 5, '如果要给鸽舍选一副对联,你觉得最合适的是( )', '["雪映梅花梅映雪 莺宜柳絮柳宜莺", "竹雨松⻛琴韵 茶烟梧月书声", "扇动双翅入云霄 传送家书寄深情", "⻛云三尺剑 花⻦一床书"]', '扇动双翅入云霄 传送家书寄深情', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s011-q007', 'exam-chinese-7a-s011', 1, 6, '下列对文章的理解不正确的一项是( )
1老舅到家里来,话题总是离不开退休后的生活内容,谈到他还可
以干翻扎⻨地这种最重的农活儿,很自豪的神情;养着一只大奶羊,早
晨起来挤下羊奶煮熟和孙子喝了,孙子去上学,他则牵着羊到坡地里去
放牧,挺诱人的一种惬意的神色;说他还养着一群鸽子,到山坡上放羊
时或每月进城领取退休金时,顺路都要放⻜自己的鸽子。我禁不住问:
“有白色的没有?纯白的?”
............
2终于出现奇迹。那天早晨,一个美丽的乡村的早晨,我刚刚走出
后⻔扬起右手的一瞬间,扑啦啦一声响,一只白鸽落在我的手臂上,迫
不及待地抢夺手心里的玉米粒儿。接着又是扑啦啦一声响,另一只白鸽
⻜落到我的肩头,旋即又跳弹到手臂上,挤着抢着啄⻝我手心里的玉米
粒儿。四只爪子掐进我的皮肉,有一种痒痒的刺疼。然而听着玉米粒儿
从鸽子喉咙滚落下去的撞击的声响,竟然不忍心抖掉鸽子,似乎是一种
早就期盼着的信赖终于到来。
3又是一个堪称美丽的早晨,⻜落到我手臂上啄⻝玉米粒儿的鸽子
仅有一只,我随之发现,另外一只静静地卧在纸箱里产卵了。新生命即
将诞生的欣喜和某种神秘感,立时就在我的心头漫溢开来。遵照老舅的
经验之说,我当即剪除了捆扎鸽子羽毛的绳索。白鸽自由了,那只雌鸽
继续钻进纸箱去孵蛋,而那只雄鸽,扑啦啦扑向天空去了。
4终于听到了破壳出卵的幼鸽的细嫩的叫声。我站在后院里,先是
发现了两只破碎的蛋壳,随之就听到从纸箱里传下来的细嫩的新生命的
啼叫声。那声音细弱而又嫩气,如同初生婴儿无意识的本能的啼叫,又
是那样令人动心动情。我几乎同时发现,两只白鸽轮番⻜进⻜出,每一
只鸽子的每一次归巢,都使纸箱里欢闹起来,可以推想,父亲或母亲为
它们捕捉回来了美味佳肴。
............
5我走出屋院站在街道上,树木笼罩的村巷依然遮挡视线,我就走
向村庄背靠的原坡,树木和房舍都在我眼底了。我的白鸽正从东边⻜翔
过来,沐浴着晚霞的橘红。沿着河水流动的方向,翼下是蜿蜒着的河流,
如烟如带的杨柳,正在吐穗扬花的⻨田。四只白鸽突然折转方向,向北
⻜去,那儿是骊山的南麓,那座不算太高的山以⻛景和温泉名扬历史和
当今,烽火戏诸侯和捉蒋兵谏的故事就发生在我的对面。两代白鸽掠过
气象万千的那一道道山岭,又折回来了,掠过河川,从我的头顶⻜过,
直⻜上白鹿原顶更为开阔的天空。原坡是绿的,梯田和荒沟有⻨子和⻘
草覆盖,这是我的家园一年四季中最迷人最令我陶醉的季节,而今又有
我养的四只白鸽在山原河川上空⻜翔,这一刻,世界对我来说就是白鸽。#1.5', '["作者通过描述老舅的退休生活,展现了一种惬意、自在的乡村生活状态。", "文中提到的“奇迹”,指的是作者终于⻅到了自己期盼已久的白鸽。", "雌鸽在纸箱里产卵后,作者遵照老舅的经验之说,剪除了捆扎鸽子羽", "文章最后一段描述白鸽⻜翔的场景时,提到了“烽火戏诸侯”和“捉蒋"]', '文章最后一段描述白鸽⻜翔的场景时,提到了“烽火戏诸侯”和“捉蒋', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s011-q008', 'exam-chinese-7a-s011', 1, 7, '第1段写老舅讲养鸽子的事有什么作用?
_________', '["目睹白鸽在家乡的山水田园上空⻜翔,“我”感到自身与白鸽融为一体,", "老舅讲述驯养鸽子的事,勾起“我”对白鸽的兴趣,引出下文“我”与白鸽", "第1至2段写有关动物的内容,表明了要关爱动物的观点,开宗明义,", "第4句。语序不当,将“仰面”和“像婴儿那样”互换位置。"]', '老舅讲述驯养鸽子的事,勾起“我”对白鸽的兴趣,引出下文“我”与白鸽', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s011-q009', 'exam-chinese-7a-s011', 1, 8, '简要分析第2段画横线句子的表达效果。
_________', '["“⻜落”“跳弹”“挤着”“抢着”这几个动词,生动形象地描绘了“我”喂⻝时", "老舅讲述驯养鸽子的事,勾起“我”对白鸽的兴趣,引出下文“我”与白鸽", "目睹白鸽在家乡的山水田园上空⻜翔,“我”感到自身与白鸽融为一体,", "第1至2段写有关动物的内容,表明了要关爱动物的观点,开宗明义,"]', '“⻜落”“跳弹”“挤着”“抢着”这几个动词,生动形象地描绘了“我”喂⻝时', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s011-q010', 'exam-chinese-7a-s011', 1, 9, '认真阅读全文,在下面的表格画横线处填入恰当的内容。
阅读下文,回答问题。
蟋 蟀
陆 蠡
1小的时候不知在什么书上看到一张图画,题的是“爱护动物”。图
中甲儿拿一根线系住蜻蜓的尾,看它款款地⻜。乙儿摇摇手劝他,说动
物也有生命,也和人一样知道痛苦,不要残忍地对待它。
2我从来不曾用线系住蝉的头颈,让它鼓着薄翅团团转转地⻜;我
从来不曾用蛛网络缠在竹箍上,来捉夏日停在墙壁上的双双叠在一起的
牛虻;也从来不曾撕断蚱蜢的大腿,去喂给母鸡。
3在动物中,我偏爱蟋蟀,想起这小小的虫,那曾消磨了我多少美
丽的童年光阴啊!那时我在深夜中和两三个淘伴蹑手蹑脚地跑到溪水对
岸的石滩,把耳朵贴在地上,屏住气息;细辨在土碴的旁边或石块底下
发出的瞿瞿的蟋蟀的声音所来自的方向。偷偷跑上前去,用衣袋里的⻨
麸做了记认,次晨在黎明时觅得夜晚的原处,把可爱的虫捉在手里。露
濡湿了赤脚穿着的鞋,衣襟有时被荆棘抓破,回家来告诉母亲说我去望
了田水回来,不等她的盘诘,立刻便溜进房中,把捉来的蟋蟀放在瓦盘
里,感到醉了般的喜悦,有时连拖泥带水的鞋子钻进床去,竟倒头睡去
了......
4我爱蟋蟀,我把它养在瓦盘里,盘里放了在溪中洗净了的清沙,
复在其中移植了有芥子园画意的细小的草,草的旁边放了两三洁白的石
块,这是我的“庭园”了。我满足于自己手创的天地,所谓壶底洞天便是
这般的园地幻想化的罢了,我曾有时这样想。我在沙中用手指掏了一个
小洞,在洞口放了两颗白米,一茎豆芽;白米给它当作干粮,豆芽给它
当润喉的果品。我希望这小小的“庭园”会比石滩上更舒适,不致使它想
要逃开。
5在蒙蒙的雨天,我拿了这瓦盘到露天底下去承受这微丝般的烟雨,
因为我没有看到露水是怎样落下来的,所以设想这便是它所喜爱的露水
了。当我看到乌碧的有美丽的皱纹的鞘翅上蒙着细微的雾粒,微微开翕
着欲鸣不鸣似的,伴着一进一退地颤抖着三对细肢,我也感到微雨的凉
意,想来抖动我的身躯了。有时很久不下细雨,我使用喷衣服的水壶把
水喷在蟋蟀的身上。
6听说蟋蟀至久活不过白露。邻居的哥儿告诉我说。“为什么呢?”
“那是因为太冷。”“只是因为太凉吗?”“它的寿命怕只有这几天日子罢。”
7于是我翻开面子撕烂了的旧⻩的日历本,去找白露的一天,几时
几刻交节。我屈指计算着我的蟋蟀还可以多活几天,不能盼望它不死,
只盼望它是最后死的一个。我希望我能够延⻓这小动物的生命。
8我天天察看这小虫的生活。我时常⻅它头埋在洞里,屁股朝外。
是避寒吗,是畏光吗?我便把这洞掏得更深一些。又在附近挖了一个较
浅的洞。
9“能有一年不死的蟋蟀吗?”我不止一次地问我的母亲。
10我屈指在计算着白露的日期。终于在白露的前五天这可怜的虫便
死了。天气并不很冷,只在早晨须得换上夹衣,白昼是热的。
11我用一只火柴盒子装了这死了的虫的肢体,在园子的一⻆,一株
芙蓉花脚下挖了一个小洞,用瓦片砌成了小小的坟,把匣子放进去,掩
上了一把土,复在一张树叶上放了三粒白米和一根豆芽,暗暗地祭奠了
一番。心里盼望着夜间会有黑衣的哥儿来入梦,说是在地下也平安的
吧。
12“你今天脸色不好,着了凉吗,孩子?”母亲这样说。
(选自《大家小文》,有删改)#1.1.14

作者最后为什么说“这一刻,世界对我来说就是白鸽”?这句话表达了
作者怎样的思想感情?
_________', '["第4句。语序不当,将“仰面”和“像婴儿那样”互换位置。", "目睹白鸽在家乡的山水田园上空⻜翔,“我”感到自身与白鸽融为一体,", "“⻜落”“跳弹”“挤着”“抢着”这几个动词,生动形象地描绘了“我”喂⻝时", "这句话是母亲看到孩子脸色不好时对孩子关心地询问,从侧面表现出"]', '目睹白鸽在家乡的山水田园上空⻜翔,“我”感到自身与白鸽融为一体,', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s011-q011', 'exam-chinese-7a-s011', 1, 10, '认真阅读全文,在下面的表格画横线处填入恰当的内容。
阅读下文,回答问题。
蟋 蟀
陆 蠡
1小的时候不知在什么书上看到一张图画,题的是“爱护动物”。图
中甲儿拿一根线系住蜻蜓的尾,看它款款地⻜。乙儿摇摇手劝他,说动
物也有生命,也和人一样知道痛苦,不要残忍地对待它。
2我从来不曾用线系住蝉的头颈,让它鼓着薄翅团团转转地⻜;我
从来不曾用蛛网络缠在竹箍上,来捉夏日停在墙壁上的双双叠在一起的
牛虻;也从来不曾撕断蚱蜢的大腿,去喂给母鸡。
3在动物中,我偏爱蟋蟀,想起这小小的虫,那曾消磨了我多少美
丽的童年光阴啊!那时我在深夜中和两三个淘伴蹑手蹑脚地跑到溪水对
岸的石滩,把耳朵贴在地上,屏住气息;细辨在土碴的旁边或石块底下
发出的瞿瞿的蟋蟀的声音所来自的方向。偷偷跑上前去,用衣袋里的⻨
麸做了记认,次晨在黎明时觅得夜晚的原处,把可爱的虫捉在手里。露
濡湿了赤脚穿着的鞋,衣襟有时被荆棘抓破,回家来告诉母亲说我去望
了田水回来,不等她的盘诘,立刻便溜进房中,把捉来的蟋蟀放在瓦盘
里,感到醉了般的喜悦,有时连拖泥带水的鞋子钻进床去,竟倒头睡去
了......
4我爱蟋蟀,我把它养在瓦盘里,盘里放了在溪中洗净了的清沙,
复在其中移植了有芥子园画意的细小的草,草的旁边放了两三洁白的石
块,这是我的“庭园”了。我满足于自己手创的天地,所谓壶底洞天便是
这般的园地幻想化的罢了,我曾有时这样想。我在沙中用手指掏了一个
小洞,在洞口放了两颗白米,一茎豆芽;白米给它当作干粮,豆芽给它
当润喉的果品。我希望这小小的“庭园”会比石滩上更舒适,不致使它想
要逃开。
5在蒙蒙的雨天,我拿了这瓦盘到露天底下去承受这微丝般的烟雨,
因为我没有看到露水是怎样落下来的,所以设想这便是它所喜爱的露水
了。当我看到乌碧的有美丽的皱纹的鞘翅上蒙着细微的雾粒,微微开翕
着欲鸣不鸣似的,伴着一进一退地颤抖着三对细肢,我也感到微雨的凉
意,想来抖动我的身躯了。有时很久不下细雨,我使用喷衣服的水壶把
水喷在蟋蟀的身上。
6听说蟋蟀至久活不过白露。邻居的哥儿告诉我说。“为什么呢?”
“那是因为太冷。”“只是因为太凉吗?”“它的寿命怕只有这几天日子罢。”
7于是我翻开面子撕烂了的旧⻩的日历本,去找白露的一天,几时
几刻交节。我屈指计算着我的蟋蟀还可以多活几天,不能盼望它不死,
只盼望它是最后死的一个。我希望我能够延⻓这小动物的生命。
8我天天察看这小虫的生活。我时常⻅它头埋在洞里,屁股朝外。
是避寒吗,是畏光吗?我便把这洞掏得更深一些。又在附近挖了一个较
浅的洞。
9“能有一年不死的蟋蟀吗?”我不止一次地问我的母亲。
10我屈指在计算着白露的日期。终于在白露的前五天这可怜的虫便
死了。天气并不很冷,只在早晨须得换上夹衣,白昼是热的。
11我用一只火柴盒子装了这死了的虫的肢体,在园子的一⻆,一株
芙蓉花脚下挖了一个小洞,用瓦片砌成了小小的坟,把匣子放进去,掩
上了一把土,复在一张树叶上放了三粒白米和一根豆芽,暗暗地祭奠了
一番。心里盼望着夜间会有黑衣的哥儿来入梦,说是在地下也平安的
吧。
12“你今天脸色不好,着了凉吗,孩子?”母亲这样说。
(选自《大家小文》,有删改)#1.1.14', '["目睹白鸽在家乡的山水田园上空⻜翔,“我”感到自身与白鸽融为一体,", "第1至2段写有关动物的内容,表明了要关爱动物的观点,开宗明义,", "正确", "第4句。语序不当,将“仰面”和“像婴儿那样”互换位置。"]', '正确', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s011-q012', 'exam-chinese-7a-s011', 1, 11, '认真阅读全文,在下面的表格画横线处填入恰当的内容。
阅读下文,回答问题。
蟋 蟀
陆 蠡
1小的时候不知在什么书上看到一张图画,题的是“爱护动物”。图
中甲儿拿一根线系住蜻蜓的尾,看它款款地⻜。乙儿摇摇手劝他,说动
物也有生命,也和人一样知道痛苦,不要残忍地对待它。
2我从来不曾用线系住蝉的头颈,让它鼓着薄翅团团转转地⻜;我
从来不曾用蛛网络缠在竹箍上,来捉夏日停在墙壁上的双双叠在一起的
牛虻;也从来不曾撕断蚱蜢的大腿,去喂给母鸡。
3在动物中,我偏爱蟋蟀,想起这小小的虫,那曾消磨了我多少美
丽的童年光阴啊!那时我在深夜中和两三个淘伴蹑手蹑脚地跑到溪水对
岸的石滩,把耳朵贴在地上,屏住气息;细辨在土碴的旁边或石块底下
发出的瞿瞿的蟋蟀的声音所来自的方向。偷偷跑上前去,用衣袋里的⻨
麸做了记认,次晨在黎明时觅得夜晚的原处,把可爱的虫捉在手里。露
濡湿了赤脚穿着的鞋,衣襟有时被荆棘抓破,回家来告诉母亲说我去望
了田水回来,不等她的盘诘,立刻便溜进房中,把捉来的蟋蟀放在瓦盘
里,感到醉了般的喜悦,有时连拖泥带水的鞋子钻进床去,竟倒头睡去
了......
4我爱蟋蟀,我把它养在瓦盘里,盘里放了在溪中洗净了的清沙,
复在其中移植了有芥子园画意的细小的草,草的旁边放了两三洁白的石
块,这是我的“庭园”了。我满足于自己手创的天地,所谓壶底洞天便是
这般的园地幻想化的罢了,我曾有时这样想。我在沙中用手指掏了一个
小洞,在洞口放了两颗白米,一茎豆芽;白米给它当作干粮,豆芽给它
当润喉的果品。我希望这小小的“庭园”会比石滩上更舒适,不致使它想
要逃开。
5在蒙蒙的雨天,我拿了这瓦盘到露天底下去承受这微丝般的烟雨,
因为我没有看到露水是怎样落下来的,所以设想这便是它所喜爱的露水
了。当我看到乌碧的有美丽的皱纹的鞘翅上蒙着细微的雾粒,微微开翕
着欲鸣不鸣似的,伴着一进一退地颤抖着三对细肢,我也感到微雨的凉
意,想来抖动我的身躯了。有时很久不下细雨,我使用喷衣服的水壶把
水喷在蟋蟀的身上。
6听说蟋蟀至久活不过白露。邻居的哥儿告诉我说。“为什么呢?”
“那是因为太冷。”“只是因为太凉吗?”“它的寿命怕只有这几天日子罢。”
7于是我翻开面子撕烂了的旧⻩的日历本,去找白露的一天,几时
几刻交节。我屈指计算着我的蟋蟀还可以多活几天,不能盼望它不死,
只盼望它是最后死的一个。我希望我能够延⻓这小动物的生命。
8我天天察看这小虫的生活。我时常⻅它头埋在洞里,屁股朝外。
是避寒吗,是畏光吗?我便把这洞掏得更深一些。又在附近挖了一个较
浅的洞。
9“能有一年不死的蟋蟀吗?”我不止一次地问我的母亲。
10我屈指在计算着白露的日期。终于在白露的前五天这可怜的虫便
死了。天气并不很冷,只在早晨须得换上夹衣,白昼是热的。
11我用一只火柴盒子装了这死了的虫的肢体,在园子的一⻆,一株
芙蓉花脚下挖了一个小洞,用瓦片砌成了小小的坟,把匣子放进去,掩
上了一把土,复在一张树叶上放了三粒白米和一根豆芽,暗暗地祭奠了
一番。心里盼望着夜间会有黑衣的哥儿来入梦,说是在地下也平安的
吧。
12“你今天脸色不好,着了凉吗,孩子?”母亲这样说。
(选自《大家小文》,有删改)#1.1.14

作者最后为什么说“这一刻,世界对我来说就是白鸽”?这句话表达了
作者怎样的思想感情?
_________

文章的标题是《蟋蟀》,可第1~2段却不直接写蟋蟀,这样安排的
好处是什么?
_________', '["老舅讲述驯养鸽子的事,勾起“我”对白鸽的兴趣,引出下文“我”与白鸽", "第1至2段写有关动物的内容,表明了要关爱动物的观点,开宗明义,", "“⻜落”“跳弹”“挤着”“抢着”这几个动词,生动形象地描绘了“我”喂⻝时", "这句话是母亲看到孩子脸色不好时对孩子关心地询问,从侧面表现出"]', '第1至2段写有关动物的内容,表明了要关爱动物的观点,开宗明义,', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s011-q013', 'exam-chinese-7a-s011', 1, 12, '认真阅读全文,在下面的表格画横线处填入恰当的内容。
阅读下文,回答问题。
蟋 蟀
陆 蠡
1小的时候不知在什么书上看到一张图画,题的是“爱护动物”。图
中甲儿拿一根线系住蜻蜓的尾,看它款款地⻜。乙儿摇摇手劝他,说动
物也有生命,也和人一样知道痛苦,不要残忍地对待它。
2我从来不曾用线系住蝉的头颈,让它鼓着薄翅团团转转地⻜;我
从来不曾用蛛网络缠在竹箍上,来捉夏日停在墙壁上的双双叠在一起的
牛虻;也从来不曾撕断蚱蜢的大腿,去喂给母鸡。
3在动物中,我偏爱蟋蟀,想起这小小的虫,那曾消磨了我多少美
丽的童年光阴啊!那时我在深夜中和两三个淘伴蹑手蹑脚地跑到溪水对
岸的石滩,把耳朵贴在地上,屏住气息;细辨在土碴的旁边或石块底下
发出的瞿瞿的蟋蟀的声音所来自的方向。偷偷跑上前去,用衣袋里的⻨
麸做了记认,次晨在黎明时觅得夜晚的原处,把可爱的虫捉在手里。露
濡湿了赤脚穿着的鞋,衣襟有时被荆棘抓破,回家来告诉母亲说我去望
了田水回来,不等她的盘诘,立刻便溜进房中,把捉来的蟋蟀放在瓦盘
里,感到醉了般的喜悦,有时连拖泥带水的鞋子钻进床去,竟倒头睡去
了......
4我爱蟋蟀,我把它养在瓦盘里,盘里放了在溪中洗净了的清沙,
复在其中移植了有芥子园画意的细小的草,草的旁边放了两三洁白的石
块,这是我的“庭园”了。我满足于自己手创的天地,所谓壶底洞天便是
这般的园地幻想化的罢了,我曾有时这样想。我在沙中用手指掏了一个
小洞,在洞口放了两颗白米,一茎豆芽;白米给它当作干粮,豆芽给它
当润喉的果品。我希望这小小的“庭园”会比石滩上更舒适,不致使它想
要逃开。
5在蒙蒙的雨天,我拿了这瓦盘到露天底下去承受这微丝般的烟雨,
因为我没有看到露水是怎样落下来的,所以设想这便是它所喜爱的露水
了。当我看到乌碧的有美丽的皱纹的鞘翅上蒙着细微的雾粒,微微开翕
着欲鸣不鸣似的,伴着一进一退地颤抖着三对细肢,我也感到微雨的凉
意,想来抖动我的身躯了。有时很久不下细雨,我使用喷衣服的水壶把
水喷在蟋蟀的身上。
6听说蟋蟀至久活不过白露。邻居的哥儿告诉我说。“为什么呢?”
“那是因为太冷。”“只是因为太凉吗?”“它的寿命怕只有这几天日子罢。”
7于是我翻开面子撕烂了的旧⻩的日历本,去找白露的一天,几时
几刻交节。我屈指计算着我的蟋蟀还可以多活几天,不能盼望它不死,
只盼望它是最后死的一个。我希望我能够延⻓这小动物的生命。
8我天天察看这小虫的生活。我时常⻅它头埋在洞里,屁股朝外。
是避寒吗,是畏光吗?我便把这洞掏得更深一些。又在附近挖了一个较
浅的洞。
9“能有一年不死的蟋蟀吗?”我不止一次地问我的母亲。
10我屈指在计算着白露的日期。终于在白露的前五天这可怜的虫便
死了。天气并不很冷,只在早晨须得换上夹衣,白昼是热的。
11我用一只火柴盒子装了这死了的虫的肢体,在园子的一⻆,一株
芙蓉花脚下挖了一个小洞,用瓦片砌成了小小的坟,把匣子放进去,掩
上了一把土,复在一张树叶上放了三粒白米和一根豆芽,暗暗地祭奠了
一番。心里盼望着夜间会有黑衣的哥儿来入梦,说是在地下也平安的
吧。
12“你今天脸色不好,着了凉吗,孩子?”母亲这样说。
(选自《大家小文》,有删改)#1.1.14

作者最后为什么说“这一刻,世界对我来说就是白鸽”?这句话表达了
作者怎样的思想感情?
_________

文章的标题是《蟋蟀》,可第1~2段却不直接写蟋蟀,这样安排的
好处是什么?
_________

“你今天脸色不好,着了凉吗,孩子?”请结合全文,简析文章以这句
话结尾所产生的表达效果。
_________', '["第1至2段写有关动物的内容,表明了要关爱动物的观点,开宗明义,", "第4句。语序不当,将“仰面”和“像婴儿那样”互换位置。", "这句话是母亲看到孩子脸色不好时对孩子关心地询问,从侧面表现出", "老舅讲述驯养鸽子的事,勾起“我”对白鸽的兴趣,引出下文“我”与白鸽"]', '这句话是母亲看到孩子脸色不好时对孩子关心地询问,从侧面表现出', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s011-q015', 'exam-chinese-7a-s011', 1, 13, '圈出下列词语中的错别字,在括号里改正。
枯躁( ) 磐旋( )
堵注( ) 蘅量( )
频烦( ) 优郁( )
辨论( ) 香浦( )
缄漠( ) 守猎( )', '["燥", "第4句。语序不当,将“仰面”和“像婴儿那样”互换位置。", "这句话是母亲看到孩子脸色不好时对孩子关心地询问,从侧面表现出", "老舅讲述驯养鸽子的事,勾起“我”对白鸽的兴趣,引出下文“我”与白鸽"]', '燥', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·19 大雁归来 (11 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s012-q001', 'exam-chinese-7a-s012', 1, 1, '本文作者_________(1887—1948),美国_________', '["利奥波德", "作者用拟人的修辞手法,描绘了一个神奇的动物世界,把大雁的鸣叫说", "写了沙锥⻦、猫头鹰、蹼鸡的声音,这样安排为下文写大雁喧闹的声音", "杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反"]', '利奥波德', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s012-q003', 'exam-chinese-7a-s012', 1, 3, '填入文段画横线处的成语,你认为最恰当的一项是( )', '["高瞻远瞩", "目空一切", "自命不凡", "虚怀若谷"]', '目空一切', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s012-q004', 'exam-chinese-7a-s012', 1, 4, '文段中带序号的句子有一句存在语病,请找出来进行修改。
_________', '["第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?", "这句话运用排比的修辞手法,写出一天四个时间段爹和⻢朝夕相处的情", "杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反", "“摩挲”是用手抚摸的意思,在第4段中表现了爹对⻩骠⻢干活卖力的喜"]', '第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s012-q005', 'exam-chinese-7a-s012', 1, 5, '下列对文章的理解和分析,不正确的一项是( )
阅读下面的文字,完成练习。
1与秋天一样,我们的春雁每天都要去玉米地作一次旅行,但绝不
是偷偷摸摸进行的。从早到晚,它们一群一群地喧闹着往收割后的玉米
地⻜去。每次出发之前,都有一场高声而有趣的辩论,而每次返回之前
的争论则更为响亮。返回的雁群,不再在沼泽上空作试探性的盘旋,而
像凋零的枫叶一样,摇晃着从空中落下来,并向下面欢呼的⻦儿们伸出
双脚。那接着而来的低语,是它们在论述⻝物的价值。它们现在所吃的
玉米遗穗在整个冬天都被厚厚的积雪覆盖着,所以才未被那些在雪中搜
寻玉米的乌鸦、棉尾兔、田鼠以及环颈雉所发现。
2通过对春雁集会的日常程序的观察,人们注意到,所有的孤雁都
有一种共性:它们的⻜行和鸣叫很频繁,而且声调忧郁。于是,人们就
得出结论:这些孤雁是伤心的单身,或是寻找失散的子女的父母。
3我和我的学生注意到每支雁队组成的数字。六年之后,在对孤雁
的解释上,出现了一束不曾预料的希望之光。从数字分析中发现,六只
或以六的倍数组成的雁队,要比偶尔出现一只,多得多。换句话说,雁
群是一些家庭,或者说是一些家庭的聚合体,而那些孤雁正好大致符合
我们先前所提出来的那种想象,它们是丧失了亲人的幸存者。单调枯燥
的数字竟能如此进一步激发爱⻦者的感伤。
4在4月的夜间,当天气暖和得可以待在屋外时,我们喜欢倾听大
雁在沼泽中集会时的鸣叫。在那儿,有很⻓一段时间都是静悄悄的,人
们听到的只是沙锥⻦扇动翅膀的声音,远处的一只猫头鹰的叫声,或者
是某只多情的蹼鸡从鼻子里发出的咯咯声。然后,突然间,刺耳的雁叫
声出现了,并且带着一阵急促的混乱的回声。有翅膀在水上的拍打声,
有蹼的划动而发出来的声音,还有这一场激烈辩论的观战者们发出的呼
叫声。随后,一个深沉的声音算是最后发言,喧闹声也渐渐低沉下去,
只能听到一些模糊的闲谈。#1.4

根据以下资料介绍大雁,要求:逻辑清楚,信息完整。#5', '["“摩挲”是用手抚摸的意思,在第4段中表现了爹对⻩骠⻢干活卖力的喜", "杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反", "____________________________________________________________...", "第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?"]', '____________________________________________________________...', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s012-q006', 'exam-chinese-7a-s012', 1, 6, '下列对文章的理解和分析,不正确的一项是( )
阅读下面的文字,完成练习。
1与秋天一样,我们的春雁每天都要去玉米地作一次旅行,但绝不
是偷偷摸摸进行的。从早到晚,它们一群一群地喧闹着往收割后的玉米
地⻜去。每次出发之前,都有一场高声而有趣的辩论,而每次返回之前
的争论则更为响亮。返回的雁群,不再在沼泽上空作试探性的盘旋,而
像凋零的枫叶一样,摇晃着从空中落下来,并向下面欢呼的⻦儿们伸出
双脚。那接着而来的低语,是它们在论述⻝物的价值。它们现在所吃的
玉米遗穗在整个冬天都被厚厚的积雪覆盖着,所以才未被那些在雪中搜
寻玉米的乌鸦、棉尾兔、田鼠以及环颈雉所发现。
2通过对春雁集会的日常程序的观察,人们注意到,所有的孤雁都
有一种共性:它们的⻜行和鸣叫很频繁,而且声调忧郁。于是,人们就
得出结论:这些孤雁是伤心的单身,或是寻找失散的子女的父母。
3我和我的学生注意到每支雁队组成的数字。六年之后,在对孤雁
的解释上,出现了一束不曾预料的希望之光。从数字分析中发现,六只
或以六的倍数组成的雁队,要比偶尔出现一只,多得多。换句话说,雁
群是一些家庭,或者说是一些家庭的聚合体,而那些孤雁正好大致符合
我们先前所提出来的那种想象,它们是丧失了亲人的幸存者。单调枯燥
的数字竟能如此进一步激发爱⻦者的感伤。
4在4月的夜间,当天气暖和得可以待在屋外时,我们喜欢倾听大
雁在沼泽中集会时的鸣叫。在那儿,有很⻓一段时间都是静悄悄的,人
们听到的只是沙锥⻦扇动翅膀的声音,远处的一只猫头鹰的叫声,或者
是某只多情的蹼鸡从鼻子里发出的咯咯声。然后,突然间,刺耳的雁叫
声出现了,并且带着一阵急促的混乱的回声。有翅膀在水上的拍打声,
有蹼的划动而发出来的声音,还有这一场激烈辩论的观战者们发出的呼
叫声。随后,一个深沉的声音算是最后发言,喧闹声也渐渐低沉下去,
只能听到一些模糊的闲谈。#1.4', '["第1段的画线句将返回的雁群比作凋零的枫叶,说明返回的雁群下落", "由第2段可知,“忧郁”“伤心的单身”是雁群中孤雁的共性特点。", "第3段加点的部分表明,作者的结论有数据支撑,体现了语言的严谨。", "文章采用逻辑顺序来讲述大雁的活动,为读者详细介绍了大雁活动的"]', '由第2段可知,“忧郁”“伤心的单身”是雁群中孤雁的共性特点。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s012-q007', 'exam-chinese-7a-s012', 1, 7, '下列对文章的理解和分析,不正确的一项是( )
阅读下面的文字,完成练习。
1与秋天一样,我们的春雁每天都要去玉米地作一次旅行,但绝不
是偷偷摸摸进行的。从早到晚,它们一群一群地喧闹着往收割后的玉米
地⻜去。每次出发之前,都有一场高声而有趣的辩论,而每次返回之前
的争论则更为响亮。返回的雁群,不再在沼泽上空作试探性的盘旋,而
像凋零的枫叶一样,摇晃着从空中落下来,并向下面欢呼的⻦儿们伸出
双脚。那接着而来的低语,是它们在论述⻝物的价值。它们现在所吃的
玉米遗穗在整个冬天都被厚厚的积雪覆盖着,所以才未被那些在雪中搜
寻玉米的乌鸦、棉尾兔、田鼠以及环颈雉所发现。
2通过对春雁集会的日常程序的观察,人们注意到,所有的孤雁都
有一种共性:它们的⻜行和鸣叫很频繁,而且声调忧郁。于是,人们就
得出结论:这些孤雁是伤心的单身,或是寻找失散的子女的父母。
3我和我的学生注意到每支雁队组成的数字。六年之后,在对孤雁
的解释上,出现了一束不曾预料的希望之光。从数字分析中发现,六只
或以六的倍数组成的雁队,要比偶尔出现一只,多得多。换句话说,雁
群是一些家庭,或者说是一些家庭的聚合体,而那些孤雁正好大致符合
我们先前所提出来的那种想象,它们是丧失了亲人的幸存者。单调枯燥
的数字竟能如此进一步激发爱⻦者的感伤。
4在4月的夜间,当天气暖和得可以待在屋外时,我们喜欢倾听大
雁在沼泽中集会时的鸣叫。在那儿,有很⻓一段时间都是静悄悄的,人
们听到的只是沙锥⻦扇动翅膀的声音,远处的一只猫头鹰的叫声,或者
是某只多情的蹼鸡从鼻子里发出的咯咯声。然后,突然间,刺耳的雁叫
声出现了,并且带着一阵急促的混乱的回声。有翅膀在水上的拍打声,
有蹼的划动而发出来的声音,还有这一场激烈辩论的观战者们发出的呼
叫声。随后,一个深沉的声音算是最后发言,喧闹声也渐渐低沉下去,
只能听到一些模糊的闲谈。#1.4

根据以下资料介绍大雁,要求:逻辑清楚,信息完整。#5

第4段写大雁鸣叫之前先写了哪几种动物的声音?为什么要这样安排?
_________', '["这句话运用排比的修辞手法,写出一天四个时间段爹和⻢朝夕相处的情", "杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反", "写了沙锥⻦、猫头鹰、蹼鸡的声音,这样安排为下文写大雁喧闹的声音", "第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?"]', '写了沙锥⻦、猫头鹰、蹼鸡的声音,这样安排为下文写大雁喧闹的声音', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s012-q008', 'exam-chinese-7a-s012', 1, 8, '第4段中,作者是怎样描绘大雁集会时的鸣叫的?表达了作者怎样的
思想感情?
_________', '["作者用拟人的修辞手法,描绘了一个神奇的动物世界,把大雁的鸣叫说", "杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反", "这句话运用排比的修辞手法,写出一天四个时间段爹和⻢朝夕相处的情", "第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?"]', '作者用拟人的修辞手法,描绘了一个神奇的动物世界,把大雁的鸣叫说', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s012-q009', 'exam-chinese-7a-s012', 1, 9, '第3段中的画线句有什么作用?
_________', '["杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反", "“摩挲”是用手抚摸的意思,在第4段中表现了爹对⻩骠⻢干活卖力的喜", "这句话运用排比的修辞手法,写出一天四个时间段爹和⻢朝夕相处的情", "写了沙锥⻦、猫头鹰、蹼鸡的声音,这样安排为下文写大雁喧闹的声音"]', '这句话运用排比的修辞手法,写出一天四个时间段爹和⻢朝夕相处的情', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s012-q010', 'exam-chinese-7a-s012', 1, 10, '结合语境,揣摩第4段和第11段中加点词语“摩挲”包含的情感。
_________', '["写了沙锥⻦、猫头鹰、蹼鸡的声音,这样安排为下文写大雁喧闹的声音", "“摩挲”是用手抚摸的意思,在第4段中表现了爹对⻩骠⻢干活卖力的喜", "这句话运用排比的修辞手法,写出一天四个时间段爹和⻢朝夕相处的情", "第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?"]', '“摩挲”是用手抚摸的意思,在第4段中表现了爹对⻩骠⻢干活卖力的喜', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s012-q011', 'exam-chinese-7a-s012', 1, 11, '下列对文章的理解和分析,不正确的一项是( )
阅读下面的文字,完成练习。
1与秋天一样,我们的春雁每天都要去玉米地作一次旅行,但绝不
是偷偷摸摸进行的。从早到晚,它们一群一群地喧闹着往收割后的玉米
地⻜去。每次出发之前,都有一场高声而有趣的辩论,而每次返回之前
的争论则更为响亮。返回的雁群,不再在沼泽上空作试探性的盘旋,而
像凋零的枫叶一样,摇晃着从空中落下来,并向下面欢呼的⻦儿们伸出
双脚。那接着而来的低语,是它们在论述⻝物的价值。它们现在所吃的
玉米遗穗在整个冬天都被厚厚的积雪覆盖着,所以才未被那些在雪中搜
寻玉米的乌鸦、棉尾兔、田鼠以及环颈雉所发现。
2通过对春雁集会的日常程序的观察,人们注意到,所有的孤雁都
有一种共性:它们的⻜行和鸣叫很频繁,而且声调忧郁。于是,人们就
得出结论:这些孤雁是伤心的单身,或是寻找失散的子女的父母。
3我和我的学生注意到每支雁队组成的数字。六年之后,在对孤雁
的解释上,出现了一束不曾预料的希望之光。从数字分析中发现,六只
或以六的倍数组成的雁队,要比偶尔出现一只,多得多。换句话说,雁
群是一些家庭,或者说是一些家庭的聚合体,而那些孤雁正好大致符合
我们先前所提出来的那种想象,它们是丧失了亲人的幸存者。单调枯燥
的数字竟能如此进一步激发爱⻦者的感伤。
4在4月的夜间,当天气暖和得可以待在屋外时,我们喜欢倾听大
雁在沼泽中集会时的鸣叫。在那儿,有很⻓一段时间都是静悄悄的,人
们听到的只是沙锥⻦扇动翅膀的声音,远处的一只猫头鹰的叫声,或者
是某只多情的蹼鸡从鼻子里发出的咯咯声。然后,突然间,刺耳的雁叫
声出现了,并且带着一阵急促的混乱的回声。有翅膀在水上的拍打声,
有蹼的划动而发出来的声音,还有这一场激烈辩论的观战者们发出的呼
叫声。随后,一个深沉的声音算是最后发言,喧闹声也渐渐低沉下去,
只能听到一些模糊的闲谈。#1.4

根据以下资料介绍大雁,要求:逻辑清楚,信息完整。#5

第4段写大雁鸣叫之前先写了哪几种动物的声音?为什么要这样安排?
_________

文中的杨二是个什么样的人?作者为什么要写这个人物?
_________', '["杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反", "第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?", "这句话运用排比的修辞手法,写出一天四个时间段爹和⻢朝夕相处的情", "“摩挲”是用手抚摸的意思,在第4段中表现了爹对⻩骠⻢干活卖力的喜"]', '杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s012-q018', 'exam-chinese-7a-s012', 1, 16, '《狼》选自《_________
_________,字_________,号_________,世称_________
东淄博)人,_________代文学家。著有文言小说集《_________
是他_________的名称,“志”是_________的意思,“异”是指_________', '["杨二是一个不爱护⻩骠⻢、⻅利忘义的人。杨二对⻩骠⻢的不爱护,反", "作者用拟人的修辞手法,描绘了一个神奇的动物世界,把大雁的鸣叫说", "第2句,否定不当,应改为:这样寒冷,这样黑暗,大雁怎么能生活?", "聊斋志异"]', '聊斋志异', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·20 狼 (19 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s013-q001', 'exam-chinese-7a-s013', 1, 1, '文中的狼具有怎样的特点?', '["1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而", "示例:“暴起”“劈”“毙”“转视”“断”等动词,一方面写出了屠戶在生死关", "八、概括文章的中心思想的方法", "不同意。1最后一段在前文叙述的基础上发表议论,收束全文,使得文"]', '1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q002', 'exam-chinese-7a-s013', 1, 2, '下列各组句子中加点词的意思和用法相同的一项是( )
【甲】螳螂捕蛇
蒲松龄
张姓者,偶行溪谷,闻崖上有声甚厉。寻途登觇1 ,⻅巨蛇围如碗
摆扑丛树中,以尾击柳,柳枝崩折。反侧倾跌之状,似有物捉制之。然
审视殊无所⻅,大疑。渐临之,则一螳螂据顶上,以刺刀攫2 其者,攧3
不可去。久之,蛇竟死。视额上革肉,已破裂云。
【乙】狼
蒲松龄
一屠晚归,担中肉尽,止有剩⻣。途中两狼,缀行甚远。
屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而前狼又
至。⻣已尽矣,而两狼之并驱如故。
屠大窘,恐前后受其敌。顾野有⻨场,场主积薪其中,苫蔽成丘。
屠乃奔倚其下,弛担持刀。狼不敢前,眈眈相向。
少时,一狼径去,其一犬坐于前。久之,目似瞑,意暇甚。屠暴起,
以刀劈狼首,又数刀毙之。方欲行,转视积薪后,一狼洞其中,意将隧
入以攻其后也。身已半入,止露尻尾。屠自后断其股,亦毙之。乃悟前
狼假寐,盖以诱敌。
狼亦黠矣,而顷刻两毙,禽兽之变诈几何哉?止增笑耳。#2.1.5
(以上文段皆选自《聊斋志异》)
【注】1觇(chān):观察,窥视。2攫(jué):用爪扎取,这里
是刺入的意思。3攧(diān):跌,摔。

屠戶是个怎样的人?文章是怎样刻画这一形象的?', '["六、句子赏析", "屠戶身上展现了复杂的性格特点。首先是怯懦,这主要表现为最初的“投", "八、概括文章的中心思想的方法", "七、词类:数词和量词"]', '屠戶身上展现了复杂的性格特点。首先是怯懦,这主要表现为最初的“投', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s013-q005', 'exam-chinese-7a-s013', 1, 4, '下列句子中加点词的解释不正确的一项是( )', '["缀行甚远", "一狼仍从", "屠大窘", "屠暴起"]', '屠暴起', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q006', 'exam-chinese-7a-s013', 1, 5, '下列句子中加点的“其”均为代词,其中指代“狼”的一项是( )', '["一狼洞其中", "意将隧入以攻其后也", "场主积薪其中", "屠自后断其股"]', '屠自后断其股', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q007', 'exam-chinese-7a-s013', 1, 6, '下列句子中加点词的意思和用法相同的一项是( )', '["屠乃奔倚其下 乃悟前狼假寐", "后狼止而前狼又至 而顷刻两毙", "而两狼之并驱如故 禽兽之变诈几何哉", "屠惧,投以⻣ 意将隧入以攻其后也"]', '后狼止而前狼又至 而顷刻两毙', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q008', 'exam-chinese-7a-s013', 1, 7, '下列句子的朗读停顿划分不正确的一项是( )', '["而/两狼之并驱/如故", "意/将隧入以攻/其后也", "屠/自后/断其股", "禽兽之变诈/几何哉"]', '意/将隧入以攻/其后也', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q011', 'exam-chinese-7a-s013', 1, 10, '下列句子中加点词的意思相同的一项是( )', '["投以⻣ 静以修身", "复投之 将复何及", "意暇甚 意将隧入以攻其后也", "而两狼之并驱如故 温故而知新"]', '复投之 将复何及', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q012', 'exam-chinese-7a-s013', 1, 11, '下列对句子的翻译不正确的一项是( )', '["途中两狼,缀行甚远。 翻译:路上遇到两只狼,远远地跟着屠戶。", "少时,一狼径去,其一犬坐于前。 翻译:一会儿,一只狼径直离开", "久之,目似瞑,意暇甚。 翻译:时间⻓了,那只狼似乎闭上眼睛,", "身已半入,止露尻尾。 翻译:狼的身子已经钻进去一半,只有屁股"]', '途中两狼,缀行甚远。 翻译:路上遇到两只狼,远远地跟着屠戶。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q013', 'exam-chinese-7a-s013', 1, 12, '屠戶给我们留下了机智、果断、勇敢的形象,结合文中加点词,谈谈
你对屠戶的看法。
_________', '["示例:“暴起”“劈”“毙”“转视”“断”等动词,一方面写出了屠戶在生死关", "屠戶身上展现了复杂的性格特点。首先是怯懦,这主要表现为最初的“投", "七、词类:数词和量词", "1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而"]', '示例:“暴起”“劈”“毙”“转视”“断”等动词,一方面写出了屠戶在生死关', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q014', 'exam-chinese-7a-s013', 1, 13, '文章前四段讲述屠戶与狼的斗争过程,叙述简洁,故事完整。有人
认为,最后一段多余,可以删除,你同意这一观点吗?说说理由。
_________', '["七、词类:数词和量词", "六、句子赏析", "不同意。1最后一段在前文叙述的基础上发表议论,收束全文,使得文", "1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而"]', '不同意。1最后一段在前文叙述的基础上发表议论,收束全文,使得文', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q015', 'exam-chinese-7a-s013', 1, 14, '下列各组句子中加点词的意思和用法相同的一项是( )
【甲】螳螂捕蛇
蒲松龄
张姓者,偶行溪谷,闻崖上有声甚厉。寻途登觇1 ,⻅巨蛇围如碗
摆扑丛树中,以尾击柳,柳枝崩折。反侧倾跌之状,似有物捉制之。然
审视殊无所⻅,大疑。渐临之,则一螳螂据顶上,以刺刀攫2 其者,攧3
不可去。久之,蛇竟死。视额上革肉,已破裂云。
【乙】狼
蒲松龄
一屠晚归,担中肉尽,止有剩⻣。途中两狼,缀行甚远。
屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而前狼又
至。⻣已尽矣,而两狼之并驱如故。
屠大窘,恐前后受其敌。顾野有⻨场,场主积薪其中,苫蔽成丘。
屠乃奔倚其下,弛担持刀。狼不敢前,眈眈相向。
少时,一狼径去,其一犬坐于前。久之,目似瞑,意暇甚。屠暴起,
以刀劈狼首,又数刀毙之。方欲行,转视积薪后,一狼洞其中,意将隧
入以攻其后也。身已半入,止露尻尾。屠自后断其股,亦毙之。乃悟前
狼假寐,盖以诱敌。
狼亦黠矣,而顷刻两毙,禽兽之变诈几何哉?止增笑耳。#2.1.5
(以上文段皆选自《聊斋志异》)
【注】1觇(chān):观察,窥视。2攫(jué):用爪扎取,这里
是刺入的意思。3攧(diān):跌,摔。', '["以尾击柳 盖以诱敌", "视额上革肉 转视积薪后", "一狼仍从 择其善者而从之", "而两狼之并驱如故 知之者不如好之者"]', '视额上革肉 转视积薪后', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s013-q016', 'exam-chinese-7a-s013', 1, 15, '下列各组句子中加点词的意思和用法相同的一项是( )
【甲】螳螂捕蛇
蒲松龄
张姓者,偶行溪谷,闻崖上有声甚厉。寻途登觇1 ,⻅巨蛇围如碗
摆扑丛树中,以尾击柳,柳枝崩折。反侧倾跌之状,似有物捉制之。然
审视殊无所⻅,大疑。渐临之,则一螳螂据顶上,以刺刀攫2 其者,攧3
不可去。久之,蛇竟死。视额上革肉,已破裂云。
【乙】狼
蒲松龄
一屠晚归,担中肉尽,止有剩⻣。途中两狼,缀行甚远。
屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而前狼又
至。⻣已尽矣,而两狼之并驱如故。
屠大窘,恐前后受其敌。顾野有⻨场,场主积薪其中,苫蔽成丘。
屠乃奔倚其下,弛担持刀。狼不敢前,眈眈相向。
少时,一狼径去,其一犬坐于前。久之,目似瞑,意暇甚。屠暴起,
以刀劈狼首,又数刀毙之。方欲行,转视积薪后,一狼洞其中,意将隧
入以攻其后也。身已半入,止露尻尾。屠自后断其股,亦毙之。乃悟前
狼假寐,盖以诱敌。
狼亦黠矣,而顷刻两毙,禽兽之变诈几何哉?止增笑耳。#2.1.5
(以上文段皆选自《聊斋志异》)
【注】1觇(chān):观察,窥视。2攫(jué):用爪扎取,这里
是刺入的意思。3攧(diān):跌,摔。

屠戶是个怎样的人?文章是怎样刻画这一形象的?

下列说法不正确的一项是( )', '["七、词类:数词和量词", "屠戶身上展现了复杂的性格特点。首先是怯懦,这主要表现为最初的“投", "D", "可是(他)仔细查看,并没有发现什么东西,他感到非常疑惑。"]', 'D', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s013-q017', 'exam-chinese-7a-s013', 1, 16, '用现代汉语翻译文中的画线句。
然审视殊无所⻅,大疑。
_________', '["七、词类:数词和量词", "共同原因:1勇于斗争,“屠暴起”“屠自后断其股”说明屠戶认清形势后", "可是(他)仔细查看,并没有发现什么东西,他感到非常疑惑。", "1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而"]', '可是(他)仔细查看,并没有发现什么东西,他感到非常疑惑。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q018', 'exam-chinese-7a-s013', 1, 17, '面对强大而凶残的对手,屠夫和螳螂最后能获胜的共同原因是什么?
请结合原文内容具体分析。
_________', '["七、词类:数词和量词", "共同原因:1勇于斗争,“屠暴起”“屠自后断其股”说明屠戶认清形势后", "1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而", "八、概括文章的中心思想的方法"]', '共同原因:1勇于斗争,“屠暴起”“屠自后断其股”说明屠戶认清形势后', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q019', 'exam-chinese-7a-s013', 1, 18, '偷偷摸摸:形容瞒着人做事,不敢让人知道。#15', '["不同意。1最后一段在前文叙述的基础上发表议论,收束全文,使得文", "屠戶身上展现了复杂的性格特点。首先是怯懦,这主要表现为最初的“投", "六、句子赏析", "1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而"]', '六、句子赏析', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q020', 'exam-chinese-7a-s013', 1, 19, '下列各组句子中加点词的意思和用法相同的一项是( )
【甲】螳螂捕蛇
蒲松龄
张姓者,偶行溪谷,闻崖上有声甚厉。寻途登觇1 ,⻅巨蛇围如碗
摆扑丛树中,以尾击柳,柳枝崩折。反侧倾跌之状,似有物捉制之。然
审视殊无所⻅,大疑。渐临之,则一螳螂据顶上,以刺刀攫2 其者,攧3
不可去。久之,蛇竟死。视额上革肉,已破裂云。
【乙】狼
蒲松龄
一屠晚归,担中肉尽,止有剩⻣。途中两狼,缀行甚远。
屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而前狼又
至。⻣已尽矣,而两狼之并驱如故。
屠大窘,恐前后受其敌。顾野有⻨场,场主积薪其中,苫蔽成丘。
屠乃奔倚其下,弛担持刀。狼不敢前,眈眈相向。
少时,一狼径去,其一犬坐于前。久之,目似瞑,意暇甚。屠暴起,
以刀劈狼首,又数刀毙之。方欲行,转视积薪后,一狼洞其中,意将隧
入以攻其后也。身已半入,止露尻尾。屠自后断其股,亦毙之。乃悟前
狼假寐,盖以诱敌。
狼亦黠矣,而顷刻两毙,禽兽之变诈几何哉?止增笑耳。#2.1.5
(以上文段皆选自《聊斋志异》)
【注】1觇(chān):观察,窥视。2攫(jué):用爪扎取,这里
是刺入的意思。3攧(diān):跌,摔。

屠戶是个怎样的人?文章是怎样刻画这一形象的?

下列说法不正确的一项是( )

量词是表示单位的词。
在现代汉语中,数词与量词一般结合起来使用,表示数量。', '["共同原因:1勇于斗争,“屠暴起”“屠自后断其股”说明屠戶认清形势后", "八、概括文章的中心思想的方法", "七、词类:数词和量词", "示例:“暴起”“劈”“毙”“转视”“断”等动词,一方面写出了屠戶在生死关"]', '八、概括文章的中心思想的方法', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s013-q021', 'exam-chinese-7a-s013', 1, 20, '狼亦黠矣,而顷刻两毙,禽兽之变诈几何哉?止增笑耳。(内容上,
运用议论的表达方式,点明主旨:狼无论多么狡诈,也不是人的对手,
终归会被人的勇敢、智慧所战胜,恶势力终将自取灭亡。结构上,总结
全文)#7', '["不同意。1最后一段在前文叙述的基础上发表议论,收束全文,使得文", "示例:“暴起”“劈”“毙”“转视”“断”等动词,一方面写出了屠戶在生死关", "可是(他)仔细查看,并没有发现什么东西,他感到非常疑惑。", "七、词类:数词和量词"]', '七、词类:数词和量词', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q023', 'exam-chinese-7a-s013', 1, 21, '用“○”圈出下列词语中的错别字,并在括号里改正。
树稍( ) 铁绀( )
云宵( ) 综迹( )
猢孙( ) 厥⻥( )', '["七、词类:数词和量词", "共同原因:1勇于斗争,“屠暴起”“屠自后断其股”说明屠戶认清形势后", "梢", "不同意。1最后一段在前文叙述的基础上发表议论,收束全文,使得文"]', '梢', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s013-q025', 'exam-chinese-7a-s013', 1, 23, '《西游记》一般认为是明代吴承恩所著。吴承恩,字_________
至中年才补上“岁贡生”,后流寓南京,⻓期靠卖文补贴家用。吴承恩晚
年出任⻓兴县丞,由于看不惯当时官场的黑暗,不久愤而辞官,贫老以', '["汝忠", "八、概括文章的中心思想的方法", "1贪婪。如“屠惧,投以⻣。一狼得⻣止,一狼仍从。复投之,后狼止而", "不同意。1最后一段在前文叙述的基础上发表议论,收束全文,使得文"]', '汝忠', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·21 小圣施威降大圣 (16 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s014-q001', 'exam-chinese-7a-s014', 1, 1, '下列对文章的理解不正确的一项是( )
阅读下面的文段,完成练习。
正嚷处,真君到了,问:“兄弟们,赶到那厢不⻅了?”众神道:“才
在这里围住,就不⻅了。”二郎圆睁凤目观看,⻅大圣变了麻雀儿,钉在
树上,就收了法象,撇了神锋,卸下弹弓,摇身一变,变做个饿鹰儿,
抖开翅,⻜将去扑打。大圣⻅了,搜的一翅⻜起去,变做一只大鹚老,
冲天而去。二郎⻅了,急抖翎毛,摇身一变,变做一只大海鹤,钻上云
霄来嗛。大圣又将身按下,入涧中,变做一个⻥儿,淬入水内。二郎赶
至涧边,不⻅踪迹。心中暗想道:“这猢狲必然下水去也,定变做 ⻥虾
之类。等我再变变拿他。”果一变变做个⻥鹰儿,飘荡在下溜头波面上,
等待片时。那大圣变⻥儿,顺水正游,忽⻅一只⻜禽,似⻘鹞,毛片不
⻘;似鹭鸶,顶上无缨;似老鹳,腿又不红:“想是二郎变化了等我
哩!......”急转头,打个花就走。二郎看⻅道:“打花的⻥儿,似鲤⻥,
尾巴不红;似鳜⻥,花鳞不⻅;似黑⻥,头上无星;似鲂⻥,鳃上无针。
他怎么⻅了我就回去了?必然是那猴变的。”赶上来,刷的啄一嘴。那大
圣就撺出水中,一变变做一条水蛇,游近岸,钻入草中,二郎因嗛他不
着。他⻅水响中,⻅一条蛇撺出去,认得是大圣,急转身,又变了一只
朱绣顶的灰鹤,伸着一个⻓嘴,与一把尖头铁钳子相似,径来吃这水蛇。
水蛇跳一跳,又变做一只花鸨,木木樗樗的,立在蓼汀之上。二郎即现
原身,走将去,取过弹弓拽满,一弹子把他打个躘踵。
那大圣趁着机会,滚下山崖,伏在那里又变,变一座土地庙儿:大
张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗棂。只
有尾巴不好收拾,竖在后面,变做一根旗竿。真君赶到崖下,不⻅打倒
的鸨⻦,只有一间小庙;急睁凤眼,仔细看之,⻅旗竿立在后面,笑道:
“是这猢狲了!他今又在那里哄我。我也曾⻅庙宇,更不曾⻅一个旗竿竖
在后面的。断是这畜生弄喧!他若哄我进去,他便一口咬住。我怎肯进
去?等我掣拳先捣窗棂,后踢⻔扇!”大圣听得,心惊道:“好狠!好狠!
⻔扇是我牙⻮,窗棂是我眼睛;若打了牙,捣了眼,却怎么是好?”扑的
一个虎跳,又冒在空中不⻅。#1.2

孙悟空每次变化,二郎神都能⻢上找到制服他的办法,作者这样写有
什么好处?', '["大圣具有桀骜不驯、勇于反抗的性格特点。", "第3句,关联词不当,“因为”应改为“虽然”。", "如来佛捉孙大圣——易如反掌。", "大圣孙悟空与小圣二郎神的一番变化争斗是本章的神来之笔。刚开始,"]', '大圣孙悟空与小圣二郎神的一番变化争斗是本章的神来之笔。刚开始,', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q002', 'exam-chinese-7a-s014', 1, 2, '下列对文章的理解不正确的一项是( )
阅读下面的文段,完成练习。
正嚷处,真君到了,问:“兄弟们,赶到那厢不⻅了?”众神道:“才
在这里围住,就不⻅了。”二郎圆睁凤目观看,⻅大圣变了麻雀儿,钉在
树上,就收了法象,撇了神锋,卸下弹弓,摇身一变,变做个饿鹰儿,
抖开翅,⻜将去扑打。大圣⻅了,搜的一翅⻜起去,变做一只大鹚老,
冲天而去。二郎⻅了,急抖翎毛,摇身一变,变做一只大海鹤,钻上云
霄来嗛。大圣又将身按下,入涧中,变做一个⻥儿,淬入水内。二郎赶
至涧边,不⻅踪迹。心中暗想道:“这猢狲必然下水去也,定变做 ⻥虾
之类。等我再变变拿他。”果一变变做个⻥鹰儿,飘荡在下溜头波面上,
等待片时。那大圣变⻥儿,顺水正游,忽⻅一只⻜禽,似⻘鹞,毛片不
⻘;似鹭鸶,顶上无缨;似老鹳,腿又不红:“想是二郎变化了等我
哩!......”急转头,打个花就走。二郎看⻅道:“打花的⻥儿,似鲤⻥,
尾巴不红;似鳜⻥,花鳞不⻅;似黑⻥,头上无星;似鲂⻥,鳃上无针。
他怎么⻅了我就回去了?必然是那猴变的。”赶上来,刷的啄一嘴。那大
圣就撺出水中,一变变做一条水蛇,游近岸,钻入草中,二郎因嗛他不
着。他⻅水响中,⻅一条蛇撺出去,认得是大圣,急转身,又变了一只
朱绣顶的灰鹤,伸着一个⻓嘴,与一把尖头铁钳子相似,径来吃这水蛇。
水蛇跳一跳,又变做一只花鸨,木木樗樗的,立在蓼汀之上。二郎即现
原身,走将去,取过弹弓拽满,一弹子把他打个躘踵。
那大圣趁着机会,滚下山崖,伏在那里又变,变一座土地庙儿:大
张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗棂。只
有尾巴不好收拾,竖在后面,变做一根旗竿。真君赶到崖下,不⻅打倒
的鸨⻦,只有一间小庙;急睁凤眼,仔细看之,⻅旗竿立在后面,笑道:
“是这猢狲了!他今又在那里哄我。我也曾⻅庙宇,更不曾⻅一个旗竿竖
在后面的。断是这畜生弄喧!他若哄我进去,他便一口咬住。我怎肯进
去?等我掣拳先捣窗棂,后踢⻔扇!”大圣听得,心惊道:“好狠!好狠!
⻔扇是我牙⻮,窗棂是我眼睛;若打了牙,捣了眼,却怎么是好?”扑的
一个虎跳,又冒在空中不⻅。#1.2

孙悟空每次变化,二郎神都能⻢上找到制服他的办法,作者这样写有
什么好处?

文中大圣与小圣的斗法过程共经历了几个阶段?各是怎样的情形?请
用简洁的语言概括。', '["文中大圣与小圣的斗法主要经历了三个阶段。开始,孙悟空变成禽⻦、", "示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "大圣具有桀骜不驯、勇于反抗的性格特点。", "第3句,关联词不当,“因为”应改为“虽然”。"]', '文中大圣与小圣的斗法主要经历了三个阶段。开始,孙悟空变成禽⻦、', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q003', 'exam-chinese-7a-s014', 1, 3, '《西游记》是中国古典四大名著之一,主要描写了唐僧、孙悟空、猪
八戒、沙悟净师徒四人去西天取经,历经九九八十一难的故事。《小圣
施威降大圣》节选自《西游记》。题目中的“小圣”指的是_________
圣”指的是_________。题目设置了悬念,激发了读者的阅读兴趣。', '["大圣孙悟空与小圣二郎神的一番变化争斗是本章的神来之笔。刚开始,", "二郎神", "大圣具有桀骜不驯、勇于反抗的性格特点。", "示例:此处对大圣与如来斗法的描述,运用了语言、动作、心理等多种"]', '二郎神', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s014-q005', 'exam-chinese-7a-s014', 1, 5, '在文段(三)横线处填入成语,你认为最恰当的一项是( )', '["狐假虎威", "言听计从", "心口不一", "忠心耿耿"]', '忠心耿耿', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s014-q006', 'exam-chinese-7a-s014', 1, 6, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["文中大圣与小圣的斗法主要经历了三个阶段。开始,孙悟空变成禽⻦、", "这两个句子是对孙悟空变土地庙儿的描写,口做庙⻔,牙⻮做⻔扇,舌", "示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "第3句,关联词不当,“因为”应改为“虽然”。"]', '第3句,关联词不当,“因为”应改为“虽然”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s014-q007', 'exam-chinese-7a-s014', 1, 7, '下列对文章的理解不正确的一项是( )
阅读下面的文段,完成练习。
正嚷处,真君到了,问:“兄弟们,赶到那厢不⻅了?”众神道:“才
在这里围住,就不⻅了。”二郎圆睁凤目观看,⻅大圣变了麻雀儿,钉在
树上,就收了法象,撇了神锋,卸下弹弓,摇身一变,变做个饿鹰儿,
抖开翅,⻜将去扑打。大圣⻅了,搜的一翅⻜起去,变做一只大鹚老,
冲天而去。二郎⻅了,急抖翎毛,摇身一变,变做一只大海鹤,钻上云
霄来嗛。大圣又将身按下,入涧中,变做一个⻥儿,淬入水内。二郎赶
至涧边,不⻅踪迹。心中暗想道:“这猢狲必然下水去也,定变做 ⻥虾
之类。等我再变变拿他。”果一变变做个⻥鹰儿,飘荡在下溜头波面上,
等待片时。那大圣变⻥儿,顺水正游,忽⻅一只⻜禽,似⻘鹞,毛片不
⻘;似鹭鸶,顶上无缨;似老鹳,腿又不红:“想是二郎变化了等我
哩!......”急转头,打个花就走。二郎看⻅道:“打花的⻥儿,似鲤⻥,
尾巴不红;似鳜⻥,花鳞不⻅;似黑⻥,头上无星;似鲂⻥,鳃上无针。
他怎么⻅了我就回去了?必然是那猴变的。”赶上来,刷的啄一嘴。那大
圣就撺出水中,一变变做一条水蛇,游近岸,钻入草中,二郎因嗛他不
着。他⻅水响中,⻅一条蛇撺出去,认得是大圣,急转身,又变了一只
朱绣顶的灰鹤,伸着一个⻓嘴,与一把尖头铁钳子相似,径来吃这水蛇。
水蛇跳一跳,又变做一只花鸨,木木樗樗的,立在蓼汀之上。二郎即现
原身,走将去,取过弹弓拽满,一弹子把他打个躘踵。
那大圣趁着机会,滚下山崖,伏在那里又变,变一座土地庙儿:大
张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗棂。只
有尾巴不好收拾,竖在后面,变做一根旗竿。真君赶到崖下,不⻅打倒
的鸨⻦,只有一间小庙;急睁凤眼,仔细看之,⻅旗竿立在后面,笑道:
“是这猢狲了!他今又在那里哄我。我也曾⻅庙宇,更不曾⻅一个旗竿竖
在后面的。断是这畜生弄喧!他若哄我进去,他便一口咬住。我怎肯进
去?等我掣拳先捣窗棂,后踢⻔扇!”大圣听得,心惊道:“好狠!好狠!
⻔扇是我牙⻮,窗棂是我眼睛;若打了牙,捣了眼,却怎么是好?”扑的
一个虎跳,又冒在空中不⻅。#1.2', '["孙悟空在文章中展现了多种变化,包括变成麻雀儿、大鹚老、⻥儿、", "二郎神追赶孙悟空,展现了高超的变幻能力。", "孙悟空最后变成一座土地庙儿,但尾巴无法完全隐藏,变成了旗竿,", "二郎神在追赶孙悟空的过程中,始终保持着同一种形态,没有进行过"]', '孙悟空在文章中展现了多种变化,包括变成麻雀儿、大鹚老、⻥儿、', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q008', 'exam-chinese-7a-s014', 1, 8, '下列对文章的理解不正确的一项是( )
阅读下面的文段,完成练习。
正嚷处,真君到了,问:“兄弟们,赶到那厢不⻅了?”众神道:“才
在这里围住,就不⻅了。”二郎圆睁凤目观看,⻅大圣变了麻雀儿,钉在
树上,就收了法象,撇了神锋,卸下弹弓,摇身一变,变做个饿鹰儿,
抖开翅,⻜将去扑打。大圣⻅了,搜的一翅⻜起去,变做一只大鹚老,
冲天而去。二郎⻅了,急抖翎毛,摇身一变,变做一只大海鹤,钻上云
霄来嗛。大圣又将身按下,入涧中,变做一个⻥儿,淬入水内。二郎赶
至涧边,不⻅踪迹。心中暗想道:“这猢狲必然下水去也,定变做 ⻥虾
之类。等我再变变拿他。”果一变变做个⻥鹰儿,飘荡在下溜头波面上,
等待片时。那大圣变⻥儿,顺水正游,忽⻅一只⻜禽,似⻘鹞,毛片不
⻘;似鹭鸶,顶上无缨;似老鹳,腿又不红:“想是二郎变化了等我
哩!......”急转头,打个花就走。二郎看⻅道:“打花的⻥儿,似鲤⻥,
尾巴不红;似鳜⻥,花鳞不⻅;似黑⻥,头上无星;似鲂⻥,鳃上无针。
他怎么⻅了我就回去了?必然是那猴变的。”赶上来,刷的啄一嘴。那大
圣就撺出水中,一变变做一条水蛇,游近岸,钻入草中,二郎因嗛他不
着。他⻅水响中,⻅一条蛇撺出去,认得是大圣,急转身,又变了一只
朱绣顶的灰鹤,伸着一个⻓嘴,与一把尖头铁钳子相似,径来吃这水蛇。
水蛇跳一跳,又变做一只花鸨,木木樗樗的,立在蓼汀之上。二郎即现
原身,走将去,取过弹弓拽满,一弹子把他打个躘踵。
那大圣趁着机会,滚下山崖,伏在那里又变,变一座土地庙儿:大
张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗棂。只
有尾巴不好收拾,竖在后面,变做一根旗竿。真君赶到崖下,不⻅打倒
的鸨⻦,只有一间小庙;急睁凤眼,仔细看之,⻅旗竿立在后面,笑道:
“是这猢狲了!他今又在那里哄我。我也曾⻅庙宇,更不曾⻅一个旗竿竖
在后面的。断是这畜生弄喧!他若哄我进去,他便一口咬住。我怎肯进
去?等我掣拳先捣窗棂,后踢⻔扇!”大圣听得,心惊道:“好狠!好狠!
⻔扇是我牙⻮,窗棂是我眼睛;若打了牙,捣了眼,却怎么是好?”扑的
一个虎跳,又冒在空中不⻅。#1.2

孙悟空每次变化,二郎神都能⻢上找到制服他的办法,作者这样写有
什么好处?

文中大圣与小圣的斗法过程共经历了几个阶段?各是怎样的情形?请
用简洁的语言概括。

从作者的语言特点方面赏析下列句子。
大张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗
棂。只有尾巴不好收拾,竖在后面,变做一根旗竿。
_________', '["示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "大圣孙悟空与小圣二郎神的一番变化争斗是本章的神来之笔。刚开始,", "写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的", "这两个句子是对孙悟空变土地庙儿的描写,口做庙⻔,牙⻮做⻔扇,舌"]', '这两个句子是对孙悟空变土地庙儿的描写,口做庙⻔,牙⻮做⻔扇,舌', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q009', 'exam-chinese-7a-s014', 1, 9, '下列对文章的理解不正确的一项是( )
阅读下面的文段,完成练习。
正嚷处,真君到了,问:“兄弟们,赶到那厢不⻅了?”众神道:“才
在这里围住,就不⻅了。”二郎圆睁凤目观看,⻅大圣变了麻雀儿,钉在
树上,就收了法象,撇了神锋,卸下弹弓,摇身一变,变做个饿鹰儿,
抖开翅,⻜将去扑打。大圣⻅了,搜的一翅⻜起去,变做一只大鹚老,
冲天而去。二郎⻅了,急抖翎毛,摇身一变,变做一只大海鹤,钻上云
霄来嗛。大圣又将身按下,入涧中,变做一个⻥儿,淬入水内。二郎赶
至涧边,不⻅踪迹。心中暗想道:“这猢狲必然下水去也,定变做 ⻥虾
之类。等我再变变拿他。”果一变变做个⻥鹰儿,飘荡在下溜头波面上,
等待片时。那大圣变⻥儿,顺水正游,忽⻅一只⻜禽,似⻘鹞,毛片不
⻘;似鹭鸶,顶上无缨;似老鹳,腿又不红:“想是二郎变化了等我
哩!......”急转头,打个花就走。二郎看⻅道:“打花的⻥儿,似鲤⻥,
尾巴不红;似鳜⻥,花鳞不⻅;似黑⻥,头上无星;似鲂⻥,鳃上无针。
他怎么⻅了我就回去了?必然是那猴变的。”赶上来,刷的啄一嘴。那大
圣就撺出水中,一变变做一条水蛇,游近岸,钻入草中,二郎因嗛他不
着。他⻅水响中,⻅一条蛇撺出去,认得是大圣,急转身,又变了一只
朱绣顶的灰鹤,伸着一个⻓嘴,与一把尖头铁钳子相似,径来吃这水蛇。
水蛇跳一跳,又变做一只花鸨,木木樗樗的,立在蓼汀之上。二郎即现
原身,走将去,取过弹弓拽满,一弹子把他打个躘踵。
那大圣趁着机会,滚下山崖,伏在那里又变,变一座土地庙儿:大
张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗棂。只
有尾巴不好收拾,竖在后面,变做一根旗竿。真君赶到崖下,不⻅打倒
的鸨⻦,只有一间小庙;急睁凤眼,仔细看之,⻅旗竿立在后面,笑道:
“是这猢狲了!他今又在那里哄我。我也曾⻅庙宇,更不曾⻅一个旗竿竖
在后面的。断是这畜生弄喧!他若哄我进去,他便一口咬住。我怎肯进
去?等我掣拳先捣窗棂,后踢⻔扇!”大圣听得,心惊道:“好狠!好狠!
⻔扇是我牙⻮,窗棂是我眼睛;若打了牙,捣了眼,却怎么是好?”扑的
一个虎跳,又冒在空中不⻅。#1.2

孙悟空每次变化,二郎神都能⻢上找到制服他的办法,作者这样写有
什么好处?

文中大圣与小圣的斗法过程共经历了几个阶段?各是怎样的情形?请
用简洁的语言概括。

从作者的语言特点方面赏析下列句子。
大张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗
棂。只有尾巴不好收拾,竖在后面,变做一根旗竿。
_________

文段中的哪个情节给你留下了深刻的印象?为什么?
示例:大圣变成大鹚老的情节给我留下了深刻的印象,它写出了大
圣逃跑躲避的速度之快,显示了作者丰富的想象力。
_________', '["如来佛捉孙大圣——易如反掌。", "第3句,关联词不当,“因为”应改为“虽然”。", "示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "大圣具有桀骜不驯、勇于反抗的性格特点。"]', '示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q010', 'exam-chinese-7a-s014', 1, 10, '下列对文章的理解不正确的一项是( )
阅读下面的文段,完成练习。
正嚷处,真君到了,问:“兄弟们,赶到那厢不⻅了?”众神道:“才
在这里围住,就不⻅了。”二郎圆睁凤目观看,⻅大圣变了麻雀儿,钉在
树上,就收了法象,撇了神锋,卸下弹弓,摇身一变,变做个饿鹰儿,
抖开翅,⻜将去扑打。大圣⻅了,搜的一翅⻜起去,变做一只大鹚老,
冲天而去。二郎⻅了,急抖翎毛,摇身一变,变做一只大海鹤,钻上云
霄来嗛。大圣又将身按下,入涧中,变做一个⻥儿,淬入水内。二郎赶
至涧边,不⻅踪迹。心中暗想道:“这猢狲必然下水去也,定变做 ⻥虾
之类。等我再变变拿他。”果一变变做个⻥鹰儿,飘荡在下溜头波面上,
等待片时。那大圣变⻥儿,顺水正游,忽⻅一只⻜禽,似⻘鹞,毛片不
⻘;似鹭鸶,顶上无缨;似老鹳,腿又不红:“想是二郎变化了等我
哩!......”急转头,打个花就走。二郎看⻅道:“打花的⻥儿,似鲤⻥,
尾巴不红;似鳜⻥,花鳞不⻅;似黑⻥,头上无星;似鲂⻥,鳃上无针。
他怎么⻅了我就回去了?必然是那猴变的。”赶上来,刷的啄一嘴。那大
圣就撺出水中,一变变做一条水蛇,游近岸,钻入草中,二郎因嗛他不
着。他⻅水响中,⻅一条蛇撺出去,认得是大圣,急转身,又变了一只
朱绣顶的灰鹤,伸着一个⻓嘴,与一把尖头铁钳子相似,径来吃这水蛇。
水蛇跳一跳,又变做一只花鸨,木木樗樗的,立在蓼汀之上。二郎即现
原身,走将去,取过弹弓拽满,一弹子把他打个躘踵。
那大圣趁着机会,滚下山崖,伏在那里又变,变一座土地庙儿:大
张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗棂。只
有尾巴不好收拾,竖在后面,变做一根旗竿。真君赶到崖下,不⻅打倒
的鸨⻦,只有一间小庙;急睁凤眼,仔细看之,⻅旗竿立在后面,笑道:
“是这猢狲了!他今又在那里哄我。我也曾⻅庙宇,更不曾⻅一个旗竿竖
在后面的。断是这畜生弄喧!他若哄我进去,他便一口咬住。我怎肯进
去?等我掣拳先捣窗棂,后踢⻔扇!”大圣听得,心惊道:“好狠!好狠!
⻔扇是我牙⻮,窗棂是我眼睛;若打了牙,捣了眼,却怎么是好?”扑的
一个虎跳,又冒在空中不⻅。#1.2

孙悟空每次变化,二郎神都能⻢上找到制服他的办法,作者这样写有
什么好处?

文中大圣与小圣的斗法过程共经历了几个阶段?各是怎样的情形?请
用简洁的语言概括。

从作者的语言特点方面赏析下列句子。
大张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗
棂。只有尾巴不好收拾,竖在后面,变做一根旗竿。
_________

文段中的哪个情节给你留下了深刻的印象?为什么?
示例:大圣变成大鹚老的情节给我留下了深刻的印象,它写出了大
圣逃跑躲避的速度之快,显示了作者丰富的想象力。
_________

分析“忽⻅一只⻜禽,似⻘鹞,毛片不⻘;似鹭鸶,顶上无缨;似老鹳,
腿又不红”的作用,找出与之照应的句子。
_________', '["写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的", "这两个句子是对孙悟空变土地庙儿的描写,口做庙⻔,牙⻮做⻔扇,舌", "文中大圣与小圣的斗法主要经历了三个阶段。开始,孙悟空变成禽⻦、", "示例:此处对大圣与如来斗法的描述,运用了语言、动作、心理等多种"]', '写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q011', 'exam-chinese-7a-s014', 1, 11, '请根据选文内容,将选文题目补充完整。
八卦炉中逃大圣 _________
阅读下面的文字,完成练习。
八卦炉中逃大圣 _________
佛祖道:“你除了生⻓变化之法,再有何能,敢占天宫胜境?”大圣
道:“我的手段多哩!我有七十二般变化,万劫不老⻓生。会驾筋斗云,
一纵十万八千里。如何坐不得天位?”佛祖道:“我与你打个赌赛:你若
有本事,一筋斗打出我这右手掌中,算你赢,再不用动刀兵苦争战,就
请玉帝到西方居住,把天宫让你;若不能打出手掌,你还下界为妖,再
那大圣闻言,暗笑道:“这如来十分好呆!我老孙一筋斗去十万八千
里。他那手掌,方圆不满一尺,如何跳不出去?”急发声道:“既如此说,
你可做得主张?”佛祖道:“做得!做得!”伸开右手,却似个荷叶大小。
那大圣收了如意棒,抖擞神威,将身一纵,站在佛祖手心里,却道声:
“我出去也!”你看他一路云光,无影无形去了。佛祖慧眼观看,⻅那猴
王⻛⻋子一般相似不住,只管前进。大圣行时,忽⻅有五根肉红柱子,
撑着一股⻘气。他道:“此间乃尽头路了。这番回去,如来作证,灵霄宫
定是我坐也。”又思量说:“且住!等我留下些记号,方好与如来说话。”
拔下一根毫毛,吹口仙气,叫“变!”变作一管浓墨双毫笔,在那中间柱
子上写一行大字云:“⻬天大圣,到此一游。”写毕,收了毫毛。又不庄
尊,却在第一根柱子根下撒了一泡猴尿。翻转筋斗云,径回本处,站在
如来骂道:“我把你这个尿精猴子!你正好不曾离了我掌哩!”大圣
道:“你是不知。我去到天尽头,⻅五根肉红柱,撑着一股⻘气,我留个
记号在那里,你敢和我同去看么?”如来道:“不消去,你只自低头看看。”
那大圣睁圆火眼金睛,低头看时,原来佛祖右手中指写着“⻬天大圣,到
此一游。”大指丫里,还有些猴尿臊气,大圣吃了一惊道:“有这等事!
有这等事!我将此字写在撑天柱子上,如何却在他手指上?莫非有个未
外,将五指化作金、木、水、火、土五座联山,唤名“五行山”,轻轻地
把他压住。众雷神与阿傩、迦叶,一个个合掌称扬道:“善哉!善哉!”#1.5', '["写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的", "第3句,关联词不当,“因为”应改为“虽然”。", "示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "五行山下"]', '五行山下', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q012', 'exam-chinese-7a-s014', 1, 12, '从选文中可以看出大圣有怎样的性格特征?
_________', '["大圣具有桀骜不驯、勇于反抗的性格特点。", "文中大圣与小圣的斗法主要经历了三个阶段。开始,孙悟空变成禽⻦、", "写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的", "如来佛捉孙大圣——易如反掌。"]', '大圣具有桀骜不驯、勇于反抗的性格特点。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s014-q013', 'exam-chinese-7a-s014', 1, 13, '⻓篇小说《西游记》脍炙人口,人们据此衍生出很多有趣的歇后语,
如“猪八戒照镜子——里外不是人”“孙悟空的眼睛——火眼金睛”等,你
能据选文内容也写个歇后语吗?
_________', '["示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "文中大圣与小圣的斗法主要经历了三个阶段。开始,孙悟空变成禽⻦、", "写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的", "如来佛捉孙大圣——易如反掌。"]', '如来佛捉孙大圣——易如反掌。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s014-q014', 'exam-chinese-7a-s014', 1, 14, '下列对文章的理解不正确的一项是( )
阅读下面的文段,完成练习。
正嚷处,真君到了,问:“兄弟们,赶到那厢不⻅了?”众神道:“才
在这里围住,就不⻅了。”二郎圆睁凤目观看,⻅大圣变了麻雀儿,钉在
树上,就收了法象,撇了神锋,卸下弹弓,摇身一变,变做个饿鹰儿,
抖开翅,⻜将去扑打。大圣⻅了,搜的一翅⻜起去,变做一只大鹚老,
冲天而去。二郎⻅了,急抖翎毛,摇身一变,变做一只大海鹤,钻上云
霄来嗛。大圣又将身按下,入涧中,变做一个⻥儿,淬入水内。二郎赶
至涧边,不⻅踪迹。心中暗想道:“这猢狲必然下水去也,定变做 ⻥虾
之类。等我再变变拿他。”果一变变做个⻥鹰儿,飘荡在下溜头波面上,
等待片时。那大圣变⻥儿,顺水正游,忽⻅一只⻜禽,似⻘鹞,毛片不
⻘;似鹭鸶,顶上无缨;似老鹳,腿又不红:“想是二郎变化了等我
哩!......”急转头,打个花就走。二郎看⻅道:“打花的⻥儿,似鲤⻥,
尾巴不红;似鳜⻥,花鳞不⻅;似黑⻥,头上无星;似鲂⻥,鳃上无针。
他怎么⻅了我就回去了?必然是那猴变的。”赶上来,刷的啄一嘴。那大
圣就撺出水中,一变变做一条水蛇,游近岸,钻入草中,二郎因嗛他不
着。他⻅水响中,⻅一条蛇撺出去,认得是大圣,急转身,又变了一只
朱绣顶的灰鹤,伸着一个⻓嘴,与一把尖头铁钳子相似,径来吃这水蛇。
水蛇跳一跳,又变做一只花鸨,木木樗樗的,立在蓼汀之上。二郎即现
原身,走将去,取过弹弓拽满,一弹子把他打个躘踵。
那大圣趁着机会,滚下山崖,伏在那里又变,变一座土地庙儿:大
张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗棂。只
有尾巴不好收拾,竖在后面,变做一根旗竿。真君赶到崖下,不⻅打倒
的鸨⻦,只有一间小庙;急睁凤眼,仔细看之,⻅旗竿立在后面,笑道:
“是这猢狲了!他今又在那里哄我。我也曾⻅庙宇,更不曾⻅一个旗竿竖
在后面的。断是这畜生弄喧!他若哄我进去,他便一口咬住。我怎肯进
去?等我掣拳先捣窗棂,后踢⻔扇!”大圣听得,心惊道:“好狠!好狠!
⻔扇是我牙⻮,窗棂是我眼睛;若打了牙,捣了眼,却怎么是好?”扑的
一个虎跳,又冒在空中不⻅。#1.2

孙悟空每次变化,二郎神都能⻢上找到制服他的办法,作者这样写有
什么好处?

文中大圣与小圣的斗法过程共经历了几个阶段?各是怎样的情形?请
用简洁的语言概括。

从作者的语言特点方面赏析下列句子。
大张着口,似个庙⻔;牙⻮变做⻔扇,舌头变做菩萨,眼睛变做窗
棂。只有尾巴不好收拾,竖在后面,变做一根旗竿。
_________

文段中的哪个情节给你留下了深刻的印象?为什么?
示例:大圣变成大鹚老的情节给我留下了深刻的印象,它写出了大
圣逃跑躲避的速度之快,显示了作者丰富的想象力。
_________

分析“忽⻅一只⻜禽,似⻘鹞,毛片不⻘;似鹭鸶,顶上无缨;似老鹳,
腿又不红”的作用,找出与之照应的句子。
_________

大圣与如来斗法,写得颇为有趣,试从描写方法的⻆度简要赏析。
_________', '["如来佛捉孙大圣——易如反掌。", "这两个句子是对孙悟空变土地庙儿的描写,口做庙⻔,牙⻮做⻔扇,舌", "示例:此处对大圣与如来斗法的描述,运用了语言、动作、心理等多种", "写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的"]', '示例:此处对大圣与如来斗法的描述,运用了语言、动作、心理等多种', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s014-q016', 'exam-chinese-7a-s014', 1, 15, '圈出下列词语中的错别字并在括号里改正。
呈抱( ) 害人听闻( )
狡滑( ) 随生附和( )', '["示例:此处对大圣与如来斗法的描述,运用了语言、动作、心理等多种", "大圣具有桀骜不驯、勇于反抗的性格特点。", "示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "报"]', '报', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s014-q017', 'exam-chinese-7a-s014', 1, 16, '选字填空。
勋 功
( )用
( )章', '["示例:大圣被追得上天无路,入地无⻔,变作一座土地庙儿的情节给我", "功", "这两个句子是对孙悟空变土地庙儿的描写,口做庙⻔,牙⻮做⻔扇,舌", "大圣具有桀骜不驯、勇于反抗的性格特点。"]', '功', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s014-q019', 'exam-chinese-7a-s014', 1, 18, '《皇帝的新装》的作者是丹⻨作家_________
《_________》《_________》《_________', '["写出二郎神识破孙悟空变化的原因,孙悟空变化时太匆忙,所以所变的", "这两个句子是对孙悟空变土地庙儿的描写,口做庙⻔,牙⻮做⻔扇,舌", "示例:此处对大圣与如来斗法的描述,运用了语言、动作、心理等多种", "安徒生"]', '安徒生', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·22 皇帝的新装 (19 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s015-q004', 'exam-chinese-7a-s015', 1, 3, '填入文段(一)画横线处的成语,你认为最恰当的一项是( )', '["司空⻅惯", "大惊小怪", "漠不关心", "随声附和"]', '随声附和', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q005', 'exam-chinese-7a-s015', 1, 4, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["抟⻩土造人", "第3句,语义重复,“唯一的独子”应改为“独子”。", "抟⻩土作人", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进"]', '第3句,语义重复,“唯一的独子”应改为“独子”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q006', 'exam-chinese-7a-s015', 1, 5, '读完课文,小邕同学有感而发,想写一副对联,但他只想出了上联,
请你将下联补充完整。
上联:骗子愚人,莫非国中无智者
下联:_________', '["孩童直言", "抟⻩土造人", "采用了动作描写、心理描写等手法。塑造的女娲形象:1她是一个神通", "增添了女娲为什么要造人、女娲造人的具体过程、女娲造人的心理活动"]', '孩童直言', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q007', 'exam-chinese-7a-s015', 1, 6, '请用简单短语梳理文段中皇帝游行时的情节。
皇帝1_________新衣 众人2_________
小孩3_________
们刚才缝好的新衣服交给他。他们在他的腰周围弄了一阵子,好像是为
他系上一件什么东西似的——这就是后裙。皇上在镜子面前转了转身子,
2“上帝,这衣服多么合身啊!裁得多么好看啊!”大家都说,“多么美
3“大家都在外面等待,准备好了华盖,以便举在陛下头上去参加游
4“对!我已经穿好了,”皇帝说,“这衣服合我的身吗?”于是他又在
镜子面前把身子转动了一下,因为他要使大家觉得他在认真地观看他的
裙似的。他们开步走,手中托着空气——他们不敢让人瞧出他们实在什
里的人都说:“乖乖!皇上的新装真是漂亮!他上衣下面的后裙是多么美丽!
这件衣服真合他的身材!”谁也不愿意让人知道自己什么也看不⻅,因为
这样就会显出自己不称职,或是太愚蠢。皇帝所有的衣服从来没有获得
7“可是他什么衣服也没有穿啊!”一个小孩子最后叫了出来。#1.7', '["运用了动作描写,写出了皇帝为掩盖自己看不到新装的事实,假装欣", "抟⻩土造人", "展示", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进"]', '展示', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s015-q008', 'exam-chinese-7a-s015', 1, 7, '关于女娲造人的方法,两文有相似之处。请结合两文内容用简洁的文
字填写下表。
【甲】女娲造人(节选)
想着,她就顺手从池边掘起一团⻩泥,掺和了水,在手里揉团着,
揉团着,揉团成了第一个娃娃样的小东西。
她把这个小东西放到地面上。说也奇怪,这个泥捏的小家伙,刚一
接触到地面,⻢上就活了起来,并且一开口就喊:
“妈妈!”
接着一阵兴高采烈的跳跃和欢呼,表示他获得生命的欢乐。
女娲看着她亲手创造的这个聪明美丽的生物,又听⻅“妈妈”的喊声,
不由得满心欢喜,眉开眼笑。
她给她心爱的孩子取了一个名字,叫作“人”。
人的身体虽然小,但据说因为是神创造的,相貌和举动也有些像神,
和⻜的⻦、爬的兽都不相同,看起来似乎便有一种管理宇宙的非凡的气
概。
女娲对于她这优美的作品,感到很满意。于是,她又继续动手做她
的工作,她用⻩泥做了许多能说会走的可爱的小人儿。这些小人儿在她
的周围跳跃欢呼,使她精神上有说不出的高兴和安慰。从此,她再也不
感到孤独、寂寞了。
............
她一心想把这些灵敏的小生物布满大地。但是,大地毕竟太大了,
她工作了许久,还没有达到她的志愿,而她本人已经疲倦不堪了。
最后,她想出了一个绝妙的创造人类的方法。她从崖壁上拉下一条
枯藤,伸入一个泥潭里,搅混了浑⻩的泥浆,向地面上这么一挥洒,泥
点儿溅落的地方,就出现了许多小小的叫着跳着的人儿,和先前用⻩泥
捏成的小人儿一般无二。“妈妈,妈妈”的喊声,震响在周围。
用这种方法来进行工作,果然简单省事。藤条一挥,就有好些活的
人出现,大地上不久就布满了人类的踪迹。
大地上虽然有了人类,女娲的工作却还没有终止。她又考虑着:人
总是要死亡的,死亡了一批再创造一批吗?未免太麻烦了。怎样能使他
们继续生存下去呢?这却是一个难题。
后来她终于想出了一个办法,就是把那些小人儿分为男女,让男人
和女人配合起来,叫他们自己去创造后代,担负起养育婴儿的责任。这
样,人类就世世代代绵延下来,并且一天比一天增多了。#1.1.11

第1段的画线句运用了什么描写方法?这句话表现了皇帝怎样的性格
特点?
_________', '["采用了动作描写、心理描写等手法。塑造的女娲形象:1她是一个神通", "抟⻩土造人", "抟⻩土作人", "运用了动作描写,写出了皇帝为掩盖自己看不到新装的事实,假装欣"]', '运用了动作描写,写出了皇帝为掩盖自己看不到新装的事实,假装欣', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s015-q009', 'exam-chinese-7a-s015', 1, 8, '关于女娲造人的方法,两文有相似之处。请结合两文内容用简洁的文
字填写下表。
【甲】女娲造人(节选)
想着,她就顺手从池边掘起一团⻩泥,掺和了水,在手里揉团着,
揉团着,揉团成了第一个娃娃样的小东西。
她把这个小东西放到地面上。说也奇怪,这个泥捏的小家伙,刚一
接触到地面,⻢上就活了起来,并且一开口就喊:
“妈妈!”
接着一阵兴高采烈的跳跃和欢呼,表示他获得生命的欢乐。
女娲看着她亲手创造的这个聪明美丽的生物,又听⻅“妈妈”的喊声,
不由得满心欢喜,眉开眼笑。
她给她心爱的孩子取了一个名字,叫作“人”。
人的身体虽然小,但据说因为是神创造的,相貌和举动也有些像神,
和⻜的⻦、爬的兽都不相同,看起来似乎便有一种管理宇宙的非凡的气
概。
女娲对于她这优美的作品,感到很满意。于是,她又继续动手做她
的工作,她用⻩泥做了许多能说会走的可爱的小人儿。这些小人儿在她
的周围跳跃欢呼,使她精神上有说不出的高兴和安慰。从此,她再也不
感到孤独、寂寞了。
............
她一心想把这些灵敏的小生物布满大地。但是,大地毕竟太大了,
她工作了许久,还没有达到她的志愿,而她本人已经疲倦不堪了。
最后,她想出了一个绝妙的创造人类的方法。她从崖壁上拉下一条
枯藤,伸入一个泥潭里,搅混了浑⻩的泥浆,向地面上这么一挥洒,泥
点儿溅落的地方,就出现了许多小小的叫着跳着的人儿,和先前用⻩泥
捏成的小人儿一般无二。“妈妈,妈妈”的喊声,震响在周围。
用这种方法来进行工作,果然简单省事。藤条一挥,就有好些活的
人出现,大地上不久就布满了人类的踪迹。
大地上虽然有了人类,女娲的工作却还没有终止。她又考虑着:人
总是要死亡的,死亡了一批再创造一批吗?未免太麻烦了。怎样能使他
们继续生存下去呢?这却是一个难题。
后来她终于想出了一个办法,就是把那些小人儿分为男女,让男人
和女人配合起来,叫他们自己去创造后代,担负起养育婴儿的责任。这
样,人类就世世代代绵延下来,并且一天比一天增多了。#1.1.11

第1段的画线句运用了什么描写方法?这句话表现了皇帝怎样的性格
特点?
_________

联系全文,一个小孩子最先说出了真相,老百姓也跟着说了真话,而
皇帝和他的大臣们仍装模作样地把戏演下去。作者这样写,有何用意?
_________', '["这样写是为了形成对比。小孩天真可爱,敢说真话,老百姓在小孩的带", "采用了动作描写、心理描写等手法。塑造的女娲形象:1她是一个神通", "第3句,语义重复,“唯一的独子”应改为“独子”。", "第4句。搭配不当,“反馈”应改为“反映”。"]', '这样写是为了形成对比。小孩天真可爱,敢说真话,老百姓在小孩的带', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s015-q010', 'exam-chinese-7a-s015', 1, 9, '从小动物们买鞭炮的故事,你明白了什么道理?
_________', '["第3句,语义重复,“唯一的独子”应改为“独子”。", "第4句。搭配不当,“反馈”应改为“反映”。", "正确", "采用了动作描写、心理描写等手法。塑造的女娲形象:1她是一个神通"]', '正确', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q011', 'exam-chinese-7a-s015', 1, 10, '请自选一个⻆度,简要分析这篇童话的特点。
提示:可以从修辞手法、用词等⻆度分析。
_________', '["示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "第4句。搭配不当,“反馈”应改为“反映”。", "这样写是为了形成对比。小孩天真可爱,敢说真话,老百姓在小孩的带", "第3句,语义重复,“唯一的独子”应改为“独子”。"]', '示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q015', 'exam-chinese-7a-s015', 1, 12, '本文的作者是_________', '["袁珂", "第4句。搭配不当,“反馈”应改为“反映”。", "抟⻩土作人", "运用了动作描写,写出了皇帝为掩盖自己看不到新装的事实,假装欣"]', '袁珂', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p289_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q016', 'exam-chinese-7a-s015', 1, 13, '人类幼年时期对自然界的许多现象还缺乏科学的认识,就想象出各种
解释,由此产生了_________', '["第3句,语义重复,“唯一的独子”应改为“独子”。", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "神话", "增添了女娲为什么要造人、女娲造人的具体过程、女娲造人的心理活动"]', '神话', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7a-chinese_p289_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q017', 'exam-chinese-7a-s015', 1, 14, '给加点字注音,根据拼音写汉字。
莽莽榛( )榛 jué( )起
阅读下列文段,完成练习。
(一)
1盘古开天辟地以后,世间还没有人类出现,显得有些荒凉。一天,
_________的女娲行走在这片莽莽榛( )榛的原野上,看着周围的景
象,感到非常孤独。2她觉得在这天地之间,应该添一点儿什么东西进
来,让它生气蓬勃起来才好。于是,她灵机一动,从池边jué( )起一
团⻩泥,掺了水,用手揉团成娃娃样的小东西放到地上。这些小家伙一
接触到地面,⻢上就活了过来。女娲⻅了,眉开眼笑。由此,人类诞生
了,世世代代绵延至今。
(二)
3中国神话故事是中国古代人⺠经过⻓期的社会实践,在劳动生活
的过程中创造出来的一种文学样式。创世神话是人类幼年时期通过幻想
对天地宇宙、人类起源、自然万物、生命探索、部族战争、劳动生活的
稚拙的解说。4中国神话故事展现了中国古代人⺠对天地万物天真、朴
素、真诚、美好的艺术想象,反馈了人们对美好生活的向往和追求。中
国神话故事在⺠间口耳相传,它神奇、瑰丽,具有无穷的艺术魅力。', '["zhēn", "居住在国都中的人", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "抟⻩土作人"]', 'zhēn', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s015-q019', 'exam-chinese-7a-s015', 1, 16, '填入文段中画横线处的成语,你认为最恰当的一项是( )', '["神通广大", "莫名其妙", "小心翼翼", "和蔼可亲"]', '神通广大', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q020', 'exam-chinese-7a-s015', 1, 17, '文段中带序号的句子有一句存在语病,请指出并修改。
_________', '["示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "运用了动作描写,写出了皇帝为掩盖自己看不到新装的事实,假装欣", "抟⻩土作人", "第4句。搭配不当,“反馈”应改为“反映”。"]', '第4句。搭配不当,“反馈”应改为“反映”。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q021', 'exam-chinese-7a-s015', 1, 18, '下面是一副关于女娲的对联,请你将下联补充完整。
上联:炼彩石补天,日月星辰照千古
下联:_________', '["抟⻩土造人", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "第4句。搭配不当,“反馈”应改为“反映”。", "这样写是为了形成对比。小孩天真可爱,敢说真话,老百姓在小孩的带"]', '抟⻩土造人', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q022', 'exam-chinese-7a-s015', 1, 19, '关于女娲造人的方法,两文有相似之处。请结合两文内容用简洁的文
字填写下表。
【甲】女娲造人(节选)
想着,她就顺手从池边掘起一团⻩泥,掺和了水,在手里揉团着,
揉团着,揉团成了第一个娃娃样的小东西。
她把这个小东西放到地面上。说也奇怪,这个泥捏的小家伙,刚一
接触到地面,⻢上就活了起来,并且一开口就喊:
“妈妈!”
接着一阵兴高采烈的跳跃和欢呼,表示他获得生命的欢乐。
女娲看着她亲手创造的这个聪明美丽的生物,又听⻅“妈妈”的喊声,
不由得满心欢喜,眉开眼笑。
她给她心爱的孩子取了一个名字,叫作“人”。
人的身体虽然小,但据说因为是神创造的,相貌和举动也有些像神,
和⻜的⻦、爬的兽都不相同,看起来似乎便有一种管理宇宙的非凡的气
概。
女娲对于她这优美的作品,感到很满意。于是,她又继续动手做她
的工作,她用⻩泥做了许多能说会走的可爱的小人儿。这些小人儿在她
的周围跳跃欢呼,使她精神上有说不出的高兴和安慰。从此,她再也不
感到孤独、寂寞了。
............
她一心想把这些灵敏的小生物布满大地。但是,大地毕竟太大了,
她工作了许久,还没有达到她的志愿,而她本人已经疲倦不堪了。
最后,她想出了一个绝妙的创造人类的方法。她从崖壁上拉下一条
枯藤,伸入一个泥潭里,搅混了浑⻩的泥浆,向地面上这么一挥洒,泥
点儿溅落的地方,就出现了许多小小的叫着跳着的人儿,和先前用⻩泥
捏成的小人儿一般无二。“妈妈,妈妈”的喊声,震响在周围。
用这种方法来进行工作,果然简单省事。藤条一挥,就有好些活的
人出现,大地上不久就布满了人类的踪迹。
大地上虽然有了人类,女娲的工作却还没有终止。她又考虑着:人
总是要死亡的,死亡了一批再创造一批吗?未免太麻烦了。怎样能使他
们继续生存下去呢?这却是一个难题。
后来她终于想出了一个办法,就是把那些小人儿分为男女,让男人
和女人配合起来,叫他们自己去创造后代,担负起养育婴儿的责任。这
样,人类就世世代代绵延下来,并且一天比一天增多了。#1.1.11', '["第3句,语义重复,“唯一的独子”应改为“独子”。", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "居住在国都中的人", "抟⻩土作人"]', '抟⻩土作人', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s015-q023', 'exam-chinese-7a-s015', 1, 20, '关于女娲造人的方法,两文有相似之处。请结合两文内容用简洁的文
字填写下表。
【甲】女娲造人(节选)
想着,她就顺手从池边掘起一团⻩泥,掺和了水,在手里揉团着,
揉团着,揉团成了第一个娃娃样的小东西。
她把这个小东西放到地面上。说也奇怪,这个泥捏的小家伙,刚一
接触到地面,⻢上就活了起来,并且一开口就喊:
“妈妈!”
接着一阵兴高采烈的跳跃和欢呼,表示他获得生命的欢乐。
女娲看着她亲手创造的这个聪明美丽的生物,又听⻅“妈妈”的喊声,
不由得满心欢喜,眉开眼笑。
她给她心爱的孩子取了一个名字,叫作“人”。
人的身体虽然小,但据说因为是神创造的,相貌和举动也有些像神,
和⻜的⻦、爬的兽都不相同,看起来似乎便有一种管理宇宙的非凡的气
概。
女娲对于她这优美的作品,感到很满意。于是,她又继续动手做她
的工作,她用⻩泥做了许多能说会走的可爱的小人儿。这些小人儿在她
的周围跳跃欢呼,使她精神上有说不出的高兴和安慰。从此,她再也不
感到孤独、寂寞了。
............
她一心想把这些灵敏的小生物布满大地。但是,大地毕竟太大了,
她工作了许久,还没有达到她的志愿,而她本人已经疲倦不堪了。
最后,她想出了一个绝妙的创造人类的方法。她从崖壁上拉下一条
枯藤,伸入一个泥潭里,搅混了浑⻩的泥浆,向地面上这么一挥洒,泥
点儿溅落的地方,就出现了许多小小的叫着跳着的人儿,和先前用⻩泥
捏成的小人儿一般无二。“妈妈,妈妈”的喊声,震响在周围。
用这种方法来进行工作,果然简单省事。藤条一挥,就有好些活的
人出现,大地上不久就布满了人类的踪迹。
大地上虽然有了人类,女娲的工作却还没有终止。她又考虑着:人
总是要死亡的,死亡了一批再创造一批吗?未免太麻烦了。怎样能使他
们继续生存下去呢?这却是一个难题。
后来她终于想出了一个办法,就是把那些小人儿分为男女,让男人
和女人配合起来,叫他们自己去创造后代,担负起养育婴儿的责任。这
样,人类就世世代代绵延下来,并且一天比一天增多了。#1.1.11

第1段的画线句运用了什么描写方法?这句话表现了皇帝怎样的性格
特点?
_________

联系全文,一个小孩子最先说出了真相,老百姓也跟着说了真话,而
皇帝和他的大臣们仍装模作样地把戏演下去。作者这样写,有何用意?
_________

《女娲造人》采用了哪些人物描写的手法?塑造了女娲什么样的形象?
(归纳出两点形象即可)
_________', '["采用了动作描写、心理描写等手法。塑造的女娲形象:1她是一个神通", "抟⻩土造人", "这样写是为了形成对比。小孩天真可爱,敢说真话,老百姓在小孩的带", "居住在国都中的人"]', '采用了动作描写、心理描写等手法。塑造的女娲形象:1她是一个神通', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s015-q024', 'exam-chinese-7a-s015', 1, 21, '关于女娲造人的方法,两文有相似之处。请结合两文内容用简洁的文
字填写下表。
【甲】女娲造人(节选)
想着,她就顺手从池边掘起一团⻩泥,掺和了水,在手里揉团着,
揉团着,揉团成了第一个娃娃样的小东西。
她把这个小东西放到地面上。说也奇怪,这个泥捏的小家伙,刚一
接触到地面,⻢上就活了起来,并且一开口就喊:
“妈妈!”
接着一阵兴高采烈的跳跃和欢呼,表示他获得生命的欢乐。
女娲看着她亲手创造的这个聪明美丽的生物,又听⻅“妈妈”的喊声,
不由得满心欢喜,眉开眼笑。
她给她心爱的孩子取了一个名字,叫作“人”。
人的身体虽然小,但据说因为是神创造的,相貌和举动也有些像神,
和⻜的⻦、爬的兽都不相同,看起来似乎便有一种管理宇宙的非凡的气
概。
女娲对于她这优美的作品,感到很满意。于是,她又继续动手做她
的工作,她用⻩泥做了许多能说会走的可爱的小人儿。这些小人儿在她
的周围跳跃欢呼,使她精神上有说不出的高兴和安慰。从此,她再也不
感到孤独、寂寞了。
............
她一心想把这些灵敏的小生物布满大地。但是,大地毕竟太大了,
她工作了许久,还没有达到她的志愿,而她本人已经疲倦不堪了。
最后,她想出了一个绝妙的创造人类的方法。她从崖壁上拉下一条
枯藤,伸入一个泥潭里,搅混了浑⻩的泥浆,向地面上这么一挥洒,泥
点儿溅落的地方,就出现了许多小小的叫着跳着的人儿,和先前用⻩泥
捏成的小人儿一般无二。“妈妈,妈妈”的喊声,震响在周围。
用这种方法来进行工作,果然简单省事。藤条一挥,就有好些活的
人出现,大地上不久就布满了人类的踪迹。
大地上虽然有了人类,女娲的工作却还没有终止。她又考虑着:人
总是要死亡的,死亡了一批再创造一批吗?未免太麻烦了。怎样能使他
们继续生存下去呢?这却是一个难题。
后来她终于想出了一个办法,就是把那些小人儿分为男女,让男人
和女人配合起来,叫他们自己去创造后代,担负起养育婴儿的责任。这
样,人类就世世代代绵延下来,并且一天比一天增多了。#1.1.11

第1段的画线句运用了什么描写方法?这句话表现了皇帝怎样的性格
特点?
_________

联系全文,一个小孩子最先说出了真相,老百姓也跟着说了真话,而
皇帝和他的大臣们仍装模作样地把戏演下去。作者这样写,有何用意?
_________

《女娲造人》采用了哪些人物描写的手法?塑造了女娲什么样的形象?
(归纳出两点形象即可)
_________

课文《女娲造人》是根据古代的有关记载改写的,对照《⻛俗通》的
记载,作者主要增添了哪些内容?为什么要增加这些内容?
_________', '["增添了女娲为什么要造人、女娲造人的具体过程、女娲造人的心理活动", "运用了动作描写,写出了皇帝为掩盖自己看不到新装的事实,假装欣", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "第3句,语义重复,“唯一的独子”应改为“独子”。"]', '增添了女娲为什么要造人、女娲造人的具体过程、女娲造人的心理活动', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s015-q026', 'exam-chinese-7a-s015', 1, 22, '圈出下列词语中的错别字并在括号里改正。
蔽护( ) 爱幕( )
恺歌( )', '["庇", "这样写是为了形成对比。小孩天真可爱,敢说真话,老百姓在小孩的带", "增添了女娲为什么要造人、女娲造人的具体过程、女娲造人的心理活动", "第4句。搭配不当,“反馈”应改为“反映”。"]', '庇', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s015-q029', 'exam-chinese-7a-s015', 1, 25, '写出下列加点词语的古今义。
国人道之
古义:_________', '["抟⻩土作人", "采用了动作描写、心理描写等手法。塑造的女娲形象:1她是一个神通", "示例一:通篇运用拟人、夸张等修辞手法,对小动物们的语言、动作进", "居住在国都中的人"]', '居住在国都中的人', '', 2, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文上册·24 寓言四则 (44 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7a-s016-q001', 'exam-chinese-7a-s016', 1, 1, '解释下列句子中活用的词语。
闻之于宋君( )', '["动词使动用法,使听到", "六、句子赏析", "示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到", "示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是"]', '动词使动用法,使听到', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q002', 'exam-chinese-7a-s016', 1, 2, '《吕氏春秋》,又称《吕览》,先秦杂家代表著作,由战国末秦相
_________(人名)集合⻔客共同编写而成。', '["六、句子赏析", "九、速读的方法", "古希腊", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是"]', '古希腊', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q003', 'exam-chinese-7a-s016', 1, 3, '《列子》,旧题为列御寇著。据后人考证,可能是晋代人的作品。今
本八篇,内容多为⺠间故事、寓言和神话传说。列御寇,相传是_________
时期的_________
理解一:我认可“用‘杞人忧天’讽刺那些为不必要的事而担忧的人”的观
点。我们不应该为没有根据的或不必要的担忧而忧虑,应实事求是地看
理解二:我认可杞人忧天“传达出强烈的忧患意识”的观点。其实《列子》
之后的一些文人已经将“杞人忧天”引申到政治生活方面,借以表达对国
家大事的关心,有“众人皆醉我独醒”之意。如李白《梁父吟》“白日不照
吾精诚,杞国无事忧天倾”。这正是以杞人自喻,抒发为国事操心而受到', '["战国", "动词使动用法,使听到", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万", "示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是"]', '战国', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q007', 'exam-chinese-7a-s016', 1, 6, '下列句子中加点的“之”的意思和用法与例句中的“之”相同的一项是
( )
例句:国人道之', '["又有忧彼之所忧者", "有闻而传之者", "求闻之若此", "因往晓之"]', '有闻而传之者', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q008', 'exam-chinese-7a-s016', 1, 7, '下列关于文学文化常识的表述有误的一项是( )', '["寓言叙述的故事往往含有教训、劝导的意味。", "寓言往往篇幅短小,语言精练,故事中的主人公可以是人,也可以是", "《赫耳墨斯和雕像者》《蚊子和狮子》都选自《伊索寓言》。伊索是", "《列子》,旧题为列御寇著。今本八篇,内容多为⺠间故事、寓言和"]', '《列子》,旧题为列御寇著。今本八篇,内容多为⺠间故事、寓言和', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q009', 'exam-chinese-7a-s016', 1, 8, '下列表述不准确的一项是( )
(一)赫耳墨斯和雕像者
赫耳墨斯想知道他在人间受到多大的尊重,就化作凡人,来到一个
雕像者的店里。他看⻅宙斯的雕像,问道:“值多少钱?”雕像者说:“一
个银元。”赫耳墨斯又笑着问道:“赫拉的雕像值多少钱?”雕像者说:“还
要贵一点儿。”后来,赫耳墨斯看⻅自己的雕像,心想他身为神使,又是
商人的庇护神,人们对他会更尊重些,于是问道:“这个值多少钱?”雕像
者回答说:“假如你买了那两个,这个算添头,白送。”
这故事适用于那些爱慕虚荣而不被人重视的人。
(二)蚊子和狮子
蚊子⻜到狮子面前,对他说:“我不怕你,你并不比我强。若说不
是这样,你到底有什么力量呢?是用爪子抓,牙⻮咬吗?女人同男人打架,
也会这么干。我比你强得多。你要是愿意,我们来较量较量吧!”1蚊子
吹着喇叭冲过去,专咬狮子鼻子周围没有毛的地方。狮子气得用爪子把
自己的脸都抓破了。2蚊子战胜了狮子,又吹起喇叭,唱着凯歌⻜走,
却被蜘蛛网粘住了。蚊子将要被吃掉时,叹息说,自己同最强大的动物
都较量过,不料被这小小的蜘蛛消灭了。
这故事适用于那些打败过大人物,却被小人物打败的人。', '["《赫耳墨斯和雕像者》《蚊子和狮子》两则寓言都采用了语言描写。", "《赫耳墨斯和雕像者》是以神喻人,《蚊子和狮子》是以动物喻人。", "《赫耳墨斯和雕像者》《蚊子和狮子》都是先点明寓意,再叙述故事。", "《赫耳墨斯和雕像者》构思精巧,文章采用三问三答的形式,这三问"]', '《赫耳墨斯和雕像者》《蚊子和狮子》都是先点明寓意,再叙述故事。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q010', 'exam-chinese-7a-s016', 1, 9, '《蚊子和狮子》中,1句的“吹着喇叭”表现了蚊子的_________
“又吹起喇叭”表现了蚊子的_________', '["自信", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是", "九、速读的方法", "开导他的人也消除疑虑了,非常高兴。"]', '自信', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q011', 'exam-chinese-7a-s016', 1, 10, '仿造示例,用一句话概括寓言的寓意。
《赫耳墨斯和雕像者》:不可自命不凡。
《蚊子和狮子》:_________
(三)杞人忧天', '["骄兵必败", "六、句子赏析", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是", "开导他的人也消除疑虑了,非常高兴。"]', '骄兵必败', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q013', 'exam-chinese-7a-s016', 1, 12, '用现代汉语翻译文中画线的句子。
晓之者亦舍然大喜。
_________', '["示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是", "开导他的人也消除疑虑了,非常高兴。", "悟空杀盗贼"]', '开导他的人也消除疑虑了,非常高兴。', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q014', 'exam-chinese-7a-s016', 1, 13, '联系生活实际,你认为杞人的担忧可笑吗?为什么?
_________', '["示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到", "示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是", "九、速读的方法", "悟空杀盗贼"]', '示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q015', 'exam-chinese-7a-s016', 1, 14, '下列句子中加点词的意思相同的一项是( )
【甲】庞葱与太子质【注】于邯郸,谓魏王曰:“今一人言市有虎,
王信之乎?”王曰:“否。”“二人言市有虎,王信之乎?”王曰:“寡人疑
之矣。”“三人言市有虎,王信之乎?”王曰:“寡人信之矣。”庞葱曰:
“夫市之无虎明矣,然而三人言而成虎。今邯郸去大梁也远于市,而议
臣者过于三人矣,愿大王察之矣。”王曰:“寡人自为知。”于是辞行,
而谗言先至,后太子罢质,果不得⻅。
(选自《战国策·魏策二》,有删改)
【乙】宋之丁氏,家无井而出溉汲,常一人居外。及其家穿井,告
人曰:“吾穿井得一人。”有闻而传之者曰:“丁氏穿井得一人。”国人道
之,闻之于宋君。宋君令人问之于丁氏,丁氏对曰:“得一人之使,非
得一人于井中也。”求闻之若此,不若无闻也。
(选自《吕氏春秋》)
【注】质:当人质。#3', '["而谗言先至 人不知而不愠", "今邯郸去大梁也远于市 一狼径去", "有闻而传之者 求闻之若此", "求闻之若此 若屈伸呼吸"]', '而谗言先至 人不知而不愠', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q016', 'exam-chinese-7a-s016', 1, 15, '下列表述不准确的一项是( )
(一)赫耳墨斯和雕像者
赫耳墨斯想知道他在人间受到多大的尊重,就化作凡人,来到一个
雕像者的店里。他看⻅宙斯的雕像,问道:“值多少钱?”雕像者说:“一
个银元。”赫耳墨斯又笑着问道:“赫拉的雕像值多少钱?”雕像者说:“还
要贵一点儿。”后来,赫耳墨斯看⻅自己的雕像,心想他身为神使,又是
商人的庇护神,人们对他会更尊重些,于是问道:“这个值多少钱?”雕像
者回答说:“假如你买了那两个,这个算添头,白送。”
这故事适用于那些爱慕虚荣而不被人重视的人。
(二)蚊子和狮子
蚊子⻜到狮子面前,对他说:“我不怕你,你并不比我强。若说不
是这样,你到底有什么力量呢?是用爪子抓,牙⻮咬吗?女人同男人打架,
也会这么干。我比你强得多。你要是愿意,我们来较量较量吧!”1蚊子
吹着喇叭冲过去,专咬狮子鼻子周围没有毛的地方。狮子气得用爪子把
自己的脸都抓破了。2蚊子战胜了狮子,又吹起喇叭,唱着凯歌⻜走,
却被蜘蛛网粘住了。蚊子将要被吃掉时,叹息说,自己同最强大的动物
都较量过,不料被这小小的蜘蛛消灭了。
这故事适用于那些打败过大人物,却被小人物打败的人。

下列对文意的理解有误的一项是( )', '["对于传言,宋君持怀疑态度,于是派人去问明情况;而魏王狂妄自大,", "示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是", "B", "开导他的人也消除疑虑了,非常高兴。"]', 'B', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q017', 'exam-chinese-7a-s016', 1, 16, '对于传言,宋君和魏王的态度有何不同?现实生活中,我们应该如
何对待传言?
_________', '["对于传言,宋君持怀疑态度,于是派人去问明情况;而魏王狂妄自大,", "开导他的人也消除疑虑了,非常高兴。", "示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是", "六、句子赏析"]', '对于传言,宋君持怀疑态度,于是派人去问明情况;而魏王狂妄自大,', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q018', 'exam-chinese-7a-s016', 1, 17, '沙僧(沙悟净、卷帘大将、金身罗汉)
特点:忠厚诚恳、任劳任怨、忠贞不贰;知错能改,有向善之心;
意志坚定;秉性善良;遇事逆来顺受,不会反抗。
经典情节:误打破琉璃盏、大战流沙河、智擒⻩狮精、险渡通天河。', '["示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万", "专题训练", "六、句子赏析", "九、速读的方法"]', '专题训练', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q019', 'exam-chinese-7a-s016', 1, 18, '阅读文段,完成练习。
那洞⻔里有两个女童,闻得声音开了⻔,⻅是牛魔王嘴脸,即入报
“奶奶,爷爷来家了。”
那罗刹听言,忙整云鬟,急移莲步,出⻔迎接。这大圣下雕鞍,牵
进金睛兽;弄大胆,诓骗女佳人。罗刹女肉眼,认他不出,即携手而入。
这段文字叙述的是孙悟空第_________次调芭蕉扇中的情节。罗刹女不愿
意借出真扇的原因是_________。', '["1自尊心强:发现弼⻢温官职小,毅然弃官。2有反抗精神:敢于挑战", "二", "示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到", "七、课本剧改编"]', '二', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q021', 'exam-chinese-7a-s016', 1, 20, '请根据《西游记》中孙悟空和唐僧之间关系变化的过程填空。
五行山获救,师徒结缘——_________
戴上紧箍圈,师徒关系始稳定——_________
战⻩袍怪救回师父,师徒彼此慢慢信任——_________
次“破裂”——假悟空被识破,_________', '["开导他的人也消除疑虑了,非常高兴。", "悟空杀盗贼", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是", "示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是"]', '悟空杀盗贼', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q022', 'exam-chinese-7a-s016', 1, 21, '阅读下面的片段,填空。
(一)
行者道:“偷果子是我,吃果子是我,推倒树也是我,怎么不先打
我,打他做甚?”
(1)文段节选自古典名著《西游记》,文中的“果子”指的是_________
(果名),镇元大仙后来与_________(人物名)结为兄弟。', '["动词使动用法,使听到", "悟空杀盗贼", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万", "孙悟空"]', '孙悟空', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q023', 'exam-chinese-7a-s016', 1, 22, '阅读《西游记》选段,按要求填空。
A捶了两拳,念个咒语,口里喷出火来,鼻子里浓烟迸出,闸闸眼,
火焰⻬生。那五辆⻋子上,火光涌出。连喷了几口,只⻅那红焰焰大火
烧空,把一座火云洞,被那烟火迷漫,真个是熯(hàn)天炽地。B慌了
道:“哥哥,不停当!这一钻在火里,莫想得活;把我弄做个烧熟的,
加上香料,尽他受用哩!快走!快走!”说声走,他也不顾行者,跑过
涧去了。
“A”是指_________(填人名),“B”是指_________(填人名)。', '["九、速读的方法", "红孩儿", "六、句子赏析", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是"]', '红孩儿', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q024', 'exam-chinese-7a-s016', 1, 23, '下列表述不准确的一项是( )
(一)赫耳墨斯和雕像者
赫耳墨斯想知道他在人间受到多大的尊重,就化作凡人,来到一个
雕像者的店里。他看⻅宙斯的雕像,问道:“值多少钱?”雕像者说:“一
个银元。”赫耳墨斯又笑着问道:“赫拉的雕像值多少钱?”雕像者说:“还
要贵一点儿。”后来,赫耳墨斯看⻅自己的雕像,心想他身为神使,又是
商人的庇护神,人们对他会更尊重些,于是问道:“这个值多少钱?”雕像
者回答说:“假如你买了那两个,这个算添头,白送。”
这故事适用于那些爱慕虚荣而不被人重视的人。
(二)蚊子和狮子
蚊子⻜到狮子面前,对他说:“我不怕你,你并不比我强。若说不
是这样,你到底有什么力量呢?是用爪子抓,牙⻮咬吗?女人同男人打架,
也会这么干。我比你强得多。你要是愿意,我们来较量较量吧!”1蚊子
吹着喇叭冲过去,专咬狮子鼻子周围没有毛的地方。狮子气得用爪子把
自己的脸都抓破了。2蚊子战胜了狮子,又吹起喇叭,唱着凯歌⻜走,
却被蜘蛛网粘住了。蚊子将要被吃掉时,叹息说,自己同最强大的动物
都较量过,不料被这小小的蜘蛛消灭了。
这故事适用于那些打败过大人物,却被小人物打败的人。

下列对文意的理解有误的一项是( )

根据《西游记》第四回《官封弼⻢心何足 名注⻬天意未宁》的故事
情节,简析孙悟空的形象特征。(答出两点即可)
_________', '["1自尊心强:发现弼⻢温官职小,毅然弃官。2有反抗精神:敢于挑战", "九、速读的方法", "自古逢秋悲寂寥", "示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到"]', '1自尊心强:发现弼⻢温官职小,毅然弃官。2有反抗精神:敢于挑战', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q025', 'exam-chinese-7a-s016', 1, 24, '从《西游记》中,有人读出了“取经惟诚,伏怪以力”的感悟。结合对
这部名著的阅读经历,谈谈你对“取经惟诚,伏怪以力”这句话的理解。
_________', '["示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是", "九、速读的方法", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万", "动词使动用法,使听到"]', '示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q026', 'exam-chinese-7a-s016', 1, 25, '人生的境遇与情怀丰富多样,古诗中也处处体现着这些情感与精神。
请根据以下情境,在横线上填写相应诗句。
遭遇挫折,心情低落时,我们应学习刘禹锡以乐观豁达之心看
待困境,用“1_________,2_________
(其一)]词的豪情激励自己,积极面对生活。
漂泊在外,思念远方的亲人,渴望与亲人相聚的心情,就像
3_________(人名)在雨夜中写下的“何当共剪西窗烛,4_________
拳拳爱国之心,是许多仁人志士的精神支柱。即使年老体衰、处境
艰难,也阻挡不了他们报效国家的决心,正如陆游的“5_________
___,6_________
年少的我们,应当拥有远大的志向和无畏的勇气,正如7_________
(人名)所写“8_________', '["六、句子赏析", "开导他的人也消除疑虑了,非常高兴。", "自古逢秋悲寂寥", "这两句是诗人想象回家团聚后畅谈的景象,以相⻅的欢愉来衬托客居的"]', '自古逢秋悲寂寥', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q027-sub1', 'exam-chinese-7a-s016', 2, 26, '艰难,也阻挡不了他们报效国家的决心,正如陆游的“5_________', NULL, '便引诗情', '', 2, '', 0, NULL, NULL, 'recitation', '艰难,也阻挡不了他们报效国家的决心,正如陆游的“5'),
('exam-chinese-7a-s016-q027-sub2', 'exam-chinese-7a-s016', 2, 27, '___,6_________', NULL, '到碧霄', '', 2, '', 0, NULL, NULL, 'recitation', '___,6'),
('exam-chinese-7a-s016-q027-sub3', 'exam-chinese-7a-s016', 2, 28, '年少的我们,应当拥有远大的志向和无畏的勇气,正如7_________', NULL, '夜阑卧听⻛吹雨', '', 2, '', 0, NULL, NULL, 'recitation', '年少的我们,应当拥有远大的志向和无畏的勇气,正如7'),
('exam-chinese-7a-s016-q027-sub4', 'exam-chinese-7a-s016', 2, 29, '(人名)所写“8_________', NULL, '铁⻢冰河入梦来', '', 2, '', 0, NULL, NULL, 'recitation', '(人名)所写“8'),
('exam-chinese-7a-s016-q027-sub5', 'exam-chinese-7a-s016', 2, 30, '比如,刘禹锡在《秋词》(其一)中用“_________,（略）', NULL, '山入潼关不解平', '', 2, '', 0, NULL, NULL, 'recitation', '比如,刘禹锡在《秋词》(其一)中用“'),
('exam-chinese-7a-s016-q027-sub6', 'exam-chinese-7a-s016', 2, 31, '比如,刘禹锡在《秋词》(其一)中用“（略）,_________', NULL, '自古逢秋悲寂寥', '', 2, '', 0, NULL, NULL, 'recitation', '比如,刘禹锡在《秋词》(其一)中用“_________,'),
('exam-chinese-7a-s016-q027-sub7', 'exam-chinese-7a-s016', 2, 32, '一月四日⻛雨大作》(其二)中的“_________,（略）', NULL, '我言秋日胜春朝', '', 2, '', 0, NULL, NULL, 'recitation', '一月四日⻛雨大作》(其二)中的“'),
('exam-chinese-7a-s016-q027-sub8', 'exam-chinese-7a-s016', 2, 33, '一月四日⻛雨大作》(其二)中的“（略）,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '一月四日⻛雨大作》(其二)中的“_________,'),
('exam-chinese-7a-s016-q027-sub9', 'exam-chinese-7a-s016', 2, 34, '迈情怀的诗句是“_________,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '迈情怀的诗句是“'),
('exam-chinese-7a-s016-q027-sub10', 'exam-chinese-7a-s016', 2, 35, '迈情怀的诗句是“（略）,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '迈情怀的诗句是“_________,'),
('exam-chinese-7a-s016-q027-sub11', 'exam-chinese-7a-s016', 2, 36, '⻆的句子是“_________,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '⻆的句子是“'),
('exam-chinese-7a-s016-q027-sub12', 'exam-chinese-7a-s016', 2, 37, '⻆的句子是“（略）,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '⻆的句子是“_________,'),
('exam-chinese-7a-s016-q028', 'exam-chinese-7a-s016', 1, 38, '下列对诗句的理解和分析不恰当的一项是( )', '["这首诗描绘了鹤⻜冲天的画面,在生机勃勃的景象中倾诉诗人的情怀。", "这首诗采用了直抒胸臆的写法,形象地表达了作者对秋天的独特感悟。", "这首诗通过对秋景的描写,表现了萧瑟空虚、冷落荒凉的感伤情调。", "这首诗抓住⻜鹤凌云进行描绘,展现了秋高气爽、万里晴空、白云飘"]', '这首诗通过对秋景的描写,表现了萧瑟空虚、冷落荒凉的感伤情调。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q029', 'exam-chinese-7a-s016', 1, 39, '全诗表现了诗人怎样的人生态度?诗人认为“秋日胜春朝”的理由是什么?
_________', '["全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是", "九、速读的方法", "悟空杀盗贼", "六、句子赏析"]', '全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q030', 'exam-chinese-7a-s016', 1, 40, '下列表述不准确的一项是( )
(一)赫耳墨斯和雕像者
赫耳墨斯想知道他在人间受到多大的尊重,就化作凡人,来到一个
雕像者的店里。他看⻅宙斯的雕像,问道:“值多少钱?”雕像者说:“一
个银元。”赫耳墨斯又笑着问道:“赫拉的雕像值多少钱?”雕像者说:“还
要贵一点儿。”后来,赫耳墨斯看⻅自己的雕像,心想他身为神使,又是
商人的庇护神,人们对他会更尊重些,于是问道:“这个值多少钱?”雕像
者回答说:“假如你买了那两个,这个算添头,白送。”
这故事适用于那些爱慕虚荣而不被人重视的人。
(二)蚊子和狮子
蚊子⻜到狮子面前,对他说:“我不怕你,你并不比我强。若说不
是这样,你到底有什么力量呢?是用爪子抓,牙⻮咬吗?女人同男人打架,
也会这么干。我比你强得多。你要是愿意,我们来较量较量吧!”1蚊子
吹着喇叭冲过去,专咬狮子鼻子周围没有毛的地方。狮子气得用爪子把
自己的脸都抓破了。2蚊子战胜了狮子,又吹起喇叭,唱着凯歌⻜走,
却被蜘蛛网粘住了。蚊子将要被吃掉时,叹息说,自己同最强大的动物
都较量过,不料被这小小的蜘蛛消灭了。
这故事适用于那些打败过大人物,却被小人物打败的人。

下列对文意的理解有误的一项是( )

根据《西游记》第四回《官封弼⻢心何足 名注⻬天意未宁》的故事
情节,简析孙悟空的形象特征。(答出两点即可)
_________

下列对诗作赏析有误的一项是( )', '["这首七绝情思委婉、清新流畅。诗人以眼前之景预测未来,遥想他日", "第一句一问一答,跌宕有致,极富表现力,其羁旅之愁与不得归之苦", "“何当”为想象、希望之词。对坐西窗,共剪烛花,想象美丽,写得逼", "尾句“巴山夜雨”四字重出,表现出作者看重这异乡奇景,想要将它描"]', '这首七绝情思委婉、清新流畅。诗人以眼前之景预测未来,遥想他日', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q031', 'exam-chinese-7a-s016', 1, 41, '下列表述不准确的一项是( )
(一)赫耳墨斯和雕像者
赫耳墨斯想知道他在人间受到多大的尊重,就化作凡人,来到一个
雕像者的店里。他看⻅宙斯的雕像,问道:“值多少钱?”雕像者说:“一
个银元。”赫耳墨斯又笑着问道:“赫拉的雕像值多少钱?”雕像者说:“还
要贵一点儿。”后来,赫耳墨斯看⻅自己的雕像,心想他身为神使,又是
商人的庇护神,人们对他会更尊重些,于是问道:“这个值多少钱?”雕像
者回答说:“假如你买了那两个,这个算添头,白送。”
这故事适用于那些爱慕虚荣而不被人重视的人。
(二)蚊子和狮子
蚊子⻜到狮子面前,对他说:“我不怕你,你并不比我强。若说不
是这样,你到底有什么力量呢?是用爪子抓,牙⻮咬吗?女人同男人打架,
也会这么干。我比你强得多。你要是愿意,我们来较量较量吧!”1蚊子
吹着喇叭冲过去,专咬狮子鼻子周围没有毛的地方。狮子气得用爪子把
自己的脸都抓破了。2蚊子战胜了狮子,又吹起喇叭,唱着凯歌⻜走,
却被蜘蛛网粘住了。蚊子将要被吃掉时,叹息说,自己同最强大的动物
都较量过,不料被这小小的蜘蛛消灭了。
这故事适用于那些打败过大人物,却被小人物打败的人。

下列对文意的理解有误的一项是( )

根据《西游记》第四回《官封弼⻢心何足 名注⻬天意未宁》的故事
情节,简析孙悟空的形象特征。(答出两点即可)
_________

下列对诗作赏析有误的一项是( )

结合诗境体会“何当共剪西窗烛,却话巴山夜雨时”这一虚写的妙处。
_________', '["悟空杀盗贼", "这两句是诗人想象回家团聚后畅谈的景象,以相⻅的欢愉来衬托客居的", "自古逢秋悲寂寥", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是"]', '这两句是诗人想象回家团聚后畅谈的景象,以相⻅的欢愉来衬托客居的', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q032', 'exam-chinese-7a-s016', 1, 42, '下列对诗歌的品析有误的一项是( )', '["九、速读的方法", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万", "开导他的人也消除疑虑了,非常高兴。", "A.诗的第一、第二句集中在“思”字上,强烈地表达了诗人希望报国的爱"]', 'A.诗的第一、第二句集中在“思”字上,强烈地表达了诗人希望报国的爱', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q033', 'exam-chinese-7a-s016', 1, 43, '这首诗的后两句巧借自然界的⻛雨,把现实与_________
借此抒发_________', '["悟空杀盗贼", "示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是", "梦境", "九、速读的方法"]', '梦境', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q034', 'exam-chinese-7a-s016', 1, 44, '下列对诗歌的理解不正确的一项是( )', '["全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是", "D", "悟空杀盗贼", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万"]', 'D', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q035', 'exam-chinese-7a-s016', 1, 45, '请你发挥想象,用生动的语言描述“河流大野犹嫌束,山入潼关不解
平”所展现的画面。
_________', '["悟空杀盗贼", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万", "示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是"]', '示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q036', 'exam-chinese-7a-s016', 1, 46, '杞人忧天:指为不必要忧虑的事情而忧虑。#10', '["动词使动用法,使听到", "六、句子赏析", "全诗表现了诗人积极向上的人生态度。诗人认为“秋日胜春朝”的理由是", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万"]', '六、句子赏析', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7a-s016-q037', 'exam-chinese-7a-s016', 1, 47, '这些小人儿在她的周围跳跃欢呼,使她精神上有说不出的高兴和
安慰。从此,她再也不感觉到孤独、寂寞了。(运用动作描写,通过描
写小人儿跳跃欢呼,营造欢快氛围。运用心理描写,通过“高兴”“安慰”
“不感觉到孤独、寂寞”,表现出女娲造人后快乐、满足的心理,塑造了
一个充满智慧的伟大的母亲形象)#3', '["示例:那从群山中冲决而出的⻩河,尽管已奔入辽阔的平原,却仍感到", "示例:唐僧师徒凭着坚定的信念、超凡的能力,降妖除魔,历经千难万", "七、课本剧改编", "对于传言,宋君持怀疑态度,于是派人去问明情况;而魏王狂妄自大,"]', '七、课本剧改编', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7a-s016-q038', 'exam-chinese-7a-s016', 1, 48, '故事情节的虚构性。主人公可以是人,也可以是动植物或其他非
生物。', '["示例一:可笑。为那些不可能发生的事情而害怕,以致寝⻝难安,真是", "六、句子赏析", "开导他的人也消除疑虑了,非常高兴。", "九、速读的方法"]', '九、速读的方法', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 1 (20 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s001-q002', 'exam-chinese-7b-s001', 1, 1, '圈出下列词语中的错别字,并改正
选骋( ) 遥言( ) 昆伦( ) 傍徨( ) 锋芒必露( ) 鞠躬尽悴
( )', '["\\"此情至真\\"指情感非常真挚、纯粹。巴金坚持说真话、做真事,用作品和行动诠释真", "表现了邓稼先不怕困难、不怕牺牲、甘为科学献身的精神和高度的责任感。", "骋→聘 遥→谣 伦→仑 傍→彷 必→毕 悴→瘁", "示例:只说不做和说一套做一套都应当杜绝。我们应该说到做到,言行一致,表里"]', '骋→聘 遥→谣 伦→仑 傍→彷 必→毕 悴→瘁', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q005', 'exam-chinese-7b-s001', 1, 3, '下列句子表述有误的一项是( )', '["第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。", "B 【解析】\\"孕育出来\\"是补充短语,不是偏正短语。", "表现了戈壁滩自然环境的恶劣,说明邓稼先工作条件艰苦;把读者引入中国历史的", "D 【解析】\\"辜负胸中十万兵,百无聊赖以诗鸣\\"不能体现邓稼先\\"心系祖国、鞠躬尽"]', 'B 【解析】"孕育出来"是补充短语,不是偏正短语。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q006', 'exam-chinese-7b-s001', 1, 4, '(跨学科综合)下列诗句不适合写入歌词的一项是( )', '["被托尔斯泰墓地的简朴所震撼,感慨于托尔斯泰的伟大与平凡生活的对比,以及他", "D 【解析】\\"辜负胸中十万兵,百无聊赖以诗鸣\\"不能体现邓稼先\\"心系祖国、鞠躬尽", "(1)向人家宣告自己要干什么或陈述自己干了什么 (2)吹嘘,自诩 (3)对于革", "第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。"]', 'D 【解析】"辜负胸中十万兵,百无聊赖以诗鸣"不能体现邓稼先"心系祖国、鞠躬尽', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q007', 'exam-chinese-7b-s001', 1, 5, '下列说法有误的一项是( )', '["C 【解析】文章不完全是按照邓稼先的生平顺序来行文的。", "(1)向人家宣告自己要干什么或陈述自己干了什么 (2)吹嘘,自诩 (3)对于革", "D 【解析】\\"慷慨淋漓\\"形容说话、写文章意气昂扬,用在此处不合语境。", "第1段突出目光犀利,有穿透力;第2段侧重其丰富多样性;第3段彰显其天赋和"]', 'C 【解析】文章不完全是按照邓稼先的生平顺序来行文的。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q008', 'exam-chinese-7b-s001', 1, 6, '赏析画横线句子的表达效果', '["第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。", "(1)向人家宣告自己要干什么或陈述自己干了什么 (2)吹嘘,自诩 (3)对于革", "运用排比的修辞手法,强调了核武器实验的要求之高、难度之大,表现了邓稼先卓", "\\"此情至真\\"指情感非常真挚、纯粹。巴金坚持说真话、做真事,用作品和行动诠释真"]', '运用排比的修辞手法,强调了核武器实验的要求之高、难度之大,表现了邓稼先卓', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q009', 'exam-chinese-7b-s001', 1, 7, '"我不能走"表现了邓稼先怎样的精神品质?', '["(1)做了再说,做了也不一定说 (2)说了就做,言行一致", "表现了邓稼先不怕困难、不怕牺牲、甘为科学献身的精神和高度的责任感。", "运用排比的修辞手法,强调了核武器实验的要求之高、难度之大,表现了邓稼先卓", "B 【解析】\\"孕育出来\\"是补充短语,不是偏正短语。"]', '表现了邓稼先不怕困难、不怕牺牲、甘为科学献身的精神和高度的责任感。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q010', 'exam-chinese-7b-s001', 1, 8, '引用《吊古战场文》的作用', '["C 【解析】文章不完全是按照邓稼先的生平顺序来行文的。", "这句话幽默地道出了托尔斯泰眼睛的与众不同,精美绝伦。", "(1)向人家宣告自己要干什么或陈述自己干了什么 (2)吹嘘,自诩 (3)对于革", "表现了戈壁滩自然环境的恶劣,说明邓稼先工作条件艰苦;把读者引入中国历史的"]', '表现了戈壁滩自然环境的恶劣,说明邓稼先工作条件艰苦;把读者引入中国历史的', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q011', 'exam-chinese-7b-s001', 1, 9, '成语使用不正确的一项', '["第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。", "这句话幽默地道出了托尔斯泰眼睛的与众不同,精美绝伦。", "D 【解析】\\"慷慨淋漓\\"形容说话、写文章意气昂扬,用在此处不合语境。", "运用排比的修辞手法,强调了核武器实验的要求之高、难度之大,表现了邓稼先卓"]', 'D 【解析】"慷慨淋漓"形容说话、写文章意气昂扬,用在此处不合语境。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q013', 'exam-chinese-7b-s001', 1, 11, '最后一段应否删去?', '["说真话:写作《随想录》时敢于说真话;为周小燕题词时率直说真话。做真事:为", "第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。", "不赞同。该段总结升华主题,强调⻘春奋斗的重要性;呼吁⻘少年以奋斗书写人生", "骋→聘 遥→谣 伦→仑 傍→彷 必→毕 悴→瘁"]', '不赞同。该段总结升华主题,强调⻘春奋斗的重要性;呼吁⻘少年以奋斗书写人生', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q014', 'exam-chinese-7b-s001', 1, 12, '作为学者和革命家的闻一多如何对待"说"和"做"', '["说真话:写作《随想录》时敢于说真话;为周小燕题词时率直说真话。做真事:为", "这句话幽默地道出了托尔斯泰眼睛的与众不同,精美绝伦。", "(1)做了再说,做了也不一定说 (2)说了就做,言行一致", "D 【解析】\\"慷慨淋漓\\"形容说话、写文章意气昂扬,用在此处不合语境。"]', '(1)做了再说,做了也不一定说 (2)说了就做,言行一致', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q015', 'exam-chinese-7b-s001', 1, 13, '解释"说"的不同含义', '["示例:只说不做和说一套做一套都应当杜绝。我们应该说到做到,言行一致,表里", "D 【解析】\\"慷慨淋漓\\"形容说话、写文章意气昂扬,用在此处不合语境。", "骋→聘 遥→谣 伦→仑 傍→彷 必→毕 悴→瘁", "(1)向人家宣告自己要干什么或陈述自己干了什么 (2)吹嘘,自诩 (3)对于革"]', '(1)向人家宣告自己要干什么或陈述自己干了什么 (2)吹嘘,自诩 (3)对于革', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q016', 'exam-chinese-7b-s001', 1, 14, '如何看待只说不做的人', '["B 【解析】\\"孕育出来\\"是补充短语,不是偏正短语。", "示例:只说不做和说一套做一套都应当杜绝。我们应该说到做到,言行一致,表里", "运用排比的修辞手法,强调了核武器实验的要求之高、难度之大,表现了邓稼先卓", "被托尔斯泰墓地的简朴所震撼,感慨于托尔斯泰的伟大与平凡生活的对比,以及他"]', '示例:只说不做和说一套做一套都应当杜绝。我们应该说到做到,言行一致,表里', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q017', 'exam-chinese-7b-s001', 1, 15, '围绕巴金的"真"写了哪几件事', '["第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。", "第1段突出目光犀利,有穿透力;第2段侧重其丰富多样性;第3段彰显其天赋和", "骋→聘 遥→谣 伦→仑 傍→彷 必→毕 悴→瘁", "说真话:写作《随想录》时敢于说真话;为周小燕题词时率直说真话。做真事:为"]', '说真话:写作《随想录》时敢于说真话;为周小燕题词时率直说真话。做真事:为', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q019', 'exam-chinese-7b-s001', 1, 16, '哪处为细节描写及好处', '["运用排比的修辞手法,强调了核武器实验的要求之高、难度之大,表现了邓稼先卓", "表现了戈壁滩自然环境的恶劣,说明邓稼先工作条件艰苦;把读者引入中国历史的", "【丙】处。运用细节描写中的动作描写,生动细腻地写出了巴金患病后艰难写作的情", "第1段突出目光犀利,有穿透力;第2段侧重其丰富多样性;第3段彰显其天赋和"]', '【丙】处。运用细节描写中的动作描写,生动细腻地写出了巴金患病后艰难写作的情', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s001-q020', 'exam-chinese-7b-s001', 1, 17, '对标题《巴金:此情至真》的理解', '["(1)做了再说,做了也不一定说 (2)说了就做,言行一致", "D 【解析】\\"慷慨淋漓\\"形容说话、写文章意气昂扬,用在此处不合语境。", "C 【解析】文章不完全是按照邓稼先的生平顺序来行文的。", "\\"此情至真\\"指情感非常真挚、纯粹。巴金坚持说真话、做真事,用作品和行动诠释真"]', '"此情至真"指情感非常真挚、纯粹。巴金坚持说真话、做真事,用作品和行动诠释真', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q021', 'exam-chinese-7b-s001', 1, 18, '选择最恰当的成语', '["第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。", "B(诚惶诚恐)", "D 【解析】\\"辜负胸中十万兵,百无聊赖以诗鸣\\"不能体现邓稼先\\"心系祖国、鞠躬尽", "C 【解析】文章不完全是按照邓稼先的生平顺序来行文的。"]', 'B(诚惶诚恐)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q022', 'exam-chinese-7b-s001', 1, 19, '指出病句并修改', '["运用排比的修辞手法,强调了核武器实验的要求之高、难度之大,表现了邓稼先卓", "第2句。成分残缺,\\"又迅速又随便地讲着表示欢迎\\"后面应加上\\"的话语\\"。", "这句话幽默地道出了托尔斯泰眼睛的与众不同,精美绝伦。", "D 【解析】\\"慷慨淋漓\\"形容说话、写文章意气昂扬,用在此处不合语境。"]', '第2句。成分残缺,"又迅速又随便地讲着表示欢迎"后面应加上"的话语"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q023', 'exam-chinese-7b-s001', 1, 20, '刻画眼睛各有侧重', '["\\"此情至真\\"指情感非常真挚、纯粹。巴金坚持说真话、做真事,用作品和行动诠释真", "第1段突出目光犀利,有穿透力;第2段侧重其丰富多样性;第3段彰显其天赋和", "D 【解析】\\"慷慨淋漓\\"形容说话、写文章意气昂扬,用在此处不合语境。", "示例:只说不做和说一套做一套都应当杜绝。我们应该说到做到,言行一致,表里"]', '第1段突出目光犀利,有穿透力;第2段侧重其丰富多样性;第3段彰显其天赋和', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q024', 'exam-chinese-7b-s001', 1, 21, '对画线句的理解', '["D 【解析】\\"辜负胸中十万兵,百无聊赖以诗鸣\\"不能体现邓稼先\\"心系祖国、鞠躬尽", "示例:只说不做和说一套做一套都应当杜绝。我们应该说到做到,言行一致,表里", "第1段突出目光犀利,有穿透力;第2段侧重其丰富多样性;第3段彰显其天赋和", "这句话幽默地道出了托尔斯泰眼睛的与众不同,精美绝伦。"]', '这句话幽默地道出了托尔斯泰眼睛的与众不同,精美绝伦。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s001-q025', 'exam-chinese-7b-s001', 1, 22, '作者心里酸酸的原因', '["B 【解析】\\"孕育出来\\"是补充短语,不是偏正短语。", "被托尔斯泰墓地的简朴所震撼,感慨于托尔斯泰的伟大与平凡生活的对比,以及他", "示例:只说不做和说一套做一套都应当杜绝。我们应该说到做到,言行一致,表里", "说真话:写作《随想录》时敢于说真话;为周小燕题词时率直说真话。做真事:为"]', '被托尔斯泰墓地的简朴所震撼,感慨于托尔斯泰的伟大与平凡生活的对比,以及他', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 2 (20 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s002-q001', 'exam-chinese-7b-s002', 1, 1, '分析鉴赏最恰当的一项', '["\\"俏\\"改为\\"峭\\" \\"禄\\"改为\\"碌\\" \\"芭\\"改为\\"笆\\" \\"绢\\"改为\\"捐\\" \\"琢\\"改为\\"捉\\"", "C", "D 【解析】孙权是三国时吴国的创建者。", "邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为"]', 'C', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q002', 'exam-chinese-7b-s002', 1, 2, '朗读节奏划分有误的一项', '["C 【解析】\\"诘问的语气斥责\\"有误。", "(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁", "\\"俏\\"改为\\"峭\\" \\"禄\\"改为\\"碌\\" \\"芭\\"改为\\"笆\\" \\"绢\\"改为\\"捐\\" \\"琢\\"改为\\"捉\\"", "A(应为:卿/今/当涂掌事)"]', 'A(应为:卿/今/当涂掌事)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q003', 'exam-chinese-7b-s002', 1, 3, '表述错误的一项', '["\\"俏\\"改为\\"峭\\" \\"禄\\"改为\\"碌\\" \\"芭\\"改为\\"笆\\" \\"绢\\"改为\\"捐\\" \\"琢\\"改为\\"捉\\"", "D 【解析】孙权是三国时吴国的创建者。", "A(随意)", "甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、"]', 'D 【解析】孙权是三国时吴国的创建者。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q005', 'exam-chinese-7b-s002', 1, 4, '《资治通鉴》体例', '["D 【解析】孙权是三国时吴国的创建者。", "(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁", "B 【解析】\\"正面烘托\\"说法有误,应为侧面烘托。", "编年体"]', '编年体', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q006', 'exam-chinese-7b-s002', 1, 5, '理解和分析错误的一项', '["B 【解析】\\"正面烘托\\"说法有误,应为侧面烘托。", "本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠", "A(应为:卿/今/当涂掌事)", "C 【解析】\\"诘问的语气斥责\\"有误。"]', 'B 【解析】"正面烘托"说法有误,应为侧面烘托。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q007', 'exam-chinese-7b-s002', 1, 6, '鲁肃为什么与吕蒙"结友"及作用', '["甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、", "C 【解析】\\"诘问的语气斥责\\"有误。", "(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁", "鲁肃为吕蒙的才略所折服,愿意与之结交,表明鲁肃的爱才、敬才。作用:与前文"]', '鲁肃为吕蒙的才略所折服,愿意与之结交,表明鲁肃的爱才、敬才。作用:与前文', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s002-q008', 'exam-chinese-7b-s002', 1, 7, '《资治通鉴》由谁主持编纂', '["A(应为:卿/今/当涂掌事)", "司⻢光", "C 【解析】\\"诘问的语气斥责\\"有误。", "邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为"]', '司⻢光', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q009', 'exam-chinese-7b-s002', 1, 8, '"造次"的注释', '["A(随意)", "(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁", "1闻一多是中国现代诗人、学者、⺠主战士。2闻一多才华横溢,著有《红烛》《死", "本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠"]', 'A(随意)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q010', 'exam-chinese-7b-s002', 1, 9, '孙权劝勉艺术分析不恰当的一项', '["C 【解析】\\"诘问的语气斥责\\"有误。", "B 【解析】\\"正面烘托\\"说法有误,应为侧面烘托。", "本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠", "甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、"]', 'C 【解析】"诘问的语气斥责"有误。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q011', 'exam-chinese-7b-s002', 1, 10, '** 学校计划在教学楼设置一条杰出人物⻓廊,请你从邓稼先、闻一多中选择一位,结
合其爱国事迹和突出成就,写一段精要的介绍文字。(80字以内)', '["D 【解析】孙权是三国时吴国的创建者。", "邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为", "(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁", "\\"俏\\"改为\\"峭\\" \\"禄\\"改为\\"碌\\" \\"芭\\"改为\\"笆\\" \\"绢\\"改为\\"捐\\" \\"琢\\"改为\\"捉\\""]', '邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q012', 'exam-chinese-7b-s002', 1, 11, '** 下列句子是关于邓稼先的描写,请你指出人物细节描写类型并分析其作用。
他阻止了其他人,不顾危险,抢先捡起核弹碎片,仔细地检查。', '["C 【解析】\\"诘问的语气斥责\\"有误。", "甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、", "邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为", "运用动作描写,体现了邓稼先勇于担当、不畏艰险、高度负责的精神。"]', '运用动作描写,体现了邓稼先勇于担当、不畏艰险、高度负责的精神。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s002-q013', 'exam-chinese-7b-s002', 1, 12, '** 请将下列介绍闻一多的⻓句改写成三个短句,每句都以"闻一多"开头。
闻一多是中国现代诗人、学者、⺠主战士,他才华横溢,著有《红烛》《死水》等诗集,同
时,他积极参与⺠主斗争,为国家和人⺠的利益英勇献身。', '["1闻一多是中国现代诗人、学者、⺠主战士。2闻一多才华横溢,著有《红烛》《死", "\\"俏\\"改为\\"峭\\" \\"禄\\"改为\\"碌\\" \\"芭\\"改为\\"笆\\" \\"绢\\"改为\\"捐\\" \\"琢\\"改为\\"捉\\"", "C 【解析】\\"诘问的语气斥责\\"有误。", "本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠"]', '1闻一多是中国现代诗人、学者、⺠主战士。2闻一多才华横溢,著有《红烛》《死', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q014', 'exam-chinese-7b-s002', 1, 13, '吕蒙令鲁肃"刮目相待"的具体表现', '["甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、", "B 【解析】\\"正面烘托\\"说法有误,应为侧面烘托。", "(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁", "邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为"]', '(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q015', 'exam-chinese-7b-s002', 1, 14, '两文叙事详略差异的原因', '["1闻一多是中国现代诗人、学者、⺠主战士。2闻一多才华横溢,著有《红烛》《死", "本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠", "C 【解析】\\"诘问的语气斥责\\"有误。", "甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、"]', '甲文出自《资治通鉴》,意在以"劝学"的故事凸显学习的重要性,启示统治者治国、', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q019', 'exam-chinese-7b-s002', 1, 16, '本文作者_________
诗《⻩河大合唱》歌颂中华⺠族精神,经_________(人名)谱曲后⻛行全国。', '["甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、", "邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为", "B 【解析】\\"正面烘托\\"说法有误,应为侧面烘托。", "光未然;冼星海"]', '光未然;冼星海', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q020', 'exam-chinese-7b-s002', 1, 17, '读了课文,在你看来,⻩河为我们中华⺠族作了哪些伟大的贡献?', '["示例一:⻩河哺育了中华⺠族。诗人把⻩河比作\\"中华⺠族的摇篮\\",生动形象地表现", "D 【解析】孙权是三国时吴国的创建者。", "B 【解析】\\"正面烘托\\"说法有误,应为侧面烘托。", "A(应为:卿/今/当涂掌事)"]', '示例一:⻩河哺育了中华⺠族。诗人把⻩河比作"中华⺠族的摇篮",生动形象地表现', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s002-q021', 'exam-chinese-7b-s002', 1, 18, '下列句子中加点词语结合语境解释不正确的一项是( )', '["邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为", "光未然;冼星海", "1闻一多是中国现代诗人、学者、⺠主战士。2闻一多才华横溢,著有《红烛》《死", "D"]', 'D', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q022', 'exam-chinese-7b-s002', 1, 19, '下列对诗歌内容和艺术手法的分析有误的一项是( )', '["邓稼先示例:他,坚忍不拔,只为中国核武器的研究和制造;他,鞠躬尽瘁,只为", "D", "本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠", "(1)主动询问鲁肃的御敌之策 (2)建议鲁肃面对关羽应预先制定计策 (3)为鲁"]', 'D', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q023', 'exam-chinese-7b-s002', 1, 20, '诗歌可以直接抒情,也可以间接抒情。本诗主要采用的是哪种抒情方式?诗人借歌颂
⻩河表达了什么感情?', '["本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠", "甲文出自《资治通鉴》,意在以\\"劝学\\"的故事凸显学习的重要性,启示统治者治国、", "光未然;冼星海", "B 【解析】\\"正面烘托\\"说法有误,应为侧面烘托。"]', '本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s002-q025', 'exam-chinese-7b-s002', 1, 21, '圈出下列词语中的错别字,并改正
俏壁( ) ⻣禄( ) 篱芭( ) 苛绢杂税( ) 不可琢摸( )', '["本诗主要采用直接抒情。诗人借歌颂⻩河歌颂我们的⺠族,激发广大中华儿女的⺠", "C 【解析】\\"诘问的语气斥责\\"有误。", "A(随意)", "\\"俏\\"改为\\"峭\\" \\"禄\\"改为\\"碌\\" \\"芭\\"改为\\"笆\\" \\"绢\\"改为\\"捐\\" \\"琢\\"改为\\"捉\\""]', '"俏"改为"峭" "禄"改为"碌" "芭"改为"笆" "绢"改为"捐" "琢"改为"捉"', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 3 (19 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s003-q002', 'exam-chinese-7b-s003', 1, 2, '诗歌中的画线句"向南北两岸/伸出千万条铁的臂膀"应该怎样理解?', '["人⺠解放军、武警、公安、医护人员、老师、环卫工人等。他们为祖国、为人⺠无", "1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神", "第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反", "画线句运用拟人的修辞手法,把⻩河比作一个巨人,⻩河主流是巨人的躯干,无数"]', '画线句运用拟人的修辞手法,把⻩河比作一个巨人,⻩河主流是巨人的躯干,无数', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q003', 'exam-chinese-7b-s003', 1, 3, '下列语句有语病的一项是', '["C(一面对两面)", "乐府诗集 南北朝 孔雀东南⻜", "\\"新⻓征路\\"指老山界的乡村振兴之路,老山界人取得新⻓征的胜利需要继承、发扬⻓", "第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反"]', 'C(一面对两面)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q005', 'exam-chinese-7b-s003', 1, 4, '读后感提纲选择题(哪项不恰当)', '["C(一面对两面)", "\\"奇观\\"指眼前火光与星光相接的壮观、浪漫的景象;更指⻓征这一伟大业绩,以及具", "(示例一)以动衬静。描写或远或近、或大或小的多种声音,衬托出深夜雷公岩的寂", "C"]', 'C', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q006', 'exam-chinese-7b-s003', 1, 5, '"奇观"含义分析', '["\\"奇观\\"指眼前火光与星光相接的壮观、浪漫的景象;更指⻓征这一伟大业绩,以及具", "乐府诗集 南北朝 孔雀东南⻜", "C(一面对两面)", "第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反"]', '"奇观"指眼前火光与星光相接的壮观、浪漫的景象;更指⻓征这一伟大业绩,以及具', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q007', 'exam-chinese-7b-s003', 1, 6, '批注写作题(声响描写段落)', '["1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神", "(示例一)以动衬静。描写或远或近、或大或小的多种声音,衬托出深夜雷公岩的寂", "乐府诗集 南北朝 孔雀东南⻜", "C(一面对两面)"]', '(示例一)以动衬静。描写或远或近、或大或小的多种声音,衬托出深夜雷公岩的寂', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q010', 'exam-chinese-7b-s003', 1, 7, '提及陆定一《老山界》的好处', '["动作、语言等细节描写,突出郭祥面临抉择前的果断和坚决,体现他顾全大局的领", "乐府诗集 南北朝 孔雀东南⻜", "点明老山界是红军⻓征的途经地,为下文写老山界人的\\"新⻓征\\"之路做铺垫;丰富文", "(示例一)人物描写,细致描写烈士牺牲时的姿态,体现战斗惨烈,抒发敬佩之情。"]', '点明老山界是红军⻓征的途经地,为下文写老山界人的"新⻓征"之路做铺垫;丰富文', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s003-q011', 'exam-chinese-7b-s003', 1, 8, '"新⻓征路"的含义与标题联系', '["\\"奇观\\"指眼前火光与星光相接的壮观、浪漫的景象;更指⻓征这一伟大业绩,以及具", "示例:剪纸展现花木兰身着骑装、骑在⻢上、手持武器、目光坚定的形象,旁边", "\\"新⻓征路\\"指老山界的乡村振兴之路,老山界人取得新⻓征的胜利需要继承、发扬⻓", "(示例一)以动衬静。描写或远或近、或大或小的多种声音,衬托出深夜雷公岩的寂"]', '"新⻓征路"指老山界的乡村振兴之路,老山界人取得新⻓征的胜利需要继承、发扬⻓', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q012', 'exam-chinese-7b-s003', 1, 9, '朗读重音分析(不正确的一项)', '["第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反", "C", "1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神", "(示例一)人物描写,细致描写烈士牺牲时的姿态,体现战斗惨烈,抒发敬佩之情。"]', 'C', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q014', 'exam-chinese-7b-s003', 1, 10, '批注写作(松⻣峰战斗描写)', '["(示例一)人物描写,细致描写烈士牺牲时的姿态,体现战斗惨烈,抒发敬佩之情。", "乐府诗集 南北朝 孔雀东南⻜", "\\"土地的誓言\\"表面是土地发出的誓言,其实是作者面对土地发出的誓言。\\"土地\\"象征", "C(一面对两面)"]', '(示例一)人物描写,细致描写烈士牺牲时的姿态,体现战斗惨烈,抒发敬佩之情。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q015', 'exam-chinese-7b-s003', 1, 11, '引用营⻓话的好处', '["人⺠解放军、武警、公安、医护人员、老师、环卫工人等。他们为祖国、为人⺠无", "1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神", "乐府诗集 南北朝 孔雀东南⻜", "增加叙述的真实性和可信度,让读者更深入地理解战争的残酷和志愿军战士的英勇"]', '增加叙述的真实性和可信度,让读者更深入地理解战争的残酷和志愿军战士的英勇', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q017', 'exam-chinese-7b-s003', 1, 12, '新时代"最可爱的人"', '["人⺠解放军、武警、公安、医护人员、老师、环卫工人等。他们为祖国、为人⺠无", "开始使用第三人称因感情较平稳,后改第二人称\\"你\\"便于直接抒情,使情感更直接、", "C(一面对两面)", "第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反"]', '人⺠解放军、武警、公安、医护人员、老师、环卫工人等。他们为祖国、为人⺠无', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q018', 'exam-chinese-7b-s003', 1, 13, '画横线句子的作用', '["点明老山界是红军⻓征的途经地,为下文写老山界人的\\"新⻓征\\"之路做铺垫;丰富文", "示例:剪纸展现花木兰身着骑装、骑在⻢上、手持武器、目光坚定的形象,旁边", "运用比喻,将炮弹比作\\"闪电\\"\\"钢板\\",写出炮火进攻的迅速和猛烈,渲染壮烈战斗场", "\\"新⻓征路\\"指老山界的乡村振兴之路,老山界人取得新⻓征的胜利需要继承、发扬⻓"]', '运用比喻,将炮弹比作"闪电""钢板",写出炮火进攻的迅速和猛烈,渲染壮烈战斗场', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s003-q019', 'exam-chinese-7b-s003', 1, 14, '细节描写妙处', '["示例:剪纸展现花木兰身着骑装、骑在⻢上、手持武器、目光坚定的形象,旁边", "动作、语言等细节描写,突出郭祥面临抉择前的果断和坚决,体现他顾全大局的领", "运用比喻,将炮弹比作\\"闪电\\"\\"钢板\\",写出炮火进攻的迅速和猛烈,渲染壮烈战斗场", "C(一面对两面)"]', '动作、语言等细节描写,突出郭祥面临抉择前的果断和坚决,体现他顾全大局的领', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s003-q020', 'exam-chinese-7b-s003', 1, 15, '叙述视⻆分析', '["第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反", "\\"奇观\\"指眼前火光与星光相接的壮观、浪漫的景象;更指⻓征这一伟大业绩,以及具", "(示例一)以动衬静。描写或远或近、或大或小的多种声音,衬托出深夜雷公岩的寂", "(示例一)人物描写,细致描写烈士牺牲时的姿态,体现战斗惨烈,抒发敬佩之情。"]', '第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q021', 'exam-chinese-7b-s003', 1, 16, '标题《红旗⻜舞》的深刻内涵', '["(示例一)以动衬静。描写或远或近、或大或小的多种声音,衬托出深夜雷公岩的寂", "C(一面对两面)", "1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神", "\\"新⻓征路\\"指老山界的乡村振兴之路,老山界人取得新⻓征的胜利需要继承、发扬⻓"]', '1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q022', 'exam-chinese-7b-s003', 1, 17, '标题《土地的誓言》好在哪里', '["C(一面对两面)", "\\"土地的誓言\\"表面是土地发出的誓言,其实是作者面对土地发出的誓言。\\"土地\\"象征", "第三人称叙述视⻆,突破时间与空间限制,能随时关注战士们言行,灵活自由地反", "1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神"]', '"土地的誓言"表面是土地发出的誓言,其实是作者面对土地发出的誓言。"土地"象征', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q023', 'exam-chinese-7b-s003', 1, 18, '人称变化原因', '["\\"奇观\\"指眼前火光与星光相接的壮观、浪漫的景象;更指⻓征这一伟大业绩,以及具", "开始使用第三人称因感情较平稳,后改第二人称\\"你\\"便于直接抒情,使情感更直接、", "1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神", "\\"土地的誓言\\"表面是土地发出的誓言,其实是作者面对土地发出的誓言。\\"土地\\"象征"]', '开始使用第三人称因感情较平稳,后改第二人称"你"便于直接抒情,使情感更直接、', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q024', 'exam-chinese-7b-s003', 1, 19, '文化文学常识', '["画线句运用拟人的修辞手法,把⻩河比作一个巨人,⻩河主流是巨人的躯干,无数", "乐府诗集 南北朝 孔雀东南⻜", "示例:剪纸展现花木兰身着骑装、骑在⻢上、手持武器、目光坚定的形象,旁边", "C(一面对两面)"]', '乐府诗集 南北朝 孔雀东南⻜', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s003-q025', 'exam-chinese-7b-s003', 1, 20, '剪纸作品介绍', '["增加叙述的真实性和可信度,让读者更深入地理解战争的残酷和志愿军战士的英勇", "1暗示战斗胜利结果,与结尾呼应。2象征战士们勇往直前、英勇无畏的战斗精神", "乐府诗集 南北朝 孔雀东南⻜", "示例:剪纸展现花木兰身着骑装、骑在⻢上、手持武器、目光坚定的形象,旁边"]', '示例:剪纸展现花木兰身着骑装、骑在⻢上、手持武器、目光坚定的形象,旁边', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 4 (18 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s004-q001', 'exam-chinese-7b-s004', 1, 1, '"赴"和"⻜"的妙处', '["两个动词气势非凡,运用夸张描写木兰身骑战⻢奔赴战场的情景,展现矫健身姿,", "示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍", "示例:1这是\\"我\\"儿时念念不忘、梦寐以求的书。2阿⻓将\\"我\\"无意说的话放在心", "作者在叙述买《山海经》一事时,是从\\"我\\"对《山海经》的渴慕和阿⻓的关心这一⻆"]', '两个动词气势非凡,运用夸张描写木兰身骑战⻢奔赴战场的情景,展现矫健身姿,', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q005', 'exam-chinese-7b-s004', 1, 3, '作家作品填空', '["周树人;文学家;思想家;革命家;朝花夕拾", "两个动词气势非凡,运用夸张描写木兰身骑战⻢奔赴战场的情景,展现矫健身姿,", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "C 【解析】\\"字形瘦⻓,笔画飘逸\\"是小篆的字体特点,而这幅书法作品并不是小篆。"]', '周树人;文学家;思想家;革命家;朝花夕拾', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q006', 'exam-chinese-7b-s004', 1, 4, '下列加点的词语解释有误的一项是', '["C 【解析】\\"全体\\"在这里指\\"全身\\"。", "作者在叙述买《山海经》一事时,是从\\"我\\"对《山海经》的渴慕和阿⻓的关心这一⻆", "1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚", "示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍"]', 'C 【解析】"全体"在这里指"全身"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q007', 'exam-chinese-7b-s004', 1, 5, '下列句子中标点符号使用正确的一项是', '["示例:1这是\\"我\\"儿时念念不忘、梦寐以求的书。2阿⻓将\\"我\\"无意说的话放在心", "A", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚"]', 'A', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q008', 'exam-chinese-7b-s004', 1, 6, '下列各句,没有语病的一项是', '["作者在叙述胡老师的故事时,略写了胡老师的外貌、工作环境和同事的态度,详写", "C 【解析】\\"字形瘦⻓,笔画飘逸\\"是小篆的字体特点,而这幅书法作品并不是小篆。", "示例:1这是\\"我\\"儿时念念不忘、梦寐以求的书。2阿⻓将\\"我\\"无意说的话放在心", "A"]', 'A', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q009', 'exam-chinese-7b-s004', 1, 7, '问题导思——在你眼中,阿⻓是一个怎样的人?', '["周树人;文学家;思想家;革命家;朝花夕拾", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "C 【解析】\\"字形瘦⻓,笔画飘逸\\"是小篆的字体特点,而这幅书法作品并不是小篆。", "示例一:阿⻓是一个粗俗却讲究规矩的人。她没有文化,难免粗俗,这从她的睡"]', '示例一:阿⻓是一个粗俗却讲究规矩的人。她没有文化,难免粗俗,这从她的睡', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s004-q010', 'exam-chinese-7b-s004', 1, 8, '书法作品赏析不正确的一项是', '["C 【解析】\\"字形瘦⻓,笔画飘逸\\"是小篆的字体特点,而这幅书法作品并不是小篆。", "示例:1这是\\"我\\"儿时念念不忘、梦寐以求的书。2阿⻓将\\"我\\"无意说的话放在心", "作者运用比喻的修辞手法,将女孩子被⻛吹红的脸比作带霜的柿叶,将冻肿的手比", "示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍"]', 'C 【解析】"字形瘦⻓,笔画飘逸"是小篆的字体特点,而这幅书法作品并不是小篆。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q011', 'exam-chinese-7b-s004', 1, 9, '作者在叙述买《山海经》一事时,是从哪个⻆度入手的?这样写有什么好处?', '["作者在叙述买《山海经》一事时,是从\\"我\\"对《山海经》的渴慕和阿⻓的关心这一⻆", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "C 【解析】\\"字形瘦⻓,笔画飘逸\\"是小篆的字体特点,而这幅书法作品并不是小篆。", "示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍"]', '作者在叙述买《山海经》一事时,是从"我"对《山海经》的渴慕和阿⻓的关心这一⻆', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q012', 'exam-chinese-7b-s004', 1, 10, '从人物描写的⻆度对第3、4段中画横线的句子进行赏析', '["画线句运用语言描写和动作描写,具体细致地描写了阿⻓给\\"我\\"买回《山海经》递", "作者在叙述胡老师的故事时,略写了胡老师的外貌、工作环境和同事的态度,详写", "两个动词气势非凡,运用夸张描写木兰身骑战⻢奔赴战场的情景,展现矫健身姿,", "周树人;文学家;思想家;革命家;朝花夕拾"]', '画线句运用语言描写和动作描写,具体细致地描写了阿⻓给"我"买回《山海经》递', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s004-q013', 'exam-chinese-7b-s004', 1, 11, '选文结尾处,作者为什么说"这四本书,乃是我最初得到,最为心爱的宝书"?', '["作者运用比喻的修辞手法,将女孩子被⻛吹红的脸比作带霜的柿叶,将冻肿的手比", "C 【解析】\\"字形瘦⻓,笔画飘逸\\"是小篆的字体特点,而这幅书法作品并不是小篆。", "1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚", "示例:1这是\\"我\\"儿时念念不忘、梦寐以求的书。2阿⻓将\\"我\\"无意说的话放在心"]', '示例:1这是"我"儿时念念不忘、梦寐以求的书。2阿⻓将"我"无意说的话放在心', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q014', 'exam-chinese-7b-s004', 1, 12, '阅读《胡老师的木箱》,完成思维导图
1_________ 2_________ 3_________', '["作者运用比喻的修辞手法,将女孩子被⻛吹红的脸比作带霜的柿叶,将冻肿的手比", "示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍", "作者在叙述买《山海经》一事时,是从\\"我\\"对《山海经》的渴慕和阿⻓的关心这一⻆", "1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚"]', '1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q015', 'exam-chinese-7b-s004', 1, 13, '指出作者在叙述胡老师的故事时的详略安排,并简述其对表现胡老师形象的作用', '["作者在叙述买《山海经》一事时,是从\\"我\\"对《山海经》的渴慕和阿⻓的关心这一⻆", "作者在叙述胡老师的故事时,略写了胡老师的外貌、工作环境和同事的态度,详写", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "示例:1这是\\"我\\"儿时念念不忘、梦寐以求的书。2阿⻓将\\"我\\"无意说的话放在心"]', '作者在叙述胡老师的故事时,略写了胡老师的外貌、工作环境和同事的态度,详写', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q016', 'exam-chinese-7b-s004', 1, 14, '试结合第3段的加点词语,对胡老师这个人物形象进行品析', '["\\"只要......就......\\"写出了胡老师对工作的认真负责;\\"各种各样\\"写出了胡老师善于捕", "两个动词气势非凡,运用夸张描写木兰身骑战⻢奔赴战场的情景,展现矫健身姿,", "到→道;燥→躁;敝→敞;诞→涎", "1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚"]', '"只要......就......"写出了胡老师对工作的认真负责;"各种各样"写出了胡老师善于捕', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s004-q020', 'exam-chinese-7b-s004', 1, 16, '你如何理解"''普通''的伟大"?', '["周树人;文学家;思想家;革命家;朝花夕拾", "示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍", "作者在叙述胡老师的故事时,略写了胡老师的外貌、工作环境和同事的态度,详写", "1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚"]', '示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q021', 'exam-chinese-7b-s004', 1, 17, '女孩子一出场就对革命战士进行了一系列刁难与批评,请简析这样写的好处', '["欲扬先抑,塑造了一个快人快语、善良热情的女孩子的形象,为下文写对女孩子印", "1漠视(淡忘)→ 2胡老师坚持写作、投稿 → 3胡老师搬走木箱 → 愧疚", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "周树人;文学家;思想家;革命家;朝花夕拾"]', '欲扬先抑,塑造了一个快人快语、善良热情的女孩子的形象,为下文写对女孩子印', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s004-q022', 'exam-chinese-7b-s004', 1, 18, '问题导思——妞儿与"我"之间的关系经历了怎样的变化?', '["\\"只要......就......\\"写出了胡老师对工作的认真负责;\\"各种各样\\"写出了胡老师善于捕", "\\"我\\"与妞儿的关系起初是有些冲突的。妞儿对\\"我\\"在河里洗脸表示不满,语气严厉地", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "C 【解析】\\"字形瘦⻓,笔画飘逸\\"是小篆的字体特点,而这幅书法作品并不是小篆。"]', '"我"与妞儿的关系起初是有些冲突的。妞儿对"我"在河里洗脸表示不满,语气严厉地', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s004-q024', 'exam-chinese-7b-s004', 1, 19, '圈出下列词语中的错别字,并改正
厚到( ) 烦燥( ) 宽敝( ) 诞水( )', '["到→道;燥→躁;敝→敞;诞→涎", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "两个动词气势非凡,运用夸张描写木兰身骑战⻢奔赴战场的情景,展现矫健身姿,", "作者运用比喻的修辞手法,将女孩子被⻛吹红的脸比作带霜的柿叶,将冻肿的手比"]', '到→道;燥→躁;敝→敞;诞→涎', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s004-q025', 'exam-chinese-7b-s004', 1, 20, '从修辞手法的⻆度赏析文中画线的句子', '["作者运用比喻的修辞手法,将女孩子被⻛吹红的脸比作带霜的柿叶,将冻肿的手比", "C 【解析】\\"全体\\"在这里指\\"全身\\"。", "到→道;燥→躁;敝→敞;诞→涎", "示例:文中胡老师其貌不扬,被同事瞧不起甚至取笑,但他毫不在意,病入膏肓仍"]', '作者运用比喻的修辞手法,将女孩子被⻛吹红的脸比作带霜的柿叶,将冻肿的手比', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 5 (18 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s005-q001', 'exam-chinese-7b-s005', 1, 1, '选文末尾,"我"为什么"一时觉得我对于面前这山,这水,这沙滩,永远不能分离
了"?', '["女孩子愿为\\"我\\"做袜子,这让\\"我\\"深刻感受到当地人⺠的善良和无私奉献。\\"我\\"意识", "昔日以捕⻦维生的村⺠,如今变身护⻦迎客的\\"⻦人\\"。", "它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天", "傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄"]', '女孩子愿为"我"做袜子,这让"我"深刻感受到当地人⺠的善良和无私奉献。"我"意识', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q003', 'exam-chinese-7b-s005', 1, 3, '"一个冬天下来,破草鞋堆得超过了台阶",这一细节描写的作用', '["\\"一个冬天\\"表明时间之短,破草鞋堆积得超过台阶,说明父亲辛勤劳作,从侧面烘托", "杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼", "本文巧设小标题,通过板块并列式的叙述结构,从不同侧面、多⻆度地展现了陆元", "\\"千丝万缕\\"一词写出了线索之多、陆元九发现问题之艰难,从而衬托了陆元九一丝不"]', '"一个冬天"表明时间之短,破草鞋堆积得超过台阶,说明父亲辛勤劳作,从侧面烘托', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s005-q007', 'exam-chinese-7b-s005', 1, 6, '从内容与结构⻆度分析第3段的作用', '["女孩子愿为\\"我\\"做袜子,这让\\"我\\"深刻感受到当地人⺠的善良和无私奉献。\\"我\\"意识", "内容上,补充交代了父亲执着地修台阶的深层原因。结构上,为下文写父亲辛苦备", "傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄", "本文巧设小标题,通过板块并列式的叙述结构,从不同侧面、多⻆度地展现了陆元"]', '内容上,补充交代了父亲执着地修台阶的深层原因。结构上,为下文写父亲辛苦备', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s005-q008', 'exam-chinese-7b-s005', 1, 7, '问题导思——卖油翁为何能"徐以杓酌油沥之,自钱孔入,而钱不湿"?', '["示例:100分才及格。理由:这句话是中国航天界流传甚广的一句\\"名言\\",最能体现", "傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄", "它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天", "卖油翁之所以能\\"徐以杓酌油沥之,自钱孔入,而钱不湿\\",是因为他⻓期在这个动作"]', '卖油翁之所以能"徐以杓酌油沥之,自钱孔入,而钱不湿",是因为他⻓期在这个动作', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q009', 'exam-chinese-7b-s005', 1, 8, '** 根据语境,在下面句子的横线处填入最恰当的词语是', '["示例:以天下为己任,发奋苦读;为祖国变强盛,毕生奉献。", "它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天", "B(\\"杏林春满\\"讲述的是医者董奉治病救人的故事,与\\"孝亲敬老\\"的主题无关。)", "A(开发)"]', 'A(开发)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q010', 'exam-chinese-7b-s005', 1, 9, '** 下列对弄岗村生态文旅发展的理解,不正确的一项是', '["示例:以天下为己任,发奋苦读;为祖国变强盛,毕生奉献。", "D", "杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼", "A(开发)"]', 'D', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q011', 'exam-chinese-7b-s005', 1, 10, '** 语段中画波浪线的句子有一处语序不当,请指出并修改', '["杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼", "卖油翁之所以能\\"徐以杓酌油沥之,自钱孔入,而钱不湿\\",是因为他⻓期在这个动作", "女孩子愿为\\"我\\"做袜子,这让\\"我\\"深刻感受到当地人⺠的善良和无私奉献。\\"我\\"意识", "昔日以捕⻦维生的村⺠,如今变身护⻦迎客的\\"⻦人\\"。"]', '昔日以捕⻦维生的村⺠,如今变身护⻦迎客的"⻦人"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q012', 'exam-chinese-7b-s005', 1, 11, '** 请为下面的句子选择最恰当的关联词', '["A", "A(开发)", "示例:100分才及格。理由:这句话是中国航天界流传甚广的一句\\"名言\\",最能体现", "示例:以天下为己任,发奋苦读;为祖国变强盛,毕生奉献。"]', 'A', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q013', 'exam-chinese-7b-s005', 1, 12, '** 孝是中华⺠族的传统美德。下列不符合"孝亲敬老"主题的故事是', '["B(\\"杏林春满\\"讲述的是医者董奉治病救人的故事,与\\"孝亲敬老\\"的主题无关。)", "它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天", "A(开发)", "女孩子愿为\\"我\\"做袜子,这让\\"我\\"深刻感受到当地人⺠的善良和无私奉献。\\"我\\"意识"]', 'B("杏林春满"讲述的是医者董奉治病救人的故事,与"孝亲敬老"的主题无关。)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q014', 'exam-chinese-7b-s005', 1, 13, '** 《驿路梨花》一文引用"驿路梨花处处开"这句诗有什么作用?', '["傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄", "既指在边疆驿路上处处盛开的梨花,又象征着到处都有学习雷锋、助人为乐的人。", "\\"一个冬天\\"表明时间之短,破草鞋堆积得超过台阶,说明父亲辛勤劳作,从侧面烘托", "杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼"]', '既指在边疆驿路上处处盛开的梨花,又象征着到处都有学习雷锋、助人为乐的人。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s005-q015', 'exam-chinese-7b-s005', 1, 14, '** 阅读材料,概括主要内容', '["年轻人\\"词穷\\"现象尤为突出,语言表达习惯发生了巨大变化。", "傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄", "它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天", "杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼"]', '年轻人"词穷"现象尤为突出,语言表达习惯发生了巨大变化。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s005-q016', 'exam-chinese-7b-s005', 1, 15, '** 改写句子', '["它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天", "杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼", "卖油翁之所以能\\"徐以杓酌油沥之,自钱孔入,而钱不湿\\",是因为他⻓期在这个动作", "昔日以捕⻦维生的村⺠,如今变身护⻦迎客的\\"⻦人\\"。"]', '它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q017', 'exam-chinese-7b-s005', 1, 16, '** 拟写座右铭', '["昔日以捕⻦维生的村⺠,如今变身护⻦迎客的\\"⻦人\\"。", "示例:以天下为己任,发奋苦读;为祖国变强盛,毕生奉献。", "傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄", "B(\\"杏林春满\\"讲述的是医者董奉治病救人的故事,与\\"孝亲敬老\\"的主题无关。)"]', '示例:以天下为己任,发奋苦读;为祖国变强盛,毕生奉献。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q019', 'exam-chinese-7b-s005', 1, 17, '圈出下列词语中的错别字并改正
傲游 严瑾 慨率 五脏六俯 千均重负 惊心动魂', '["傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄", "杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼", "昔日以捕⻦维生的村⺠,如今变身护⻦迎客的\\"⻦人\\"。", "它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天"]', '傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q022', 'exam-chinese-7b-s005', 1, 19, '从选文中可以看出,杨利伟有哪些优秀品质?', '["杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼", "卖油翁之所以能\\"徐以杓酌油沥之,自钱孔入,而钱不湿\\",是因为他⻓期在这个动作", "B(\\"杏林春满\\"讲述的是医者董奉治病救人的故事,与\\"孝亲敬老\\"的主题无关。)", "示例:100分才及格。理由:这句话是中国航天界流传甚广的一句\\"名言\\",最能体现"]', '杨利伟英勇无畏、敢于探索、不怕牺牲、求实严谨、无私奉献、沉着稳重、坚毅拼', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s005-q023', 'exam-chinese-7b-s005', 1, 20, '本文在结构上有什么特点?这样写有什么好处?', '["A(开发)", "既指在边疆驿路上处处盛开的梨花,又象征着到处都有学习雷锋、助人为乐的人。", "本文巧设小标题,通过板块并列式的叙述结构,从不同侧面、多⻆度地展现了陆元", "\\"千丝万缕\\"一词写出了线索之多、陆元九发现问题之艰难,从而衬托了陆元九一丝不"]', '本文巧设小标题,通过板块并列式的叙述结构,从不同侧面、多⻆度地展现了陆元', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s005-q024', 'exam-chinese-7b-s005', 1, 21, '从分析加点词语的表达效果的⻆度赏析第4段画线的语句', '["\\"千丝万缕\\"一词写出了线索之多、陆元九发现问题之艰难,从而衬托了陆元九一丝不", "内容上,补充交代了父亲执着地修台阶的深层原因。结构上,为下文写父亲辛苦备", "卖油翁之所以能\\"徐以杓酌油沥之,自钱孔入,而钱不湿\\",是因为他⻓期在这个动作", "它不是开在阳春三月,而是开在寒冬腊月;它不是在花坛暖房里开放,而是在冰天"]', '"千丝万缕"一词写出了线索之多、陆元九发现问题之艰难,从而衬托了陆元九一丝不', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s005-q025', 'exam-chinese-7b-s005', 1, 22, '从文章中选择一句话,将本文的标题补充完整并简要说明理由', '["示例:100分才及格。理由:这句话是中国航天界流传甚广的一句\\"名言\\",最能体现", "傲→遨 瑾→谨 慨→概 俯→腑 均→钧 魂→魄", "卖油翁之所以能\\"徐以杓酌油沥之,自钱孔入,而钱不湿\\",是因为他⻓期在这个动作", "昔日以捕⻦维生的村⺠,如今变身护⻦迎客的\\"⻦人\\"。"]', '示例:100分才及格。理由:这句话是中国航天界流传甚广的一句"名言",最能体现', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 6 (19 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s006-q001', 'exam-chinese-7b-s006', 1, 1, '陆元九作为我国航天事业的重要开拓者之一,他身上有哪些精神值得我们学习?', '["C 【解析】A.应为\\"建立和完善\\";B.\\"培养......水平\\"搭配不当;D.应删掉\\"使\\"。", "\\"蛟⻰\\"号第18次下潜任务圆满完成。", "1开拓创新、不断探索的精神。2热爱祖国、无私奉献的精神。3踏实、严谨的科", "示例:\\"天问\\"探火,让我们跨越星际,追寻火星的踪迹;\\"嫦娥\\"奔月,让我们⻜天揽"]', '1开拓创新、不断探索的精神。2热爱祖国、无私奉献的精神。3踏实、严谨的科', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q002', 'exam-chinese-7b-s006', 1, 2, '圈出下列词语中的错别字并改正
莫然( ) 嘱目( ) 弘图( ) 会声会色( ) 淋漓尽至( ) 愁躇满志( ) 披
波斩浪( )', '["中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "B 【解析】A.中顿号应改为逗号;C.中问号应在双引号里面;D.中第一个逗号应改", "蓦 瞩 宏 绘 致 踌 劈", "D(53214)"]', '蓦 瞩 宏 绘 致 踌 劈', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q004', 'exam-chinese-7b-s006', 1, 4, '本文作者是_________(人名),山东德州人。其报告文学作品《第四极——中国"蛟⻰"号', '["策略:进行周密严格的探测,在确认具备试验条件后,他们决定按时下潜。心态:", "C 【解析】A.\\"全波段\\"有误;B.\\"嫦娥二号\\"不能标志\\"我国探月工程第三步的实施\\";", "C 【解析】运用了对比的修辞手法,而非\\"夸张\\"。", "许晨"]', '许晨', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q005', 'exam-chinese-7b-s006', 1, 5, '子轩搜集了"蛟⻰"号的相关新闻,请帮他拟一个标题', '["\\"蛟⻰\\"号第18次下潜任务圆满完成。", "1开拓创新、不断探索的精神。2热爱祖国、无私奉献的精神。3踏实、严谨的科", "B 【解析】A.中顿号应改为逗号;C.中问号应在双引号里面;D.中第一个逗号应改", "示例:\\"天问\\"探火,让我们跨越星际,追寻火星的踪迹;\\"嫦娥\\"奔月,让我们⻜天揽"]', '"蛟⻰"号第18次下潜任务圆满完成。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q006', 'exam-chinese-7b-s006', 1, 6, '仿照画横线的语句,将空缺处补充完整
"神舟"⻜天,让我们仰望星空,追逐宇宙的奥秘;"蛟⻰"探海,让我们潜入深渊,探寻海洋的
神秘;_________;_________', '["示例:\\"天问\\"探火,让我们跨越星际,追寻火星的踪迹;\\"嫦娥\\"奔月,让我们⻜天揽", "中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "D 【解析】\\"貌合神离\\"与语境不符,应改为\\"心有灵犀\\"。", "D(53214)"]', '示例:"天问"探火,让我们跨越星际,追寻火星的踪迹;"嫦娥"奔月,让我们⻜天揽', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q007', 'exam-chinese-7b-s006', 1, 7, '请仔细观察中国"蛟⻰"号科考标志,写出其构图要素,并说明图形寓意', '["蓦 瞩 宏 绘 致 踌 劈", "中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "1开拓创新、不断探索的精神。2热爱祖国、无私奉献的精神。3踏实、严谨的科", "D(53214)"]', '中国"蛟⻰"号科考标志以"蓝色的大海""蛟⻰""五⻆星""腾⻜的巨⻰"等元素为基础进', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q008', 'exam-chinese-7b-s006', 1, 8, '下列对文章内容的理解与分析不正确的一项是', '["小姑娘困于地心而无法返回地表,但她仍按照原计划努力工作,彰显出她坚强、勇", "C 【解析】A.\\"全波段\\"有误;B.\\"嫦娥二号\\"不能标志\\"我国探月工程第三步的实施\\";", "\\"蛟⻰\\"号第18次下潜任务圆满完成。", "C 【解析】运用了对比的修辞手法,而非\\"夸张\\"。"]', 'C 【解析】运用了对比的修辞手法,而非"夸张"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q009', 'exam-chinese-7b-s006', 1, 9, '结合文章内容,分析"蛟⻰号"海试团队在面对恶劣天气时的应对策略和心态', '["中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "1开拓创新、不断探索的精神。2热爱祖国、无私奉献的精神。3踏实、严谨的科", "\\"蛟⻰\\"号第18次下潜任务圆满完成。", "策略:进行周密严格的探测,在确认具备试验条件后,他们决定按时下潜。心态:"]', '策略:进行周密严格的探测,在确认具备试验条件后,他们决定按时下潜。心态:', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q010', 'exam-chinese-7b-s006', 1, 10, '第4段中的细节描写有何作用?', '["中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "C 【解析】A.应为\\"建立和完善\\";B.\\"培养......水平\\"搭配不当;D.应删掉\\"使\\"。", "细节描写不仅营造了紧张有序的现场氛围,也写出了科学工作者们全神贯注、认真", "C 【解析】A.\\"全波段\\"有误;B.\\"嫦娥二号\\"不能标志\\"我国探月工程第三步的实施\\";"]', '细节描写不仅营造了紧张有序的现场氛围,也写出了科学工作者们全神贯注、认真', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s006-q011', 'exam-chinese-7b-s006', 1, 11, '下列对材料的理解和分析,正确的一项是', '["蓦 瞩 宏 绘 致 踌 劈", "中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "C 【解析】A.\\"全波段\\"有误;B.\\"嫦娥二号\\"不能标志\\"我国探月工程第三步的实施\\";", "示例:\\"天问\\"探火,让我们跨越星际,追寻火星的踪迹;\\"嫦娥\\"奔月,让我们⻜天揽"]', 'C 【解析】A."全波段"有误;B."嫦娥二号"不能标志"我国探月工程第三步的实施";', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q013', 'exam-chinese-7b-s006', 1, 13, '请从以下名称中选取一个,仿照【材料三】中画线句子的内容,用一段话对这个名称
加以阐释。备选名称:"夸父一号" "玉兔号" "⻓征十号"', '["\\"蛟⻰\\"号第18次下潜任务圆满完成。", "D 【解析】\\"貌合神离\\"与语境不符,应改为\\"心有灵犀\\"。", "D(53214)", "示例:\\"夸父一号\\"取自我国的神话故事\\"夸父逐日\\",彰显了中国人探索宇宙的执着精"]', '示例:"夸父一号"取自我国的神话故事"夸父逐日",彰显了中国人探索宇宙的执着精', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s006-q018', 'exam-chinese-7b-s006', 1, 16, '刘慈欣,中国_________', '["中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "B 【解析】A.中顿号应改为逗号;C.中问号应在双引号里面;D.中第一个逗号应改", "科幻", "小姑娘困于地心而无法返回地表,但她仍按照原计划努力工作,彰显出她坚强、勇"]', '科幻', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q019', 'exam-chinese-7b-s006', 1, 17, '下列句中加点词语使用有误的一项是', '["B 【解析】A.中顿号应改为逗号;C.中问号应在双引号里面;D.中第一个逗号应改", "C 【解析】运用了对比的修辞手法,而非\\"夸张\\"。", "策略:进行周密严格的探测,在确认具备试验条件后,他们决定按时下潜。心态:", "D 【解析】\\"貌合神离\\"与语境不符,应改为\\"心有灵犀\\"。"]', 'D 【解析】"貌合神离"与语境不符,应改为"心有灵犀"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q020', 'exam-chinese-7b-s006', 1, 18, '下列句中标点符号使用无误的一项是', '["\\"蛟⻰\\"号第18次下潜任务圆满完成。", "C 【解析】A.\\"全波段\\"有误;B.\\"嫦娥二号\\"不能标志\\"我国探月工程第三步的实施\\";", "B 【解析】A.中顿号应改为逗号;C.中问号应在双引号里面;D.中第一个逗号应改", "小姑娘困于地心而无法返回地表,但她仍按照原计划努力工作,彰显出她坚强、勇"]', 'B 【解析】A.中顿号应改为逗号;C.中问号应在双引号里面;D.中第一个逗号应改', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q021', 'exam-chinese-7b-s006', 1, 19, '下列各项中,没有语病的一项是', '["C 【解析】A.应为\\"建立和完善\\";B.\\"培养......水平\\"搭配不当;D.应删掉\\"使\\"。", "策略:进行周密严格的探测,在确认具备试验条件后,他们决定按时下潜。心态:", "中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "示例:\\"天问\\"探火,让我们跨越星际,追寻火星的踪迹;\\"嫦娥\\"奔月,让我们⻜天揽"]', 'C 【解析】A.应为"建立和完善";B."培养......水平"搭配不当;D.应删掉"使"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q022', 'exam-chinese-7b-s006', 1, 20, '为下面语句排序,最合理的一项是', '["C 【解析】A.应为\\"建立和完善\\";B.\\"培养......水平\\"搭配不当;D.应删掉\\"使\\"。", "B 【解析】A.中顿号应改为逗号;C.中问号应在双引号里面;D.中第一个逗号应改", "中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "D(53214)"]', 'D(53214)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s006-q023', 'exam-chinese-7b-s006', 1, 21, '这篇科幻小说有一明一暗两条线索,请根据文章内容填写表格
明线:地点_________,事件"我"带着她的"眼睛"一起游历。暗线:地点"落日六号",事件_________', '["C 【解析】A.应为\\"建立和完善\\";B.\\"培养......水平\\"搭配不当;D.应删掉\\"使\\"。", "1开拓创新、不断探索的精神。2热爱祖国、无私奉献的精神。3踏实、严谨的科", "C 【解析】A.\\"全波段\\"有误;B.\\"嫦娥二号\\"不能标志\\"我国探月工程第三步的实施\\";", "1草原 2小姑娘独自按研究计划进行地心探测工作。"]', '1草原 2小姑娘独自按研究计划进行地心探测工作。', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s006-q024', 'exam-chinese-7b-s006', 1, 22, '伏笔指前文看似无关紧要的事或物,对后文将要呈现的人物或事件预先做的某种提示
或暗示。请你找到文中的一处伏笔,并具体分析其表达效果。', '["C 【解析】运用了对比的修辞手法,而非\\"夸张\\"。", "伏笔:前文中,当\\"我\\"说\\"同你周围的太空比起来,这草原太小了\\"时,小姑娘\\"沉默", "C 【解析】A.应为\\"建立和完善\\";B.\\"培养......水平\\"搭配不当;D.应删掉\\"使\\"。", "策略:进行周密严格的探测,在确认具备试验条件后,他们决定按时下潜。心态:"]', '伏笔:前文中,当"我"说"同你周围的太空比起来,这草原太小了"时,小姑娘"沉默', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s006-q025', 'exam-chinese-7b-s006', 1, 23, '从选文最后一段中,你可以看出小姑娘怎样的性格特点?', '["C 【解析】运用了对比的修辞手法,而非\\"夸张\\"。", "中国\\"蛟⻰\\"号科考标志以\\"蓝色的大海\\"\\"蛟⻰\\"\\"五⻆星\\"\\"腾⻜的巨⻰\\"等元素为基础进", "小姑娘困于地心而无法返回地表,但她仍按照原计划努力工作,彰显出她坚强、勇", "C 【解析】A.应为\\"建立和完善\\";B.\\"培养......水平\\"搭配不当;D.应删掉\\"使\\"。"]', '小姑娘困于地心而无法返回地表,但她仍按照原计划努力工作,彰显出她坚强、勇', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 7 (16 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s007-q001', 'exam-chinese-7b-s007', 1, 1, '下列对《梦之海》(节选)文章内容理解不正确的一项是', '["C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是\\"整个过程居", "\\"求\\"是渴求,\\"访\\"是咨询、征求意⻅,两个字写出了汉文帝求贤时的迫切。", "二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思", "A 【解析】B.若/印/数十百千本;C.用讫/再火/令药镕;D.其印/为予群从/所得。"]', 'C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是"整个过程居', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q004', 'exam-chinese-7b-s007', 1, 3, '解释下列句子中加点词的含义', '["C 【解析】这两句诗从字面上看似乎是批评歌女,实际上是诗人借晚唐国事衰微、", "示例:印刷术和造纸术是我国古代劳动人⺠的智慧结晶,为人类的进步、科技的发", "印:1印刷 2字模;帖:1动词,标记 2名词,标签;就:1靠近 2完成;", "A 【解析】\\"先抑后扬\\"说法错误,应是\\"先扬后抑\\"。"]', '印:1印刷 2字模;帖:1动词,标记 2名词,标签;就:1靠近 2完成;', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q005', 'exam-chinese-7b-s007', 1, 4, '概括颜冬的心路历程,填写表格
| 情节 | 颜冬的感受 |
|------|-----------|
| 低温艺术家出现并展示其非凡的冷冻能力。 | 1_________
| 2_________', '["二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思", "\\"求\\"是渴求,\\"访\\"是咨询、征求意⻅,两个字写出了汉文帝求贤时的迫切。", "1惊讶和好奇。2低温艺术家\\"创作\\"出巨大的冰块并将其送入地球轨道,形成壮丽的", "D 【解析】因为天下人都认可、使用蔡伦做的这种纸,所以将其称为\\"蔡侯纸\\"。"]', '1惊讶和好奇。2低温艺术家"创作"出巨大的冰块并将其送入地球轨道,形成壮丽的', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s007-q006', 'exam-chinese-7b-s007', 1, 5, '科幻作品的特点之一在于"经以科学,纬以人文",请结合文本分析这一特点。', '["A 【解析】\\"先抑后扬\\"说法错误,应是\\"先扬后抑\\"。", "《梦之海》以科学想象和人文关怀构建奇幻的科幻世界。科学性上,低温艺术家冻结", "示例:印刷术和造纸术是我国古代劳动人⺠的智慧结晶,为人类的进步、科技的发", "C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是\\"整个过程居"]', '《梦之海》以科学想象和人文关怀构建奇幻的科幻世界。科学性上,低温艺术家冻结', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q011', 'exam-chinese-7b-s007', 1, 9, '下列句子朗读节奏的划分正确的一项是
A.有/奇字/素无备者 B.若/印数/十百千本 C.用讫/再火令/药镕 D.其印为/予群/从所得', '["《梦之海》以科学想象和人文关怀构建奇幻的科幻世界。科学性上,低温艺术家冻结", "C 【解析】A.动词,完成/动词,进行;B.副词,另外/代词,我;C.都是介词,用;", "A 【解析】B.若/印/数十百千本;C.用讫/再火/令药镕;D.其印/为予群从/所得。", "示例:印刷术和造纸术是我国古代劳动人⺠的智慧结晶,为人类的进步、科技的发"]', 'A 【解析】B.若/印/数十百千本;C.用讫/再火/令药镕;D.其印/为予群从/所得。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q012', 'exam-chinese-7b-s007', 1, 10, '下列相关文学文化常识的表述错误的一项是', '["二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思", "\\"犹\\"字表示\\"还,尚且\\"的意思。表面是对歌女不顾时局安危、依旧演奏靡靡之音的埋", "1烟笼寒水月笼沙 夜泊秦淮近酒家 3李商隐《贾生》 4⻘草池塘处处蛙 鉴", "C 【解析】毕昇首创活字印刷术,与指南针、造纸术、火药并称为我国\\"古代四大发"]', 'C 【解析】毕昇首创活字印刷术,与指南针、造纸术、火药并称为我国"古代四大发', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q015', 'exam-chinese-7b-s007', 1, 13, '本文有些语句用形象的语言介绍了活字印刷的特点,请找出一处,仿照示例加以说明', '["示例一:\\"字平如砥\\",写出了(所有排在铁板上的)活字平整的特点。示例二:\\"瞬", "二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思", "C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是\\"整个过程居", "A 【解析】\\"先抑后扬\\"说法错误,应是\\"先扬后抑\\"。"]', '示例一:"字平如砥",写出了(所有排在铁板上的)活字平整的特点。示例二:"瞬', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q016', 'exam-chinese-7b-s007', 1, 14, '下列各组句子中,加点词语的意思和用法相同的一项是', '["动词,完成/动词,进行;", "副词,另外/代词,我;", "都是介词,用;", "介词,被/动词,成为。"]', '都是介词,用;', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q017', 'exam-chinese-7b-s007', 1, 15, '下列对【甲】【乙】两文的理解分析,有误的一项是', '["D 【解析】因为天下人都认可、使用蔡伦做的这种纸,所以将其称为\\"蔡侯纸\\"。", "二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思", "1烟笼寒水月笼沙 夜泊秦淮近酒家 3李商隐《贾生》 4⻘草池塘处处蛙 鉴", "C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是\\"整个过程居"]', 'D 【解析】因为天下人都认可、使用蔡伦做的这种纸,所以将其称为"蔡侯纸"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q019', 'exam-chinese-7b-s007', 1, 17, '结合【甲】【乙】两文的内容,说说毕昇与蔡伦有哪些共同点', '["\\"犹\\"字表示\\"还,尚且\\"的意思。表面是对歌女不顾时局安危、依旧演奏靡靡之音的埋", "C 【解析】A.动词,完成/动词,进行;B.副词,另外/代词,我;C.都是介词,用;", "二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思", "C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是\\"整个过程居"]', '二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q020', 'exam-chinese-7b-s007', 1, 18, '印刷术和造纸术是我国古代四大发明中的两大发明,读了两篇选文后,你有何感悟?', '["印:1印刷 2字模;帖:1动词,标记 2名词,标签;就:1靠近 2完成;", "示例:印刷术和造纸术是我国古代劳动人⺠的智慧结晶,为人类的进步、科技的发", "1烟笼寒水月笼沙 夜泊秦淮近酒家 3李商隐《贾生》 4⻘草池塘处处蛙 鉴", "C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是\\"整个过程居"]', '示例:印刷术和造纸术是我国古代劳动人⺠的智慧结晶,为人类的进步、科技的发', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q021', 'exam-chinese-7b-s007', 1, 19, '请按要求补充诗句
1月亮意象:_________,_________
3_________(出处)4⻩梅时节家家雨,_________
出一山拦。(鉴赏:_________', '["C 【解析】原文中描述低温艺术家创作的冰块上升过程并不迅速,而是\\"整个过程居", "二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思", "1烟笼寒水月笼沙 夜泊秦淮近酒家 3李商隐《贾生》 4⻘草池塘处处蛙 鉴", "印:1印刷 2字模;帖:1动词,标记 2名词,标签;就:1靠近 2完成;"]', '1烟笼寒水月笼沙 夜泊秦淮近酒家 3李商隐《贾生》 4⻘草池塘处处蛙 鉴', '', 2, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q022', 'exam-chinese-7b-s007', 1, 20, '下列对这首诗的理解和分析,不正确的一项是', '["C 【解析】这两句诗从字面上看似乎是批评歌女,实际上是诗人借晚唐国事衰微、", "《梦之海》以科学想象和人文关怀构建奇幻的科幻世界。科学性上,低温艺术家冻结", "C 【解析】A.动词,完成/动词,进行;B.副词,另外/代词,我;C.都是介词,用;", "A 【解析】\\"先抑后扬\\"说法错误,应是\\"先扬后抑\\"。"]', 'C 【解析】这两句诗从字面上看似乎是批评歌女,实际上是诗人借晚唐国事衰微、', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q023', 'exam-chinese-7b-s007', 1, 21, '"隔江犹唱后庭花"中的"犹"表达什么意思?请结合诗歌内容简要分析。', '["D 【解析】因为天下人都认可、使用蔡伦做的这种纸,所以将其称为\\"蔡侯纸\\"。", "A 【解析】\\"先抑后扬\\"说法错误,应是\\"先扬后抑\\"。", "C 【解析】A.动词,完成/动词,进行;B.副词,另外/代词,我;C.都是介词,用;", "\\"犹\\"字表示\\"还,尚且\\"的意思。表面是对歌女不顾时局安危、依旧演奏靡靡之音的埋"]', '"犹"字表示"还,尚且"的意思。表面是对歌女不顾时局安危、依旧演奏靡靡之音的埋', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q024', 'exam-chinese-7b-s007', 1, 22, '下列对诗歌的理解和分析,不正确的一项是', '["A 【解析】\\"先抑后扬\\"说法错误,应是\\"先扬后抑\\"。", "印:1印刷 2字模;帖:1动词,标记 2名词,标签;就:1靠近 2完成;", "示例一:\\"字平如砥\\",写出了(所有排在铁板上的)活字平整的特点。示例二:\\"瞬", "1烟笼寒水月笼沙 夜泊秦淮近酒家 3李商隐《贾生》 4⻘草池塘处处蛙 鉴"]', 'A 【解析】"先抑后扬"说法错误,应是"先扬后抑"。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s007-q025', 'exam-chinese-7b-s007', 1, 23, '从炼字的⻆度赏析第一句中"求""访"两个字', '["C 【解析】这两句诗从字面上看似乎是批评歌女,实际上是诗人借晚唐国事衰微、", "《梦之海》以科学想象和人文关怀构建奇幻的科幻世界。科学性上,低温艺术家冻结", "\\"求\\"是渴求,\\"访\\"是咨询、征求意⻅,两个字写出了汉文帝求贤时的迫切。", "二人均善于思考、勇于创新。毕昇针对雕版印刷术效率低、不易修改的缺陷进行思"]', '"求"是渴求,"访"是咨询、征求意⻅,两个字写出了汉文帝求贤时的迫切。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 8 (48 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s008-q001', 'exam-chinese-7b-s008', 1, 1, '下列对诗歌的理解和分析不正确的一项是', '["C 【解析】运用的是拟人的修辞手法,一\\"放\\"一\\"拦\\"将山拟人化,而不是夸张。", "B 【解析】\\"可歌可泣\\"意思是值得歌颂,使人感动得流泪,与前面\\"生死存亡的关键", "B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "B 【解析】据材料一第1段可知,相关调查的对象并非全国各地的⻘少年。"]', 'C 【解析】运用的是拟人的修辞手法,一"放"一"拦"将山拟人化,而不是夸张。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q002', 'exam-chinese-7b-s008', 1, 2, '科技节上,小文想把这首诗作为自己追逐科研梦想的箴言。请结合诗歌内容,简要概
括小文同学把本首诗作为箴言的原因。', '["B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春", "示例:小文想勉励自己:科研道路如同行山路,无数艰难险阻如山拦在路前。不能", "示例:1积极参与校园榜样教育活动。2积极向榜样学习,参加有益的社会活动,"]', '示例:小文想勉励自己:科研道路如同行山路,无数艰难险阻如山拦在路前。不能', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q003', 'exam-chinese-7b-s008', 1, 3, '古诗文默写
1当窗理云鬓,_________(《木兰诗》)2_________,弹琴复⻓啸(王维《竹里馆》)3_________
人不起故园情(李白《春夜洛城闻笛》)4_________,_________(韩愈《晚春》珍惜光阴,不失时
机)5苔痕上阶绿,_________(刘禹锡《陋室铭》)6_________,_________(杜牧《泊秦淮》借古讽
今,心忧国家)7山重水复疑无路,_________(陆游《游山西村》)8有约不来过夜半,_________
(赵师秀《约客》)9_________,_________

请对"闲敲棋子落灯花"进行简要赏析', '["示例:小文想勉励自己:科研道路如同行山路,无数艰难险阻如山拦在路前。不能", "C 【解析】\\"鞠躬尽瘁\\"意思是小心谨慎,贡献出全部精力,与下文\\"为人⺠做事\\"语境", "B 【解析】据材料一第1段可知,相关调查的对象并非全国各地的⻘少年。", "\\"敲\\"字写明诗人约客而客人久久未至,诗人在棋盘上轻轻敲打棋子,将⻓⻓的灯花震"]', '"敲"字写明诗人约客而客人久久未至,诗人在棋盘上轻轻敲打棋子,将⻓⻓的灯花震', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s008-q004', 'exam-chinese-7b-s008', 1, 4, '两诗结尾均写到了"后庭花",两者的含义是否一样?【甲】《泊秦淮》【乙】《金陵怀
古》', '["示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春", "C 【解析】运用的是拟人的修辞手法,一\\"放\\"一\\"拦\\"将山拟人化,而不是夸张。", "两诗结尾的\\"后庭花\\"含义并不完全相同。【甲】诗中的\\"后庭花\\"借指商女所唱,暗讽", "1\\"望舒\\"是驾⻋女神,也指代月亮,既贴合月球⻋的内涵,也寄托了中华儿女世代的"]', '两诗结尾的"后庭花"含义并不完全相同。【甲】诗中的"后庭花"借指商女所唱,暗讽', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q007', 'exam-chinese-7b-s008', 1, 6, '填入画横线处最恰当的成语
A.鲜为人知 B.锋芒毕露 C.鞠躬尽瘁 D.气冲斗牛', '["1\\"望舒\\"是驾⻋女神,也指代月亮,既贴合月球⻋的内涵,也寄托了中华儿女世代的", "C 【解析】运用的是拟人的修辞手法,一\\"放\\"一\\"拦\\"将山拟人化,而不是夸张。", "B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "C 【解析】\\"鞠躬尽瘁\\"意思是小心谨慎,贡献出全部精力,与下文\\"为人⺠做事\\"语境"]', 'C 【解析】"鞠躬尽瘁"意思是小心谨慎,贡献出全部精力,与下文"为人⺠做事"语境', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q008', 'exam-chinese-7b-s008', 1, 7, '根据资料夹信息,介绍"踏⻘"这项活动', '["C 【解析】\\"鞠躬尽瘁\\"意思是小心谨慎,贡献出全部精力,与下文\\"为人⺠做事\\"语境", "B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春", "示例:《基石》海报中的\\"钉子\\"象征着继承雷锋精神的中国特色社会主义的建设者"]', '示例:踏⻘又叫"春游",古时亦有"探春""寻春"等称谓。它源于远古农耕祭祀的迎春', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q009-sub1', 'exam-chinese-7b-s008', 2, 8, '1造化钟神秀,_________ 2⻩梅时节家家雨,（略） 3出淤泥而不染,（略）', NULL, '1阴阳割昏晓 2⻘草池塘处处蛙 3濯清涟而不妖 4隔江犹唱后庭花 5化作', '', 2, '', 0, NULL, NULL, 'recitation', '1造化钟神秀,'),
('exam-chinese-7b-s008-q009-sub2', 'exam-chinese-7b-s008', 2, 9, '1造化钟神秀,（略） 2⻩梅时节家家雨,_________ 3出淤泥而不染,（略）', NULL, '春泥更护花 6独怆然而涕下 7惟吾德馨 8山重水复疑无路,柳暗花明又一村 10政', '', 2, '', 0, NULL, NULL, 'recitation', '1造化钟神秀,_________ 2⻩梅时节家家雨,'),
('exam-chinese-7b-s008-q009-sub3', 'exam-chinese-7b-s008', 2, 10, '1造化钟神秀,（略） 2⻩梅时节家家雨,（略） 3出淤泥而不染,_________', NULL, '入万山围子里', '', 2, '', 0, NULL, NULL, 'recitation', '1造化钟神秀,_________ 2⻩梅时节家家雨,_________ 3出淤泥而不染,'),
('exam-chinese-7b-s008-q009-sub4', 'exam-chinese-7b-s008', 2, 11, '亡国恨,_________ 5落红不是无情物,（略） 6念天地之悠悠,（略）', NULL, '巩固训练(二)', '', 2, '', 0, NULL, NULL, 'recitation', '亡国恨,'),
('exam-chinese-7b-s008-q009-sub5', 'exam-chinese-7b-s008', 2, 12, '亡国恨,（略） 5落红不是无情物,_________ 6念天地之悠悠,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '亡国恨,_________ 5落红不是无情物,'),
('exam-chinese-7b-s008-q009-sub6', 'exam-chinese-7b-s008', 2, 13, '亡国恨,（略） 5落红不是无情物,（略） 6念天地之悠悠,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '亡国恨,_________ 5落红不是无情物,_________ 6念天地之悠悠,'),
('exam-chinese-7b-s008-q009-sub7', 'exam-chinese-7b-s008', 2, 14, '_________ 8（略）,（略）(《游山西村》道出世间事物消⻓变化的哲理) 10（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '亡国恨,_________ 5落红不是无情物,_________ 6念天地之悠悠,_________'),
('exam-chinese-7b-s008-q009-sub8', 'exam-chinese-7b-s008', 2, 15, '（略） 8_________,（略）(《游山西村》道出世间事物消⻓变化的哲理) 10（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '_________ 8'),
('exam-chinese-7b-s008-q009-sub9', 'exam-chinese-7b-s008', 2, 16, '（略） 8（略）,_________(《游山西村》道出世间事物消⻓变化的哲理) 10（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '_________ 8_________,'),
('exam-chinese-7b-s008-q009-sub10', 'exam-chinese-7b-s008', 2, 17, '（略） 8（略）,（略）(《游山西村》道出世间事物消⻓变化的哲理) 10_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '_________ 8_________,_________(《游山西村》道出世间事物消⻓变化的哲理) 10'),
('exam-chinese-7b-s008-q011', 'exam-chinese-7b-s008', 1, 18, '填入画横线处最恰当的成语
A.目不窥园 B.可歌可泣 C.当之无愧 D.沥尽心血', '["B 【解析】\\"可歌可泣\\"意思是值得歌颂,使人感动得流泪,与前面\\"生死存亡的关键", "\\"华盖\\"使得月球⻋看起来更加美观、典雅;有利于铺设太阳能电池;为航天员遮挡强", "C 【解析】\\"鞠躬尽瘁\\"意思是小心谨慎,贡献出全部精力,与下文\\"为人⺠做事\\"语境", "示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春"]', 'B 【解析】"可歌可泣"意思是值得歌颂,使人感动得流泪,与前面"生死存亡的关键', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q013', 'exam-chinese-7b-s008', 1, 20, '根据资料夹信息,介绍红军过的草地', '["示例:红军过的草地主要是现在的川西北若尔盖地区,位于⻘藏高原与四川盆地的", "示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春", "两诗结尾的\\"后庭花\\"含义并不完全相同。【甲】诗中的\\"后庭花\\"借指商女所唱,暗讽", "C 【解析】\\"鞠躬尽瘁\\"意思是小心谨慎,贡献出全部精力,与下文\\"为人⺠做事\\"语境"]', '示例:红军过的草地主要是现在的川西北若尔盖地区,位于⻘藏高原与四川盆地的', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q014-sub1', 'exam-chinese-7b-s008', 2, 21, '1曹操《观沧海》:_________,若出其里 2⻢致远《天净沙·秋思》:夕阳西下,（略）', NULL, '1星汉灿烂 2断肠人在天涯 3正是江南好⻛景,落花时节又逢君 4遥怜故园', '', 2, '', 0, NULL, NULL, 'recitation', '1曹操《观沧海》:'),
('exam-chinese-7b-s008-q014-sub2', 'exam-chinese-7b-s008', 2, 22, '1曹操《观沧海》:（略）,若出其里 2⻢致远《天净沙·秋思》:夕阳西下,_________', NULL, '菊,应傍战场开 5回乐烽前沙似雪,受降城外月如霜 6峨眉山月半轮秋,影入平羌江', '', 2, '', 0, NULL, NULL, 'recitation', '1曹操《观沧海》:_________,若出其里 2⻢致远《天净沙·秋思》:夕阳西下,'),
('exam-chinese-7b-s008-q014-sub3', 'exam-chinese-7b-s008', 2, 23, '《江南逢李龟年》借花传达个人身世之悲:_________,（略）', NULL, '水流', '', 2, '', 0, NULL, NULL, 'recitation', '《江南逢李龟年》借花传达个人身世之悲:'),
('exam-chinese-7b-s008-q014-sub4', 'exam-chinese-7b-s008', 2, 24, '《江南逢李龟年》借花传达个人身世之悲:（略）,_________', NULL, '巩固训练(三)', '', 2, '', 0, NULL, NULL, 'recitation', '《江南逢李龟年》借花传达个人身世之悲:_________,'),
('exam-chinese-7b-s008-q014-sub5', 'exam-chinese-7b-s008', 2, 25, '借花寄托思乡之情、忧⺠之意:_________,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '借花寄托思乡之情、忧⺠之意:'),
('exam-chinese-7b-s008-q014-sub6', 'exam-chinese-7b-s008', 2, 26, '借花寄托思乡之情、忧⺠之意:（略）,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '借花寄托思乡之情、忧⺠之意:_________,'),
('exam-chinese-7b-s008-q014-sub7', 'exam-chinese-7b-s008', 2, 27, '如霜:_________,（略） 6李白《峨眉山月歌》⻘山高峻,明月有情:（略）,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '如霜:'),
('exam-chinese-7b-s008-q014-sub8', 'exam-chinese-7b-s008', 2, 28, '如霜:（略）,_________ 6李白《峨眉山月歌》⻘山高峻,明月有情:（略）,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '如霜:_________,'),
('exam-chinese-7b-s008-q014-sub9', 'exam-chinese-7b-s008', 2, 29, '如霜:（略）,（略） 6李白《峨眉山月歌》⻘山高峻,明月有情:_________,（略）', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '如霜:_________,_________ 6李白《峨眉山月歌》⻘山高峻,明月有情:'),
('exam-chinese-7b-s008-q014-sub10', 'exam-chinese-7b-s008', 2, 30, '如霜:（略）,（略） 6李白《峨眉山月歌》⻘山高峻,明月有情:（略）,_________', NULL, '', '', 2, '', 0, NULL, NULL, 'recitation', '如霜:_________,_________ 6李白《峨眉山月歌》⻘山高峻,明月有情:_________,'),
('exam-chinese-7b-s008-q017', 'exam-chinese-7b-s008', 1, 32, 'A、B、C三处选词填空(备选:家喻戶晓、不以为然、气冲斗牛、微不足道、坚韧不
拔)', '["A.微不足道 B.坚韧不拔 C.家喻戶晓", "B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "C 【解析】运用的是拟人的修辞手法,一\\"放\\"一\\"拦\\"将山拟人化,而不是夸张。", "示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春"]', 'A.微不足道 B.坚韧不拔 C.家喻戶晓', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q018', 'exam-chinese-7b-s008', 1, 33, '根据"雷锋精神"的内涵,解读《螺丝钉》海报的寓意', '["示例:《基石》海报中的\\"钉子\\"象征着继承雷锋精神的中国特色社会主义的建设者", "\\"华盖\\"使得月球⻋看起来更加美观、典雅;有利于铺设太阳能电池;为航天员遮挡强", "C 【解析】运用的是拟人的修辞手法,一\\"放\\"一\\"拦\\"将山拟人化,而不是夸张。", "B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。"]', '示例:《基石》海报中的"钉子"象征着继承雷锋精神的中国特色社会主义的建设者', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q019-sub1', 'exam-chinese-7b-s008', 2, 34, '1当窗理云鬓,_________(《木兰诗》)2（略）,弹琴复⻓啸(王维《竹里馆》)3（略）', NULL, '1对镜帖花⻩ 2独坐幽篁里 3此夜曲中闻折柳 4杨花榆荚无才思,惟解漫天', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '1当窗理云鬓,'),
('exam-chinese-7b-s008-q019-sub2', 'exam-chinese-7b-s008', 2, 35, '1当窗理云鬓,（略）(《木兰诗》)2_________,弹琴复⻓啸(王维《竹里馆》)3（略）', NULL, '作雪⻜ 5草色入帘⻘ 6商女不知亡国恨,隔江犹唱后庭花 7柳暗花明又一村 8闲', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '1当窗理云鬓,_________(《木兰诗》)2'),
('exam-chinese-7b-s008-q019-sub3', 'exam-chinese-7b-s008', 2, 36, '1当窗理云鬓,（略）(《木兰诗》)2（略）,弹琴复⻓啸(王维《竹里馆》)3_________', NULL, '敲棋子落灯花 9落红不是无情物,化作春泥更护花', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '1当窗理云鬓,_________(《木兰诗》)2_________,弹琴复⻓啸(王维《竹里馆》)3'),
('exam-chinese-7b-s008-q019-sub4', 'exam-chinese-7b-s008', 2, 37, '人不起故园情(李白《春夜洛城闻笛》)4_________,（略）(韩愈《晚春》珍惜光阴,不失时', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '人不起故园情(李白《春夜洛城闻笛》)4'),
('exam-chinese-7b-s008-q019-sub5', 'exam-chinese-7b-s008', 2, 38, '人不起故园情(李白《春夜洛城闻笛》)4（略）,_________(韩愈《晚春》珍惜光阴,不失时', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '人不起故园情(李白《春夜洛城闻笛》)4_________,'),
('exam-chinese-7b-s008-q019-sub6', 'exam-chinese-7b-s008', 2, 39, '机)5苔痕上阶绿,_________(刘禹锡《陋室铭》)6（略）,（略）(杜牧《泊秦淮》借古讽', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '机)5苔痕上阶绿,'),
('exam-chinese-7b-s008-q019-sub7', 'exam-chinese-7b-s008', 2, 40, '机)5苔痕上阶绿,（略）(刘禹锡《陋室铭》)6_________,（略）(杜牧《泊秦淮》借古讽', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '机)5苔痕上阶绿,_________(刘禹锡《陋室铭》)6'),
('exam-chinese-7b-s008-q019-sub8', 'exam-chinese-7b-s008', 2, 41, '机)5苔痕上阶绿,（略）(刘禹锡《陋室铭》)6（略）,_________(杜牧《泊秦淮》借古讽', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '机)5苔痕上阶绿,_________(刘禹锡《陋室铭》)6_________,'),
('exam-chinese-7b-s008-q019-sub9', 'exam-chinese-7b-s008', 2, 42, '今,心忧国家)7山重水复疑无路,_________(陆游《游山西村》)8有约不来过夜半,（略）', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '今,心忧国家)7山重水复疑无路,'),
('exam-chinese-7b-s008-q019-sub10', 'exam-chinese-7b-s008', 2, 43, '今,心忧国家)7山重水复疑无路,（略）(陆游《游山西村》)8有约不来过夜半,_________', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '今,心忧国家)7山重水复疑无路,_________(陆游《游山西村》)8有约不来过夜半,'),
('exam-chinese-7b-s008-q019-sub11', 'exam-chinese-7b-s008', 2, 44, '(赵师秀《约客》)9_________,（略）', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '(赵师秀《约客》)9'),
('exam-chinese-7b-s008-q019-sub12', 'exam-chinese-7b-s008', 2, 45, '(赵师秀《约客》)9（略）,_________', NULL, '', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p064_0.jpeg"]', NULL, 'recitation', '(赵师秀《约客》)9_________,'),
('exam-chinese-7b-s008-q020', 'exam-chinese-7b-s008', 1, 46, '下列对以上材料的理解和判断,不正确的一项是', '["\\"华盖\\"使得月球⻋看起来更加美观、典雅;有利于铺设太阳能电池;为航天员遮挡强", "B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "示例:1积极参与校园榜样教育活动。2积极向榜样学习,参加有益的社会活动,", "B 【解析】\\"可歌可泣\\"意思是值得歌颂,使人感动得流泪,与前面\\"生死存亡的关键"]', 'B 【解析】"完全来自秦始皇陵出土的铜⻋⻢"说法太过绝对。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q021', 'exam-chinese-7b-s008', 1, 47, '结合【材料一】和【材料二】,说说"望舒之辇"载人月球⻋顶部"华盖"的设计有哪些妙
处?', '["示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春", "示例:红军过的草地主要是现在的川西北若尔盖地区,位于⻘藏高原与四川盆地的", "\\"华盖\\"使得月球⻋看起来更加美观、典雅;有利于铺设太阳能电池;为航天员遮挡强", "两诗结尾的\\"后庭花\\"含义并不完全相同。【甲】诗中的\\"后庭花\\"借指商女所唱,暗讽"]', '"华盖"使得月球⻋看起来更加美观、典雅;有利于铺设太阳能电池;为航天员遮挡强', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q022', 'exam-chinese-7b-s008', 1, 48, '结合【材料一】和【材料三】分析,中国载人月球⻋命名为"望舒之辇"的原因有哪
些?', '["示例:小学生对榜样的关注更多体现在比较生活化的内容上。初中生对榜样的公益", "示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春", "1\\"望舒\\"是驾⻋女神,也指代月亮,既贴合月球⻋的内涵,也寄托了中华儿女世代的", "两诗结尾的\\"后庭花\\"含义并不完全相同。【甲】诗中的\\"后庭花\\"借指商女所唱,暗讽"]', '1"望舒"是驾⻋女神,也指代月亮,既贴合月球⻋的内涵,也寄托了中华儿女世代的', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q023', 'exam-chinese-7b-s008', 1, 49, '下列与"榜样"相关的解读与分析有误的一项是', '["B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "B 【解析】据材料一第1段可知,相关调查的对象并非全国各地的⻘少年。", "示例:小学生对榜样的关注更多体现在比较生活化的内容上。初中生对榜样的公益", "示例:红军过的草地主要是现在的川西北若尔盖地区,位于⻘藏高原与四川盆地的"]', 'B 【解析】据材料一第1段可知,相关调查的对象并非全国各地的⻘少年。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q024', 'exam-chinese-7b-s008', 1, 50, '小学生、初中生和高中生对榜样的关注有什么不同?', '["B 【解析】\\"可歌可泣\\"意思是值得歌颂,使人感动得流泪,与前面\\"生死存亡的关键", "C 【解析】\\"鞠躬尽瘁\\"意思是小心谨慎,贡献出全部精力,与下文\\"为人⺠做事\\"语境", "示例:踏⻘又叫\\"春游\\",古时亦有\\"探春\\"\\"寻春\\"等称谓。它源于远古农耕祭祀的迎春", "示例:小学生对榜样的关注更多体现在比较生活化的内容上。初中生对榜样的公益"]', '示例:小学生对榜样的关注更多体现在比较生活化的内容上。初中生对榜样的公益', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s008-q025', 'exam-chinese-7b-s008', 1, 51, '作为⻘少年,你如何汲取身边榜样的力量?', '["C 【解析】\\"鞠躬尽瘁\\"意思是小心谨慎,贡献出全部精力,与下文\\"为人⺠做事\\"语境", "B 【解析】\\"完全来自秦始皇陵出土的铜⻋⻢\\"说法太过绝对。", "示例:小文想勉励自己:科研道路如同行山路,无数艰难险阻如山拦在路前。不能", "示例:1积极参与校园榜样教育活动。2积极向榜样学习,参加有益的社会活动,"]', '示例:1积极参与校园榜样教育活动。2积极向榜样学习,参加有益的社会活动,', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 9 (23 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s009-q001', 'exam-chinese-7b-s009', 1, 1, '小文总是把"箫鼓追随春社近"的"箫"字写成"萧",请根据不同偏旁的含义,帮他记住
这个字的正确写法', '["匠人在重复,大师在创造;匠人在实践层面,大师在理论层面;匠人较单一,大师", "示例:1⻘年应具有国家未来的主人翁的意识,主动担当起国家富强、⺠族复兴的", "\\"爆米花香\\"中的\\"香\\"不仅寄托了作者对爆米花的喜爱,也流露了作者对童年生活的怀", "\\"箫\\"指的是一种管乐器,因此是竹字头(\\"⺮\\");而\\"萧\\"则表示冷落、衰败,所以是"]', '"箫"指的是一种管乐器,因此是竹字头("⺮");而"萧"则表示冷落、衰败,所以是', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q002', 'exam-chinese-7b-s009', 1, 2, '结合【材料三】并联系生活实际,你认为有哪些利于汉字传承的措施?', '["示例:1⻘年应具有国家未来的主人翁的意识,主动担当起国家富强、⺠族复兴的", "示例:1开设汉字课程,学习汉字书写和汉字文化,加深对汉字的理解和掌握。2", "匠人在重复,大师在创造;匠人在实践层面,大师在理论层面;匠人较单一,大师", "这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上"]', '示例:1开设汉字课程,学习汉字书写和汉字文化,加深对汉字的理解和掌握。2', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q003', 'exam-chinese-7b-s009', 1, 3, '下列对材料内容的理解不正确的一项是', '["\\"箫\\"指的是一种管乐器,因此是竹字头(\\"⺮\\");而\\"萧\\"则表示冷落、衰败,所以是", "C 【解析】结合第7段和第8段可知,此处并非高兴而是失落中有所感悟。", "C 【解析】\\"唯一纪年历法\\"与原文不符。据材料二\\"''干支纪年法''是中国古代纪年历法", "题目串起了\\"我\\"陪母亲在端午节月影下包粽子的两个场景。童年时充满欢乐和期盼;"]', 'C 【解析】"唯一纪年历法"与原文不符。据材料二"''干支纪年法''是中国古代纪年历法', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q004', 'exam-chinese-7b-s009', 1, 4, '按照"干支纪年法",2025年被称为"乙⺒蛇年",那么2026年应被称为什么年呢?', '["示例:1这碗阳春面是对牺牲官兵们的承诺,以此为招牌菜,代表着对烈士的缅", "2026年是丙午⻢年。根据\\"干支纪年法\\",2025年是\\"乙⺒蛇年\\",每年立春换年,天", "示例:我的家乡春节期间会举办庙会,人们在庙会上观看舞⻰舞狮表演、品尝各种", "\\"爆米花香\\"中的\\"香\\"不仅寄托了作者对爆米花的喜爱,也流露了作者对童年生活的怀"]', '2026年是丙午⻢年。根据"干支纪年法",2025年是"乙⺒蛇年",每年立春换年,天', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q005', 'exam-chinese-7b-s009', 1, 5, '请结合材料和本地实际,说说你的家乡通过哪些活动庆贺新春?这些活动有何寓意?', '["示例:我的家乡春节期间会举办庙会,人们在庙会上观看舞⻰舞狮表演、品尝各种", "题目串起了\\"我\\"陪母亲在端午节月影下包粽子的两个场景。童年时充满欢乐和期盼;", "本段先提出\\"⻘年要担当,就要有深厚的爱国情怀\\"的观点;然后讲道理,摆事实,列", "C 【解析】结合第7段和第8段可知,此处并非高兴而是失落中有所感悟。"]', '示例:我的家乡春节期间会举办庙会,人们在庙会上观看舞⻰舞狮表演、品尝各种', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q006', 'exam-chinese-7b-s009', 1, 6, '下列对文章的理解和分析,不正确的一项是', '["这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上", "C 【解析】结合第7段和第8段可知,此处并非高兴而是失落中有所感悟。", "示例:我的家乡春节期间会举办庙会,人们在庙会上观看舞⻰舞狮表演、品尝各种", "题目串起了\\"我\\"陪母亲在端午节月影下包粽子的两个场景。童年时充满欢乐和期盼;"]', 'C 【解析】结合第7段和第8段可知,此处并非高兴而是失落中有所感悟。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q008', 'exam-chinese-7b-s009', 1, 8, '结合全文,谈谈你对题目《将月光包进粽叶》的理解', '["示例:1这碗阳春面是对牺牲官兵们的承诺,以此为招牌菜,代表着对烈士的缅", "这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上", "题目串起了\\"我\\"陪母亲在端午节月影下包粽子的两个场景。童年时充满欢乐和期盼;", "\\"爆米花香\\"中的\\"香\\"不仅寄托了作者对爆米花的喜爱,也流露了作者对童年生活的怀"]', '题目串起了"我"陪母亲在端午节月影下包粽子的两个场景。童年时充满欢乐和期盼;', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q009', 'exam-chinese-7b-s009', 1, 9, '请简析本文第2段与《爱莲说》在写法上的共同点', '["示例:1开设汉字课程,学习汉字书写和汉字文化,加深对汉字的理解和掌握。2", "本文第2段和《爱莲说》都运用了衬托(对比)的手法。本文第2段以萱草、⻩", "这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上", "示例:1⻘年应具有国家未来的主人翁的意识,主动担当起国家富强、⺠族复兴的"]', '本文第2段和《爱莲说》都运用了衬托(对比)的手法。本文第2段以萱草、⻩', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q010', 'exam-chinese-7b-s009', 1, 10, '下列对文章内容的理解和分析,不正确的一项是', '["示例:1这碗阳春面是对牺牲官兵们的承诺,以此为招牌菜,代表着对烈士的缅", "B 【解析】\\"倒叙\\"有误,第3段运用的是插叙。", "\\"箫\\"指的是一种管乐器,因此是竹字头(\\"⺮\\");而\\"萧\\"则表示冷落、衰败,所以是", "示例:夕阳像熟了的柿子一般饱满滋润,阳光倾斜着行走,将每个人的身影拉⻓。"]', 'B 【解析】"倒叙"有误,第3段运用的是插叙。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q011', 'exam-chinese-7b-s009', 1, 11, '根据文章内容填写表格
| 时间 | 葵花的生⻓ | 祖母的表现、做法 |
|------|-----------|----------------|
| 开春 | 1_________
| 春雨过后 | 发芽生⻓ | 2_________
| 几番⻛雨后 | 3_________', '["题目串起了\\"我\\"陪母亲在端午节月影下包粽子的两个场景。童年时充满欢乐和期盼;", "1等待萌芽 2小心翼翼侍弄葵花苗 3⻓成人那么高", "示例:1⻘年应具有国家未来的主人翁的意识,主动担当起国家富强、⺠族复兴的", "示例:当我们遇到困难、遭遇打击时,我们要像紫藤萝、向日葵一样,用饱满的生"]', '1等待萌芽 2小心翼翼侍弄葵花苗 3⻓成人那么高', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q013', 'exam-chinese-7b-s009', 1, 13, '品读链接材料,根据《葵花地》的内容,联系生活,谈谈你对"生命"的认识和理解
【链接材料】花和人都会遇到各种各样的不幸,但是生命的⻓河是无止境的。(宗璞《紫藤萝
瀑布》)', '["示例:当我们遇到困难、遭遇打击时,我们要像紫藤萝、向日葵一样,用饱满的生", "匠人在重复,大师在创造;匠人在实践层面,大师在理论层面;匠人较单一,大师", "示例:1这碗阳春面是对牺牲官兵们的承诺,以此为招牌菜,代表着对烈士的缅", "本段先提出\\"⻘年要担当,就要有深厚的爱国情怀\\"的观点;然后讲道理,摆事实,列"]', '示例:当我们遇到困难、遭遇打击时,我们要像紫藤萝、向日葵一样,用饱满的生', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q014', 'exam-chinese-7b-s009', 1, 14, '结合语境,自选⻆度赏析下面的句子
段光沉默着,小心翼翼地为烈士们分面,一碗接一碗,他终于没能忍住眼眶边打转的眼泪。', '["示例:\\"沉默\\"\\"小心翼翼\\"等神态、动作描写,形象地写出段光为烈士分面时强忍泪", "本文第2段和《爱莲说》都运用了衬托(对比)的手法。本文第2段以萱草、⻩", "B 【解析】\\"倒叙\\"有误,第3段运用的是插叙。", "A 【解析】本文开篇通过引用名言引出中心观点,并非直接引用名言作为中心观"]', '示例:"沉默""小心翼翼"等神态、动作描写,形象地写出段光为烈士分面时强忍泪', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q015', 'exam-chinese-7b-s009', 1, 15, '请在第9段横线处补上适当的环境描写(至少两句),烘托出战士们完成任务后轻松
愉悦的心情', '["C 【解析】结合第7段和第8段可知,此处并非高兴而是失落中有所感悟。", "示例:我的家乡春节期间会举办庙会,人们在庙会上观看舞⻰舞狮表演、品尝各种", "示例:夕阳像熟了的柿子一般饱满滋润,阳光倾斜着行走,将每个人的身影拉⻓。", "示例:\\"沉默\\"\\"小心翼翼\\"等神态、动作描写,形象地写出段光为烈士分面时强忍泪"]', '示例:夕阳像熟了的柿子一般饱满滋润,阳光倾斜着行走,将每个人的身影拉⻓。', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q016', 'exam-chinese-7b-s009', 1, 16, '文章第10段为什么说"这碗面看着简单,却是我们连队的招牌菜"?', '["\\"箫\\"指的是一种管乐器,因此是竹字头(\\"⺮\\");而\\"萧\\"则表示冷落、衰败,所以是", "本段先提出\\"⻘年要担当,就要有深厚的爱国情怀\\"的观点;然后讲道理,摆事实,列", "示例:1开设汉字课程,学习汉字书写和汉字文化,加深对汉字的理解和掌握。2", "示例:1这碗阳春面是对牺牲官兵们的承诺,以此为招牌菜,代表着对烈士的缅"]', '示例:1这碗阳春面是对牺牲官兵们的承诺,以此为招牌菜,代表着对烈士的缅', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q017', 'exam-chinese-7b-s009', 1, 17, '结合语境,赏析第11段中加点词语"咀嚼"', '["C 【解析】\\"唯一纪年历法\\"与原文不符。据材料二\\"''干支纪年法''是中国古代纪年历法", "示例:当我们遇到困难、遭遇打击时,我们要像紫藤萝、向日葵一样,用饱满的生", "\\"咀嚼\\"本义是\\"用牙⻮磨碎⻝物\\",在这里是\\"反复体会\\"的意思,用\\"咀嚼\\"这个词,准", "示例:我的家乡春节期间会举办庙会,人们在庙会上观看舞⻰舞狮表演、品尝各种"]', '"咀嚼"本义是"用牙⻮磨碎⻝物",在这里是"反复体会"的意思,用"咀嚼"这个词,准', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q018', 'exam-chinese-7b-s009', 1, 18, '文章以《爆米花香》为题,有哪些妙处?', '["匠人在重复,大师在创造;匠人在实践层面,大师在理论层面;匠人较单一,大师", "1等待萌芽 2小心翼翼侍弄葵花苗 3⻓成人那么高", "本文第2段和《爱莲说》都运用了衬托(对比)的手法。本文第2段以萱草、⻩", "1强调爆米花\\"香\\",可以激发读者的阅读兴趣。2概括文章主要内容\\"爆米花香\\"。3"]', '1强调爆米花"香",可以激发读者的阅读兴趣。2概括文章主要内容"爆米花香"。3', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q019', 'exam-chinese-7b-s009', 1, 19, '下列对本文有关内容的理解和分析,不正确的一项是', '["B 【解析】\\"倒叙\\"有误,第3段运用的是插叙。", "\\"箫\\"指的是一种管乐器,因此是竹字头(\\"⺮\\");而\\"萧\\"则表示冷落、衰败,所以是", "A 【解析】本文开篇通过引用名言引出中心观点,并非直接引用名言作为中心观", "\\"咀嚼\\"本义是\\"用牙⻮磨碎⻝物\\",在这里是\\"反复体会\\"的意思,用\\"咀嚼\\"这个词,准"]', 'A 【解析】本文开篇通过引用名言引出中心观点,并非直接引用名言作为中心观', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s009-q020', 'exam-chinese-7b-s009', 1, 20, '简要分析第3段的行文思路', '["示例:我的家乡春节期间会举办庙会,人们在庙会上观看舞⻰舞狮表演、品尝各种", "示例:1这碗阳春面是对牺牲官兵们的承诺,以此为招牌菜,代表着对烈士的缅", "本段先提出\\"⻘年要担当,就要有深厚的爱国情怀\\"的观点;然后讲道理,摆事实,列", "\\"爆米花香\\"中的\\"香\\"不仅寄托了作者对爆米花的喜爱,也流露了作者对童年生活的怀"]', '本段先提出"⻘年要担当,就要有深厚的爱国情怀"的观点;然后讲道理,摆事实,列', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q021', 'exam-chinese-7b-s009', 1, 21, '读了本文,你认为⻘年应该怎样做才能担当起重任?', '["这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上", "示例:1开设汉字课程,学习汉字书写和汉字文化,加深对汉字的理解和掌握。2", "C 【解析】\\"唯一纪年历法\\"与原文不符。据材料二\\"''干支纪年法''是中国古代纪年历法", "示例:1⻘年应具有国家未来的主人翁的意识,主动担当起国家富强、⺠族复兴的"]', '示例:1⻘年应具有国家未来的主人翁的意识,主动担当起国家富强、⺠族复兴的', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q022', 'exam-chinese-7b-s009', 1, 22, '下列关于文章内容的理解,说法正确的一项是', '["D", "本段先提出\\"⻘年要担当,就要有深厚的爱国情怀\\"的观点;然后讲道理,摆事实,列", "2026年是丙午⻢年。根据\\"干支纪年法\\",2025年是\\"乙⺒蛇年\\",每年立春换年,天", "这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上"]', 'D', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q023', 'exam-chinese-7b-s009', 1, 23, '统观全文,匠人与大师的区别主要表现在哪些方面?', '["匠人在重复,大师在创造;匠人在实践层面,大师在理论层面;匠人较单一,大师", "示例:1开设汉字课程,学习汉字书写和汉字文化,加深对汉字的理解和掌握。2", "这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上", "题目串起了\\"我\\"陪母亲在端午节月影下包粽子的两个场景。童年时充满欢乐和期盼;"]', '匠人在重复,大师在创造;匠人在实践层面,大师在理论层面;匠人较单一,大师', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q024', 'exam-chinese-7b-s009', 1, 24, '"爆米花香"的"香"寄托了"我"的哪些情感?', '["本段先提出\\"⻘年要担当,就要有深厚的爱国情怀\\"的观点;然后讲道理,摆事实,列", "\\"爆米花香\\"中的\\"香\\"不仅寄托了作者对爆米花的喜爱,也流露了作者对童年生活的怀", "匠人在重复,大师在创造;匠人在实践层面,大师在理论层面;匠人较单一,大师", "2026年是丙午⻢年。根据\\"干支纪年法\\",2025年是\\"乙⺒蛇年\\",每年立春换年,天"]', '"爆米花香"中的"香"不仅寄托了作者对爆米花的喜爱,也流露了作者对童年生活的怀', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s009-q025', 'exam-chinese-7b-s009', 1, 25, '怎样理解第5段中的画线句"大师是辉煌的里程碑,匠人是可贵的铺路石"?', '["\\"箫\\"指的是一种管乐器,因此是竹字头(\\"⺮\\");而\\"萧\\"则表示冷落、衰败,所以是", "\\"爆米花香\\"中的\\"香\\"不仅寄托了作者对爆米花的喜爱,也流露了作者对童年生活的怀", "示例:1⻘年应具有国家未来的主人翁的意识,主动担当起国家富强、⺠族复兴的", "这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上"]', '这句话精辟地阐述了匠人和大师之间的关系,匠人是基础,大师是在匠人的基础上', '', 3, '', 0, NULL, NULL, 'jiyu', NULL);

-- Paper: 七年级语文下册·综合练习 10 (23 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s010-q002', 'exam-chinese-7b-s010', 1, 2, '同学们决定以"家国情怀"为专题整理古诗文材料,请按要求填写相关的内容
| 作者 | 题目 | 批注 | 诗文 |
|------|------|------|------|
| 佚名 | 《木兰诗》 | 夸张,远行万里,投身战事,像⻜一样越山度关 | 1_________,_________
| 龚自珍 | 2_________ | 比喻,以"落红"自比 | 3_________,_________
| 岑参 | 《逢入京使》 | 抒情,对家人的万千思念 | 4_________,_________
| 5_________ | 《游山西村》 | 描写,农人欢天喜地庆贺"春社" | 箫鼓追随春社近,6_________
| 杜牧 | 《泊秦淮》 | 用典,批评歌女唱亡国之音 | 7_________,_________
| 李商隐 | 《贾生》 | 托古讽今 | 8_________

请从描写⻆度为第2段画线句做批注', '["D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", "C 【解析】【材料二】第3段提到\\"借助短视频平台,旅游目的地提升了曝光度和知", "示例:小文,别担心,参加劳动不仅不会影响学习,还会给你带来不少帮助呢。劳", "运用语言描写,通过描写焦裕禄教育儿子不能看\\"白戏\\"时说的话,生动形象地刻画出"]', '运用语言描写,通过描写焦裕禄教育儿子不能看"白戏"时说的话,生动形象地刻画出', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s010-q003', 'exam-chinese-7b-s010', 1, 3, '文中第3段和第6段都写到了姐姐流泪,请结合文章分析姐姐两次流泪的不同心理感
受', '["示例:第3段\\"姐姐经常默默流泪\\"既是不甘心、不理解父亲的决定,也是因工作劳", "D 【解析】根据对联知识可知,D项\\"空谷幽兰\\"是偏正结构,\\"绝美人\\"是偏正结构,", "D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", "尼·奥斯特洛夫斯基;崇高的理想主义光芒;童工(杂役);朱赫来"]', '示例:第3段"姐姐经常默默流泪"既是不甘心、不理解父亲的决定,也是因工作劳', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q004', 'exam-chinese-7b-s010', 1, 4, '同学们决定以"家国情怀"为专题整理古诗文材料,请按要求填写相关的内容
| 作者 | 题目 | 批注 | 诗文 |
|------|------|------|------|
| 佚名 | 《木兰诗》 | 夸张,远行万里,投身战事,像⻜一样越山度关 | 1_________,_________
| 龚自珍 | 2_________ | 比喻,以"落红"自比 | 3_________,_________
| 岑参 | 《逢入京使》 | 抒情,对家人的万千思念 | 4_________,_________
| 5_________ | 《游山西村》 | 描写,农人欢天喜地庆贺"春社" | 箫鼓追随春社近,6_________
| 杜牧 | 《泊秦淮》 | 用典,批评歌女唱亡国之音 | 7_________,_________
| 李商隐 | 《贾生》 | 托古讽今 | 8_________

请从描写⻆度为第2段画线句做批注

请结合文章内容和链接材料,联系生活实际,谈谈良好家⻛对你的影响', '["B 【解析】A.依赖:侧重依靠他人或事物,不能自主,不符合语境。B.依托:指依", "D 【解析】根据对联知识可知,D项\\"空谷幽兰\\"是偏正结构,\\"绝美人\\"是偏正结构,", "运用语言描写,通过描写焦裕禄教育儿子不能看\\"白戏\\"时说的话,生动形象地刻画出", "示例:焦裕禄教导子女不搞特殊化、吃苦耐劳、正直无私,让子女终身受益且代代"]', '示例:焦裕禄教导子女不搞特殊化、吃苦耐劳、正直无私,让子女终身受益且代代', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s010-q005', 'exam-chinese-7b-s010', 1, 5, '下列说法最符合文意的一项是', '["示例:第3段\\"姐姐经常默默流泪\\"既是不甘心、不理解父亲的决定,也是因工作劳", "C 【解析】【材料二】第3段提到\\"借助短视频平台,旅游目的地提升了曝光度和知", "示例:图中有文字\\"傲与谦\\",画中饱满的⻨穗\\"低下了头\\",干瘪的⻨穗却\\"高昂着", "B"]', 'B', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q006', 'exam-chinese-7b-s010', 1, 6, '同学们决定以"家国情怀"为专题整理古诗文材料,请按要求填写相关的内容
| 作者 | 题目 | 批注 | 诗文 |
|------|------|------|------|
| 佚名 | 《木兰诗》 | 夸张,远行万里,投身战事,像⻜一样越山度关 | 1_________,_________
| 龚自珍 | 2_________ | 比喻,以"落红"自比 | 3_________,_________
| 岑参 | 《逢入京使》 | 抒情,对家人的万千思念 | 4_________,_________
| 5_________ | 《游山西村》 | 描写,农人欢天喜地庆贺"春社" | 箫鼓追随春社近,6_________
| 杜牧 | 《泊秦淮》 | 用典,批评歌女唱亡国之音 | 7_________,_________
| 李商隐 | 《贾生》 | 托古讽今 | 8_________

请从描写⻆度为第2段画线句做批注

请结合文章内容和链接材料,联系生活实际,谈谈良好家⻛对你的影响

小文所在的学校开展"走进田间"劳动教育实践活动。他担心参加活动会影响学习,不
愿意参加。假如你是他的好朋友,请结合选文内容,劝他参加此次活动。', '["B 【解析】A.依赖:侧重依靠他人或事物,不能自主,不符合语境。B.依托:指依", "示例:小文,别担心,参加劳动不仅不会影响学习,还会给你带来不少帮助呢。劳", "示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书", "示例:焦裕禄教导子女不搞特殊化、吃苦耐劳、正直无私,让子女终身受益且代代"]', '示例:小文,别担心,参加劳动不仅不会影响学习,还会给你带来不少帮助呢。劳', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p072_0.png"]', NULL, 'reading', NULL),
('exam-chinese-7b-s010-q007', 'exam-chinese-7b-s010', 1, 7, '劳动课程是必修课,请你结合你的学习和生活实际,说一说学校可以开设哪些有意义
的劳动课。', '["示例:我会选\\"家和万事兴\\"。理由:我家人口较多,是典型的三世同堂,希望在\\"家", "示例:图中有文字\\"傲与谦\\",画中饱满的⻨穗\\"低下了头\\",干瘪的⻨穗却\\"高昂着", "示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书", "D 【解析】根据对联知识可知,D项\\"空谷幽兰\\"是偏正结构,\\"绝美人\\"是偏正结构,"]', '示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p072_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q008', 'exam-chinese-7b-s010', 1, 8, '《钢铁是怎样炼成的》的作者是_________,作为一部闪烁着_________
成功之处就在于塑造了保尔·柯察金这一无产阶级英雄形象。保尔当过_________
层饱受折磨和侮辱,后来在_________(人名)的影响下逐步走上革命道路。', '["尼·奥斯特洛夫斯基;崇高的理想主义光芒;童工(杂役);朱赫来", "D 【解析】根据对联知识可知,D项\\"空谷幽兰\\"是偏正结构,\\"绝美人\\"是偏正结构,", "示例:我会选\\"家和万事兴\\"。理由:我家人口较多,是典型的三世同堂,希望在\\"家", "示例:图中有文字\\"傲与谦\\",画中饱满的⻨穗\\"低下了头\\",干瘪的⻨穗却\\"高昂着"]', '尼·奥斯特洛夫斯基;崇高的理想主义光芒;童工(杂役);朱赫来', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p074_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q009', 'exam-chinese-7b-s010', 1, 9, '《竹韵》小报的"咏竹诗联"栏目里,有一副对联的下联与别的对联弄混了。请你判断哪
一句是这副对联的下联?(填序号)上联:凌云劲竹真君子
A.野泉声入砚池中 B.清香移在菊花枝 C.梅梢月斜人影孤 D.空谷幽兰绝美人', '["D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", "D 【解析】根据对联知识可知,D项\\"空谷幽兰\\"是偏正结构,\\"绝美人\\"是偏正结构,", "语病类型:不合逻辑。修改:北部湾畔的暖冬之旅,是自然馈赠与人文智慧的结", "方案三:开展孝亲敬老演讲比赛 方案四:举行孝亲敬老话剧表演"]', 'D 【解析】根据对联知识可知,D项"空谷幽兰"是偏正结构,"绝美人"是偏正结构,', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p077_0.jpeg"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q010', 'exam-chinese-7b-s010', 1, 10, '【赏漫画】班级决定制作"学生素养提升实践活动手册",选择了一张图片作为活动手册
封底的背景图片,请你说说选择的理由。
(附"傲与谦"漫画图片:饱满的⻨穗"低下了头",干瘪的⻨穗却"高昂着头")', '["D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", "示例:我不赞同\\"将来再尽孝\\"的观点,尽孝要从现在做起。多陪伴父母,常为父母做", "[A]我的萝卜和梨一样甜。[B]我的梨和萝卜一样便宜。", "示例:图中有文字\\"傲与谦\\",画中饱满的⻨穗\\"低下了头\\",干瘪的⻨穗却\\"高昂着"]', '示例:图中有文字"傲与谦",画中饱满的⻨穗"低下了头",干瘪的⻨穗却"高昂着', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p077_0.jpeg"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q011', 'exam-chinese-7b-s010', 1, 11, '【评书法】请你根据书法的特点和活动主题,将评语补充完整。
评委评语:作品一用行书撰写,飘逸灵动,写出了君子的雅逸⻛度。作品二用_________', '["示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书", "(示例)隶书写成,秀美丰润(古朴匀称/丰腴饱满/踏实稳重/蚕头燕尾/雄浑质朴/提按", "D 【解析】根据对联知识可知,D项\\"空谷幽兰\\"是偏正结构,\\"绝美人\\"是偏正结构,", "[A]我的萝卜和梨一样甜。[B]我的梨和萝卜一样便宜。"]', '(示例)隶书写成,秀美丰润(古朴匀称/丰腴饱满/踏实稳重/蚕头燕尾/雄浑质朴/提按', '', 2, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p078_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q012', 'exam-chinese-7b-s010', 1, 12, '【说吆喝】集贸市场上,两个小贩竞相吆喝,招揽生意。[A]卖萝卜小贩吆喝道:"快
来买呀,梨样甜。" [B]卖梨的也吆喝道:"不买白不买,萝卜样的价儿。"两人吆喝的意思
分别是?', '["示例:图中有文字\\"傲与谦\\",画中饱满的⻨穗\\"低下了头\\",干瘪的⻨穗却\\"高昂着", "[A]我的萝卜和梨一样甜。[B]我的梨和萝卜一样便宜。", "示例:学习(记住)祖训;学习⻓辈(父母)的优良言行;遵守一些好规矩。(答出", "语病类型:不合逻辑。修改:北部湾畔的暖冬之旅,是自然馈赠与人文智慧的结"]', '[A]我的萝卜和梨一样甜。[B]我的梨和萝卜一样便宜。', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p078_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q013', 'exam-chinese-7b-s010', 1, 13, '【开展"孝亲敬老,从我做起"综合性学习活动】小南同学为本次活动设计了两种活动方
案,请你再设计两种。方案一:摘录孝亲敬老名言 方案二:征集孝亲敬老故事', '["示例:我不赞同\\"将来再尽孝\\"的观点,尽孝要从现在做起。多陪伴父母,常为父母做", "(示例)隶书写成,秀美丰润(古朴匀称/丰腴饱满/踏实稳重/蚕头燕尾/雄浑质朴/提按", "方案三:开展孝亲敬老演讲比赛 方案四:举行孝亲敬老话剧表演", "[A]我的萝卜和梨一样甜。[B]我的梨和萝卜一样便宜。"]', '方案三:开展孝亲敬老演讲比赛 方案四:举行孝亲敬老话剧表演', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p078_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q014', 'exam-chinese-7b-s010', 1, 14, '1从"父母心愿"汇总表中,你发现了什么问题?2你认为应该如何解决这个问题?
| 心愿 | 希望子女常回家看看 | 希望在子女陪同或帮助下旅游 | 希望子女购置物品 | 其他 |
|-----|------------------|------------------------|---------------|-----|
| 比例 | 73.9% | 14.5% | 7.9% | 3.7% |', '["示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书", "示例:我会选\\"家和万事兴\\"。理由:我家人口较多,是典型的三世同堂,希望在\\"家", "1大多数父母的心愿是希望孩子常回家看看。2示例:子女们合理安排工作、学习", "语病类型:不合逻辑。修改:北部湾畔的暖冬之旅,是自然馈赠与人文智慧的结"]', '1大多数父母的心愿是希望孩子常回家看看。2示例:子女们合理安排工作、学习', '', 3, '', 1, '["http://localhost:8080/chinese_pages/7b-chinese_p078_0.png"]', NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q015', 'exam-chinese-7b-s010', 1, 15, '针对"将来再尽孝"的观点,你怎么看?请谈谈你的看法。要求:观点明确,80字以
内。', '["示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书", "示例:我不赞同\\"将来再尽孝\\"的观点,尽孝要从现在做起。多陪伴父母,常为父母做", "示例:图中有文字\\"傲与谦\\",画中饱满的⻨穗\\"低下了头\\",干瘪的⻨穗却\\"高昂着", "尼·奥斯特洛夫斯基;崇高的理想主义光芒;童工(杂役);朱赫来"]', '示例:我不赞同"将来再尽孝"的观点,尽孝要从现在做起。多陪伴父母,常为父母做', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q016', 'exam-chinese-7b-s010', 1, 16, '【展家⻛】下面有三项体现家⻛的内容,假如你想请书法家将其写成一幅字挂在家里,
你会选哪项,请结合家庭实际阐述理由。家和万事兴 / 天道酬勤 / 百善孝为先', '["D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", "(示例)隶书写成,秀美丰润(古朴匀称/丰腴饱满/踏实稳重/蚕头燕尾/雄浑质朴/提按", "示例:我会选\\"家和万事兴\\"。理由:我家人口较多,是典型的三世同堂,希望在\\"家", "[A]我的萝卜和梨一样甜。[B]我的梨和萝卜一样便宜。"]', '示例:我会选"家和万事兴"。理由:我家人口较多,是典型的三世同堂,希望在"家', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q017', 'exam-chinese-7b-s010', 1, 17, '【寻家⻛】我们可以通过哪些途径把优良的家⻛传承下来?请结合材料写出两种。', '["方案三:开展孝亲敬老演讲比赛 方案四:举行孝亲敬老话剧表演", "示例:学习(记住)祖训;学习⻓辈(父母)的优良言行;遵守一些好规矩。(答出", "示例:第3段\\"姐姐经常默默流泪\\"既是不甘心、不理解父亲的决定,也是因工作劳", "示例:图中有文字\\"傲与谦\\",画中饱满的⻨穗\\"低下了头\\",干瘪的⻨穗却\\"高昂着"]', '示例:学习(记住)祖训;学习⻓辈(父母)的优良言行;遵守一些好规矩。(答出', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q019', 'exam-chinese-7b-s010', 1, 18, '同学们决定以"家国情怀"为专题整理古诗文材料,请按要求填写相关的内容
| 作者 | 题目 | 批注 | 诗文 |
|------|------|------|------|
| 佚名 | 《木兰诗》 | 夸张,远行万里,投身战事,像⻜一样越山度关 | 1_________,_________
| 龚自珍 | 2_________ | 比喻,以"落红"自比 | 3_________,_________
| 岑参 | 《逢入京使》 | 抒情,对家人的万千思念 | 4_________,_________
| 5_________ | 《游山西村》 | 描写,农人欢天喜地庆贺"春社" | 箫鼓追随春社近,6_________
| 杜牧 | 《泊秦淮》 | 用典,批评歌女唱亡国之音 | 7_________,_________
| 李商隐 | 《贾生》 | 托古讽今 | 8_________

请从描写⻆度为第2段画线句做批注

请结合文章内容和链接材料,联系生活实际,谈谈良好家⻛对你的影响

小文所在的学校开展"走进田间"劳动教育实践活动。他担心参加活动会影响学习,不
愿意参加。假如你是他的好朋友,请结合选文内容,劝他参加此次活动。

根据语境,在下面句子的横线处填入最恰当的词语
北部湾三市_________', '["依赖:侧重依靠他人或事物,不能自主,不符合语境。", "依托:指依", "依附:带有附属、依从的意味,语义", "依据:多作名词或介词,指根据,如\\"依据事实\\",不能作谓语动词。"]', '依托:指依', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s010-q020', 'exam-chinese-7b-s010', 1, 19, '下列对北部湾三市文旅相关内容的理解,不正确的一项是', '["D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", "示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书", "尼·奥斯特洛夫斯基;崇高的理想主义光芒;童工(杂役);朱赫来", "C 【解析】【材料二】第3段提到\\"借助短视频平台,旅游目的地提升了曝光度和知"]', 'D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q021', 'exam-chinese-7b-s010', 1, 20, '语段中画横线的句子有一处语病,请指出并修改', '["示例:1种植课,种植葱、姜、蒜等。2收纳整理课,可以整理自己的书包、书", "语病类型:不合逻辑。修改:北部湾畔的暖冬之旅,是自然馈赠与人文智慧的结", "C 【解析】【材料二】第3段提到\\"借助短视频平台,旅游目的地提升了曝光度和知", "示例:第3段\\"姐姐经常默默流泪\\"既是不甘心、不理解父亲的决定,也是因工作劳"]', '语病类型:不合逻辑。修改:北部湾畔的暖冬之旅,是自然馈赠与人文智慧的结', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q022', 'exam-chinese-7b-s010', 1, 21, '请在语段中□处填入恰当的标点符号', '["D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", ",(逗号)", "示例:我不赞同\\"将来再尽孝\\"的观点,尽孝要从现在做起。多陪伴父母,常为父母做", "C 【解析】【材料二】第3段提到\\"借助短视频平台,旅游目的地提升了曝光度和知"]', ',(逗号)', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q023', 'exam-chinese-7b-s010', 1, 22, '同学们决定以"家国情怀"为专题整理古诗文材料,请按要求填写相关的内容
| 作者 | 题目 | 批注 | 诗文 |
|------|------|------|------|
| 佚名 | 《木兰诗》 | 夸张,远行万里,投身战事,像⻜一样越山度关 | 1_________,_________
| 龚自珍 | 2_________ | 比喻,以"落红"自比 | 3_________,_________
| 岑参 | 《逢入京使》 | 抒情,对家人的万千思念 | 4_________,_________
| 5_________ | 《游山西村》 | 描写,农人欢天喜地庆贺"春社" | 箫鼓追随春社近,6_________
| 杜牧 | 《泊秦淮》 | 用典,批评歌女唱亡国之音 | 7_________,_________
| 李商隐 | 《贾生》 | 托古讽今 | 8_________', '["示例:我不赞同\\"将来再尽孝\\"的观点,尽孝要从现在做起。多陪伴父母,常为父母做", "D 【解析】D项错误,北海以慢享旅居为核心,防城港凭边海⻛情出圈,钦州以观", "语病类型:不合逻辑。修改:北部湾畔的暖冬之旅,是自然馈赠与人文智慧的结", "1万里赴戎机,关山度若⻜ 2《己亥杂诗》(其五) 3落红不是无情物,化作春"]', '1万里赴戎机,关山度若⻜ 2《己亥杂诗》(其五) 3落红不是无情物,化作春', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s010-q024', 'exam-chinese-7b-s010', 1, 23, '下列说法与材料意思不相符的一项是', '["示例:我不赞同\\"将来再尽孝\\"的观点,尽孝要从现在做起。多陪伴父母,常为父母做", "1大多数父母的心愿是希望孩子常回家看看。2示例:子女们合理安排工作、学习", "C 【解析】【材料二】第3段提到\\"借助短视频平台,旅游目的地提升了曝光度和知", "尼·奥斯特洛夫斯基;崇高的理想主义光芒;童工(杂役);朱赫来"]', 'C 【解析】【材料二】第3段提到"借助短视频平台,旅游目的地提升了曝光度和知', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s010-q025', 'exam-chinese-7b-s010', 1, 24, '同学们决定以"家国情怀"为专题整理古诗文材料,请按要求填写相关的内容
| 作者 | 题目 | 批注 | 诗文 |
|------|------|------|------|
| 佚名 | 《木兰诗》 | 夸张,远行万里,投身战事,像⻜一样越山度关 | 1_________,_________
| 龚自珍 | 2_________ | 比喻,以"落红"自比 | 3_________,_________
| 岑参 | 《逢入京使》 | 抒情,对家人的万千思念 | 4_________,_________
| 5_________ | 《游山西村》 | 描写,农人欢天喜地庆贺"春社" | 箫鼓追随春社近,6_________
| 杜牧 | 《泊秦淮》 | 用典,批评歌女唱亡国之音 | 7_________,_________
| 李商隐 | 《贾生》 | 托古讽今 | 8_________

请从描写⻆度为第2段画线句做批注

请结合文章内容和链接材料,联系生活实际,谈谈良好家⻛对你的影响

小文所在的学校开展"走进田间"劳动教育实践活动。他担心参加活动会影响学习,不
愿意参加。假如你是他的好朋友,请结合选文内容,劝他参加此次活动。

根据语境,在下面句子的横线处填入最恰当的词语
北部湾三市_________

各地文旅的创新举措提升了旅游品质,请你结合材料概括各地文旅的举措带来的积极
作用。(写出三点即可)', '["1大多数父母的心愿是希望孩子常回家看看。2示例:子女们合理安排工作、学习", "示例:我不赞同\\"将来再尽孝\\"的观点,尽孝要从现在做起。多陪伴父母,常为父母做", "示例:点燃了人⺠群众的出游热情;提升旅游目的地的曝光度和知名度;拉动旅游", "1万里赴戎机,关山度若⻜ 2《己亥杂诗》(其五) 3落红不是无情物,化作春"]', '示例:点燃了人⺠群众的出游热情;提升旅游目的地的曝光度和知名度;拉动旅游', '', 3, '', 0, NULL, NULL, 'reading', NULL);

-- Paper: 七年级语文下册·综合练习 11 (11 questions)
INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)
VALUES
('exam-chinese-7b-s011-q001', 'exam-chinese-7b-s011', 1, 1, '"小砂糖橘"视频持续火爆,网友纷纷喊话广西文旅接住这波"流量"。如何把"流
量"变"留量",提升广西旅游品牌的影响力?请你结合材料提两点建议。', '["示例:1开发更多创意满满、体验感更足的旅游新场景。2利用短视频平台宣传广", "这句话运用了动作描写、神态描写和语言描写。\\"瞪\\"\\"哆嗦\\"等是动作描写,母亲的话", "示例一:\\"岱宗夫如何?⻬鲁⻘未了\\",开篇以问答形式表现泰山的雄伟,空间上跨越", "【甲】文中的莲\\"出淤泥而不染,濯清涟而不妖\\",表现了君子在污浊的环境中保持独"]', '示例:1开发更多创意满满、体验感更足的旅游新场景。2利用短视频平台宣传广', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s011-q002', 'exam-chinese-7b-s011', 1, 2, '下列对文章的理解不正确的一项是', '["C 【解析】选项中,母亲\\"对李婶心怀强烈的不满之情\\"的说法有误。", "示例一:\\"岱宗夫如何?⻬鲁⻘未了\\",开篇以问答形式表现泰山的雄伟,空间上跨越", "1借戒指 2赔戒指 3还戒指", "D 【解析】\\"会当\\"是\\"终当(终要)\\"的意思,说明诗人写作该诗时并未登临泰山顶"]', 'C 【解析】选项中,母亲"对李婶心怀强烈的不满之情"的说法有误。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s011-q003', 'exam-chinese-7b-s011', 1, 3, '仔细阅读选文,请根据提示将文章的故事情节填入下面的括号内
(1_________)—丢戒指—(2_________)—现戒指—(3_________', '["1\\"闪光的戒指\\"是文章的线索。2表面是指金戒指的光泽闪闪发亮,实际上是指母亲", "1借戒指 2赔戒指 3还戒指", "示例:1开发更多创意满满、体验感更足的旅游新场景。2利用短视频平台宣传广", "示例一:\\"岱宗夫如何?⻬鲁⻘未了\\",开篇以问答形式表现泰山的雄伟,空间上跨越"]', '1借戒指 2赔戒指 3还戒指', '', 2, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s011-q004', 'exam-chinese-7b-s011', 1, 4, '请从描写⻆度赏析文章中画横线的句子
"母亲惊愕地瞪圆了双眼,端着面瓢的手也在不停地哆嗦着,颤着声说:''我把戒指放在沙发扶
手上了,你没有看到?''"', '["这句话运用了动作描写、神态描写和语言描写。\\"瞪\\"\\"哆嗦\\"等是动作描写,母亲的话", "运用了衬托的手法,用菊花和牡丹衬托莲,以突出莲的高洁品质。", "1借戒指 2赔戒指 3还戒指", "【甲】文中的莲\\"出淤泥而不染,濯清涟而不妖\\",表现了君子在污浊的环境中保持独"]', '这句话运用了动作描写、神态描写和语言描写。"瞪""哆嗦"等是动作描写,母亲的话', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s011-q005', 'exam-chinese-7b-s011', 1, 5, '文章以《闪光的戒指》为题有什么作用?请说说你的理解。', '["1\\"闪光的戒指\\"是文章的线索。2表面是指金戒指的光泽闪闪发亮,实际上是指母亲", "1借戒指 2赔戒指 3还戒指", "这句话运用了动作描写、神态描写和语言描写。\\"瞪\\"\\"哆嗦\\"等是动作描写,母亲的话", "运用了衬托的手法,用菊花和牡丹衬托莲,以突出莲的高洁品质。"]', '1"闪光的戒指"是文章的线索。2表面是指金戒指的光泽闪闪发亮,实际上是指母亲', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s011-q006', 'exam-chinese-7b-s011', 1, 6, '下列对《望岳》的赏析,错误的一项是', '["D 【解析】\\"会当\\"是\\"终当(终要)\\"的意思,说明诗人写作该诗时并未登临泰山顶", "1\\"闪光的戒指\\"是文章的线索。2表面是指金戒指的光泽闪闪发亮,实际上是指母亲", "示例一:\\"岱宗夫如何?⻬鲁⻘未了\\",开篇以问答形式表现泰山的雄伟,空间上跨越", "C 【解析】A.都是助词,\\"的\\"的意思;B.都是介词,\\"自从\\"的意思;C.表转折的连"]', 'D 【解析】"会当"是"终当(终要)"的意思,说明诗人写作该诗时并未登临泰山顶', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s011-q007', 'exam-chinese-7b-s011', 1, 7, '"语不惊人死不休"在《望岳》中有多处体现。请以具体诗句为例,进行分析。', '["示例一:\\"岱宗夫如何?⻬鲁⻘未了\\",开篇以问答形式表现泰山的雄伟,空间上跨越", "1\\"闪光的戒指\\"是文章的线索。2表面是指金戒指的光泽闪闪发亮,实际上是指母亲", "【甲】文中的莲\\"出淤泥而不染,濯清涟而不妖\\",表现了君子在污浊的环境中保持独", "运用了衬托的手法,用菊花和牡丹衬托莲,以突出莲的高洁品质。"]', '示例一:"岱宗夫如何?⻬鲁⻘未了",开篇以问答形式表现泰山的雄伟,空间上跨越', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s011-q008', 'exam-chinese-7b-s011', 1, 8, '下列加点词的意义和用法不相同的一项是', '["都是助词,\\"的\\"的意思;", "都是介词,\\"自从\\"的意思;", "表转折的连", "都是副词,\\"很,十分\\"的意思。"]', '表转折的连', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s011-q009', 'exam-chinese-7b-s011', 1, 9, '下列对选文有关内容的概括与分析,正确的一项是', '["C 【解析】A.都是助词,\\"的\\"的意思;B.都是介词,\\"自从\\"的意思;C.表转折的连", "运用了衬托的手法,用菊花和牡丹衬托莲,以突出莲的高洁品质。", "1借戒指 2赔戒指 3还戒指", "A"]', 'A', '', 3, '', 0, NULL, NULL, 'reading', NULL),
('exam-chinese-7b-s011-q011', 'exam-chinese-7b-s011', 1, 11, '【甲】文主要是写"莲",为什么还要写"菊"和"牡丹"?', '["1借戒指 2赔戒指 3还戒指", "【甲】文中的莲\\"出淤泥而不染,濯清涟而不妖\\",表现了君子在污浊的环境中保持独", "D 【解析】\\"会当\\"是\\"终当(终要)\\"的意思,说明诗人写作该诗时并未登临泰山顶", "运用了衬托的手法,用菊花和牡丹衬托莲,以突出莲的高洁品质。"]', '运用了衬托的手法,用菊花和牡丹衬托莲,以突出莲的高洁品质。', '', 3, '', 0, NULL, NULL, 'jiyu', NULL),
('exam-chinese-7b-s011-q012', 'exam-chinese-7b-s011', 1, 12, '【甲】【乙】两文都表现了"君子"形象,但侧重点有所不同,请结合选文简要分析。', '["示例一:\\"岱宗夫如何?⻬鲁⻘未了\\",开篇以问答形式表现泰山的雄伟,空间上跨越", "【甲】文中的莲\\"出淤泥而不染,濯清涟而不妖\\",表现了君子在污浊的环境中保持独", "1借戒指 2赔戒指 3还戒指", "这句话运用了动作描写、神态描写和语言描写。\\"瞪\\"\\"哆嗦\\"等是动作描写,母亲的话"]', '【甲】文中的莲"出淤泥而不染,濯清涟而不妖",表现了君子在污浊的环境中保持独', '', 3, '', 0, NULL, NULL, 'reading', NULL);
