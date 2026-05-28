INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, status)
VALUES ('exam-math-7b-002', 'math', '7', '下册', 1, '平面直角坐标系', '平面直角坐标系_全章素养达标训练A.pdf', 19, 19, 1)
ON DUPLICATE KEY UPDATE title = VALUES(title), total_questions = VALUES(total_questions);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q01', 'exam-math-7b-002', 1, 1, '七年级数学 ·  下册
"平面直角坐标系"
全章素养达标训练（A）
建议完成时间：40分钟
满分：100分    附加题：20分

2
"平面直角坐标系"全章素养达标训练（A）
建议完成时间：40分钟    满分：100分    附加题：20分    等级：________', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q02', 'exam-math-7b-002', 3, 2, '选择题（每小题4分，共32分）', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q03', 'exam-math-7b-002', 2, 3, '根据下列表述，能够确定位置的是（    ）
A. 甲地在乙地的正东方向上
B. 一只风筝飞到距A处20 m处
C. 某市位于北纬30°，东经120°
D. 影院座位在一楼二排', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q04', 'exam-math-7b-002', 2, 4, '在平面直角坐标系中，点(1,2)位于（    ）
A. 第一象限
B. 第二象限
C. 第三象限
D. 第四象限', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q05', 'exam-math-7b-002', 2, 5, '已知点P在x轴上，位于原点右侧，距离原点3个单位长度，则点P的坐标是（    ）
A. (−3,0)
B. (3,0)
C. (0,−3)
D. (0,3)', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q06', 'exam-math-7b-002', 2, 6, '如图1，在平面直角坐标系中，点O为坐标原点，点P的坐标为(2,1)，则点Q的坐标为（    ）
A. (3,0)
B. (0,2)
C. (3,2)
D. (1,2)', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q07', 'exam-math-7b-002', 2, 7, '在平面直角坐标系中，把点A(−2,3)平移到点A′(1,5)，下列平移方式正确的是（    ）
A. 先向右平移3个单位长度，再向下平移2个
单位长度
B. 先向左平移3个单位长度，再向下平移2个单
位长度
C. 先向左平移3个单位长度，再向上平移2个单
位长度
D. 先向右平移3个单位长度，再向上平移2个单
位长度

3', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q08', 'exam-math-7b-002', 2, 8, '图3是一所学校的平面示意图。若用(3,2)表示教学楼，(4,0)表示旗杆，则实验楼的位置可表示成
（    ）
A. (1,−2)
B. (−2,1)
C. (−3,2)
D. (2,−3)', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q09', 'exam-math-7b-002', 2, 9, '已知点A(1,0)，B(0,2)，点P在x轴上，且三角形PAB的面积为5，则点P的坐标为（    ）
A. (−4,0)
B. (6,0)
C. (−4,0)或(6,0)
D. 无法确定', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q10', 'exam-math-7b-002', 3, 10, '填空题（每空3分，共24分）', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q11', 'exam-math-7b-002', 3, 11, '点(−3,5)到x轴的距离是
个单位长度，到y轴的距离是
个单位长度。', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q12', 'exam-math-7b-002', 3, 12, '如图4，小刚在小明的
方向的
m处。', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q13', 'exam-math-7b-002', 3, 13, '长方形ABCD在平面直角坐标系中的位置如图5所示，AB∥y轴，AD∥x轴，AB=6，AD=5，
C(3,−3)，则点A的坐标是
。', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q14', 'exam-math-7b-002', 3, 14, '在同一平面直角坐标系中，点A的坐标为(−2,1)，点B的坐标为(−2,x)，且线段AB的长为7，则x=
。

4', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q15', 'exam-math-7b-002', 3, 15, '如图7，动点P在平面直角坐标系中按图中箭头所示方向运动，第1次从原点运动到点(1,1)，第2次
运动到点(2,0)，第3次运动到点(3,2)…… 按这样的规律，经过2025次运动后，点P的坐标是
。', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q16', 'exam-math-7b-002', 5, 16, '解答题（共44分）', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q17', 'exam-math-7b-002', 3, 17, '（满分14分）如图8，在平面直角坐标系中，已知三角形ABC的三个顶点坐标分别为A(−1,0)，
B(−3,−2)，C(0,−3)。
(1)（6分）在平面直角坐标系中，画出三角形ABC。
(2)（8分）将三角形ABC向右平移3个单位长度，再向上平移1个单位长度，得到三角形A1B1C1。
请画出三角形A1B1C1，并写出点B1的坐标。', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q18', 'exam-math-7b-002', 3, 18, '（满分14分）已知点A(3a−6,a+1)，分别根据下列条件，求出点A的坐标。
(1)（7分）点A在x轴上。
(2)（7分）点A在过点P(3,−2)，且与y轴平行的直线上。

5
附加题（共20分）', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-002-q19', 'exam-math-7b-002', 5, 19, '（满分20分）理解与应用
【阅读材料】在平面直角坐标系中，对于P，Q两点给出如下定义：若点P到x轴、y轴的距离之差的
绝对值等于点Q到x轴、y轴的距离之差的绝对值，则称P，Q两点互为“等差点”。例如：点P(−1,2)
与点Q(4,3)到x轴、y轴的距离之差的绝对值都等于1，它们互为“等差点”。
【定义应用】(1)（6分）有下列各点：①(−4,7)，②(−3,1)，③(3,−6)，其中与(2,−5)互为“等差点”
的有
。（填序号）
【问题拓展】(2)（14分）若点M(−3,5)与点N(1,n−1)互为“等差点”，则n的值是多少？', NULL, '', '', 1, 0, NULL, 'math_coordinate', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);