INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, status)
VALUES ('exam-math-7b-001', 'math', '7', '下册', 1, '相交线与平行线', '相交线与平行线_全章素养达标训练B.pdf', 22, 22, 1)
ON DUPLICATE KEY UPDATE title = VALUES(title), total_questions = VALUES(total_questions);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q01', 'exam-math-7b-001', 1, 1, '七年级下册 ·  人教版
"相交线与平行线"
全章素养达标训练（B）
班级：__________
姓名：__________
（建议完成时间：40分钟　满分：100分　附加题：20分）

2
"相交线与平行线"全章素养达标训练（B）
（建议完成时间：40分钟　满分：100分　附加题：20分）', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q02', 'exam-math-7b-001', 3, 2, '选择题（每小题4分，共32分）', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q03', 'exam-math-7b-001', 2, 3, '下列各图中，
 和 
 为对顶角的是（　　）.', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q04', 'exam-math-7b-001', 2, 4, '如图1，在同一平面内，若 
，
，且垂足都为 
，则 
 与 
 重合，其数学
依据是（　　）.
A. 两点之间，线段最短
B. 垂线段最短
C. 经过直线外一点，有且只有一条直线与这条直线平行
D. 在同一平面内，过一点有且只有一条直线与已知直线垂直', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q05', 'exam-math-7b-001', 2, 5, '下列说法正确的是（　　）.
A. 命题"同旁内角互补"是真命题
B. "作线段 
"这句话是命题
C. "对顶角相等"是定义
D. 定理及推论可以作为证明的依据', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q06', 'exam-math-7b-001', 2, 6, '如图2，将三角形 
 沿 
 方向平移至三角形 
 的位置，若 
，
，则平移距离为（　　）.
A. 2
B. 3
C. 4
D. 5
∠1
∠2
OA ⊥l
OB ⊥l
O
OA
OB
AB
ABC
BA
A B C
′
′
′
A B =
′
5
AB =
′
1

3', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q07', 'exam-math-7b-001', 2, 7, '如图3，直线 
，
，
 相交，若 
，则图中用数字标注的角（
 除
外）与 
 相等的有（　　）.
A. 1个
B. 2个
C. 3个
D. 4个', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q08', 'exam-math-7b-001', 2, 8, '如图4，点 
 在 
 的延长线上，下列条件能判断 
 的是（　　）.
A. 
B. 
C. 
D.', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q09', 'exam-math-7b-001', 2, 9, '如图5，有下列说法：
    ① 若 
，则 
；
    ② 若 
，则 
；
    ③ 若 
，则 
；
    ④ 若 
，
，则 
。
其中正确的说法有（　　）.
A. 1个
B. 2个
C. 3个
D. 4个', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q10', 'exam-math-7b-001', 2, 10, '如图6，一条公路修到湖边时，需拐弯绕道而过，第一次拐弯的角是 
，第二次
拐弯的角是 
，第三次拐弯的角是 
，此时的道路恰好和第一次拐弯之前的
道路平行，
 的度数为（　　）.
AB
CD
EF
∠1 + ∠5 = 180∘
∠1
∠1
E
AC
AB ∥CD
∠3 = ∠4
∠D + ∠ACD = 180∘
∠D = ∠DCE
∠1 = ∠2
∠1 = ∠2
∠D = ∠4
∠C = ∠D
∠4 = ∠C
∠A = ∠F
∠1 = ∠2
∠1 = ∠2
∠C = ∠D
∠A = ∠F
∠MAB = 115∘
∠ABC = 145∘
∠BCN
∠BCN

4
A. 
B. 
C. 
D.', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q11', 'exam-math-7b-001', 3, 11, '填空题（每空3分，共24分）', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q12', 'exam-math-7b-001', 3, 12, '写出一个能说明命题"若 
，则 
"是假命题的例子：
．', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q13', 'exam-math-7b-001', 3, 13, '如图7，
 和 
 是直线 
，
 被直线
所截形成的内错角；
的同位角有
．', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q14', 'exam-math-7b-001', 3, 14, '图8是地球截面图，其中 
，
 分别表示赤道和南回归线，冬至正午时，太阳光直射南回
归线（太阳光线 
 的延长线经过地心 
），此时，太阳光线与地面水平线 
 垂直．若
，则 
 的度数是
．', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q15', 'exam-math-7b-001', 3, 15, '如图9，
，
，
，
 和 
 的位置关系是
，
．
115∘
145∘
150∘
160∘
a > b
a >
2
b2
∠A
∠ACD
AB
CD
∠B
AB
CD
MD
O
EF
∠MDN = 23 26
∘
′
∠EDN
∠AFE = ∠ABC
DG ∥BE
∠DGB = 130∘
EF
BC
∠FEB =
∘

5', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q16', 'exam-math-7b-001', 3, 16, '如图10，有一块长为  m、宽为3 m的长方形地，中间阴影部分是一条小路，空白部分为草
地，小路的左边线向右平移1 m 能得到它的右边线．若草地的面积为 
，则 
．', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q17', 'exam-math-7b-001', 2, 17, '如图11，已知 
，
，
 的交点为 
，现作如下操作：
    第一次操作，分别作 
 和 
 的平分线，交点为 
；
    第二次操作，分别作 
 和 
 的平分线，交点为 
；
    第三次操作，分别作 
 和 
 的平分线，交点为 
；
    ……第 
（
）次操作，分别作 
 和 
 的平分线，交点为 
．若
，则 
．（用含 
， 的代数式表示）', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q18', 'exam-math-7b-001', 5, 18, '解答题（共44分）', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q19', 'exam-math-7b-001', 3, 19, '（满分14分）如图12，在方格纸中，三角形 
 的三个顶点均在小方格的顶点上．
(1)（3分）过点 
 作 
 的平行线．
(2)（3分）过点 
 作 
 的垂线段，垂足为 
．
a
10 m2
a =
AB ∥CD
BE
DE
E
∠ABE
∠CDE
E
​1
∠ABE
​1
∠CDE
​1
E
​2
∠ABE
​2
∠CDE
​2
E
​3
n
n ≥2
∠ABE
​
n−1
∠CDE
​
n−1
E
​n
∠E
​ =
n
α∘
∠BED =
∘
α
n
ABC
C
AB
A
BC
D

6
(3)（4分）比较线段 
 和线段 
 的大小，并说明理由．
(4)（4分）将三角形 
 先向下平移5格，再向右平移6格得到三角形 
（点 
 的对应点
为点 
，点 
 的对应点为点 
，点 
 的对应点为点 
），画出三角形 
．', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q20', 'exam-math-7b-001', 3, 20, '（满分14分）如图13，直线 
，
 相交于点 
，
 平分 
，
 平分 
．
(1)（7分）请判断 
，
 的位置关系，并说明理由．
(2)（7分）已知 
，求 
 的度数．', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q21', 'exam-math-7b-001', 2, 21, '（满分16分）探究与证明
【推理证明】(1)（5分）如图14，已知 
，
，求证 
．请补全
下面的证明过程．
证明：
（已知），
（
）．
（已知），
（等量代换）．
（
）．
【迁移学习】(2)（5分）若已知条件中的"
"不变，将题设"
"与结论"
"调换，所得命题是真命题还是假命题？若是真命题，则仿照(1)写出证明过程；若
是假命题，则请举出反例．
AB
AD
ABC
EFG
A
E
B
F
C
G
EFG
AB
CD
O
OE
∠AOC
OF
∠AOD
OE
OF
∠AOC : ∠AOF = 2 : 3
∠BOE
∠A = ∠C
AB ∥CD
BC ∥AD
∵AB ∥CD
∴∠ABE = ∠C
∵∠A = ∠C
∴∠ABE =
∴BC ∥AD
∠A = ∠C
AB ∥CD
BC ∥AD

7
【拓展应用】(3)（6分）如图14，已知有三个条件 ① 
，② 
，
③ 
，选出两个作为题设，另一个作为结论组成一个命题，能组成多少个真命题？请
将这些真命题用"如果……那么……"的形式写出来．
附加题（共20分）', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('exam-math-7b-001-q22', 'exam-math-7b-001', 3, 22, '（满分20分）点 
 在射线 
 上，点 
，
 为射线 
 上的两个动点，满足 
，
，
 平分 
．
(1)（6分）如图15，当点 
 在点 
 右侧时，求证 
．
(2)（6分）如图16，当点 
 在点 
 左侧时，求证 
．
(3)（8分）如图17，在(2)的条件下，
 为 
 延长线上一点，
 平分 
，交 
于点 
，
 平分 
，交 
 于点 
，连接 
．当 
，
 时，求 
 的度数．
∠ADC = ∠ABC
AB ∥CD
BC ∥AD
E
DA
F
G
BC
∠DBF =
∠DEF
∠BDG = ∠BGD
DG
∠BDE
G
F
BD ∥EF
G
F
∠DGE = ∠BDG + ∠FEG
P
BD
DM
∠BDG
BC
M
DN
∠P DM
EF
N
NG
DG ⊥NG
∠B −
∠DNG = ∠EDN
∠B', NULL, '', '', 1, 0, NULL, 'math_intersect_parallel', 1)
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);