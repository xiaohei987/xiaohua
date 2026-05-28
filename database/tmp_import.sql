DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%');
DELETE FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_questions WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_papers WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';

-- ==========================================================
-- 考试试炼 — 七年级上册
-- Generated: 2026-05-11 03:17:08
-- ==========================================================

USE xiaohua_class;

-- Paper: 七年级语文上册第一单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-001') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-001';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-001';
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
  '第一单元：四季美景',
  20,
  44,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-001-q01', 'exam-chinese-7a-001', 1, 1, '《春》的作者是哪位现代著名散文家？', '["老舍", "朱自清", "鲁迅", "巴金"]', '朱自清', '《春》是现代著名散文家朱自清的经典作品，创作于1933年。', 2, 0),
('exam-chinese-7a-001-q02', 'exam-chinese-7a-001', 2, 2, '盼望着，盼望着，东风来了，_________。', NULL, '春天的脚步近了', '这是文章开头的经典句子，运用反复修辞表达了作者对春天的急切盼望。', 2, 0),
('exam-chinese-7a-001-q03', 'exam-chinese-7a-001', 1, 3, '作者把春天比作"刚落地的娃娃""小姑娘""健壮的青年"，主要运用的修辞手法是？', '["排比和拟人", "比喻和排比", "夸张和比喻", "对比和拟人"]', '比喻和排比', '作者用三个比喻构成排比，从不同角度赞美春天的"新""美""力"。', 2, 0),
('exam-chinese-7a-001-q04', 'exam-chinese-7a-001', 2, 4, '小草偷偷地从土里_________，嫩嫩的，绿绿的。', NULL, '钻出来', '"钻"字生动地写出了小草顽强不屈的生命力。', 2, 0),
('exam-chinese-7a-001-q05', 'exam-chinese-7a-001', 1, 5, '下列对课文内容理解不正确的一项是？', '["文章描绘了春草图、春花图、春风图、春雨图、迎春图五幅画面", "\\"红的像火，粉的像霞，白的像雪\\"描写的是春花的颜色", "\\"吹面不寒杨柳风\\"出自志南和尚的《绝句》", "文章表达了对冬天的留恋之情"]', '文章表达了对冬天的留恋之情', '文章表达的是对春天的热爱和赞美，而非对冬天的留恋。', 2, 0),
('exam-chinese-7a-001-q06', 'exam-chinese-7a-001', 1, 6, '《济南的冬天》的作者老舍，原名是什么？', '["周树人", "舒庆春", "沈德鸿", "李尧棠"]', '舒庆春', '老舍，原名舒庆春，字舍予，北京人，现代著名作家。', 2, 0),
('exam-chinese-7a-001-q07', 'exam-chinese-7a-001', 2, 7, '济南的冬天是_________的。', NULL, '温晴', '"温晴"是济南冬天最突出的特点，也是全文描写的中心。', 2, 0),
('exam-chinese-7a-001-q08', 'exam-chinese-7a-001', 1, 8, '作者把济南比作什么，来表现其温暖安适的特点？', '["摇篮", "小摇篮", "母亲", "婴儿"]', '小摇篮', '作者把济南四周的小山比作"小摇篮"，生动形象地写出了济南的地形特点和温暖安适的环境。', 2, 0),
('exam-chinese-7a-001-q09', 'exam-chinese-7a-001', 2, 9, '天儿越晴，水藻越绿，就凭这些绿的精神，水也_________。', NULL, '不忍得冻上', '运用拟人手法，写出了济南冬天水的温柔多情。', 2, 0),
('exam-chinese-7a-001-q10', 'exam-chinese-7a-001', 1, 10, '下列对课文理解正确的一项是？', '["济南的冬天是寒冷的", "作者认为济南的冬天是响晴的", "文章主要描写了济南的雪景", "作者对济南的冬天没有特别的感情"]', '作者认为济南的冬天是响晴的', '文章开篇即说"济南的冬天是响晴的"，全文围绕这一特点展开描写。', 2, 0),
('exam-chinese-7a-001-q11', 'exam-chinese-7a-001', 1, 11, '《雨的四季》中，作者认为夏天的雨有什么特点？', '["温柔而娇媚", "热烈而粗犷", "端庄而沉思", "自然而平静"]', '热烈而粗犷', '作者用"热烈而粗犷"来形容夏雨，突出夏雨来得急、去得快的特点。', 2, 0),
('exam-chinese-7a-001-q12', 'exam-chinese-7a-001', 2, 12, '春雨的特点是_________而_________。', NULL, '温柔 娇媚', '作者用"温柔而娇媚"来形容春雨，写出了春雨细柔、滋润万物的特点。', 2, 0),
('exam-chinese-7a-001-q13', 'exam-chinese-7a-001', 1, 13, '下列对课文内容理解不正确的一项是？', '["作者喜欢雨，因为雨给他的生命带来活力", "秋雨的特点是\\"端庄而沉思\\"", "冬雨的特点是\\"自然而平静\\"", "作者只喜欢春天的雨"]', '作者只喜欢春天的雨', '作者喜爱四季的雨，不同季节的雨有不同的美。', 2, 0),
('exam-chinese-7a-001-q14', 'exam-chinese-7a-001', 2, 14, '雨，似乎也像_________，降临在探索者的心头。', NULL, '出嫁生了孩子的妇人', '作者用比喻手法写出了秋雨的成熟稳重。', 2, 0),
('exam-chinese-7a-001-q15', 'exam-chinese-7a-001', 3, 15, '东临碣石，以观沧海。
请默写出下句', NULL, '水何澹澹，山岛竦峙。', '出自曹操《观沧海》，描写大海的壮阔景象。', 3, 0),
('exam-chinese-7a-001-q16', 'exam-chinese-7a-001', 3, 16, '潮平两岸阔，风正一帆悬。
请默写出下句', NULL, '海日生残夜，江春入旧年。', '出自王湾《次北固山下》，蕴含新旧交替的哲理。', 3, 0),
('exam-chinese-7a-001-q17', 'exam-chinese-7a-001', 1, 17, '"我寄愁心与明月，随君直到夜郎西"表达了诗人怎样的情感？', '["对朋友的思念与担忧", "对故乡的思念", "对美景的赞美", "对功名的渴望"]', '对朋友的思念与担忧', '李白得知王昌龄被贬，写下此诗表达对友人的深切关怀。', 2, 0),
('exam-chinese-7a-001-q18', 'exam-chinese-7a-001', 3, 18, '枯藤老树昏鸦，小桥流水人家，古道西风瘦马。
请默写出下句', NULL, '夕阳西下，断肠人在天涯。', '出自马致远《天净沙·秋思》，被誉为"秋思之祖"。', 3, 0),
('exam-chinese-7a-001-q19', 'exam-chinese-7a-001', 1, 19, '《观沧海》的作者是？', '["刘备", "孙权", "曹操", "诸葛亮"]', '曹操', '《观沧海》是东汉末年政治家、军事家、诗人曹操的名作。', 2, 0),
('exam-chinese-7a-001-q20', 'exam-chinese-7a-001', 3, 20, '杨花落尽子规啼，闻道龙标过五溪。
请默写出下句', NULL, '我寄愁心与明月，随君直到夜郎西。', '出自李白《闻王昌龄左迁龙标遥有此寄》。', 3, 0)
;

-- Paper: 七年级语文上册第二单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-002') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-002';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-002';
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
  '第二单元：至爱亲情',
  18,
  38,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-002-q01', 'exam-chinese-7a-002', 1, 1, '《秋天的怀念》的作者史铁生，在文中回忆的是谁？', '["父亲", "母亲", "奶奶", "姐姐"]', '母亲', '文章回忆了母亲在自己双腿瘫痪后默默付出的伟大母爱。', 2, 0),
('exam-chinese-7a-002-q02', 'exam-chinese-7a-002', 2, 2, '母亲扑过来抓住我的手，忍住哭声说："咱娘儿俩在一块儿，_________。"', NULL, '好好儿活，好好儿活', '"好好儿活"是全文的关键语句，体现了母亲对儿子的期望和生命的坚韧。', 2, 0),
('exam-chinese-7a-002-q03', 'exam-chinese-7a-002', 1, 3, '文章标题"秋天的怀念"中，"秋天"有什么含义？', '["只指故事发生的季节", "象征作者生命的成熟与对母亲的怀念", "暗示天气变冷", "与春天的希望形成对比"]', '象征作者生命的成熟与对母亲的怀念', '"秋天"既指母亲去世的季节，也象征着作者在经历磨难后的生命成熟。', 2, 0),
('exam-chinese-7a-002-q04', 'exam-chinese-7a-002', 2, 4, '黄色的花淡雅，白色的花高洁，紫红色的花热烈而深沉，_________。', NULL, '泼泼洒洒，秋风中正开得烂漫', '作者借菊花描写，表达了对母亲的怀念和对生命的领悟。', 2, 0),
('exam-chinese-7a-002-q05', 'exam-chinese-7a-002', 1, 5, '下列对课文理解不正确的一项是？', '["文章表达了对母亲深深的怀念和愧疚", "\\"我\\"双腿瘫痪后脾气变得暴躁", "母亲一直隐瞒自己的病情", "作者认为母亲不理解自己"]', '作者认为母亲不理解自己', '母亲非常理解儿子，小心翼翼地呵护着儿子脆弱的内心。', 2, 0),
('exam-chinese-7a-002-q06', 'exam-chinese-7a-002', 1, 6, '《散步》一文中，走大路还是走小路的分歧发生在谁之间？', '["夫妻之间", "母子之间", "祖孙之间", "父子之间"]', '祖孙之间', '母亲想走大路，儿子想走小路，体现了老一辈和晚辈的不同需求。', 2, 0),
('exam-chinese-7a-002-q07', 'exam-chinese-7a-002', 2, 7, '但我和妻子都是慢慢地，稳稳地，走得很仔细，好像我背上的同她背上的加起来，就是_________。', NULL, '整个世界', '"整个世界"形象地说明了中年一代肩负的责任——上有老下有小。', 2, 0),
('exam-chinese-7a-002-q08', 'exam-chinese-7a-002', 1, 8, '文章的主题是？', '["描写春天的美景", "表现尊老爱幼的传统美德", "批评现代社会的人际关系", "探讨人生的意义"]', '表现尊老爱幼的传统美德', '文章通过一家三代散步的小事，表现了中华民族尊老爱幼的传统美德。', 2, 0),
('exam-chinese-7a-002-q09', 'exam-chinese-7a-002', 2, 9, '我的母亲虽然高大，然而很瘦，_________。', NULL, '自然不算重', '作者通过对比，写出了照顾老小的责任感。', 2, 0),
('exam-chinese-7a-002-q10', 'exam-chinese-7a-002', 1, 10, '《金色花》的作者是？', '["冰心", "泰戈尔", "鲁迅", "老舍"]', '泰戈尔', '《金色花》是印度诗人泰戈尔的作品，表达了对母亲的依恋。', 2, 0),
('exam-chinese-7a-002-q11', 'exam-chinese-7a-002', 1, 11, '《荷叶·母亲》中，作者把母亲比作什么？', '["荷花", "荷叶", "红莲", "白莲"]', '荷叶', '作者借雨中荷叶庇护红莲的景象，联想到母亲对子女的呵护。', 2, 0),
('exam-chinese-7a-002-q12', 'exam-chinese-7a-002', 2, 12, '母亲啊！你是_________，我是红莲，心中的雨点来了，除了你，谁是我在无遮拦天空下的荫蔽？', NULL, '荷叶', '运用比喻手法，表达了母亲对子女的庇护之情。', 2, 0),
('exam-chinese-7a-002-q13', 'exam-chinese-7a-002', 1, 13, '《金色花》中，孩子变成金色花后做了哪些事？', '["只在枝头跳舞", "在母亲祷告时散发香气，在母亲读书时投影", "到处飞来飞去", "帮助母亲做家务"]', '在母亲祷告时散发香气，在母亲读书时投影', '孩子变成金色花，默默地陪伴着母亲，表达了对母亲的依恋和爱。', 2, 0),
('exam-chinese-7a-002-q14', 'exam-chinese-7a-002', 3, 14, '谢太傅寒雪日内集，与儿女讲论文义。
请默写出下句', NULL, '俄而雪骤，公欣然曰："白雪纷纷何所似？"', '出自《咏雪》，描写了谢太傅与儿女讨论雪景的雅事。', 3, 0),
('exam-chinese-7a-002-q15', 'exam-chinese-7a-002', 1, 15, '"未若柳絮因风起"是谁说的？', '["谢太傅", "胡儿", "谢道韫", "陈太丘"]', '谢道韫', '谢道韫用"柳絮因风起"比喻雪花，被誉为"咏絮之才"。', 2, 0),
('exam-chinese-7a-002-q16', 'exam-chinese-7a-002', 3, 16, '陈太丘与友期行，期日中。过中不至，太丘舍去，去后乃至。
请默写出下句', NULL, '元方时年七岁，门外戏。', '出自《陈太丘与友期行》，交代了元方的年龄和当时的情境。', 3, 0),
('exam-chinese-7a-002-q17', 'exam-chinese-7a-002', 1, 17, '《陈太丘与友期行》中，元方反驳友人的两个依据是什么？', '["友人不守信、对子骂父", "友人迟到、态度傲慢", "友人不请自来、言语粗鲁", "友人失信、不讲礼貌"]', '友人不守信、对子骂父', '元方指出友人"日中不至，则是无信；对子骂父，则是无礼"。', 2, 0),
('exam-chinese-7a-002-q18', 'exam-chinese-7a-002', 2, 18, '兄子胡儿曰："撒盐空中差可拟。"兄女曰："_________。"', NULL, '未若柳絮因风起', '"咏絮之才"的典故即来源于此。', 2, 0)
;

-- Paper: 七年级语文上册第三单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-003') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-003';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-003';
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
  '第三单元：学习生活',
  19,
  41,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-003-q01', 'exam-chinese-7a-003', 1, 1, '《从百草园到三味书屋》的作者鲁迅，原名是？', '["周作人", "周树人", "周建人", "沈从文"]', '周树人', '鲁迅，原名周树人，字豫才，浙江绍兴人，伟大的文学家、思想家、革命家。', 2, 0),
('exam-chinese-7a-003-q02', 'exam-chinese-7a-003', 2, 2, '不必说碧绿的菜畦，光滑的石井栏，高大的皂荚树，_________。', NULL, '紫红的桑椹', '运用排比手法，写出了百草园景物的丰富多彩。', 2, 0),
('exam-chinese-7a-003-q03', 'exam-chinese-7a-003', 1, 3, '文中"美女蛇"的故事有什么作用？', '["增加了百草园的神秘色彩", "说明百草园很危险", "批评封建迷信", "表现长妈妈的愚昧"]', '增加了百草园的神秘色彩', '"美女蛇"的故事增添了百草园的神秘感，符合儿童的好奇心理。', 2, 0),
('exam-chinese-7a-003-q04', 'exam-chinese-7a-003', 2, 4, '三味书屋后面也有一个园，虽然小，但在那里也可以_________。', NULL, '爬上花坛去折腊梅花', '写出了即使在规矩森严的书屋，孩子们也能找到乐趣。', 2, 0),
('exam-chinese-7a-003-q05', 'exam-chinese-7a-003', 1, 5, '下列对课文理解不正确的一项是？', '["百草园是作者童年的乐园", "三味书屋是完全枯燥无味的地方", "寿镜吾先生是一位严而不厉的老师", "文章表达了对童年生活的怀念"]', '三味书屋是完全枯燥无味的地方', '三味书屋虽然规矩多，但作者也在其中找到了一些乐趣，并非完全枯燥。', 2, 0),
('exam-chinese-7a-003-q06', 'exam-chinese-7a-003', 1, 6, '"往事依依"中的"依依"是什么意思？', '["依依不舍", "萦绕胸怀，十分留恋", "模糊不清", "遥远"]', '萦绕胸怀，十分留恋', '"依依"形容萦绕胸怀、十分留恋的样子，表达了对往事的深切怀念。', 2, 0),
('exam-chinese-7a-003-q07', 'exam-chinese-7a-003', 2, 7, '往事依依，_________。', NULL, '历历在目', '作者回忆往事，仿佛就在眼前。', 2, 0),
('exam-chinese-7a-003-q08', 'exam-chinese-7a-003', 1, 8, '作者回忆了哪些往事？', '["只看山水画", "看山水画、读《水浒传》、听国文老师讲课等", "只读《水浒传》", "只听国文老师讲课"]', '看山水画、读《水浒传》、听国文老师讲课等', '作者回忆了多件往事，这些往事都对她的成长产生了深远影响。', 2, 0),
('exam-chinese-7a-003-q09', 'exam-chinese-7a-003', 2, 9, '书，给我以广阔的天地，_________。', NULL, '而其中编织我童年美丽的生活花环的', '作者将书比作编织童年生活的材料，表达了对读书的热爱。', 2, 0),
('exam-chinese-7a-003-q10', 'exam-chinese-7a-003', 1, 10, '《再塑生命的人》的作者海伦·凯勒是哪国人？', '["英国", "法国", "美国", "德国"]', '美国', '海伦·凯勒是美国著名女作家、教育家、慈善家、社会活动家。', 2, 0),
('exam-chinese-7a-003-q11', 'exam-chinese-7a-003', 2, 11, '莎莉文老师来到我家的这一天，是我_________。', NULL, '一生中最重要的一天', '莎莉文老师的到来改变了海伦·凯勒的命运。', 2, 0),
('exam-chinese-7a-003-q12', 'exam-chinese-7a-003', 1, 12, '"水唤醒了我的灵魂，并给予我光明、希望、快乐和自由"这句话的含义是？', '["水是生命之源", "通过\\"水\\"这个事物，作者明白了事物的名称和概念", "作者喜欢喝水", "水让作者感到凉爽"]', '通过"水"这个事物，作者明白了事物的名称和概念', '"水"是海伦认识世界的起点，从此她明白了文字与事物的联系。', 2, 0),
('exam-chinese-7a-003-q13', 'exam-chinese-7a-003', 2, 13, '啊！世界上还有比我更幸福的孩子吗？_________。', NULL, '没有', '表达了作者遇到好老师后的幸福感。', 2, 0),
('exam-chinese-7a-003-q14', 'exam-chinese-7a-003', 3, 14, '学而时习之，不亦说乎？
请默写出下句', NULL, '有朋自远方来，不亦乐乎？', '《论语》开篇第一章，表达了对学习和友谊的重视。', 3, 0),
('exam-chinese-7a-003-q15', 'exam-chinese-7a-003', 3, 15, '学而不思则罔，
请默写出下句', NULL, '思而不学则殆。', '强调学习与思考要相结合。', 3, 0),
('exam-chinese-7a-003-q16', 'exam-chinese-7a-003', 1, 16, '"温故而知新，可以为师矣"的意思是？', '["复习旧知识就能成为老师", "温习旧知识能有新体会，就可以做老师了", "老师要经常复习旧知识", "新知识比旧知识更重要"]', '温习旧知识能有新体会，就可以做老师了', '这句话强调复习旧知识的重要性，并从中获得新的理解和体会。', 2, 0),
('exam-chinese-7a-003-q17', 'exam-chinese-7a-003', 3, 17, '三人行，必有我师焉。
请默写出下句', NULL, '择其善者而从之，其不善者而改之。', '表达了虚心向他人学习的态度。', 3, 0),
('exam-chinese-7a-003-q18', 'exam-chinese-7a-003', 2, 18, '知之者不如好之者，_________。', NULL, '好之者不如乐之者', '强调以学习为乐的重要性。', 2, 0),
('exam-chinese-7a-003-q19', 'exam-chinese-7a-003', 1, 19, '"不义而富且贵，于我如浮云"体现了孔子怎样的态度？', '["鄙视财富", "反对通过不正当手段获取财富", "认为富贵不重要", "喜欢过贫穷的生活"]', '反对通过不正当手段获取财富', '孔子反对的是不义之财，而非富贵本身。', 2, 0)
;

-- Paper: 七年级语文上册期中测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-004') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-004';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-004';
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
  '期中测试（第一至三单元）',
  24,
  48,
  60,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-004-q01', 'exam-chinese-7a-004', 2, 1, '小草偷偷地从土里_________，嫩嫩的，绿绿的。', NULL, '钻出来', '"钻"字生动地写出了小草顽强不屈的生命力。', 2, 0),
('exam-chinese-7a-004-q02', 'exam-chinese-7a-004', 1, 2, '《春》的作者是哪位现代著名散文家？', '["老舍", "朱自清", "鲁迅", "巴金"]', '朱自清', '《春》是现代著名散文家朱自清的经典作品，创作于1933年。', 2, 0),
('exam-chinese-7a-004-q03', 'exam-chinese-7a-004', 2, 3, '天儿越晴，水藻越绿，就凭这些绿的精神，水也_________。', NULL, '不忍得冻上', '运用拟人手法，写出了济南冬天水的温柔多情。', 2, 0),
('exam-chinese-7a-004-q04', 'exam-chinese-7a-004', 1, 4, '作者把济南比作什么，来表现其温暖安适的特点？', '["摇篮", "小摇篮", "母亲", "婴儿"]', '小摇篮', '作者把济南四周的小山比作"小摇篮"，生动形象地写出了济南的地形特点和温暖安适的环境。', 2, 0),
('exam-chinese-7a-004-q05', 'exam-chinese-7a-004', 1, 5, '"我寄愁心与明月，随君直到夜郎西"表达了诗人怎样的情感？', '["对朋友的思念与担忧", "对故乡的思念", "对美景的赞美", "对功名的渴望"]', '对朋友的思念与担忧', '李白得知王昌龄被贬，写下此诗表达对友人的深切关怀。', 2, 0),
('exam-chinese-7a-004-q06', 'exam-chinese-7a-004', 1, 6, '作者把春天比作"刚落地的娃娃""小姑娘""健壮的青年"，主要运用的修辞手法是？', '["排比和拟人", "比喻和排比", "夸张和比喻", "对比和拟人"]', '比喻和排比', '作者用三个比喻构成排比，从不同角度赞美春天的"新""美""力"。', 2, 0),
('exam-chinese-7a-004-q07', 'exam-chinese-7a-004', 2, 7, '春雨的特点是_________而_________。', NULL, '温柔 娇媚', '作者用"温柔而娇媚"来形容春雨，写出了春雨细柔、滋润万物的特点。', 2, 0),
('exam-chinese-7a-004-q08', 'exam-chinese-7a-004', 2, 8, '盼望着，盼望着，东风来了，_________。', NULL, '春天的脚步近了', '这是文章开头的经典句子，运用反复修辞表达了作者对春天的急切盼望。', 2, 0),
('exam-chinese-7a-004-q09', 'exam-chinese-7a-004', 2, 9, '黄色的花淡雅，白色的花高洁，紫红色的花热烈而深沉，_________。', NULL, '泼泼洒洒，秋风中正开得烂漫', '作者借菊花描写，表达了对母亲的怀念和对生命的领悟。', 2, 0),
('exam-chinese-7a-004-q10', 'exam-chinese-7a-004', 1, 10, '《秋天的怀念》的作者史铁生，在文中回忆的是谁？', '["父亲", "母亲", "奶奶", "姐姐"]', '母亲', '文章回忆了母亲在自己双腿瘫痪后默默付出的伟大母爱。', 2, 0),
('exam-chinese-7a-004-q11', 'exam-chinese-7a-004', 2, 11, '我的母亲虽然高大，然而很瘦，_________。', NULL, '自然不算重', '作者通过对比，写出了照顾老小的责任感。', 2, 0),
('exam-chinese-7a-004-q12', 'exam-chinese-7a-004', 2, 12, '兄子胡儿曰："撒盐空中差可拟。"兄女曰："_________。"', NULL, '未若柳絮因风起', '"咏絮之才"的典故即来源于此。', 2, 0),
('exam-chinese-7a-004-q13', 'exam-chinese-7a-004', 1, 13, '"未若柳絮因风起"是谁说的？', '["谢太傅", "胡儿", "谢道韫", "陈太丘"]', '谢道韫', '谢道韫用"柳絮因风起"比喻雪花，被誉为"咏絮之才"。', 2, 0),
('exam-chinese-7a-004-q14', 'exam-chinese-7a-004', 1, 14, '文章标题"秋天的怀念"中，"秋天"有什么含义？', '["只指故事发生的季节", "象征作者生命的成熟与对母亲的怀念", "暗示天气变冷", "与春天的希望形成对比"]', '象征作者生命的成熟与对母亲的怀念', '"秋天"既指母亲去世的季节，也象征着作者在经历磨难后的生命成熟。', 2, 0),
('exam-chinese-7a-004-q15', 'exam-chinese-7a-004', 2, 15, '母亲啊！你是_________，我是红莲，心中的雨点来了，除了你，谁是我在无遮拦天空下的荫蔽？', NULL, '荷叶', '运用比喻手法，表达了母亲对子女的庇护之情。', 2, 0),
('exam-chinese-7a-004-q16', 'exam-chinese-7a-004', 2, 16, '母亲扑过来抓住我的手，忍住哭声说："咱娘儿俩在一块儿，_________。"', NULL, '好好儿活，好好儿活', '"好好儿活"是全文的关键语句，体现了母亲对儿子的期望和生命的坚韧。', 2, 0),
('exam-chinese-7a-004-q17', 'exam-chinese-7a-004', 2, 17, '三味书屋后面也有一个园，虽然小，但在那里也可以_________。', NULL, '爬上花坛去折腊梅花', '写出了即使在规矩森严的书屋，孩子们也能找到乐趣。', 2, 0),
('exam-chinese-7a-004-q18', 'exam-chinese-7a-004', 1, 18, '《从百草园到三味书屋》的作者鲁迅，原名是？', '["周作人", "周树人", "周建人", "沈从文"]', '周树人', '鲁迅，原名周树人，字豫才，浙江绍兴人，伟大的文学家、思想家、革命家。', 2, 0),
('exam-chinese-7a-004-q19', 'exam-chinese-7a-004', 2, 19, '书，给我以广阔的天地，_________。', NULL, '而其中编织我童年美丽的生活花环的', '作者将书比作编织童年生活的材料，表达了对读书的热爱。', 2, 0),
('exam-chinese-7a-004-q20', 'exam-chinese-7a-004', 1, 20, '作者回忆了哪些往事？', '["只看山水画", "看山水画、读《水浒传》、听国文老师讲课等", "只读《水浒传》", "只听国文老师讲课"]', '看山水画、读《水浒传》、听国文老师讲课等', '作者回忆了多件往事，这些往事都对她的成长产生了深远影响。', 2, 0),
('exam-chinese-7a-004-q21', 'exam-chinese-7a-004', 1, 21, '"不义而富且贵，于我如浮云"体现了孔子怎样的态度？', '["鄙视财富", "反对通过不正当手段获取财富", "认为富贵不重要", "喜欢过贫穷的生活"]', '反对通过不正当手段获取财富', '孔子反对的是不义之财，而非富贵本身。', 2, 0),
('exam-chinese-7a-004-q22', 'exam-chinese-7a-004', 1, 22, '文中"美女蛇"的故事有什么作用？', '["增加了百草园的神秘色彩", "说明百草园很危险", "批评封建迷信", "表现长妈妈的愚昧"]', '增加了百草园的神秘色彩', '"美女蛇"的故事增添了百草园的神秘感，符合儿童的好奇心理。', 2, 0),
('exam-chinese-7a-004-q23', 'exam-chinese-7a-004', 1, 23, '"水唤醒了我的灵魂，并给予我光明、希望、快乐和自由"这句话的含义是？', '["水是生命之源", "通过\\"水\\"这个事物，作者明白了事物的名称和概念", "作者喜欢喝水", "水让作者感到凉爽"]', '通过"水"这个事物，作者明白了事物的名称和概念', '"水"是海伦认识世界的起点，从此她明白了文字与事物的联系。', 2, 0),
('exam-chinese-7a-004-q24', 'exam-chinese-7a-004', 2, 24, '不必说碧绿的菜畦，光滑的石井栏，高大的皂荚树，_________。', NULL, '紫红的桑椹', '运用排比手法，写出了百草园景物的丰富多彩。', 2, 0)
;

-- Paper: 七年级语文上册第四单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-005') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-005';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-005';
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
  '第四单元：人生之舟',
  19,
  43,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-005-q01', 'exam-chinese-7a-005', 1, 1, '白求恩是哪国人？', '["中国", "美国", "加拿大", "英国"]', '加拿大', '诺尔曼·白求恩是加拿大共产党员，著名的胸外科医生。', 2, 0),
('exam-chinese-7a-005-q02', 'exam-chinese-7a-005', 2, 2, '白求恩同志是加拿大共产党员，_________，为了帮助中国的抗日战争，受加拿大共产党和美国共产党的派遣，不远万里，来到中国。', NULL, '五十多岁了', '毛泽东在文中介绍了白求恩来到中国援助抗日的情况。', 2, 0),
('exam-chinese-7a-005-q03', 'exam-chinese-7a-005', 1, 3, '毛泽东号召学习白求恩的什么精神？', '["毫不利己专门利人的精神", "吃苦耐劳的精神", "勇敢战斗的精神", "勤俭节约的精神"]', '毫不利己专门利人的精神', '文章的核心是赞扬白求恩"毫不利己专门利人"的国际主义精神。', 2, 0),
('exam-chinese-7a-005-q04', 'exam-chinese-7a-005', 2, 4, '一个人能力有大小，但只要有这点精神，就是一个高尚的人，一个纯粹的人，一个有道德的人，一个脱离了低级趣味的人，_________。', NULL, '一个有益于人民的人', '这是文章的经典结尾，连用五个"一个"，气势恢宏。', 2, 0),
('exam-chinese-7a-005-q05', 'exam-chinese-7a-005', 1, 5, '下列对白求恩精神的理解不正确的一项是？', '["对工作极端负责任", "对同志对人民极端热忱", "对技术精益求精", "只关心自己的利益"]', '只关心自己的利益', '白求恩精神的核心是舍己为人，与"只关心自己的利益"完全相反。', 2, 0),
('exam-chinese-7a-005-q06', 'exam-chinese-7a-005', 1, 6, '《回忆我的母亲》的作者朱德是中国人民解放军的？', '["元帅", "大将", "上将", "中将"]', '元帅', '朱德是中国人民解放军的缔造者之一，十大元帅之首。', 2, 0),
('exam-chinese-7a-005-q07', 'exam-chinese-7a-005', 2, 7, '母亲最大的特点是_________。', NULL, '一生不曾脱离过劳动', '勤劳是母亲最突出的品质，也是全文歌颂的重点。', 2, 0),
('exam-chinese-7a-005-q08', 'exam-chinese-7a-005', 1, 8, '作者回忆母亲，主要表现了她哪些品质？', '["只表现了勤劳", "勤劳、善良、支持革命", "只表现了支持革命", "只表现了善良"]', '勤劳、善良、支持革命', '作者从多个角度回忆母亲，展现了一位普通劳动妇女的伟大品格。', 2, 0),
('exam-chinese-7a-005-q09', 'exam-chinese-7a-005', 2, 9, '母亲是一个平凡的人，她只是中国千百万劳动人民中的一员，但是，_________。', NULL, '正是这千百万人创造了和创造着中国的历史', '作者由对母亲的爱升华到对劳动人民的爱，深化了主题。', 2, 0),
('exam-chinese-7a-005-q10', 'exam-chinese-7a-005', 1, 10, '《梅岭三章》的作者陈毅是？', '["元帅", "大将", "诗人", "以上都是"]', '以上都是', '陈毅既是十大元帅之一，也是著名的"元帅诗人"。', 2, 0),
('exam-chinese-7a-005-q11', 'exam-chinese-7a-005', 3, 11, '此去泉台招旧部，
请默写出下句', NULL, '旌旗十万斩阎罗。', '第一章，表现了诗人视死如归的革命精神。', 3, 0),
('exam-chinese-7a-005-q12', 'exam-chinese-7a-005', 3, 12, '南国烽烟正十年，
请默写出下句', NULL, '此头须向国门悬。', '第二章，借用伍子胥典故，表达了诗人对革命胜利的渴望。', 3, 0),
('exam-chinese-7a-005-q13', 'exam-chinese-7a-005', 3, 13, '投身革命即为家，
请默写出下句', NULL, '血雨腥风应有涯。', '第三章，表达了对革命必胜的坚定信念。', 3, 0),
('exam-chinese-7a-005-q14', 'exam-chinese-7a-005', 2, 14, '取义成仁今日事，_________。', NULL, '人间遍种自由花', '第三章结尾，表达了对美好未来的向往。', 2, 0),
('exam-chinese-7a-005-q15', 'exam-chinese-7a-005', 3, 15, '夫君子之行，静以修身，俭以养德。
请默写出下句', NULL, '非淡泊无以明志，非宁静无以致远。', '诸葛亮告诫儿子要通过淡泊宁静来修养身心。', 3, 0),
('exam-chinese-7a-005-q16', 'exam-chinese-7a-005', 1, 16, '"非学无以广才，非志无以成学"强调了什么关系？', '["学习与才能的关系", "志向与学习的关系", "学习与志向相互促进的关系", "才能与志向的关系"]', '学习与志向相互促进的关系', '诸葛亮认为学习增长才干，志向成就学业，二者相辅相成。', 2, 0),
('exam-chinese-7a-005-q17', 'exam-chinese-7a-005', 3, 17, '淫慢则不能励精，险躁则不能治性。
请默写出下句', NULL, '年与时驰，意与日去，遂成枯落，多不接世，悲守穷庐，将复何及！', '诸葛亮告诫儿子要珍惜时间，否则会一事无成。', 3, 0),
('exam-chinese-7a-005-q18', 'exam-chinese-7a-005', 2, 18, '夫学须静也，才须学也，_________，非志无以成学。', NULL, '非学无以广才', '强调了学习、才能、志向三者之间的关系。', 2, 0),
('exam-chinese-7a-005-q19', 'exam-chinese-7a-005', 1, 19, '《诫子书》的中心内容是什么？', '["告诫儿子要勤俭节约", "告诫儿子要修身养性、勤学立志", "告诫儿子要忠于国家", "告诫儿子要孝顺父母"]', '告诫儿子要修身养性、勤学立志', '全文围绕"修身""养德""勤学""立志"展开，是一篇家训名篇。', 2, 0)
;

-- Paper: 七年级语文上册第五单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-006') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-006';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-006';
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
  '第五单元：人与动物',
  19,
  40,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-006-q01', 'exam-chinese-7a-006', 1, 1, '《猫》的作者郑振铎是哪里人？', '["浙江温州", "福建长乐", "江苏苏州", "广东汕头"]', '福建长乐', '郑振铎，福建长乐人，现代作家、翻译家、文学史家。', 2, 0),
('exam-chinese-7a-006-q02', 'exam-chinese-7a-006', 1, 2, '作者一共养了几只猫？', '["两只", "三只", "四只", "五只"]', '三只', '作者先后养了三只猫，第三只猫的遭遇是全文的重点。', 2, 0),
('exam-chinese-7a-006-q03', 'exam-chinese-7a-006', 2, 3, '我对于它的亡失，比以前的两只猫的亡失，更_________。', NULL, '难过得多', '因为第三只猫的亡失与"我"的偏见和武断有关，所以作者更加内疚。', 2, 0),
('exam-chinese-7a-006-q04', 'exam-chinese-7a-006', 1, 4, '文章表达了作者怎样的情感？', '["只表达了对猫的喜爱", "对弱小者的同情和对自己偏见的反省", "对养猫的厌倦", "对家人的不满"]', '对弱小者的同情和对自己偏见的反省', '文章通过第三只猫的遭遇，表达了对弱小生命的同情和对自身过失的深深自责。', 2, 0),
('exam-chinese-7a-006-q05', 'exam-chinese-7a-006', 2, 5, '我心里十分地难过，真的，我的良心受伤了，我没有判断明白，便_________。', NULL, '妄下断语', '"妄下断语"是作者深刻反省自己错误的关键词。', 2, 0),
('exam-chinese-7a-006-q06', 'exam-chinese-7a-006', 1, 6, '《我的白鸽》的作者陈忠实是哪部著名长篇小说的作者？', '["《平凡的世界》", "《白鹿原》", "《活着》", "《尘埃落定》"]', '《白鹿原》', '陈忠实是著名作家，代表作《白鹿原》获得茅盾文学奖。', 2, 0),
('exam-chinese-7a-006-q07', 'exam-chinese-7a-006', 2, 7, '白鸽是人类的朋友，_________。', NULL, '和平的象征', '白鸽象征着和平与纯洁，这也是文章的主题之一。', 2, 0),
('exam-chinese-7a-006-q08', 'exam-chinese-7a-006', 1, 8, '文章主要描写了白鸽的什么过程？', '["从出生到成长飞翔", "从捕捉到放飞", "从受伤到康复", "从迷路到回家"]', '从出生到成长飞翔', '文章细致描写了白鸽从孵化到学会飞翔的成长过程。', 2, 0),
('exam-chinese-7a-006-q09', 'exam-chinese-7a-006', 2, 9, '看着白鸽飞上蓝天，我的心情_________。', NULL, '无比激动', '白鸽飞翔象征着生命的自由和美好。', 2, 0),
('exam-chinese-7a-006-q10', 'exam-chinese-7a-006', 1, 10, '《大雁归来》的作者利奥波德是哪国人？', '["英国", "法国", "美国", "德国"]', '美国', '奥尔多·利奥波德是美国著名生态学家、环境保护主义者。', 2, 0),
('exam-chinese-7a-006-q11', 'exam-chinese-7a-006', 2, 11, '一只燕子的来临说明不了春天，但当一群大雁冲破了3月暖流的雾霭时，_________。', NULL, '春天就来到了', '大雁归来是春天到来的标志。', 2, 0),
('exam-chinese-7a-006-q12', 'exam-chinese-7a-006', 1, 12, '文章表达了作者怎样的观点？', '["大雁只是普通的鸟类", "要保护野生动物，与自然和谐相处", "大雁的迁徙没有意义", "人类应该征服自然"]', '要保护野生动物，与自然和谐相处', '文章体现了利奥波德的"土地伦理"思想，呼吁人与自然和谐共处。', 2, 0),
('exam-chinese-7a-006-q13', 'exam-chinese-7a-006', 2, 13, '在这种每年一度的迁徙中，整个大陆所获得的是从3月的天空洒下来的一首_________。', NULL, '有益无损的带着野性的诗歌', '作者将大雁的鸣叫比作诗歌，表达了对大雁的赞美。', 2, 0),
('exam-chinese-7a-006-q14', 'exam-chinese-7a-006', 1, 14, '《狼》选自哪部文言小说集？', '["《聊斋志异》", "《搜神记》", "《世说新语》", "《阅微草堂笔记》"]', '《聊斋志异》', '《狼》选自清代蒲松龄的《聊斋志异》，是一部优秀的文言短篇小说集。', 2, 0),
('exam-chinese-7a-006-q15', 'exam-chinese-7a-006', 3, 15, '一屠晚归，担中肉尽，止有剩骨。
请默写出下句', NULL, '途中两狼，缀行甚远。', '交代了故事的起因。', 3, 0),
('exam-chinese-7a-006-q16', 'exam-chinese-7a-006', 1, 16, '"其一犬坐于前"中"犬"的用法是？', '["名词作动词", "名词作状语", "动词作名词", "形容词作名词"]', '名词作状语', '"犬"在这里是名词作状语，表示"像狗一样"，是文言文中的词类活用。', 2, 0),
('exam-chinese-7a-006-q17', 'exam-chinese-7a-006', 2, 17, '狼亦黠矣，而顷刻两毙，_________？', NULL, '禽兽之变诈几何哉', '文章结尾的议论，点明了主旨。', 2, 0),
('exam-chinese-7a-006-q18', 'exam-chinese-7a-006', 1, 18, '这个故事告诉我们什么道理？', '["狼是可怕的动物", "对待像狼一样的恶人，不能妥协退让，要敢于斗争、善于斗争", "不要晚上出门", "屠夫比狼厉害"]', '对待像狼一样的恶人，不能妥协退让，要敢于斗争、善于斗争', '文章借屠户杀狼的故事，告诫人们对恶势力不能妥协，要勇于斗争。', 2, 0),
('exam-chinese-7a-006-q19', 'exam-chinese-7a-006', 3, 19, '骨已尽矣，而两狼之并驱如故。
请默写出下句', NULL, '屠大窘，恐前后受其敌。', '写出了屠户面临的危急处境。', 3, 0)
;

-- Paper: 七年级语文上册第六单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-007') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-007';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-007';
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
  '第六单元：想象之翼',
  18,
  37,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-007-q01', 'exam-chinese-7a-007', 1, 1, '"小圣"指的是谁？', '["孙悟空", "二郎神", "哪吒", "太上老君"]', '二郎神', '"小圣"指二郎神杨戬，"大圣"指孙悟空。', 2, 0),
('exam-chinese-7a-007-q02', 'exam-chinese-7a-007', 1, 2, '孙悟空和二郎神斗法时，孙悟空先后变成了哪些事物？', '["只变成了一只鸟", "麻雀、大鹚老、鱼儿、水蛇、花鸨、土地庙", "只变成了一条鱼", "只变成了一座庙"]', '麻雀、大鹚老、鱼儿、水蛇、花鸨、土地庙', '孙悟空七十二变，变化多端，二郎神则变化相随。', 2, 0),
('exam-chinese-7a-007-q03', 'exam-chinese-7a-007', 2, 3, '二郎神即灌口二郎，亦称_________。', NULL, '杨戬', '二郎神是中国神话中著名的神仙人物。', 2, 0),
('exam-chinese-7a-007-q04', 'exam-chinese-7a-007', 1, 4, '这个故事出自哪部古典名著？', '["《三国演义》", "《水浒传》", "《西游记》", "《红楼梦》"]', '《西游记》', '选自《西游记》第六回，描写了孙悟空大闹天宫时的精彩斗法场面。', 2, 0),
('exam-chinese-7a-007-q05', 'exam-chinese-7a-007', 1, 5, '《皇帝的新装》的作者安徒生是哪国人？', '["英国", "法国", "丹麦", "德国"]', '丹麦', '安徒生是丹麦著名童话作家，被誉为"世界儿童文学的太阳"。', 2, 0),
('exam-chinese-7a-007-q06', 'exam-chinese-7a-007', 2, 6, '任何不称职的或者愚蠢得不可救药的人，都_________。', NULL, '看不见这衣服', '这是骗子设下的圈套，也是推动情节发展的关键。', 2, 0),
('exam-chinese-7a-007-q07', 'exam-chinese-7a-007', 1, 7, '最后是谁说出了真相？', '["大臣", "皇帝", "小孩子", "侍卫"]', '小孩子', '天真无邪的小孩子敢于说出真相，与成人的虚伪形成鲜明对比。', 2, 0),
('exam-chinese-7a-007-q08', 'exam-chinese-7a-007', 2, 8, '可是他什么衣服也没有穿呀！_________。', NULL, '一个小孩子最后叫了出来', '孩子的天真话语揭开了谎言的面纱。', 2, 0),
('exam-chinese-7a-007-q09', 'exam-chinese-7a-007', 1, 9, '这个故事讽刺了什么？', '["讽刺了皇帝的奢侈", "讽刺了成人世界的虚伪和愚蠢", "讽刺了骗子的狡猾", "讽刺了小孩子的无知"]', '讽刺了成人世界的虚伪和愚蠢', '故事深刻揭露了封建统治阶级的虚伪、愚蠢和自欺欺人。', 2, 0),
('exam-chinese-7a-007-q10', 'exam-chinese-7a-007', 1, 10, '女娲造人的神话属于哪个民族？', '["汉族", "藏族", "蒙古族", "维吾尔族"]', '汉族', '女娲造人是中国古代汉族创世神话之一。', 2, 0),
('exam-chinese-7a-007-q11', 'exam-chinese-7a-007', 2, 11, '女娲用_________仿照自己的样子造出了人。', NULL, '黄泥', '神话中女娲用黄泥捏人，后来用藤条蘸泥甩出更多人。', 2, 0),
('exam-chinese-7a-007-q12', 'exam-chinese-7a-007', 1, 12, '女娲为什么造人？', '["为了统治世界", "因为世间荒凉寂寞", "为了显示自己的本领", "为了报复其他神仙"]', '因为世间荒凉寂寞', '女娲看到世间荒凉寂寞，于是产生了造人的想法。', 2, 0),
('exam-chinese-7a-007-q13', 'exam-chinese-7a-007', 2, 13, '她把那些小人儿分为男女，让男人和女人_________。', NULL, '配合起来', '女娲让人类可以自行繁衍，体现了古代先民的生殖崇拜。', 2, 0),
('exam-chinese-7a-007-q14', 'exam-chinese-7a-007', 1, 14, '《赫耳墨斯和雕像者》选自？', '["《吕氏春秋》", "《列子》", "《伊索寓言》", "《韩非子》"]', '《伊索寓言》', '《赫耳墨斯和雕像者》和《蚊子和狮子》都选自《伊索寓言》。', 2, 0),
('exam-chinese-7a-007-q15', 'exam-chinese-7a-007', 1, 15, '"穿井得一人"这个故事告诉我们什么道理？', '["挖井可以得到人", "传言不可轻信，语言表达要准确", "挖井很费力", "古代人口很少"]', '传言不可轻信，语言表达要准确', '故事揭示了以讹传讹的危害，告诫人们对传言要核实。', 2, 0),
('exam-chinese-7a-007-q16', 'exam-chinese-7a-007', 3, 16, '宋之丁氏，家无井而出溉汲，常一人居外。
请默写出下句', NULL, '及其家穿井，告人曰："吾穿井得一人。"', '出自《穿井得一人》，选自《吕氏春秋》。', 3, 0),
('exam-chinese-7a-007-q17', 'exam-chinese-7a-007', 1, 17, '《杞人忧天》讽刺了什么样的人？', '["勇敢的人", "为不必要的事情忧虑的人", "勤劳的人", "聪明的人"]', '为不必要的事情忧虑的人', '成语"杞人忧天"比喻为不必要忧虑的事情而忧虑。', 2, 0),
('exam-chinese-7a-007-q18', 'exam-chinese-7a-007', 2, 18, '《蚊子和狮子》中，蚊子战胜了狮子，却被_________消灭了。', NULL, '蜘蛛网', '寓意是骄傲自满没有好下场，即使战胜了强大的对手，也可能败在小事上。', 2, 0)
;

-- Paper: 七年级语文上册期末测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-008') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7a-008';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7a-008';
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
  '期末测试（全部六单元）',
  24,
  48,
  90,
  3,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7a-008-q01', 'exam-chinese-7a-008', 2, 1, '小草偷偷地从土里_________，嫩嫩的，绿绿的。', NULL, '钻出来', '"钻"字生动地写出了小草顽强不屈的生命力。', 2, 0),
('exam-chinese-7a-008-q02', 'exam-chinese-7a-008', 1, 2, '《春》的作者是哪位现代著名散文家？', '["老舍", "朱自清", "鲁迅", "巴金"]', '朱自清', '《春》是现代著名散文家朱自清的经典作品，创作于1933年。', 2, 0),
('exam-chinese-7a-008-q03', 'exam-chinese-7a-008', 2, 3, '天儿越晴，水藻越绿，就凭这些绿的精神，水也_________。', NULL, '不忍得冻上', '运用拟人手法，写出了济南冬天水的温柔多情。', 2, 0),
('exam-chinese-7a-008-q04', 'exam-chinese-7a-008', 1, 4, '作者把济南比作什么，来表现其温暖安适的特点？', '["摇篮", "小摇篮", "母亲", "婴儿"]', '小摇篮', '作者把济南四周的小山比作"小摇篮"，生动形象地写出了济南的地形特点和温暖安适的环境。', 2, 0),
('exam-chinese-7a-008-q05', 'exam-chinese-7a-008', 2, 5, '黄色的花淡雅，白色的花高洁，紫红色的花热烈而深沉，_________。', NULL, '泼泼洒洒，秋风中正开得烂漫', '作者借菊花描写，表达了对母亲的怀念和对生命的领悟。', 2, 0),
('exam-chinese-7a-008-q06', 'exam-chinese-7a-008', 1, 6, '《秋天的怀念》的作者史铁生，在文中回忆的是谁？', '["父亲", "母亲", "奶奶", "姐姐"]', '母亲', '文章回忆了母亲在自己双腿瘫痪后默默付出的伟大母爱。', 2, 0),
('exam-chinese-7a-008-q07', 'exam-chinese-7a-008', 2, 7, '我的母亲虽然高大，然而很瘦，_________。', NULL, '自然不算重', '作者通过对比，写出了照顾老小的责任感。', 2, 0),
('exam-chinese-7a-008-q08', 'exam-chinese-7a-008', 2, 8, '兄子胡儿曰："撒盐空中差可拟。"兄女曰："_________。"', NULL, '未若柳絮因风起', '"咏絮之才"的典故即来源于此。', 2, 0),
('exam-chinese-7a-008-q09', 'exam-chinese-7a-008', 2, 9, '三味书屋后面也有一个园，虽然小，但在那里也可以_________。', NULL, '爬上花坛去折腊梅花', '写出了即使在规矩森严的书屋，孩子们也能找到乐趣。', 2, 0),
('exam-chinese-7a-008-q10', 'exam-chinese-7a-008', 1, 10, '《从百草园到三味书屋》的作者鲁迅，原名是？', '["周作人", "周树人", "周建人", "沈从文"]', '周树人', '鲁迅，原名周树人，字豫才，浙江绍兴人，伟大的文学家、思想家、革命家。', 2, 0),
('exam-chinese-7a-008-q11', 'exam-chinese-7a-008', 2, 11, '书，给我以广阔的天地，_________。', NULL, '而其中编织我童年美丽的生活花环的', '作者将书比作编织童年生活的材料，表达了对读书的热爱。', 2, 0),
('exam-chinese-7a-008-q12', 'exam-chinese-7a-008', 1, 12, '作者回忆了哪些往事？', '["只看山水画", "看山水画、读《水浒传》、听国文老师讲课等", "只读《水浒传》", "只听国文老师讲课"]', '看山水画、读《水浒传》、听国文老师讲课等', '作者回忆了多件往事，这些往事都对她的成长产生了深远影响。', 2, 0),
('exam-chinese-7a-008-q13', 'exam-chinese-7a-008', 2, 13, '一个人能力有大小，但只要有这点精神，就是一个高尚的人，一个纯粹的人，一个有道德的人，一个脱离了低级趣味的人，_________。', NULL, '一个有益于人民的人', '这是文章的经典结尾，连用五个"一个"，气势恢宏。', 2, 0),
('exam-chinese-7a-008-q14', 'exam-chinese-7a-008', 1, 14, '白求恩是哪国人？', '["中国", "美国", "加拿大", "英国"]', '加拿大', '诺尔曼·白求恩是加拿大共产党员，著名的胸外科医生。', 2, 0),
('exam-chinese-7a-008-q15', 'exam-chinese-7a-008', 2, 15, '母亲是一个平凡的人，她只是中国千百万劳动人民中的一员，但是，_________。', NULL, '正是这千百万人创造了和创造着中国的历史', '作者由对母亲的爱升华到对劳动人民的爱，深化了主题。', 2, 0),
('exam-chinese-7a-008-q16', 'exam-chinese-7a-008', 1, 16, '作者回忆母亲，主要表现了她哪些品质？', '["只表现了勤劳", "勤劳、善良、支持革命", "只表现了支持革命", "只表现了善良"]', '勤劳、善良、支持革命', '作者从多个角度回忆母亲，展现了一位普通劳动妇女的伟大品格。', 2, 0),
('exam-chinese-7a-008-q17', 'exam-chinese-7a-008', 1, 17, '文章表达了作者怎样的情感？', '["只表达了对猫的喜爱", "对弱小者的同情和对自己偏见的反省", "对养猫的厌倦", "对家人的不满"]', '对弱小者的同情和对自己偏见的反省', '文章通过第三只猫的遭遇，表达了对弱小生命的同情和对自身过失的深深自责。', 2, 0),
('exam-chinese-7a-008-q18', 'exam-chinese-7a-008', 1, 18, '《猫》的作者郑振铎是哪里人？', '["浙江温州", "福建长乐", "江苏苏州", "广东汕头"]', '福建长乐', '郑振铎，福建长乐人，现代作家、翻译家、文学史家。', 2, 0),
('exam-chinese-7a-008-q19', 'exam-chinese-7a-008', 2, 19, '看着白鸽飞上蓝天，我的心情_________。', NULL, '无比激动', '白鸽飞翔象征着生命的自由和美好。', 2, 0),
('exam-chinese-7a-008-q20', 'exam-chinese-7a-008', 1, 20, '文章主要描写了白鸽的什么过程？', '["从出生到成长飞翔", "从捕捉到放飞", "从受伤到康复", "从迷路到回家"]', '从出生到成长飞翔', '文章细致描写了白鸽从孵化到学会飞翔的成长过程。', 2, 0),
('exam-chinese-7a-008-q21', 'exam-chinese-7a-008', 1, 21, '这个故事出自哪部古典名著？', '["《三国演义》", "《水浒传》", "《西游记》", "《红楼梦》"]', '《西游记》', '选自《西游记》第六回，描写了孙悟空大闹天宫时的精彩斗法场面。', 2, 0),
('exam-chinese-7a-008-q22', 'exam-chinese-7a-008', 1, 22, '"小圣"指的是谁？', '["孙悟空", "二郎神", "哪吒", "太上老君"]', '二郎神', '"小圣"指二郎神杨戬，"大圣"指孙悟空。', 2, 0),
('exam-chinese-7a-008-q23', 'exam-chinese-7a-008', 1, 23, '这个故事讽刺了什么？', '["讽刺了皇帝的奢侈", "讽刺了成人世界的虚伪和愚蠢", "讽刺了骗子的狡猾", "讽刺了小孩子的无知"]', '讽刺了成人世界的虚伪和愚蠢', '故事深刻揭露了封建统治阶级的虚伪、愚蠢和自欺欺人。', 2, 0),
('exam-chinese-7a-008-q24', 'exam-chinese-7a-008', 2, 24, '《蚊子和狮子》中，蚊子战胜了狮子，却被_________消灭了。', NULL, '蜘蛛网', '寓意是骄傲自满没有好下场，即使战胜了强大的对手，也可能败在小事上。', 2, 0)
;

-- ==========================================================
-- 考试试炼 — 七年级下册
-- Generated: 2026-05-11 03:17:08
-- ==========================================================

USE xiaohua_class;

-- Paper: 七年级语文下册第一单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-001') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-001';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-001';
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
  '第一单元：杰出人物',
  18,
  38,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-001-q01', 'exam-chinese-7b-001', 1, 1, '邓稼先被誉为什么？', '["中国航天之父", "两弹元勋", "杂交水稻之父", "中国天眼之父"]', '两弹元勋', '邓稼先是中国核武器研制的奠基人之一，被誉为"两弹元勋"。', 2, 0),
('exam-chinese-7b-001-q02', 'exam-chinese-7b-001', 2, 2, '邓稼先是中国研制和发展核武器的重要技术领导人，为中国成功研制_________做出了重大贡献。', NULL, '原子弹、氢弹', '邓稼先领导了中国的原子弹和氢弹研制工作。', 2, 0),
('exam-chinese-7b-001-q03', 'exam-chinese-7b-001', 1, 3, '作者杨振宁与邓稼先是什么关系？', '["父子", "兄弟", "同学", "师生"]', '同学', '杨振宁与邓稼先曾是西南联大的同学，有着深厚的友谊。', 2, 0),
('exam-chinese-7b-001-q04', 'exam-chinese-7b-001', 2, 4, '邓稼先的一生，是_________的一生，是默默奉献的一生。', NULL, '鞠躬尽瘁 死而后已', '邓稼先为中国的核事业奉献了毕生精力，甚至在病中仍坚持工作。', 2, 0),
('exam-chinese-7b-001-q05', 'exam-chinese-7b-001', 1, 5, '下列对邓稼先精神品质概括不准确的一项是？', '["热爱祖国、无私奉献", "严谨治学、勇于探索", "追求名利、贪图享受", "身先士卒、不怕牺牲"]', '追求名利、贪图享受', '邓稼先隐姓埋名数十年，不求名利，为中国核事业做出了巨大贡献。', 2, 0),
('exam-chinese-7b-001-q06', 'exam-chinese-7b-001', 1, 6, '闻一多先生作为学者时的特点是什么？', '["慷慨激昂", "做了再说，做了不说", "言行一致", "无所畏惧"]', '做了再说，做了不说', '作为学者，闻一多先生潜心钻研，"做了再说，做了不说"。', 2, 0),
('exam-chinese-7b-001-q07', 'exam-chinese-7b-001', 2, 7, '他，是_________。他，是_________。', NULL, '口的巨人 行的高标', '这是对闻一多先生作为革命家的最高评价。', 2, 0),
('exam-chinese-7b-001-q08', 'exam-chinese-7b-001', 1, 8, '闻一多先生作为革命家时的特点是什么？', '["沉默寡言", "说了就做，言行一致", "只做不说", "只做不说"]', '说了就做，言行一致', '作为革命家，闻一多先生"说了就做"，最后为此献出了生命。', 2, 0),
('exam-chinese-7b-001-q09', 'exam-chinese-7b-001', 2, 9, '他要给我们衰微的民族开一剂_________。', NULL, '救济的文化药方', '闻一多先生研究古代典籍，是为了寻找振兴民族文化的方法。', 2, 0),
('exam-chinese-7b-001-q10', 'exam-chinese-7b-001', 1, 10, '列夫·托尔斯泰是哪国作家？', '["英国", "法国", "俄国", "德国"]', '俄国', '列夫·托尔斯泰是19世纪俄国伟大的批判现实主义作家。', 2, 0),
('exam-chinese-7b-001-q11', 'exam-chinese-7b-001', 2, 11, '托尔斯泰的代表作有《_________》《安娜·卡列尼娜》《复活》等。', NULL, '战争与和平', '《战争与和平》是托尔斯泰最著名的长篇小说之一。', 2, 0),
('exam-chinese-7b-001-q12', 'exam-chinese-7b-001', 1, 12, '文章对托尔斯泰外貌的描写有什么特点？', '["只描写了他英俊的外貌", "先抑后扬，外貌平庸但眼睛深邃", "只描写了他的眼睛", "描写了他的衣着华丽"]', '先抑后扬，外貌平庸但眼睛深邃', '文章先描写托尔斯泰平凡甚至丑陋的外貌，再突出他眼睛的深邃和敏锐。', 2, 0),
('exam-chinese-7b-001-q13', 'exam-chinese-7b-001', 2, 13, '托尔斯泰这对眼睛里有一百只_________。', NULL, '眼珠', '夸张地表现了托尔斯泰眼睛的敏锐和洞察力。', 2, 0),
('exam-chinese-7b-001-q14', 'exam-chinese-7b-001', 3, 14, '初，权谓吕蒙曰："卿今当涂掌事，不可不学！"
请默写出下句', NULL, '蒙辞以军中多务。', '开篇交代了孙权劝学的背景和吕蒙推辞的理由。', 3, 0),
('exam-chinese-7b-001-q15', 'exam-chinese-7b-001', 1, 15, '"刮目相待"这个成语出自本文，它的意思是？', '["擦亮眼睛仔细看", "用新的眼光看待", "刮去眼睛的污垢", "眼睛受伤需要治疗"]', '用新的眼光看待', '鲁肃对吕蒙的进步感到十分惊讶，说"士别三日，即更刮目相待"。', 2, 0),
('exam-chinese-7b-001-q16', 'exam-chinese-7b-001', 3, 16, '孤岂欲卿治经为博士邪！
请默写出下句', NULL, '但当涉猎，见往事耳。', '孙权告诉吕蒙，读书不是为了做学问，而是为了了解历史。', 3, 0),
('exam-chinese-7b-001-q17', 'exam-chinese-7b-001', 1, 17, '这个故事告诉我们什么道理？', '["只有将军才需要学习", "学习可以改变人，任何时候开始都不晚", "读书只是为了做官", "学习是年轻人的事"]', '学习可以改变人，任何时候开始都不晚', '吕蒙从军后才读书，却取得了很大进步，说明学习永远不嫌晚。', 2, 0),
('exam-chinese-7b-001-q18', 'exam-chinese-7b-001', 2, 18, '士别三日，_________，大兄何见事之晚乎！', NULL, '即更刮目相待', '吕蒙用这个成语表达自己进步很大，已经不是原来的自己了。', 2, 0)
;

-- Paper: 七年级语文下册第二单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-002') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-002';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-002';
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
  '第二单元：家国情怀',
  22,
  47,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-002-q01', 'exam-chinese-7b-002', 1, 1, '《黄河颂》是一首什么体裁的作品？', '["散文", "诗歌", "小说", "戏剧"]', '诗歌', '《黄河颂》是组诗《黄河大合唱》的第二乐章，是一首颂歌。', 2, 0),
('exam-chinese-7b-002-q02', 'exam-chinese-7b-002', 2, 2, '啊！黄河！你是中华民族的_________！', NULL, '摇篮', '黄河是中华民族的母亲河，是中华文明的发源地。', 2, 0),
('exam-chinese-7b-002-q03', 'exam-chinese-7b-002', 1, 3, '诗人从哪些方面赞美了黄河？', '["只赞美了黄河的风景", "黄河的自然特点、地理意义、历史贡献", "只赞美了黄河的历史", "只赞美了黄河的长度"]', '黄河的自然特点、地理意义、历史贡献', '诗人从多角度歌颂黄河，将黄河与中华民族的苦难和抗争联系在一起。', 2, 0),
('exam-chinese-7b-002-q04', 'exam-chinese-7b-002', 2, 4, '我们祖国的英雄儿女，将要学习你的榜样，像你一样的伟大_________！', NULL, '坚强', '诗人号召中华儿女学习黄河伟大坚强的精神。', 2, 0),
('exam-chinese-7b-002-q05', 'exam-chinese-7b-002', 1, 5, '老山界是红军长征途中翻越的一座什么山？', '["雪山", "高山", "草地", "沼泽"]', '高山', '老山界是五岭之一越城岭的最高峰，海拔约2100米。', 2, 0),
('exam-chinese-7b-002-q06', 'exam-chinese-7b-002', 2, 6, '满天都是星光，火把也亮起来了。从山脚向上望，只见火把排成许多"_________"字形。', NULL, '之', '生动描写了红军夜行军时火把蜿蜒而上的壮观景象。', 2, 0),
('exam-chinese-7b-002-q07', 'exam-chinese-7b-002', 1, 7, '文章表现了红军怎样的精神？', '["贪图安逸", "不怕困难、乐观向上", "畏惧艰险", "抱怨环境"]', '不怕困难、乐观向上', '文章通过描写红军翻山的艰难和战士们的乐观态度，展现了革命精神。', 2, 0),
('exam-chinese-7b-002-q08', 'exam-chinese-7b-002', 2, 8, '耳朵里有不可捉摸的声响，极远的又是极近的，极洪大的又是极细切的，像春蚕在咀嚼桑叶，像野马在平原上奔驰，像_________，像波涛在澎湃。', NULL, '山泉在呜咽', '运用比喻和排比手法，描写了深山中各种奇特的声音。', 2, 0),
('exam-chinese-7b-002-q09', 'exam-chinese-7b-002', 1, 9, '《谁是最可爱的人》写的是哪支军队？', '["八路军", "新四军", "中国人民志愿军", "解放军"]', '中国人民志愿军', '文章写的是抗美援朝战争中中国人民志愿军的英雄事迹。', 2, 0),
('exam-chinese-7b-002-q10', 'exam-chinese-7b-002', 2, 10, '谁是我们最可爱的人呢？我们的战士，我感到他们是最可爱的人。他们的品质是那样的纯洁和高尚，他们的意志是那样的_________。', NULL, '坚韧和刚强', '这是文章的经典段落，歌颂了志愿军战士的优秀品质。', 2, 0),
('exam-chinese-7b-002-q11', 'exam-chinese-7b-002', 1, 11, '文章写了哪三个典型事例？', '["松骨峰战斗、马玉祥救朝鲜儿童、防空洞谈话", "渡江战役、上甘岭战役、长津湖战役", "红军长征、抗日战争、解放战争", "黄继光堵枪眼、邱少云烧死、董存瑞炸碉堡"]', '松骨峰战斗、马玉祥救朝鲜儿童、防空洞谈话', '这三个事例分别从战斗、救人、思想三个角度展现了志愿军战士的伟大。', 2, 0),
('exam-chinese-7b-002-q12', 'exam-chinese-7b-002', 2, 12, '朋友，你是否意识到你是在幸福之中呢？请你意识到这是一种幸福吧，因为只有你意识到这一点，_________。', NULL, '你才能更深刻了解我们的战士', '作者通过与读者的对话，引导读者珍惜和平生活，理解战士的牺牲。', 2, 0),
('exam-chinese-7b-002-q13', 'exam-chinese-7b-002', 1, 13, '《土地的誓言》的作者端木蕻良是什么时代的作家？', '["唐代", "宋代", "现代", "当代"]', '现代', '端木蕻良是现代著名作家，东北作家群代表人物之一。', 2, 0),
('exam-chinese-7b-002-q14', 'exam-chinese-7b-002', 2, 14, '我必定为她而战斗到底。土地，原野，我的家乡，你必须被解放！_________！', NULL, '你必须站立', '表达了作者对家乡解放的坚定信念和决心。', 2, 0),
('exam-chinese-7b-002-q15', 'exam-chinese-7b-002', 1, 15, '文章的"誓言"是指什么？', '["向土地发誓", "作者为了解放故乡而战斗的誓言", "不离开故乡的誓言", "保护环境的誓言"]', '作者为了解放故乡而战斗的誓言', '"土地的誓言"是指作者面对被侵占的土地，发誓要为解放故乡而战斗。', 2, 0),
('exam-chinese-7b-002-q16', 'exam-chinese-7b-002', 2, 16, '在那田垄里埋葬过我的欢笑，_________。', NULL, '在那稻棵上我捉过蚱蜢', '回忆了童年在故乡的快乐生活，与现在的沦陷形成对比。', 2, 0),
('exam-chinese-7b-002-q17', 'exam-chinese-7b-002', 3, 17, '唧唧复唧唧，木兰当户织。
请默写出下句', NULL, '不闻机杼声，唯闻女叹息。', '开篇交代了木兰停机叹息的情景，设置悬念。', 3, 0),
('exam-chinese-7b-002-q18', 'exam-chinese-7b-002', 3, 18, '万里赴戎机，关山度若飞。
请默写出下句', NULL, '朔气传金柝，寒光照铁衣。', '描写了木兰行军途中的艰苦和战斗生活的紧张。', 3, 0),
('exam-chinese-7b-002-q19', 'exam-chinese-7b-002', 1, 19, '"雄兔脚扑朔，雌兔眼迷离；双兔傍地走，安能辨我是雄雌？"运用了什么修辞手法？', '["比喻", "拟人", "对偶", "比喻和反问"]', '比喻和反问', '以兔为喻，巧妙回答了木兰女扮男装不被发现的奥秘，富有生活情趣。', 2, 0),
('exam-chinese-7b-002-q20', 'exam-chinese-7b-002', 2, 20, '将军百战死，_________。', NULL, '壮士十年归', '运用互文手法，表现了战争的旷日持久和惨烈。', 2, 0),
('exam-chinese-7b-002-q21', 'exam-chinese-7b-002', 1, 21, '下列对《木兰诗》理解不正确的一项是？', '["木兰代父从军表现了孝顺和勇敢", "木兰不愿做官，只想回家与家人团聚", "诗中运用了很多排比和互文手法", "木兰从军是为了追求功名"]', '木兰从军是为了追求功名', '木兰代父从军是为了尽孝，胜利后不慕荣利，表现了她的高尚品格。', 2, 0),
('exam-chinese-7b-002-q22', 'exam-chinese-7b-002', 3, 22, '开我东阁门，坐我西阁床。
请默写出下句', NULL, '脱我战时袍，著我旧时裳。', '描写了木兰回家后恢复女儿装的喜悦。', 3, 0)
;

-- Paper: 七年级语文下册第三单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-003') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-003';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-003';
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
  '第三单元：凡人小事',
  17,
  35,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-003-q01', 'exam-chinese-7b-003', 1, 1, '阿长是鲁迅家的什么人？', '["母亲", "姐姐", "保姆", "老师"]', '保姆', '阿长是鲁迅儿时的保姆，一个普通的劳动妇女。', 2, 0),
('exam-chinese-7b-003-q02', 'exam-chinese-7b-003', 2, 2, '别人不肯做，或不能做的事，她却能够做成功。她确有伟大的神力。_________。', NULL, '谋害隐鼠的怨恨，从此完全消灭了', '阿长为"我"买来《山海经》，让"我"对她产生了由衷的敬意。', 2, 0),
('exam-chinese-7b-003-q03', 'exam-chinese-7b-003', 1, 3, '阿长有哪些让"我"不满的习惯？', '["爱讲故事、爱睡觉", "喜欢切切察察、睡相不好、有许多规矩", "不做家务、不照顾孩子", "太爱干净、太讲究"]', '喜欢切切察察、睡相不好、有许多规矩', '文章先写阿长的缺点，后写她的善良，运用了欲扬先抑的手法。', 2, 0),
('exam-chinese-7b-003-q04', 'exam-chinese-7b-003', 2, 4, '仁厚黑暗的地母呵，愿在你怀里_________！', NULL, '永安她的魂灵', '文章结尾，鲁迅深情地祝福阿长，表达了对这位普通劳动妇女的深切怀念。', 2, 0),
('exam-chinese-7b-003-q05', 'exam-chinese-7b-003', 1, 5, '《山地回忆》的作者孙犁是什么流派的代表作家？', '["山药蛋派", "荷花淀派", "伤痕文学", "朦胧诗派"]', '荷花淀派', '孙犁是"荷花淀派"（也称"白洋淀派"）的创始人，作品风格清新。', 2, 0),
('exam-chinese-7b-003-q06', 'exam-chinese-7b-003', 2, 6, '那是个冬天，我去一个_________采访。', NULL, '小村庄', '文章以第一人称回忆了在山区村庄的经历。', 2, 0),
('exam-chinese-7b-003-q07', 'exam-chinese-7b-003', 1, 7, '文章主要表现了什么主题？', '["战争的残酷", "军民鱼水情", "农村生活的美好", "个人的成长"]', '军民鱼水情', '文章通过回忆山区人民对八路军的支持，表现了军民之间的深厚感情。', 2, 0),
('exam-chinese-7b-003-q08', 'exam-chinese-7b-003', 2, 8, '山地的人们，在战争中表现得_________。', NULL, '那样坚强和乐观', '文章歌颂了山区人民在战争中的坚强和乐观精神。', 2, 0),
('exam-chinese-7b-003-q09', 'exam-chinese-7b-003', 1, 9, '《台阶》中的父亲为什么想建高台阶的新屋？', '["为了攀比", "为了显示自己的地位", "为了家人住得更舒服", "台阶高代表地位高，是父亲一生的追求"]', '台阶高代表地位高，是父亲一生的追求', '在当地，台阶高代表家庭地位高，父亲为此奋斗了大半辈子。', 2, 0),
('exam-chinese-7b-003-q10', 'exam-chinese-7b-003', 2, 10, '父亲总觉得我们家的台阶_________。', NULL, '低', '"台阶低"是父亲心中的遗憾，也是他奋斗的动力。', 2, 0),
('exam-chinese-7b-003-q11', 'exam-chinese-7b-003', 1, 11, '新屋建成后，父亲为什么反而觉得不自在？', '["新屋不好", "他习惯了低台阶的生活", "台阶太高上不去", "村里人嫉妒"]', '他习惯了低台阶的生活', '父亲为建台阶付出了太多，建成后发现自己的青春和力气都已耗尽。', 2, 0),
('exam-chinese-7b-003-q12', 'exam-chinese-7b-003', 2, 12, '父亲的两手没处放似的，抄着不是，贴在胯骨上也不是。他仿佛觉得有许多目光在望他，就尽力把胸挺得高些，无奈，他的背是_________。', NULL, '驼惯了的', '父亲的形象令人心酸，他付出了毕生精力，却未能获得真正的尊严。', 2, 0),
('exam-chinese-7b-003-q13', 'exam-chinese-7b-003', 3, 13, '陈康肃公善射，当世无双，公亦以此自矜。
请默写出下句', NULL, '尝射于家圃，有卖油翁释担而立，睨之久而不去。', '交代了陈尧咨善射和卖油翁出现的情景。', 3, 0),
('exam-chinese-7b-003-q14', 'exam-chinese-7b-003', 1, 14, '卖油翁对陈尧咨射箭的态度是怎样的？', '["非常崇拜", "非常不屑", "只是微微点头，表示不过如此", "非常嫉妒"]', '只是微微点头，表示不过如此', '卖油翁"但微颔之"，意思是只不过手熟罢了，没什么了不起。', 2, 0),
('exam-chinese-7b-003-q15', 'exam-chinese-7b-003', 2, 15, '乃取一葫芦置于地，以钱覆其口，徐以杓酌油沥之，_________。', NULL, '自钱孔入，而钱不湿', '卖油翁通过这个绝技，展示了熟能生巧的道理。', 2, 0),
('exam-chinese-7b-003-q16', 'exam-chinese-7b-003', 1, 16, '这个故事说明了什么道理？', '["射箭不难", "熟能生巧", "卖油比射箭难", "不要骄傲"]', '熟能生巧', '"我亦无他，惟手熟尔"点明了文章主旨：任何技艺，只要勤学苦练，都能达到精熟的程度。', 2, 0),
('exam-chinese-7b-003-q17', 'exam-chinese-7b-003', 2, 17, '康肃笑而遣之。_________。', NULL, '（无固定下句，此为结尾）', '陈尧咨笑着让卖油翁走了，说明他明白了道理。', 2, 0)
;

-- Paper: 七年级语文下册期中测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-004') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-004';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-004';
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
  '期中测试（第一至三单元）',
  24,
  50,
  60,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-004-q01', 'exam-chinese-7b-004', 2, 1, '邓稼先的一生，是_________的一生，是默默奉献的一生。', NULL, '鞠躬尽瘁 死而后已', '邓稼先为中国的核事业奉献了毕生精力，甚至在病中仍坚持工作。', 2, 0),
('exam-chinese-7b-004-q02', 'exam-chinese-7b-004', 1, 2, '邓稼先被誉为什么？', '["中国航天之父", "两弹元勋", "杂交水稻之父", "中国天眼之父"]', '两弹元勋', '邓稼先是中国核武器研制的奠基人之一，被誉为"两弹元勋"。', 2, 0),
('exam-chinese-7b-004-q03', 'exam-chinese-7b-004', 2, 3, '他要给我们衰微的民族开一剂_________。', NULL, '救济的文化药方', '闻一多先生研究古代典籍，是为了寻找振兴民族文化的方法。', 2, 0),
('exam-chinese-7b-004-q04', 'exam-chinese-7b-004', 2, 4, '士别三日，_________，大兄何见事之晚乎！', NULL, '即更刮目相待', '吕蒙用这个成语表达自己进步很大，已经不是原来的自己了。', 2, 0),
('exam-chinese-7b-004-q05', 'exam-chinese-7b-004', 1, 5, '"刮目相待"这个成语出自本文，它的意思是？', '["擦亮眼睛仔细看", "用新的眼光看待", "刮去眼睛的污垢", "眼睛受伤需要治疗"]', '用新的眼光看待', '鲁肃对吕蒙的进步感到十分惊讶，说"士别三日，即更刮目相待"。', 2, 0),
('exam-chinese-7b-004-q06', 'exam-chinese-7b-004', 1, 6, '作者杨振宁与邓稼先是什么关系？', '["父子", "兄弟", "同学", "师生"]', '同学', '杨振宁与邓稼先曾是西南联大的同学，有着深厚的友谊。', 2, 0),
('exam-chinese-7b-004-q07', 'exam-chinese-7b-004', 1, 7, '文章对托尔斯泰外貌的描写有什么特点？', '["只描写了他英俊的外貌", "先抑后扬，外貌平庸但眼睛深邃", "只描写了他的眼睛", "描写了他的衣着华丽"]', '先抑后扬，外貌平庸但眼睛深邃', '文章先描写托尔斯泰平凡甚至丑陋的外貌，再突出他眼睛的深邃和敏锐。', 2, 0),
('exam-chinese-7b-004-q08', 'exam-chinese-7b-004', 2, 8, '邓稼先是中国研制和发展核武器的重要技术领导人，为中国成功研制_________做出了重大贡献。', NULL, '原子弹、氢弹', '邓稼先领导了中国的原子弹和氢弹研制工作。', 2, 0),
('exam-chinese-7b-004-q09', 'exam-chinese-7b-004', 1, 9, '下列对《木兰诗》理解不正确的一项是？', '["木兰代父从军表现了孝顺和勇敢", "木兰不愿做官，只想回家与家人团聚", "诗中运用了很多排比和互文手法", "木兰从军是为了追求功名"]', '木兰从军是为了追求功名', '木兰代父从军是为了尽孝，胜利后不慕荣利，表现了她的高尚品格。', 2, 0),
('exam-chinese-7b-004-q10', 'exam-chinese-7b-004', 2, 10, '我们祖国的英雄儿女，将要学习你的榜样，像你一样的伟大_________！', NULL, '坚强', '诗人号召中华儿女学习黄河伟大坚强的精神。', 2, 0),
('exam-chinese-7b-004-q11', 'exam-chinese-7b-004', 1, 11, '《黄河颂》是一首什么体裁的作品？', '["散文", "诗歌", "小说", "戏剧"]', '诗歌', '《黄河颂》是组诗《黄河大合唱》的第二乐章，是一首颂歌。', 2, 0),
('exam-chinese-7b-004-q12', 'exam-chinese-7b-004', 1, 12, '《谁是最可爱的人》写的是哪支军队？', '["八路军", "新四军", "中国人民志愿军", "解放军"]', '中国人民志愿军', '文章写的是抗美援朝战争中中国人民志愿军的英雄事迹。', 2, 0),
('exam-chinese-7b-004-q13', 'exam-chinese-7b-004', 2, 13, '耳朵里有不可捉摸的声响，极远的又是极近的，极洪大的又是极细切的，像春蚕在咀嚼桑叶，像野马在平原上奔驰，像_________，像波涛在澎湃。', NULL, '山泉在呜咽', '运用比喻和排比手法，描写了深山中各种奇特的声音。', 2, 0),
('exam-chinese-7b-004-q14', 'exam-chinese-7b-004', 3, 14, '万里赴戎机，关山度若飞。
请默写出下句', NULL, '朔气传金柝，寒光照铁衣。', '描写了木兰行军途中的艰苦和战斗生活的紧张。', 3, 0),
('exam-chinese-7b-004-q15', 'exam-chinese-7b-004', 1, 15, '老山界是红军长征途中翻越的一座什么山？', '["雪山", "高山", "草地", "沼泽"]', '高山', '老山界是五岭之一越城岭的最高峰，海拔约2100米。', 2, 0),
('exam-chinese-7b-004-q16', 'exam-chinese-7b-004', 2, 16, '朋友，你是否意识到你是在幸福之中呢？请你意识到这是一种幸福吧，因为只有你意识到这一点，_________。', NULL, '你才能更深刻了解我们的战士', '作者通过与读者的对话，引导读者珍惜和平生活，理解战士的牺牲。', 2, 0),
('exam-chinese-7b-004-q17', 'exam-chinese-7b-004', 2, 17, '仁厚黑暗的地母呵，愿在你怀里_________！', NULL, '永安她的魂灵', '文章结尾，鲁迅深情地祝福阿长，表达了对这位普通劳动妇女的深切怀念。', 2, 0),
('exam-chinese-7b-004-q18', 'exam-chinese-7b-004', 1, 18, '阿长是鲁迅家的什么人？', '["母亲", "姐姐", "保姆", "老师"]', '保姆', '阿长是鲁迅儿时的保姆，一个普通的劳动妇女。', 2, 0),
('exam-chinese-7b-004-q19', 'exam-chinese-7b-004', 2, 19, '父亲的两手没处放似的，抄着不是，贴在胯骨上也不是。他仿佛觉得有许多目光在望他，就尽力把胸挺得高些，无奈，他的背是_________。', NULL, '驼惯了的', '父亲的形象令人心酸，他付出了毕生精力，却未能获得真正的尊严。', 2, 0),
('exam-chinese-7b-004-q20', 'exam-chinese-7b-004', 1, 20, '《山地回忆》的作者孙犁是什么流派的代表作家？', '["山药蛋派", "荷花淀派", "伤痕文学", "朦胧诗派"]', '荷花淀派', '孙犁是"荷花淀派"（也称"白洋淀派"）的创始人，作品风格清新。', 2, 0),
('exam-chinese-7b-004-q21', 'exam-chinese-7b-004', 2, 21, '康肃笑而遣之。_________。', NULL, '（无固定下句，此为结尾）', '陈尧咨笑着让卖油翁走了，说明他明白了道理。', 2, 0),
('exam-chinese-7b-004-q22', 'exam-chinese-7b-004', 3, 22, '陈康肃公善射，当世无双，公亦以此自矜。
请默写出下句', NULL, '尝射于家圃，有卖油翁释担而立，睨之久而不去。', '交代了陈尧咨善射和卖油翁出现的情景。', 3, 0),
('exam-chinese-7b-004-q23', 'exam-chinese-7b-004', 1, 23, '阿长有哪些让"我"不满的习惯？', '["爱讲故事、爱睡觉", "喜欢切切察察、睡相不好、有许多规矩", "不做家务、不照顾孩子", "太爱干净、太讲究"]', '喜欢切切察察、睡相不好、有许多规矩', '文章先写阿长的缺点，后写她的善良，运用了欲扬先抑的手法。', 2, 0),
('exam-chinese-7b-004-q24', 'exam-chinese-7b-004', 2, 24, '别人不肯做，或不能做的事，她却能够做成功。她确有伟大的神力。_________。', NULL, '谋害隐鼠的怨恨，从此完全消灭了', '阿长为"我"买来《山海经》，让"我"对她产生了由衷的敬意。', 2, 0)
;

-- Paper: 七年级语文下册第四单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-005') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-005';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-005';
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
  '第四单元：中华美德',
  18,
  39,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-005-q01', 'exam-chinese-7b-005', 1, 1, '《驿路梨花》的标题有什么含义？', '["指路边的梨花树", "既指自然界的梨花，也指梨花姑娘和雷锋精神", "指一个叫梨花的人", "指春天的景色"]', '既指自然界的梨花，也指梨花姑娘和雷锋精神', '"驿路梨花"一语双关，既写梨花美景，又象征助人为乐的雷锋精神。', 2, 0),
('exam-chinese-7b-005-q02', 'exam-chinese-7b-005', 2, 2, '白色梨花开满枝头，多么美丽的一片梨树林啊！_________。', NULL, '老余说："这里有梨树，前边就会有人家。"', '梨花林给迷路的人带来了希望。', 2, 0),
('exam-chinese-7b-005-q03', 'exam-chinese-7b-005', 1, 3, '小茅屋的主人到底是谁？', '["只有梨花姑娘", "只有瑶族老人", "解放军、梨花姑娘、哈尼族姑娘等许多人", "只有解放军"]', '解放军、梨花姑娘、哈尼族姑娘等许多人', '小茅屋是许多人接力建造和维护的，体现了雷锋精神的传承。', 2, 0),
('exam-chinese-7b-005-q04', 'exam-chinese-7b-005', 2, 4, '驿路梨花处处开，_________。', NULL, '雷锋精神代代传', '文章结尾点题，歌颂了雷锋精神的广泛传播。', 2, 0),
('exam-chinese-7b-005-q05', 'exam-chinese-7b-005', 1, 5, '《青春之光》主要歌颂了什么？', '["青春的美好时光", "新时代青年的奋斗精神", "爱情的美好", "友谊的珍贵"]', '新时代青年的奋斗精神', '文章歌颂了新时代青年在各自岗位上发光发热的精神风貌。', 2, 0),
('exam-chinese-7b-005-q06', 'exam-chinese-7b-005', 2, 6, '青春是用来_________的。', NULL, '奋斗', '文章的主题是青春与奋斗。', 2, 0),
('exam-chinese-7b-005-q07', 'exam-chinese-7b-005', 1, 7, '文章中的"青春之光"指的是什么？', '["太阳的光芒", "青年人的理想和担当", "灯光", "星光"]', '青年人的理想和担当', '"青春之光"象征着青年人的理想、担当和奉献精神。', 2, 0),
('exam-chinese-7b-005-q08', 'exam-chinese-7b-005', 2, 8, '让青春在_________中绽放光彩。', NULL, '奋斗', '号召青年人在奋斗中实现人生价值。', 2, 0),
('exam-chinese-7b-005-q09', 'exam-chinese-7b-005', 1, 9, '《有为有不为》的作者季羡林是什么领域的著名学者？', '["物理学", "语言学、历史学", "数学", "化学"]', '语言学、历史学', '季羡林是著名的语言学家、历史学家、佛学家，被誉为"国学大师"。', 2, 0),
('exam-chinese-7b-005-q10', 'exam-chinese-7b-005', 2, 10, '人生在世，应当_________，有所不为。', NULL, '有所为', '"有所为有所不为"是文章的题目和中心论点。', 2, 0),
('exam-chinese-7b-005-q11', 'exam-chinese-7b-005', 1, 11, '作者认为"为"与"不为"的标准是什么？', '["个人利益", "社会道德和良心", "法律法规", "他人评价"]', '社会道德和良心', '作者认为要以道德和良心为标尺，判断什么事该做、什么事不该做。', 2, 0),
('exam-chinese-7b-005-q12', 'exam-chinese-7b-005', 2, 12, '凡事应当_________，不能随心所欲。', NULL, '三思而行', '作者劝诫人们做事要谨慎思考，不能任性妄为。', 2, 0),
('exam-chinese-7b-005-q13', 'exam-chinese-7b-005', 3, 13, '山不在高，有仙则名。水不在深，有龙则灵。
请默写出下句', NULL, '斯是陋室，惟吾德馨。', '出自刘禹锡《陋室铭》，开篇点明了文章主旨。', 3, 0),
('exam-chinese-7b-005-q14', 'exam-chinese-7b-005', 3, 14, '予独爱莲之出淤泥而不染，
请默写出下句', NULL, '濯清涟而不妖。', '出自周敦颐《爱莲说》，描写了莲花的高洁品格。', 3, 0),
('exam-chinese-7b-005-q15', 'exam-chinese-7b-005', 1, 15, '《陋室铭》中"何陋之有"出自哪里？', '["《论语》", "《孟子》", "《诗经》", "《尚书》"]', '《论语》', '"何陋之有"出自《论语·子罕》，孔子说"君子居之，何陋之有"。', 2, 0),
('exam-chinese-7b-005-q16', 'exam-chinese-7b-005', 2, 16, '莲，花之_________者也。', NULL, '君子', '作者将莲花比作君子，赞美其高洁品格。', 2, 0),
('exam-chinese-7b-005-q17', 'exam-chinese-7b-005', 1, 17, '下列对两篇文章理解正确的一项是？', '["《陋室铭》表达了作者对豪华住宅的向往", "《爱莲说》批评了菊花和牡丹", "两篇文章都表现了作者不慕名利、洁身自好的品格", "《陋室铭》作者是周敦颐"]', '两篇文章都表现了作者不慕名利、洁身自好的品格', '刘禹锡和周敦颐都通过托物言志，表达了自己高洁的品格和不慕名利的态度。', 2, 0),
('exam-chinese-7b-005-q18', 'exam-chinese-7b-005', 3, 18, '苔痕上阶绿，草色入帘青。
请默写出下句', NULL, '谈笑有鸿儒，往来无白丁。', '描写了陋室环境的清幽和交往人物的高雅。', 3, 0)
;

-- Paper: 七年级语文下册第五单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-006') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-006';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-006';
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
  '第五单元：哲理之思',
  19,
  43,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-006-q01', 'exam-chinese-7b-006', 1, 1, '《井冈翠竹》中，翠竹象征了什么？', '["井冈山的自然风光", "井冈山人民的革命精神", "竹子的经济价值", "竹子的美丽"]', '井冈山人民的革命精神', '翠竹象征了井冈山人民坚贞不屈、英勇斗争的革命精神。', 2, 0),
('exam-chinese-7b-006-q02', 'exam-chinese-7b-006', 2, 2, '井冈山的竹子，是革命的竹子！_________。', NULL, '它们从来不曾屈服', '文章借竹子歌颂了井冈山人民在革命斗争中的不屈精神。', 2, 0),
('exam-chinese-7b-006-q03', 'exam-chinese-7b-006', 1, 3, '文章运用的主要写作手法是什么？', '["夸张", "象征", "对比", "拟人"]', '象征', '文章以翠竹象征井冈山人民，是典型的象征手法。', 2, 0),
('exam-chinese-7b-006-q04', 'exam-chinese-7b-006', 2, 4, '翠竹的生命力是那样的_________。', NULL, '顽强', '描写了翠竹顽强的生命力，隐喻革命精神永不磨灭。', 2, 0),
('exam-chinese-7b-006-q05', 'exam-chinese-7b-006', 1, 5, '《紫藤萝瀑布》的作者宗璞原名是什么？', '["冯钟璞", "杨沫", "冰心", "萧红"]', '冯钟璞', '宗璞，原名冯钟璞，著名女作家，哲学家冯友兰之女。', 2, 0),
('exam-chinese-7b-006-q06', 'exam-chinese-7b-006', 2, 6, '花和人都会遇到各种各样的不幸，但是_________。', NULL, '生命的长河是无止境的', '这是文章的中心句，表达了作者对生命的深刻感悟。', 2, 0),
('exam-chinese-7b-006-q07', 'exam-chinese-7b-006', 1, 7, '作者从紫藤萝花中感悟到了什么？', '["花比人幸福", "生命是永恒的，要乐观面对生活", "人应该多赏花", "紫藤萝花很美丽"]', '生命是永恒的，要乐观面对生活', '作者由花及人，感悟到生命的美好和永恒，要珍惜生命、热爱生活。', 2, 0),
('exam-chinese-7b-006-q08', 'exam-chinese-7b-006', 2, 8, '我只是伫立凝望，觉得这一条紫藤萝瀑布不只在我眼前，也在我心上缓缓流过。流着流着，它带走了这些时一直压在我心上的_________。', NULL, '焦虑和悲痛', '紫藤萝花的生命力让作者从悲痛中解脱出来，获得了心灵的慰藉。', 2, 0),
('exam-chinese-7b-006-q09', 'exam-chinese-7b-006', 3, 9, '假如生活欺骗了你，
请默写出下句', NULL, '不要悲伤，不要心急！', '出自普希金《假如生活欺骗了你》，这是一首著名的哲理诗。', 3, 0),
('exam-chinese-7b-006-q10', 'exam-chinese-7b-006', 1, 10, '《未选择的路》的作者弗罗斯特是哪国人？', '["英国", "俄国", "美国", "法国"]', '美国', '罗伯特·弗罗斯特是20世纪美国最受欢迎的诗人和散文家之一。', 2, 0),
('exam-chinese-7b-006-q11', 'exam-chinese-7b-006', 3, 11, '黄色的树林里分出两条路，
请默写出下句', NULL, '可惜我不能同时去涉足。', '出自弗罗斯特《未选择的路》，表达了对人生选择的思考。', 3, 0),
('exam-chinese-7b-006-q12', 'exam-chinese-7b-006', 1, 12, '《假如生活欺骗了你》表达了怎样的人生态度？', '["悲观消极", "乐观积极", "愤怒不满", "冷漠淡然"]', '乐观积极', '普希金劝慰人们在逆境中保持乐观，相信快乐的日子将会来临。', 2, 0),
('exam-chinese-7b-006-q13', 'exam-chinese-7b-006', 2, 13, '而那过去了的，就会成为_________。', NULL, '亲切的怀恋', '普希金认为，经历过苦难后回首，那些经历会成为珍贵的回忆。', 2, 0),
('exam-chinese-7b-006-q14', 'exam-chinese-7b-006', 3, 14, '前不见古人，后不见来者。
请默写出下句', NULL, '念天地之悠悠，独怆然而涕下！', '出自陈子昂《登幽州台歌》，表达了孤独和悲凉的情感。', 3, 0),
('exam-chinese-7b-006-q15', 'exam-chinese-7b-006', 3, 15, '会当凌绝顶，
请默写出下句', NULL, '一览众山小。', '出自杜甫《望岳》，表达了诗人不怕困难、敢于攀登绝顶、俯视一切的雄心和气概。', 3, 0),
('exam-chinese-7b-006-q16', 'exam-chinese-7b-006', 1, 16, '"不畏浮云遮望眼，自缘身在最高层"出自谁的诗？', '["杜甫", "王安石", "陆游", "龚自珍"]', '王安石', '出自王安石《登飞来峰》，表达了站得高看得远的哲理。', 2, 0),
('exam-chinese-7b-006-q17', 'exam-chinese-7b-006', 3, 17, '山重水复疑无路，
请默写出下句', NULL, '柳暗花明又一村。', '出自陆游《游山西村》，蕴含了困境中总有希望的哲理。', 3, 0),
('exam-chinese-7b-006-q18', 'exam-chinese-7b-006', 2, 18, '落红不是无情物，_________。', NULL, '化作春泥更护花', '出自龚自珍《己亥杂诗》，表达了无私奉献的精神。', 2, 0),
('exam-chinese-7b-006-q19', 'exam-chinese-7b-006', 1, 19, '下列诗句与作者对应不正确的一项是？', '["《登幽州台歌》——陈子昂", "《望岳》——杜甫", "《游山西村》——李白", "《己亥杂诗》——龚自珍"]', '《游山西村》——李白', '《游山西村》的作者是陆游，不是李白。', 2, 0)
;

-- Paper: 七年级语文下册第六单元测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-007') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-007';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-007';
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
  '第六单元：科幻探险',
  17,
  35,
  45,
  2,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-007-q01', 'exam-chinese-7b-007', 1, 1, '杨利伟是中国第几位进入太空的航天员？', '["第一位", "第二位", "第三位", "第四位"]', '第一位', '杨利伟是中国进入太空的第一人，2003年乘坐神舟五号飞船升空。', 2, 0),
('exam-chinese-7b-007-q02', 'exam-chinese-7b-007', 2, 2, '2003年10月15日，神舟五号飞船载着杨利伟飞向了_________。', NULL, '太空', '这一天是中国航天史上的里程碑。', 2, 0),
('exam-chinese-7b-007-q03', 'exam-chinese-7b-007', 1, 3, '文章中杨利伟在太空中看到了什么景象？', '["只有黑暗", "地球的美丽弧线和浩瀚星空", "外星人", "其他飞船"]', '地球的美丽弧线和浩瀚星空', '杨利伟在太空中看到了地球的弧线和宇宙的浩瀚，感到非常震撼。', 2, 0),
('exam-chinese-7b-007-q04', 'exam-chinese-7b-007', 2, 4, '杨利伟的太空之行，标志着中国成为世界上第_________个能够独立开展载人航天活动的国家。', NULL, '三', '中国成为继苏联（俄罗斯）和美国之后第三个独立掌握载人航天技术的国家。', 2, 0),
('exam-chinese-7b-007-q05', 'exam-chinese-7b-007', 1, 5, '"蛟龙号"是什么类型的潜水器？', '["无人潜水器", "载人潜水器", "遥控潜水器", "自动潜水器"]', '载人潜水器', '"蛟龙号"是中国自主研制的载人潜水器，最大下潜深度达7062米。', 2, 0),
('exam-chinese-7b-007-q06', 'exam-chinese-7b-007', 2, 6, '"蛟龙号"深潜的意义在于探索_________的奥秘。', NULL, '深海', '"蛟龙号"使中国具备了深海探测的能力。', 2, 0),
('exam-chinese-7b-007-q07', 'exam-chinese-7b-007', 1, 7, '"蛟龙"探海体现了什么精神？', '["冒险精神", "科学探索精神", "商业精神", "娱乐精神"]', '科学探索精神', '"蛟龙号"的深海探测体现了中国科学家勇于探索、追求卓越的精神。', 2, 0),
('exam-chinese-7b-007-q08', 'exam-chinese-7b-007', 2, 8, '中国深海探测事业_________。', NULL, '不断取得新突破', '"蛟龙号"是中国深海科技发展的重要里程碑。', 2, 0),
('exam-chinese-7b-007-q09', 'exam-chinese-7b-007', 1, 9, '《带上她的眼睛》的作者刘慈欣最著名的作品是什么？', '["《流浪地球》", "《三体》", "《球状闪电》", "《超新星纪元》"]', '《三体》', '刘慈欣是中国最著名的科幻作家之一，《三体》系列获得雨果奖。', 2, 0),
('exam-chinese-7b-007-q10', 'exam-chinese-7b-007', 2, 10, '"眼睛"实际上是一种_________装置。', NULL, '传感', '"眼睛"是一种可以让地心的宇航员看到地面景象的传感装置。', 2, 0),
('exam-chinese-7b-007-q11', 'exam-chinese-7b-007', 1, 11, '故事中的女宇航员被困在哪里？', '["月球", "火星", "地心", "太空站"]', '地心', '女宇航员在执行地心探测任务时被困，再也无法返回地面。', 2, 0),
('exam-chinese-7b-007-q12', 'exam-chinese-7b-007', 2, 12, '小说表达了对_________的渴望和对牺牲者的敬意。', NULL, '自由', '被困地心的女宇航员对地面世界的渴望令人动容。', 2, 0),
('exam-chinese-7b-007-q13', 'exam-chinese-7b-007', 1, 13, '《活板》的作者沈括是哪朝的科学家？', '["唐朝", "宋朝", "明朝", "清朝"]', '宋朝', '沈括是北宋著名的科学家、政治家，著有《梦溪笔谈》。', 2, 0),
('exam-chinese-7b-007-q14', 'exam-chinese-7b-007', 3, 14, '板印书籍，唐人尚未盛为之。
请默写出下句', NULL, '自冯瀛王始印五经，已后典籍皆为板本。', '交代了雕版印刷的历史背景。', 3, 0),
('exam-chinese-7b-007-q15', 'exam-chinese-7b-007', 1, 15, '活字印刷术的发明者是谁？', '["沈括", "毕昇", "蔡伦", "鲁班"]', '毕昇', '毕昇在北宋庆历年间（1041-1048年）发明了活字印刷术。', 2, 0),
('exam-chinese-7b-007-q16', 'exam-chinese-7b-007', 2, 16, '用胶泥刻字，薄如钱唇，每字为一印，_________。', NULL, '火烧令坚', '介绍了制作活字的方法：用胶泥刻字，火烧使其坚硬。', 2, 0),
('exam-chinese-7b-007-q17', 'exam-chinese-7b-007', 1, 17, '活字印刷术比雕版印刷有哪些优点？', '["只能印一次", "活字可以重复使用，更加灵活", "制作更复杂", "成本更高"]', '活字可以重复使用，更加灵活', '活字印刷的最大优点是活字可以重复使用，大大提高了印刷效率。', 2, 0)
;

-- Paper: 七年级语文下册期末测试卷
DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-008') x);
DELETE FROM exam_user_results WHERE paper_id = 'exam-chinese-7b-008';
DELETE FROM exam_questions WHERE paper_id = 'exam-chinese-7b-008';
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
  '期末测试（全部六单元）',
  24,
  50,
  90,
  3,
  1
);

INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)
VALUES
('exam-chinese-7b-008-q01', 'exam-chinese-7b-008', 2, 1, '邓稼先的一生，是_________的一生，是默默奉献的一生。', NULL, '鞠躬尽瘁 死而后已', '邓稼先为中国的核事业奉献了毕生精力，甚至在病中仍坚持工作。', 2, 0),
('exam-chinese-7b-008-q02', 'exam-chinese-7b-008', 1, 2, '邓稼先被誉为什么？', '["中国航天之父", "两弹元勋", "杂交水稻之父", "中国天眼之父"]', '两弹元勋', '邓稼先是中国核武器研制的奠基人之一，被誉为"两弹元勋"。', 2, 0),
('exam-chinese-7b-008-q03', 'exam-chinese-7b-008', 2, 3, '他要给我们衰微的民族开一剂_________。', NULL, '救济的文化药方', '闻一多先生研究古代典籍，是为了寻找振兴民族文化的方法。', 2, 0),
('exam-chinese-7b-008-q04', 'exam-chinese-7b-008', 2, 4, '士别三日，_________，大兄何见事之晚乎！', NULL, '即更刮目相待', '吕蒙用这个成语表达自己进步很大，已经不是原来的自己了。', 2, 0),
('exam-chinese-7b-008-q05', 'exam-chinese-7b-008', 1, 5, '下列对《木兰诗》理解不正确的一项是？', '["木兰代父从军表现了孝顺和勇敢", "木兰不愿做官，只想回家与家人团聚", "诗中运用了很多排比和互文手法", "木兰从军是为了追求功名"]', '木兰从军是为了追求功名', '木兰代父从军是为了尽孝，胜利后不慕荣利，表现了她的高尚品格。', 2, 0),
('exam-chinese-7b-008-q06', 'exam-chinese-7b-008', 2, 6, '我们祖国的英雄儿女，将要学习你的榜样，像你一样的伟大_________！', NULL, '坚强', '诗人号召中华儿女学习黄河伟大坚强的精神。', 2, 0),
('exam-chinese-7b-008-q07', 'exam-chinese-7b-008', 1, 7, '《黄河颂》是一首什么体裁的作品？', '["散文", "诗歌", "小说", "戏剧"]', '诗歌', '《黄河颂》是组诗《黄河大合唱》的第二乐章，是一首颂歌。', 2, 0),
('exam-chinese-7b-008-q08', 'exam-chinese-7b-008', 1, 8, '《谁是最可爱的人》写的是哪支军队？', '["八路军", "新四军", "中国人民志愿军", "解放军"]', '中国人民志愿军', '文章写的是抗美援朝战争中中国人民志愿军的英雄事迹。', 2, 0),
('exam-chinese-7b-008-q09', 'exam-chinese-7b-008', 2, 9, '仁厚黑暗的地母呵，愿在你怀里_________！', NULL, '永安她的魂灵', '文章结尾，鲁迅深情地祝福阿长，表达了对这位普通劳动妇女的深切怀念。', 2, 0),
('exam-chinese-7b-008-q10', 'exam-chinese-7b-008', 1, 10, '阿长是鲁迅家的什么人？', '["母亲", "姐姐", "保姆", "老师"]', '保姆', '阿长是鲁迅儿时的保姆，一个普通的劳动妇女。', 2, 0),
('exam-chinese-7b-008-q11', 'exam-chinese-7b-008', 2, 11, '父亲的两手没处放似的，抄着不是，贴在胯骨上也不是。他仿佛觉得有许多目光在望他，就尽力把胸挺得高些，无奈，他的背是_________。', NULL, '驼惯了的', '父亲的形象令人心酸，他付出了毕生精力，却未能获得真正的尊严。', 2, 0),
('exam-chinese-7b-008-q12', 'exam-chinese-7b-008', 1, 12, '《山地回忆》的作者孙犁是什么流派的代表作家？', '["山药蛋派", "荷花淀派", "伤痕文学", "朦胧诗派"]', '荷花淀派', '孙犁是"荷花淀派"（也称"白洋淀派"）的创始人，作品风格清新。', 2, 0),
('exam-chinese-7b-008-q13', 'exam-chinese-7b-008', 2, 13, '驿路梨花处处开，_________。', NULL, '雷锋精神代代传', '文章结尾点题，歌颂了雷锋精神的广泛传播。', 2, 0),
('exam-chinese-7b-008-q14', 'exam-chinese-7b-008', 1, 14, '《驿路梨花》的标题有什么含义？', '["指路边的梨花树", "既指自然界的梨花，也指梨花姑娘和雷锋精神", "指一个叫梨花的人", "指春天的景色"]', '既指自然界的梨花，也指梨花姑娘和雷锋精神', '"驿路梨花"一语双关，既写梨花美景，又象征助人为乐的雷锋精神。', 2, 0),
('exam-chinese-7b-008-q15', 'exam-chinese-7b-008', 1, 15, '《有为有不为》的作者季羡林是什么领域的著名学者？', '["物理学", "语言学、历史学", "数学", "化学"]', '语言学、历史学', '季羡林是著名的语言学家、历史学家、佛学家，被誉为"国学大师"。', 2, 0),
('exam-chinese-7b-008-q16', 'exam-chinese-7b-008', 3, 16, '苔痕上阶绿，草色入帘青。
请默写出下句', NULL, '谈笑有鸿儒，往来无白丁。', '描写了陋室环境的清幽和交往人物的高雅。', 3, 0),
('exam-chinese-7b-008-q17', 'exam-chinese-7b-008', 2, 17, '翠竹的生命力是那样的_________。', NULL, '顽强', '描写了翠竹顽强的生命力，隐喻革命精神永不磨灭。', 2, 0),
('exam-chinese-7b-008-q18', 'exam-chinese-7b-008', 1, 18, '《井冈翠竹》中，翠竹象征了什么？', '["井冈山的自然风光", "井冈山人民的革命精神", "竹子的经济价值", "竹子的美丽"]', '井冈山人民的革命精神', '翠竹象征了井冈山人民坚贞不屈、英勇斗争的革命精神。', 2, 0),
('exam-chinese-7b-008-q19', 'exam-chinese-7b-008', 3, 19, '假如生活欺骗了你，
请默写出下句', NULL, '不要悲伤，不要心急！', '出自普希金《假如生活欺骗了你》，这是一首著名的哲理诗。', 3, 0),
('exam-chinese-7b-008-q20', 'exam-chinese-7b-008', 2, 20, '我只是伫立凝望，觉得这一条紫藤萝瀑布不只在我眼前，也在我心上缓缓流过。流着流着，它带走了这些时一直压在我心上的_________。', NULL, '焦虑和悲痛', '紫藤萝花的生命力让作者从悲痛中解脱出来，获得了心灵的慰藉。', 2, 0),
('exam-chinese-7b-008-q21', 'exam-chinese-7b-008', 2, 21, '杨利伟的太空之行，标志着中国成为世界上第_________个能够独立开展载人航天活动的国家。', NULL, '三', '中国成为继苏联（俄罗斯）和美国之后第三个独立掌握载人航天技术的国家。', 2, 0),
('exam-chinese-7b-008-q22', 'exam-chinese-7b-008', 1, 22, '杨利伟是中国第几位进入太空的航天员？', '["第一位", "第二位", "第三位", "第四位"]', '第一位', '杨利伟是中国进入太空的第一人，2003年乘坐神舟五号飞船升空。', 2, 0),
('exam-chinese-7b-008-q23', 'exam-chinese-7b-008', 2, 23, '小说表达了对_________的渴望和对牺牲者的敬意。', NULL, '自由', '被困地心的女宇航员对地面世界的渴望令人动容。', 2, 0),
('exam-chinese-7b-008-q24', 'exam-chinese-7b-008', 1, 24, '"蛟龙号"是什么类型的潜水器？', '["无人潜水器", "载人潜水器", "遥控潜水器", "自动潜水器"]', '载人潜水器', '"蛟龙号"是中国自主研制的载人潜水器，最大下潜深度达7062米。', 2, 0)
;
