-- ==========================================================
-- 考试试炼 — 语文七年级上册
-- 自动生成于 2026-05-11 02:58:55
-- ==========================================================

USE xiaohua_class;

-- Paper: 七年级语文上册第一单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-001';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-001');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-001';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-001';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-001',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册第一单元测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '第一单元：四季美景 - 包含《春》《济南的冬天》《雨的四季》《古代诗歌四首》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文上册第二单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-002';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-002');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-002';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-002';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-002',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册第二单元测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '第二单元：至爱亲情 - 包含《秋天的怀念》《散步》《散文诗二首》《世说新语二则》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文上册第三单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-003';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-003');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-003';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-003';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-003',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册第三单元测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '第三单元：学习生活 - 包含《从百草园到三味书屋》《往事依依》《再塑生命的人》《论语十二章》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文上册期中测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-004';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-004');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-004';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-004';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-004',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册期中测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '期中测试 - 覆盖第一至三单元',
  0,
  0,
  60,
  2,
  1
);

-- Paper: 七年级语文上册第四单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-005';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-005');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-005';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-005';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-005',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册第四单元测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '第四单元：人生之舟 - 包含《纪念白求恩》《回忆我的母亲》《梅岭三章》《诫子书》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文上册第五单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-006';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-006');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-006';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-006';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-006',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册第五单元测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '第五单元：人与动物 - 包含《猫》《我的白鸽》《大雁归来》《狼》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文上册第六单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-007';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-007');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-007';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-007';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-007',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册第六单元测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '第六单元：想象之翼 - 包含《小圣施威降大圣》《皇帝的新装》《女娲造人》《寓言四则》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文上册期末测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-008';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-008');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-008';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7a-008';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7a-008',
  'chinese',
  '7',
  '上册',
  1,
  '七年级语文上册期末测试卷',
  '七年级上册语文_题目与答案汇总.pdf',
  '期末测试 - 覆盖全部六个单元',
  0,
  0,
  90,
  3,
  1
);

-- ==========================================================
-- 考试试炼 — 语文七年级下册
-- 自动生成于 2026-05-11 02:58:55
-- ==========================================================

USE xiaohua_class;

-- Paper: 七年级语文下册第一单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-001';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-001');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-001';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-001';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-001',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册第一单元测试卷',
  '七年级语文下册题目集.pdf',
  '第一单元：杰出人物 - 包含《邓稼先》《说和做》《回忆鲁迅先生》《孙权劝学》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文下册第二单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-002';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-002');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-002';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-002';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-002',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册第二单元测试卷',
  '七年级语文下册题目集.pdf',
  '第二单元：家国情怀 - 包含《黄河颂》《最后一课》《土地的誓言》《木兰诗》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文下册第三单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-003';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-003');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-003';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-003';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-003',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册第三单元测试卷',
  '七年级语文下册题目集.pdf',
  '第三单元：凡人小事 - 包含《阿长与山海经》《老王》《台阶》《卖油翁》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文下册期中测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-004';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-004');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-004';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-004';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-004',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册期中测试卷',
  '七年级语文下册题目集.pdf',
  '期中测试 - 覆盖第一至三单元',
  0,
  0,
  60,
  2,
  1
);

-- Paper: 七年级语文下册第四单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-005';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-005');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-005';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-005';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-005',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册第四单元测试卷',
  '七年级语文下册题目集.pdf',
  '第四单元：中华美德 - 包含《叶圣陶先生二三事》《驿路梨花》《最苦与最乐》《陋室铭》《爱莲说》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文下册第五单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-006';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-006');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-006';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-006';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-006',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册第五单元测试卷',
  '七年级语文下册题目集.pdf',
  '第五单元：哲理之思 - 包含《紫藤萝瀑布》《一棵小桃树》《外国诗二首》《古代诗歌五首》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文下册第六单元测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-007';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-007');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-007';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-007';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-007',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册第六单元测试卷',
  '七年级语文下册题目集.pdf',
  '第六单元：科幻探险 - 包含《伟大的悲剧》《太空一日》《带上她的眼睛》《河中石兽》',
  0,
  0,
  45,
  2,
  1
);

-- Paper: 七年级语文下册期末测试卷
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-008';
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-008');
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-008';
DELETE FROM exam_papers WHERE paper_id = 'exam-chinese-7b-008';

INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  'exam-chinese-7b-008',
  'chinese',
  '7',
  '下册',
  1,
  '七年级语文下册期末测试卷',
  '七年级语文下册题目集.pdf',
  '期末测试 - 覆盖全部六个单元',
  0,
  0,
  90,
  3,
  1
);
