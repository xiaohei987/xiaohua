-- ============================================
-- 政治七年级下册知识点修正 - 基于PDF复习提纲
-- 修复：补充8个缺失知识点 + 修正5处错别字
-- ============================================
USE xiaohua_class;

-- 更新总知识点数为59
INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, source_pdf, total_points) VALUES ('politics-7b', 'politics', '7', '下册', '道德与法治七年级下册', '道德与法治_七年级下册_知识提纲.pdf', 59) ON DUPLICATE KEY UPDATE title='道德与法治七年级下册', source_pdf='道德与法治_七年级下册_知识提纲.pdf', total_points=59;

-- ============================================
-- 一、修正现有知识点中的错别字
-- ============================================

-- 修正：教林 -> 教材
UPDATE knowledge_points SET title='我们获取性知识的正规途径有哪些?', content='1.从课堂、教材、科普读物中了解相关知识;2.向父母、老师等咨询相关问题,获得他们的指导和帮助。' WHERE point_id='politics-7b-2-6';

-- 修正：坚诀 -> 坚决
UPDATE knowledge_points SET title='我们如何树立正确的性观念?', content='1.我们应当自重自爱,言谈举止不越界;2.树立规则意识,触碰道德底线的事情坚决不做,违反法律的事情坚决不做。' WHERE point_id='politics-7b-2-7';

-- 修正：与肘俱进 -> 与时俱进
UPDATE knowledge_points SET title='中华优秀传统文化思想理念包括哪些具体内容?', content='1.道法自然、天人合一。(主张尊重、顺应大自然的规律,与天地万物和谐共生。)2.脚踏实地,实事求是的思想。(要在实践中探求真知,按照事物的实际情况正确对待和处理事情。)3.革故鼎新、与时俱进。(要顺应时代发展潮流,不断创造与创新。)4.惠民利民,安民富民。' WHERE point_id='politics-7b-8-2';

-- 修正：形神蒹备 -> 形神兼备；解诀 -> 解决
UPDATE knowledge_points SET title='中华人文精神包括哪些内容?有何意义?', content='1.求同存异、和而不同的处世方法。(意义:有助于解决人际关系,为化解当代社会冲突提供重要启示)2.文以载道、以文化人的教化思想。(意义:对于丰富人的精神生活,提升精神境界具有重要意义)3.形神兼备、情景交融的美学追求。(意义:塑造了中华民族独特的审美气质)4.俭约自守、中和泰和的生活理念。(意义:有助于人们坚守做人的品格,克服拜金主义、消费主义、享乐主义,有利于真正实现人的价值)' WHERE point_id='politics-7b-9-1';

-- 修正：见义勇办 -> 见义勇为
UPDATE knowledge_points SET title='我们应该如何传承和践行中华传统美德?', content='我们要大力弘扬和践行自强不息、敬业乐群、扶危济困、见义勇为、孝老爱亲等中华传统美德。传承中华传统美德,关键在于践行。' WHERE point_id='politics-7b-10-3';

-- ============================================
-- 二、补充缺失的8个知识点
-- ============================================

-- #12 进入青春期我们需要了解性知识，树立正确的性观念 (P9)
-- 插入到 lesson 2 的 point_order=5 和 6 之间，使用 point_order=5.5 的变体ID
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-5a', 'politics-7b', 2, '异性交往与自我保护', 5, '进入青春期我们需要了解性知识，树立正确的性观念', '进入青春期，我们需要了解性知识，树立正确的性观念。', '[]', 0) ON DUPLICATE KEY UPDATE title='进入青春期我们需要了解性知识，树立正确的性观念', content='进入青春期，我们需要了解性知识，树立正确的性观念。', keywords='[]', keyword_count=0;

-- #18 情绪是人内心世界的"晴雨表" (P14)
-- 插入到 lesson 3 的 point_order=1 和 2 之间
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-1a', 'politics-7b', 3, '情绪与情感', 1, '情绪是人内心世界的"晴雨表"', '情绪是人内心世界的"晴雨表"。', '[]', 0) ON DUPLICATE KEY UPDATE title='情绪是人内心世界的"晴雨表"', content='情绪是人内心世界的"晴雨表"。', keywords='[]', keyword_count=0;

-- #22 我们要管理好情绪，做自己情绪的主人 (P16)
-- 插入到 lesson 3 的 point_order=4 和 5 之间
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-4a', 'politics-7b', 3, '情绪与情感', 4, '我们要管理好情绪，做自己情绪的主人', '我们要管理好情绪，做自己情绪的主人。', '[]', 0) ON DUPLICATE KEY UPDATE title='我们要管理好情绪，做自己情绪的主人', content='我们要管理好情绪，做自己情绪的主人。', keywords='[]', keyword_count=0;

-- #31 自尊是一种良好的心理状态，是一个人德行的具体表现 (P26)
-- 插入到 lesson 4 的 point_order=0（最前面）
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-4-0', 'politics-7b', 4, '自尊', 0, '自尊是一种良好的心理状态，是一个人德行的具体表现', '自尊是一种良好的心理状态，是一个人德行的具体表现。', '[]', 0) ON DUPLICATE KEY UPDATE title='自尊是一种良好的心理状态，是一个人德行的具体表现', content='自尊是一种良好的心理状态，是一个人德行的具体表现。', keywords='[]', keyword_count=0;

-- #41 我们要怀着对未来的憧憬，坚定民族自信心... (P37)
-- 插入到 lesson 5 末尾
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-5-5', 'politics-7b', 5, '自信', 5, '做自信的中国人', '我们要怀着对未来的憧憬，坚定民族自信心，在全面建设社会主义现代化国家的新征程上做自信的中国人。', '[]', 0) ON DUPLICATE KEY UPDATE title='做自信的中国人', content='我们要怀着对未来的憧憬，坚定民族自信心，在全面建设社会主义现代化国家的新征程上做自信的中国人。', keywords='[]', keyword_count=0;

-- #44 自强不息是中华民族几千年来文化传承... (P44)
-- 插入到 lesson 6 的 point_order=2 和 3 之间
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-6-2a', 'politics-7b', 6, '自强', 2, '自强不息是中华民族的优良传统', '自强不息是中华民族几千年来文化传承和社会实践沉淀出的优良传统，我们要做自强不息的中国人。', '[]', 0) ON DUPLICATE KEY UPDATE title='自强不息是中华民族的优良传统', content='自强不息是中华民族几千年来文化传承和社会实践沉淀出的优良传统，我们要做自强不息的中国人。', keywords='[]', keyword_count=0;

-- #52 中华人文精神彰显了中华民族对现实生活意义的探索和道德情操的涵养 (P59)
-- 插入到 lesson 9 最前面
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-9-0', 'politics-7b', 9, '中华人文精神', 0, '中华人文精神彰显了中华民族对现实生活意义的探索和道德情操的涵养', '中华人文精神彰显了中华民族对现实生活意义的探索和道德情操的涵养。', '[]', 0) ON DUPLICATE KEY UPDATE title='中华人文精神彰显了中华民族对现实生活意义的探索和道德情操的涵养', content='中华人文精神彰显了中华民族对现实生活意义的探索和道德情操的涵养。', keywords='[]', keyword_count=0;

-- #59 传承中华传统美德，关键在于践行 (P71)
-- 插入到 lesson 10 末尾
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-10-4', 'politics-7b', 10, '中华传统美德', 4, '传承中华传统美德，关键在于践行', '传承中华传统美德，关键在于践行。', '[]', 0) ON DUPLICATE KEY UPDATE title='传承中华传统美德，关键在于践行', content='传承中华传统美德，关键在于践行。', keywords='[]', keyword_count=0;
