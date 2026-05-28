-- ============================================
-- 政治七年级下册知识点 - 完整版（基于PDF复习提纲）
-- 共59个知识点，10个lesson
-- ============================================
USE xiaohua_class;

DELETE FROM knowledge_points WHERE book_id = 'politics-7b';

INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, source_pdf, total_points) VALUES ('politics-7b', 'politics', '7', '下册', '道德与法治七年级下册', '道德与法治_七年级下册_知识提纲.pdf', 59) ON DUPLICATE KEY UPDATE title='道德与法治七年级下册', source_pdf='道德与法治_七年级下册_知识提纲.pdf', total_points=59;

-- ============================================
-- Lesson 1: 青春的生理与心理变化 (6个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-1-1', 'politics-7b', 1, '青春的生理与心理变化', 1, '青春期生理变化主要表现在哪些方面?', '1.身体外形的变化;2.体内机能的增强;3.性的发育和成熟。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-1-2', 'politics-7b', 1, '青春的生理与心理变化', 2, '我们应怎样正确对待青春期的生理变化?', '我们要正确对待青春期的生理变化，既不因自己的生理变化而焦虑或自卑，也不嘲弄他人的生理变化。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-1-3', 'politics-7b', 1, '青春的生理与心理变化', 3, '青春期心理变化主要表现在哪些方面?', '1.认知能力得到提高;2.自我意识不断增强;3.情感世界愈加丰富。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-1-4', 'politics-7b', 1, '青春的生理与心理变化', 4, '青春期心理矛盾的主要表现有哪些?', '1.独立与依赖;2.闭锁与开放;3.勇敢与怯懦。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-1-5', 'politics-7b', 1, '青春的生理与心理变化', 5, '我们怎样调节青春期的心理矛盾?', '1.参加集体活动，在集体温暖中接纳和调整自己;2.求助老师、家长和心理医生，化解烦恼，解决问题;3.学会自我调节，成为自己的"心理保健医生"。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-1-6', 'politics-7b', 1, '青春的生理与心理变化', 6, '我们应怎样如何应对青春期的身体和心理变化?', '我们要不断求知与探索，在塑造身体、仪表等外在美的同时，更要注重品德和文化修养，提升内在美，追求内外兼修的青春美。(或:我们要不断求知与探索，注重内外兼修。)', '[]', 0);

-- ============================================
-- Lesson 2: 异性交往与自我保护 (10个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-1', 'politics-7b', 2, '异性交往与自我保护', 1, '男生女生有何差异?', '1.生理差异。2.心理差异:性格特征、兴趣爱好、思维方式等。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-2', 'politics-7b', 2, '异性交往与自我保护', 2, '青春期心理萌动有哪些表现?我们怎样正确认识青春期心理萌动?', '1.表现:在异性面前有表现自己的欲望，更在意自己形象，渴望得到异性的肯定和赞赏。2.正确认识:青春期心理萌动是正常的青春期心理现象，了解并接纳这一心理现象，有助于我们学会与异性交往。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-3', 'politics-7b', 2, '异性交往与自我保护', 3, '与异性交往有何积极作用?', '1.有助于增进对异性的了解，消除神秘感;2.可以扩大交往范围，提高交往能力;3.与异性友好坦然地合作，有助于完善自身，在团结和睦的集体中共同成长。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-4', 'politics-7b', 2, '异性交往与自我保护', 4, '我们应如何正确与异性交往?', '1.与异性交往要把握好尺度(核心句);2.注意交往的方式、场合、时间和频率;3.既要热情大方，又要掌握分寸，做到言谈得当、举止得体。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-5', 'politics-7b', 2, '异性交往与自我保护', 5, '怎样正确处理青春期对异性的朦胧情感?', '面对青春期可能出现的朦胧的情感，我们应慎重对待、理智处理。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-6', 'politics-7b', 2, '异性交往与自我保护', 6, '进入青春期我们需要了解性知识，树立正确的性观念', '进入青春期，我们需要了解性知识，树立正确的性观念。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-7', 'politics-7b', 2, '异性交往与自我保护', 7, '我们获取性知识的正规途径有哪些?', '1.从课堂、教材、科普读物中了解相关知识;2.向父母、老师等咨询相关问题，获得他们的指导和帮助。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-8', 'politics-7b', 2, '异性交往与自我保护', 8, '我们如何树立正确的性观念?', '1.我们应当自重自爱，言谈举止不越界;2.树立规则意识，触碰道德底线的事情坚决不做，违反法律的事情坚决不做。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-9', 'politics-7b', 2, '异性交往与自我保护', 9, '应对性骚扰、性侵害，我们应如何学会自我保护?', '1.增强自我保护意识，提高预防和应对性骚扰、性侵害的能力;2.学会辨别并抵制性骚扰、性侵害等行为;3.掌握有效的应对方法和策略;4.学会运用法律武器维护自己的合法权益。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-2-10', 'politics-7b', 2, '异性交往与自我保护', 10, '应对性骚扰、性侵害，自我保护的方法和策略有哪些?', '1.保护身体的隐私部位;2.拒绝黄色笑话;3.快速离开危险;4.勇于说"不";5.寻求帮助。', '[]', 0);

-- ============================================
-- Lesson 3: 情绪与情感 (14个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-1', 'politics-7b', 3, '情绪与情感', 1, '情绪的种类有哪些?', '1.常见情绪:喜、怒、哀、惧;2.还有:自豪、感激、焦虑、厌恶、内疚等。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-2', 'politics-7b', 3, '情绪与情感', 2, '情绪是人内心世界的"晴雨表"', '情绪是人内心世界的"晴雨表"。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-3', 'politics-7b', 3, '情绪与情感', 3, '青春期情绪有哪些特点?', '1.情绪细腻;2.情绪反应强烈;3.情绪波动大。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-4', 'politics-7b', 3, '情绪与情感', 4, '情绪有什么作用和影响?', '1.情绪会影响我们的观念和行动;2.积极情绪可以提高人的积极性和活动能力;3.消极情绪会产生负面影响，在一定条件下，消极情绪也会有积极作用。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-5', 'politics-7b', 3, '情绪与情感', 5, '影响情绪的因素有哪些?', '外部环境、生活事件、个人的性格特点、对事物的观念和看法等。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-6', 'politics-7b', 3, '情绪与情感', 6, '我们要管理好情绪，做自己情绪的主人', '我们要管理好情绪，做自己情绪的主人。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-7', 'politics-7b', 3, '情绪与情感', 7, '我们应怎样管理好情绪?(管理情绪的方法)', '1.学会认识自己的情绪;2.学会调节情绪;3.学会合理表达情绪(选择合适的场合，用合理的方式表达情绪，注意关照他人的感受);4.学会在帮助他人、奉献社会中培养积极健康的情绪。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-8', 'politics-7b', 3, '情绪与情感', 8, '调节情绪的方法有哪些?', '1.注意转移法，如外出散步、听音乐;2.合理宣泄法，如大哭、找人倾诉、运动、唱歌等;3.认知调节法，如换个角度看问题、自我安慰、心理换位、情感升华等;4.放松训练法，如深呼吸放松法、肌肉放松法。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-9', 'politics-7b', 3, '情绪与情感', 9, '认识情感(情感与情绪有何联系?)', '1.情感是比情绪更为深刻、稳定的内心体验，是人基本的精神需求;2.当对某些人或者事物的情绪随着时间的推移形成比较稳定的倾向时，我们就会产生某种情感。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-10', 'politics-7b', 3, '情绪与情感', 10, '情感的类型有哪些?', '1.基本情感，如安全感、归属感;2.高层次情感，如道德感、荣誉感;3.积极情感:正义感、胜任感、美感;4.消极情感:挫折感、倦怠感、厌恶感;5.混合情感:敬畏感。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-11', 'politics-7b', 3, '情绪与情感', 11, '情感有哪些作用?', '1.情感影响我们对人对事的判断和选择，驱使我们做出行动;2.丰富的情感有助于我们更全面地观察事物，探索未知;3.情感的发展体现我们的生命成长，使我们的情怀更宽广、博大。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-12', 'politics-7b', 3, '情绪与情感', 12, '我们应怎样品味美好情感?', '1.有意识增加自己的积极情感体验;2.学会承受和转化消极情感;3.在实践中提升情感境界。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-13', 'politics-7b', 3, '情绪与情感', 13, '我们应怎样去获得积极情感体验?', '1.通过与人交往、参与有意义的社会活动等方式获得积极情感体验;2.用热情和行动来影响周围的环境，让世界因我们的积极情感多一份美好。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-3-14', 'politics-7b', 3, '情绪与情感', 14, '消极情感有什么作用?', '1.消极情感会给我们带来不舒服、不愉快的负面感受，甚至会影响我们的生活质量;2.接受挫折的考验，学会转化消极情感，可以让我们感受到生活的美好，不断成长。', '[]', 0);

-- ============================================
-- Lesson 4: 自尊 (6个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-4-1', 'politics-7b', 4, '自尊', 1, '自尊是一种良好的心理状态，是一个人德行的具体表现', '自尊是一种良好的心理状态，是一个人德行的具体表现。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-4-2', 'politics-7b', 4, '自尊', 2, '自尊的内涵是什么?', '自尊是对自我价值的肯定，包括自我尊重和赢得他人的尊重。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-4-3', 'politics-7b', 4, '自尊', 3, '自尊有哪些表现?', '1.自尊的人能认可自己;2.自尊的人知廉耻、明是非;3.自尊的人不爱慕虚荣。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-4-4', 'politics-7b', 4, '自尊', 4, '我们如何做到自尊?', '1.学会维护自己的人格尊严;2.学会不断提升自己;3.学会尊重他人。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-4-5', 'politics-7b', 4, '自尊', 5, '我们应怎样维护自己的人格尊严?', '1.面对他人的议论或批评，我们要有平和、豁达的心态(从传统道德角度);2.面对他人侮辱和诋毁，我们应当予以回击，必要时运用法律武器保护自己(从法律角度)。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-4-6', 'politics-7b', 4, '自尊', 6, '我们应如何尊重他人?', '1.要尊重他人的隐私和人格，不取笑、歧视他人，更不能侮辱他人;2.接纳他人不同的个性和处世风格，尊重他人不同的生活习惯，珍惜他人的劳动和付出。', '[]', 0);

-- ============================================
-- Lesson 5: 自信 (5个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-5-1', 'politics-7b', 5, '自信', 1, '自信的内涵是什么?', '自信就是相信自己，是一个人对自身能力的肯定，是一个人自身能力有彰显，是一个人精神风貌的体现。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-5-2', 'politics-7b', 5, '自信', 2, '自信有什么作用?', '1.自信让人乐观坚定;2.自信让人远离自负与自卑。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-5-3', 'politics-7b', 5, '自信', 3, '自信来源什么?', '1.自信源于自己的实力;2.自信源于他人的肯定;3.自信源于从社会稳定发展、国家繁荣富强中获得的安全感、成就感和自豪感。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-5-4', 'politics-7b', 5, '自信', 4, '获得自信的方法有哪些?', '1.找准定位，扬长避短;2.专注当下，积极行动;3.勇于探索，增强底气。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-5-5', 'politics-7b', 5, '自信', 5, '做自信的中国人', '我们要怀着对未来的憧憬，坚定民族自信心，在全面建设社会主义现代化国家的新征程上做自信的中国人。', '[]', 0);

-- ============================================
-- Lesson 6: 自强 (4个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-6-1', 'politics-7b', 6, '自强', 1, '自强的内涵是什么?', '1.自强是自我勉励、发愤图强;2.自强是一种奋发进取的精神状态;3.自强是一种不断完善自我、超越自我的人生追求。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-6-2', 'politics-7b', 6, '自强', 2, '自强有何重要性?', '1.自强使人自主自立;2.自强使人奋发向上;3.自强关系民族的命运和国家的未来。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-6-3', 'politics-7b', 6, '自强', 3, '自强不息是中华民族的优良传统', '自强不息是中华民族几千年来文化传承和社会实践沉淀出的优良传统，我们要做自强不息的中国人。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-6-4', 'politics-7b', 6, '自强', 4, '我们怎样做自强不息的中国人?', '1.树立远大理想;2.求得真学问，练就真本领;3.在苦干实干中磨砺成长，砥砺前行。', '[]', 0);

-- ============================================
-- Lesson 7: 中华优秀传统文化的特点与传承 (3个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-7-1', 'politics-7b', 7, '中华优秀传统文化的特点与传承', 1, '中华优秀传统文化有何重要性?', '1.中华优秀传统文化包含着中华民族最根本的精神基因;2.为中华民族生生不息、发展壮大提供了强大精神力量。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-7-2', 'politics-7b', 7, '中华优秀传统文化的特点与传承', 2, '中华优秀传统文化有何特点?', '源远流长、博大精深、历久弥新。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-7-3', 'politics-7b', 7, '中华优秀传统文化的特点与传承', 3, '我们应怎样传承发展中华优秀传统文化?', '1.我们传承发展中华优秀传统文化，要传承核心思想理念、弘扬中华人文精神、践行中华传统美德;2.要用它滋养我们的精神世界，坚定文化自信，实现精神上的独立自主，做堂堂正正的中国人。', '[]', 0);

-- ============================================
-- Lesson 8: 核心思想理念 (3个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-8-1', 'politics-7b', 8, '核心思想理念', 1, '中华优秀传统文化思想理念的地位(作用)是什么?', '1.中华优秀传统文化的思想理念深邃博大，是解读中华民族历史发展的重要密码;2.潜移默化地影响着中国人的思维方式和行为方式，至今仍然散发着历久弥新的魅力。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-8-2', 'politics-7b', 8, '核心思想理念', 2, '中华优秀传统文化思想理念包括哪些具体内容?', '1.道法自然、天人合一。(主张尊重、顺应大自然的规律，与天地万物和谐共生。)2.脚踏实地，实事求是的思想。(要在实践中探求真知，按照事物的实际情况正确对待和处理事情。)3.革故鼎新、与时俱进。(要顺应时代发展潮流，不断创造与创新。)4.惠民利民，安民富民。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-8-3', 'politics-7b', 8, '核心思想理念', 3, '我们应如何传承中华核心思想理念?', '1.讲仁爱(要求爱自己的亲人，爱全社会的人，爱天地万物);2.重民本(要求我们爱民保民利民，站稳人民立场，不断增强为人民服务的本领);3.守诚信(要求我们做到真实无欺、言行一致，树立诚信意识，做诚实守信的人);4.崇正义(要求我们坚持做正确的事，符合道义的事);5.尚和合(要求我们追求和谐，强调多样性统一，正确看待差异与矛盾，坚持多样统一，构建和谐的人与人、人与自然的关系);6.求大同(要求我们胸怀天下，追求和谐美好的理想社会，热爱祖国和人民，积极为人类的发展和进步作贡献)。', '[]', 0);

-- ============================================
-- Lesson 9: 中华人文精神 (4个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-9-1', 'politics-7b', 9, '中华人文精神', 1, '中华人文精神彰显了中华民族对现实生活意义的探索和道德情操的涵养', '中华人文精神彰显了中华民族对现实生活意义的探索和道德情操的涵养。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-9-2', 'politics-7b', 9, '中华人文精神', 2, '中华人文精神包括哪些内容?有何意义?', '1.求同存异、和而不同的处世方法。(意义:有助于解决人际关系，为化解当代社会冲突提供重要启示)2.文以载道、以文化人的教化思想。(意义:对于丰富人的精神生活，提升精神境界具有重要意义)3.形神兼备、情景交融的美学追求。(意义:塑造了中华民族独特的审美气质)4.俭约自守、中和泰和的生活理念。(意义:有助于人们坚守做人的品格，克服拜金主义、消费主义、享乐主义，有利于真正实现人的价值)', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-9-3', 'politics-7b', 9, '中华人文精神', 3, '中华人文精神有何作用?', '历史上的中华人文精神，渗透在诗书礼乐等精神文明的创造中，发挥了强大的熏陶教化、凝聚示范作用。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-9-4', 'politics-7b', 9, '中华人文精神', 4, '我们怎样弘扬中华人文精神?', '1.弘扬促进社会和谐的思想文化(我们应当正确运用求同存异、和而不同的方法，为促进社会和谐贡献力量);2.弘扬向上向善的思想文化(我们要积极进取，向着更高更远的目标努力奋进，爱人利人，择善而行，追求至善的人生境界)。', '[]', 0);

-- ============================================
-- Lesson 10: 中华传统美德 (4个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-10-1', 'politics-7b', 10, '中华传统美德', 1, '中华传统美德有何重要意义?', '中华传统美德是中华优秀传统文化的精髓，是世代相传的民族智慧，是中华民族走向未来的宝贵精神财富。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-10-2', 'politics-7b', 10, '中华传统美德', 2, '中华传统美德有哪些?', '1.孝悌忠信、礼义廉耻的荣辱观念;2.崇德向善、见贤思齐的社会风尚;3.精忠报国、振兴中华的爱国情怀;4.天下兴亡、匹夫有责的担当。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-10-3', 'politics-7b', 10, '中华传统美德', 3, '我们应该如何传承和践行中华传统美德?', '我们要大力弘扬和践行自强不息、敬业乐群、扶危济困、见义勇为、孝老爱亲等中华传统美德。', '[]', 0);
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('politics-7b-10-4', 'politics-7b', 10, '中华传统美德', 4, '传承中华传统美德，关键在于践行', '传承中华传统美德，关键在于践行。', '[]', 0);
