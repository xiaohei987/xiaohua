-- 知识点复习资料数据
USE xiaohua_class;

INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, source_pdf, total_points) VALUES ('history-7b', 'history', '7', '下册', '历史七年级下册知识提纲', '历史七年级下册知识提纲.pdf', 57) ON DUPLICATE KEY UPDATE title='历史七年级下册知识提纲', source_pdf='历史七年级下册知识提纲.pdf', total_points=57;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-1', 'history-7b', 1, '隋朝统一与灭亡', 1, '建立:  581年;', '杨坚夺取北周政权。建立隋朝。仍以长安为都。两年后迁大兴城;是为京师。
杨坚就是隋文帝。', '["杨坚", "大兴城", "隋文帝", "隋朝", "北周", "夺取", "京师", "长安", "政权", "581年"]', 10) ON DUPLICATE KEY UPDATE title='建立:  581年;', content='杨坚夺取北周政权。建立隋朝。仍以长安为都。两年后迁大兴城;是为京师。
杨坚就是隋文帝。', keywords='["杨坚", "大兴城", "隋文帝", "隋朝", "北周", "夺取", "京师", "长安", "政权", "581年"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-3', 'history-7b', 1, '隋朝统一与灭亡', 3, '意义:  隋的统一;', '结束了长期分裂局面; 顺应了民族交融的大趋势;进一步促进了南北方经
济。文化的交流和发展。
二
巩固统治', '["南北方", "交融", "顺应", "分裂", "交流", "巩固", "统治", "民族", "文化"]', 9) ON DUPLICATE KEY UPDATE title='意义:  隋的统一;', content='结束了长期分裂局面; 顺应了民族交融的大趋势;进一步促进了南北方经
济。文化的交流和发展。
二
巩固统治', keywords='["南北方", "交融", "顺应", "分裂", "交流", "巩固", "统治", "民族", "文化"]', keyword_count=9;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-4', 'history-7b', 1, '隋朝统一与灭亡', 4, '措施:  发展经济,', '编订户籍;
核实户口;
减轻百姓赋役负担,
统一币制和度量衡;  加强中央
集权,
修订和减省刑律;简化行政机构;
提高效率。', '["减省", "刑律", "编订", "提高效率", "集权", "度量衡", "币制", "赋役", "核实", "户口"]', 10) ON DUPLICATE KEY UPDATE title='措施:  发展经济,', content='编订户籍;
核实户口;
减轻百姓赋役负担,
统一币制和度量衡;  加强中央
集权,
修订和减省刑律;简化行政机构;
提高效率。', keywords='["减省", "刑律", "编订", "提高效率", "集权", "度量衡", "币制", "赋役", "核实", "户口"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-5', 'history-7b', 1, '隋朝统一与灭亡', 5, '结果:  隋朝经济迅速恢复和发展,', '人口数量和垦田面积大幅度增长;
成为国力强盛的壬朝。
三
开通大运河', '["垦田", "隋朝经济", "人口数量", "大运河", "国力", "开通", "面积", "王朝"]', 8) ON DUPLICATE KEY UPDATE title='结果:  隋朝经济迅速恢复和发展,', content='人口数量和垦田面积大幅度增长;
成为国力强盛的壬朝。
三
开通大运河', keywords='["垦田", "隋朝经济", "人口数量", "大运河", "国力", "开通", "面积", "王朝"]', keyword_count=8;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-12', 'history-7b', 1, '隋朝统一与灭亡', 12, '意义:  大运河的开凿和贯通,', '带动了沿河城市的繁荣与发展。加强了南北地区政治
经济和
文化上的交流;
有利于国家统一和民族交融。
凹  开创科举取士制度', '["政治", "取士", "交融", "科举", "沿河城市", "开创", "交流", "南北", "大运河", "南北交流"]', 10) ON DUPLICATE KEY UPDATE title='意义:  大运河的开凿和贯通,', content='带动了沿河城市的繁荣与发展。加强了南北地区政治
经济和
文化上的交流;
有利于国家统一和民族交融。
凹  开创科举取士制度', keywords='["政治", "取士", "交融", "科举", "沿河城市", "开创", "交流", "南北", "大运河", "南北交流"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-14', 'history-7b', 1, '隋朝统一与灭亡', 14, '意义:  科举制度是我国古代选官制度的重大变革。它的延续和完善;', '加强了朝廷在选官上的
权力,使通过考试选拔官员的用人制度逐渐确立。它不仅扩大了统治基础;对社会阶层流动
笫一单元隋唐时期:  繁荣与开放的时代
也起到积极作用,还显著提高了整个官僚队伍的文化素养。此后,科举制成为历朝选拔官员
的主要制度,
直延续了约1300年。
五。隋朝的灭亡', '["选拔", "选官", "官员", "制度", "科举制", "社会阶层", "历朝", "素养", "隋朝", "用人"]', 10) ON DUPLICATE KEY UPDATE title='意义:  科举制度是我国古代选官制度的重大变革。它的延续和完善;', content='加强了朝廷在选官上的
权力,使通过考试选拔官员的用人制度逐渐确立。它不仅扩大了统治基础;对社会阶层流动
笫一单元隋唐时期:  繁荣与开放的时代
也起到积极作用,还显著提高了整个官僚队伍的文化素养。此后,科举制成为历朝选拔官员
的主要制度,
直延续了约1300年。
五。隋朝的灭亡', keywords='["选拔", "选官", "官员", "制度", "科举制", "社会阶层", "历朝", "素养", "隋朝", "用人"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-15', 'history-7b', 1, '隋朝统一与灭亡', 15, '原因:  隋炀帝统治残暴 (根本原因)', '急功近利,不恤民力,又纵情享乐;
奢侈无度; 导致社
会矛盾激化;最终爆发大规模农民起义。', '["恤民", "急功近利", "纵情", "矛盾激化", "享乐", "农民起义", "爆发"]', 7) ON DUPLICATE KEY UPDATE title='原因:  隋炀帝统治残暴 (根本原因)', content='急功近利,不恤民力,又纵情享乐;
奢侈无度; 导致社
会矛盾激化;最终爆发大规模农民起义。', keywords='["恤民", "急功近利", "纵情", "矛盾激化", "享乐", "农民起义", "爆发"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-1-18', 'history-7b', 1, '隋朝统一与灭亡', 18, '如何评价隋炀帝:', '功:  隋炀帝时开通了大运河,
加强了南北地区政治
经济和文化上的交流;  设置进士
科;
标志着科举制的正式创立。科举制度是中国古代选官制度的重大变革。
过:  好大喜功,
不恤民力;又纵情享乐;
奢侈无度。他在位期间,
营建了一系列重大工
程;
屡次发动战争,
致使民不聊生。社会矛盾激化;
最终导致隋朝灭亡。
相同点: ].重视人才;''', '["恤民", "政治", "选官", "相同点", "好大喜功", "科举制", "纵情", "科举制度", "发动战争", "民不聊生"]', 10) ON DUPLICATE KEY UPDATE title='如何评价隋炀帝:', content='功:  隋炀帝时开通了大运河,
加强了南北地区政治
经济和文化上的交流;  设置进士
科;
标志着科举制的正式创立。科举制度是中国古代选官制度的重大变革。
过:  好大喜功,
不恤民力;又纵情享乐;
奢侈无度。他在位期间,
营建了一系列重大工
程;
屡次发动战争,
致使民不聊生。社会矛盾激化;
最终导致隋朝灭亡。
相同点: ].重视人才;''', keywords='["恤民", "政治", "选官", "相同点", "好大喜功", "科举制", "纵情", "科举制度", "发动战争", "民不聊生"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-2-2', 'history-7b', 2, '唐朝建立与"贞观之治"', 2, '原因:  唐太宗吸取隋朝速亡的历史教训,', '励精图治;勤于政事。澄清吏治。虚心纳谏。从善
如流;戒奢从简,施行与民休息的政策。', '["从善", "戒奢", "从简", "纳谏", "励精图治", "勤于", "虚心", "吏治", "政事", "澄清"]', 10) ON DUPLICATE KEY UPDATE title='原因:  唐太宗吸取隋朝速亡的历史教训,', content='励精图治;勤于政事。澄清吏治。虚心纳谏。从善
如流;戒奢从简,施行与民休息的政策。', keywords='["从善", "戒奢", "从简", "纳谏", "励精图治", "勤于", "虚心", "吏治", "政事", "澄清"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-2-3', 'history-7b', 2, '唐朝建立与"贞观之治"', 3, '具体措施:', '用人上:  广纳贤才;知人善任 (魏征敢于直言;  房玄龄善于谋略。杜如晦敢于决断)
政治上:  进一步完善三省六部制;  制定法律。减省刑罚;  增加科举考试科目。鼓励士人
报考;进士科逐渐成为最重要的科目;  严格考察各级官吏的政绩
尤为重视对地方官的
考核。
经济上:  关注民间疾苦;减轻百姓的田租和劳役负担,
鼓励发展农业生产。
笫一单元隋唐时期:  繁荣与开放的时代', '["科目", "敢于", "鼓励", "杜奶", "三省", "广纳", "知人善任", "贤才", "魏征", "房玄龄"]', 10) ON DUPLICATE KEY UPDATE title='具体措施:', content='用人上:  广纳贤才;知人善任 (魏征敢于直言;  房玄龄善于谋略。杜如晦敢于决断)
政治上:  进一步完善三省六部制;  制定法律。减省刑罚;  增加科举考试科目。鼓励士人
报考;进士科逐渐成为最重要的科目;  严格考察各级官吏的政绩
尤为重视对地方官的
考核。
经济上:  关注民间疾苦;减轻百姓的田租和劳役负担,
鼓励发展农业生产。
笫一单元隋唐时期:  繁荣与开放的时代', keywords='["科目", "敢于", "鼓励", "杜奶", "三省", "广纳", "知人善任", "贤才", "魏征", "房玄龄"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-2-4', 'history-7b', 2, '唐朝建立与"贞观之治"', 4, '表现:  唐太宗统治期间,政治比较清明,', '经济得到恢复和发展;国力增强;文教昌盛;各族
友好关系进一步发展;历史上称为"贞观之治''
三;武则天的统治', '["贞观之治", "昌盛", "友好关系", "文教", "武则天", "国力", "统治", "恢复", "称为", "得到"]', 10) ON DUPLICATE KEY UPDATE title='表现:  唐太宗统治期间,政治比较清明,', content='经济得到恢复和发展;国力增强;文教昌盛;各族
友好关系进一步发展;历史上称为"贞观之治''
三;武则天的统治', keywords='["贞观之治", "昌盛", "友好关系", "文教", "武则天", "国力", "统治", "恢复", "称为", "得到"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-2-6', 'history-7b', 2, '唐朝建立与"贞观之治"', 6, '统治措施:  大力发展科举制,创立殿试;  不拘一格选拔人才,', '不仅扩大了统治基础,
也使贤
能之士脱颖而出;  继续推行减轻百姓负担的政策和措施
重视发展生产', '["能之士", "脱颖而出", "负担", "减轻", "推行", "百姓", "重视", "统治", "扩大", "基础"]', 10) ON DUPLICATE KEY UPDATE title='统治措施:  大力发展科举制,创立殿试;  不拘一格选拔人才,', content='不仅扩大了统治基础,
也使贤
能之士脱颖而出;  继续推行减轻百姓负担的政策和措施
重视发展生产', keywords='["能之士", "脱颖而出", "负担", "减轻", "推行", "百姓", "重视", "统治", "扩大", "基础"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-2-7', 'history-7b', 2, '唐朝建立与"贞观之治"', 7, '影响:  这期间,经济得以持续发展,', '社会相对安宁,
人口不断增长;
为后来开元盛世局面的
出现奠定了基础。
唐朝的清明治世对后世统治者有何启示?
(1)  必须正确认识人民力量的伟大;
使之有效地为社会发展作出贡献。
(2)清明的政治 安定的社会环境是社会经济发展
盛世局面出现的重要保证和必要前提。
(3)  统治者的个人作为至关重要。统治者要励精图治。勤于政事。关注民生。重视科技发展
和人才的培养等。', '["统治者", "社会", "盛世", "政治", "治世", "励精图治", "勤于", "正确认识", "作出贡献", "启示"]', 10) ON DUPLICATE KEY UPDATE title='影响:  这期间,经济得以持续发展,', content='社会相对安宁,
人口不断增长;
为后来开元盛世局面的
出现奠定了基础。
唐朝的清明治世对后世统治者有何启示?
(1)  必须正确认识人民力量的伟大;
使之有效地为社会发展作出贡献。
(2)清明的政治 安定的社会环境是社会经济发展
盛世局面出现的重要保证和必要前提。
(3)  统治者的个人作为至关重要。统治者要励精图治。勤于政事。关注民生。重视科技发展
和人才的培养等。', keywords='["统治者", "社会", "盛世", "政治", "治世", "励精图治", "勤于", "正确认识", "作出贡献", "启示"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-3-2', 'history-7b', 3, '"开元盛世"与唐朝经济的繁荣', 2, '措施:  稳定政局,励精图治;重用贤能。在贤相姚崇和宋琛的辅佐下;', '实行了一系列改革:
@政治上;抑制权贵;
整顿吏治;
裁减冗员;
()经济上;
大力发展农业生产;
注重兴修水利,
整顿漕运;
改革税制;
@文化上;注重文教。编修图籍。', '["整顿", "注重", "改革", "图籍", "冗员", "税制", "兴修水利", "裁减", "编修", "文教"]', 10) ON DUPLICATE KEY UPDATE title='措施:  稳定政局,励精图治;重用贤能。在贤相姚崇和宋琛的辅佐下;', content='实行了一系列改革:
@政治上;抑制权贵;
整顿吏治;
裁减冗员;
()经济上;
大力发展农业生产;
注重兴修水利,
整顿漕运;
改革税制;
@文化上;注重文教。编修图籍。', keywords='["整顿", "注重", "改革", "图籍", "冗员", "税制", "兴修水利", "裁减", "编修", "文教"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-3-3', 'history-7b', 3, '"开元盛世"与唐朝经济的繁荣', 3, '表现:  当时政治稳定,', '经济繁荣;
文化发达,
国库充盈;
人口数量增长明显;
民众生活安
定。唐朝的国力达到前所未有的强大;
出现了盛世局面;历史上称为"开元盛世''
经济的繁荣
1。农业
(1)  垦田面积逐渐扩大;
农业生产技术不断改进。曲辕犁
筒车等重要的生产工具得以发明
和推广;
有效提高了粮食亩产量;
(2)经济作物尤其是茶叶种植有长足的发展;
饮茶之风盛行。
笫一单元隋唐时期:  繁荣与开放的时代', '["盛世", "筒车", "亩产量", "垦田", "曲辕犁", "农业", "人口数量", "不断改进", "饮茶", "经济繁荣"]', 10) ON DUPLICATE KEY UPDATE title='表现:  当时政治稳定,', content='经济繁荣;
文化发达,
国库充盈;
人口数量增长明显;
民众生活安
定。唐朝的国力达到前所未有的强大;
出现了盛世局面;历史上称为"开元盛世''
经济的繁荣
1。农业
(1)  垦田面积逐渐扩大;
农业生产技术不断改进。曲辕犁
筒车等重要的生产工具得以发明
和推广;
有效提高了粮食亩产量;
(2)经济作物尤其是茶叶种植有长足的发展;
饮茶之风盛行。
笫一单元隋唐时期:  繁荣与开放的时代', keywords='["盛世", "筒车", "亩产量", "垦田", "曲辕犁", "农业", "人口数量", "不断改进", "饮茶", "经济繁荣"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-3-4', 'history-7b', 3, '"开元盛世"与唐朝经济的繁荣', 4, '手工业', '(1)  纺织业:  纺织品种类繁多,
其中蜀锦以色彩艳丽。纹饰精妙冠绝全国;
(2)陶瓷业:  越窑的青瓷。邢窑的白瓷唐三彩;
(3)造船业。矿冶业造纸业等颇具规模。
3。商业
(1)  唐朝商业十分繁荣;
水陆交通发达;
国内贸易兴盛;
出现了长安
洛阳。扬州广州
益州等大都市;  草市逐渐兴起;  商品种类日益丰富;
(2)陆上丝绸之路畅通;
东南沿海的海上丝绸之路发挥着越来越重要的作用;唐朝与周边各
族及国外的贸易往来都非常频繁。
三
国际大都市长安', '["大都市", "丝绸之路", "唐朝", "长安", "邢窑", "白瓷", "繁荣", "草市", "冠绝", "商业"]', 10) ON DUPLICATE KEY UPDATE title='手工业', content='(1)  纺织业:  纺织品种类繁多,
其中蜀锦以色彩艳丽。纹饰精妙冠绝全国;
(2)陶瓷业:  越窑的青瓷。邢窑的白瓷唐三彩;
(3)造船业。矿冶业造纸业等颇具规模。
3。商业
(1)  唐朝商业十分繁荣;
水陆交通发达;
国内贸易兴盛;
出现了长安
洛阳。扬州广州
益州等大都市;  草市逐渐兴起;  商品种类日益丰富;
(2)陆上丝绸之路畅通;
东南沿海的海上丝绸之路发挥着越来越重要的作用;唐朝与周边各
族及国外的贸易往来都非常频繁。
三
国际大都市长安', keywords='["大都市", "丝绸之路", "唐朝", "长安", "邢窑", "白瓷", "繁荣", "草市", "冠绝", "商业"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-3-6', 'history-7b', 3, '"开元盛世"与唐朝经济的繁荣', 6, '布局:  长安城分为宫城', '皇城和外郭城。宫城是皇帝起居和办公的地方,
皇城是中央官署所
在地
外郭城实行坊市制度。坊为居民居住区,
市为商品交易区。两者有严格的区分。后
来;
随着城市和商品经济的发展,
坊市制度逐渐松弛。', '["坊市", "郭城", "皇城", "市为", "制度", "商品交易", "官署", "宫城", "起居", "居住区"]', 10) ON DUPLICATE KEY UPDATE title='布局:  长安城分为宫城', content='皇城和外郭城。宫城是皇帝起居和办公的地方,
皇城是中央官署所
在地
外郭城实行坊市制度。坊为居民居住区,
市为商品交易区。两者有严格的区分。后
来;
随着城市和商品经济的发展,
坊市制度逐渐松弛。', keywords='["坊市", "郭城", "皇城", "市为", "制度", "商品交易", "官署", "宫城", "起居", "居住区"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-4-1', 'history-7b', 4, '安史之乱与唐朝衰亡', 1, '原因:  唐玄宗在位后期;', '朝政腐败;
奢侈之风日盛;
连年的战争使民众不堪重负;社会矛盾
日趋尖锐。边疆形势愈为紧张;  节度使势力逐渐膨胀。中央与地方的力量对比失衡。形成外
重内轻的局面。', '["不堪重负", "日盛", "力量对比", "边疆", "节度使", "朝政", "膨胀", "民众", "势力", "战争"]', 10) ON DUPLICATE KEY UPDATE title='原因:  唐玄宗在位后期;', content='朝政腐败;
奢侈之风日盛;
连年的战争使民众不堪重负;社会矛盾
日趋尖锐。边疆形势愈为紧张;  节度使势力逐渐膨胀。中央与地方的力量对比失衡。形成外
重内轻的局面。', keywords='["不堪重负", "日盛", "力量对比", "边疆", "节度使", "朝政", "膨胀", "民众", "势力", "战争"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-4-3', 'history-7b', 4, '安史之乱与唐朝衰亡', 3, '影响:  使唐朝的国势由盛转衰;  对社会经济造成极大的破坏;尤其是北方地区损失严重; 中', '央权力衰微,安史旧将和内地节度使拥兵自重;逐渐形成藩镇割据的局面。
黄巢起义', '["旧将", "拥兵自重", "安史", "藩镇割据", "黄巢起义", "节度使", "内地", "权力"]', 8) ON DUPLICATE KEY UPDATE title='影响:  使唐朝的国势由盛转衰;  对社会经济造成极大的破坏;尤其是北方地区损失严重; 中', content='央权力衰微,安史旧将和内地节度使拥兵自重;逐渐形成藩镇割据的局面。
黄巢起义', keywords='["旧将", "拥兵自重", "安史", "藩镇割据", "黄巢起义", "节度使", "内地", "权力"]', keyword_count=8;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-4-10', 'history-7b', 4, '安史之乱与唐朝衰亡', 10, '十国:  南方地区出现的吴', '南唐。吴越。前蜀。后蜀。楚
闽。南汉。南平九个政权;
再加
上北方割据太原的北汉。', '["南汉", "北汉", "南平", "南唐", "九个", "割据", "太原", "政权", "北方"]', 9) ON DUPLICATE KEY UPDATE title='十国:  南方地区出现的吴', content='南唐。吴越。前蜀。后蜀。楚
闽。南汉。南平九个政权;
再加
上北方割据太原的北汉。', keywords='["南汉", "北汉", "南平", "南唐", "九个", "割据", "太原", "政权", "北方"]', keyword_count=9;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-4-11', 'history-7b', 4, '安史之乱与唐朝衰亡', 11, '评价:  五代十国是唐末以来藩镇割据局面的延续;', '开国君主都是掌握兵权的武将。北方政权
更迭,
战事不断,政局动荡不安。南方地区由于受战乱影响较小;
政局相对稳定;
北方人口
大量迂入,经济有一定的发展。各地经济。文化发展联系日益密切,各族交往进一步加强;
统一因素不断增长。', '["政局", "北方", "迂入", "动荡不安", "兵权", "武将", "开国", "战事", "战乱", "君主"]', 10) ON DUPLICATE KEY UPDATE title='评价:  五代十国是唐末以来藩镇割据局面的延续;', content='开国君主都是掌握兵权的武将。北方政权
更迭,
战事不断,政局动荡不安。南方地区由于受战乱影响较小;
政局相对稳定;
北方人口
大量迂入,经济有一定的发展。各地经济。文化发展联系日益密切,各族交往进一步加强;
统一因素不断增长。', keywords='["政局", "北方", "迂入", "动荡不安", "兵权", "武将", "开国", "战事", "战乱", "君主"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-5-2', 'history-7b', 5, '隋唐时期的民族交往与交融', 2, '战争:  630年;', '唐太宗击败东突厥,
各首领及继位者接受唐廷的册封;  唐高宗时,唐朝灭西突
厥;
中央政权完全统一西域。', '["灭西", "唐廷", "东突厥", "唐高宗", "册封", "唐太宗", "继位", "唐朝", "西域", "击败"]', 10) ON DUPLICATE KEY UPDATE title='战争:  630年;', content='唐太宗击败东突厥,
各首领及继位者接受唐廷的册封;  唐高宗时,唐朝灭西突
厥;
中央政权完全统一西域。', keywords='["灭西", "唐廷", "东突厥", "唐高宗", "册封", "唐太宗", "继位", "唐朝", "西域", "击败"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-5-5', 'history-7b', 5, '隋唐时期的民族交往与交融', 5, '平定叛乱:  744年。唐朝联合漠北回纥等出兵平定了后突厥汗国,突厥于8世纪中后期解体。', '突厥在我国北方退出历史舞台。
三
回纥。渤海。南诏', '["回纥", "历史舞台", "南诏", "突厥", "渤海", "北方", "退出"]', 7) ON DUPLICATE KEY UPDATE title='平定叛乱:  744年。唐朝联合漠北回纥等出兵平定了后突厥汗国,突厥于8世纪中后期解体。', content='突厥在我国北方退出历史舞台。
三
回纥。渤海。南诏', keywords='["回纥", "历史舞台", "南诏", "突厥", "渤海", "北方", "退出"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-5-7', 'history-7b', 5, '隋唐时期的民族交往与交融', 7, '唐玄宗册封渤海国首领大祚荣为渤海郡王,', '以渤海为号。
笫一单元隋唐时期:  繁荣与开放的时代', '["隋唐", "单元", "渤海", "开放"]', 4) ON DUPLICATE KEY UPDATE title='唐玄宗册封渤海国首领大祚荣为渤海郡王,', content='以渤海为号。
笫一单元隋唐时期:  繁荣与开放的时代', keywords='["隋唐", "单元", "渤海", "开放"]', keyword_count=4;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-5-9', 'history-7b', 5, '隋唐时期的民族交往与交融', 9, '意义:  隋唐时期。边疆地区得到开发。中央王朝加强了对各族地区的统辖。统一多民族国家', '得到进一步发展和巩固。
凹  唐朝疆域
唐朝疆域:  盛唐时的疆域。东到大海;酉到咸海;酉北到巴尔喀什湖以东
以南地区,
北达贝加
尔湖,东北至黑龙江以北。外兴安岭一带。南及南海。超过了西汉鼎盛时期。唐朝成为当时世界
上版图最大  势力最强的国家。', '["疆域", "唐朝", "酉北", "北达贝加", "尔湖", "南及", "盛唐时", "外兴安岭", "咸海", "巴尔喀什湖"]', 10) ON DUPLICATE KEY UPDATE title='意义:  隋唐时期。边疆地区得到开发。中央王朝加强了对各族地区的统辖。统一多民族国家', content='得到进一步发展和巩固。
凹  唐朝疆域
唐朝疆域:  盛唐时的疆域。东到大海;酉到咸海;酉北到巴尔喀什湖以东
以南地区,
北达贝加
尔湖,东北至黑龙江以北。外兴安岭一带。南及南海。超过了西汉鼎盛时期。唐朝成为当时世界
上版图最大  势力最强的国家。', keywords='["疆域", "唐朝", "酉北", "北达贝加", "尔湖", "南及", "盛唐时", "外兴安岭", "咸海", "巴尔喀什湖"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-6-3', 'history-7b', 6, '隋唐时期的中外文化交流', 3, '影响:', '日本仿照唐朝的先进制度进行了一系列改革; 都城平城京的建造仿照长安城;  唐朝的
天文历法。文字。典籍等传到日本。对日本社会的发展产生深远的影响。
鉴萁东渡', '["仿照", "唐朝", "日本", "平城", "东渡", "长安城", "历法", "典籍", "传到", "都城"]', 10) ON DUPLICATE KEY UPDATE title='影响:', content='日本仿照唐朝的先进制度进行了一系列改革; 都城平城京的建造仿照长安城;  唐朝的
天文历法。文字。典籍等传到日本。对日本社会的发展产生深远的影响。
鉴萁东渡', keywords='["仿照", "唐朝", "日本", "平城", "东渡", "长安城", "历法", "典籍", "传到", "都城"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-6-5', 'history-7b', 6, '隋唐时期的中外文化交流', 5, '贡献:  在日本传授佛经;', '还传播中国的医药。文学
书法。建筑。绘画等
对中日文化交流
作出了卓越贡献。
与新罗的交往', '["新罗", "卓越贡献", "文化交流", "中日", "书法", "交往", "绘画", "传播", "文学", "医药"]', 10) ON DUPLICATE KEY UPDATE title='贡献:  在日本传授佛经;', content='还传播中国的医药。文学
书法。建筑。绘画等
对中日文化交流
作出了卓越贡献。
与新罗的交往', keywords='["新罗", "卓越贡献", "文化交流", "中日", "书法", "交往", "绘画", "传播", "文学", "医药"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-6-7', 'history-7b', 6, '隋唐时期的中外文化交流', 7, '影响:  新罗仿唐制建立了政治制度,采用科举制选拔官员。还引入了中国的医学', '天文历算
等科学技术,
建筑。艺术。服饰多受唐朝的影响。朝鲜半岛的音乐也传入中国。
凹  玄奘西行
概况:  贞观初年;玄奘酉行前往天竺取经。他遍访天竺名寺;
曾在当时被认为是佛学最高学
府的那烂陀寺游学;并在多地讲学。成为远近闻名的佛学大师。', '["佛学", "天竺", "玄奘西", "酉行", "陀寺", "天文历算", "名寺", "遍访", "远近闻名", "游学"]', 10) ON DUPLICATE KEY UPDATE title='影响:  新罗仿唐制建立了政治制度,采用科举制选拔官员。还引入了中国的医学', content='天文历算
等科学技术,
建筑。艺术。服饰多受唐朝的影响。朝鲜半岛的音乐也传入中国。
凹  玄奘西行
概况:  贞观初年;玄奘酉行前往天竺取经。他遍访天竺名寺;
曾在当时被认为是佛学最高学
府的那烂陀寺游学;并在多地讲学。成为远近闻名的佛学大师。', keywords='["佛学", "天竺", "玄奘西", "酉行", "陀寺", "天文历算", "名寺", "遍访", "远近闻名", "游学"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-6-9', 'history-7b', 6, '隋唐时期的中外文化交流', 9, '相关著作:  根据他的口述,', '由弟子记录成书的《大唐西域记》是研究中外交流史的珍贵文
献。
五
与东罗马帝国。大食的交往', '["交流史", "大食", "大唐", "成书", "罗马帝国", "中外", "弟子", "西域", "交往", "记录"]', 10) ON DUPLICATE KEY UPDATE title='相关著作:  根据他的日述,', content='由弟子记录成书的《大唐西域记》是研究中外交流史的珍贵文
献。
五
与东罗马帝国。大食的交往', keywords='["交流史", "大食", "大唐", "成书", "罗马帝国", "中外", "弟子", "西域", "交往", "记录"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-6-11', 'history-7b', 6, '隋唐时期的中外文化交流', 11, '犬食 (唐朝称古代阿拉伯人建立的帝国):  多次派遣使臣与唐朝通好;  中国的造纸术还通过大', '食传播到西方,促进了世界文化的发展。
对外交流的特点:  对外开放。双向交流;兼收并蓄。
唐朝对外交往活跃的原因:
@唐朝高度发达的经济文化对各国具有吸引力。
()唐朝实行开放的对外政策。
@周边国家重视与唐朝的交往。
@对外交通发达。
笫一单元隋唐时期:  繁荣与开放的时代', '["唐朝", "对外", "交往", "开放", "双向交流", "兼收并蓄", "文化", "高度发达", "周边国家", "对外开放"]', 10) ON DUPLICATE KEY UPDATE title='犬食 (唐朝称古代阿拉伯人建立的帝国):  多次派遣使臣与唐朝通好;  中国的造纸术还通过大', content='食传播到西方,促进了世界文化的发展。
对外交流的特点:  对外开放。双向交流;兼收并蓄。
唐朝对外交往活跃的原因:
@唐朝高度发达的经济文化对各国具有吸引力。
()唐朝实行开放的对外政策。
@周边国家重视与唐朝的交往。
@对外交通发达。
笫一单元隋唐时期:  繁荣与开放的时代', keywords='["唐朝", "对外", "交往", "开放", "双向交流", "兼收并蓄", "文化", "高度发达", "周边国家", "对外开放"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-4', 'history-7b', 8, '北宋的政治', 4, '继承传统文化。秦汉以来我国许多领域都处于世界领先地位;  魏晋南北朝时,我国北方民', '族的融合和江南地区经济的发展;为科学技术及文学艺术的进一步发展奠定了基础。
12
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
第二单元辽宋夏金元肘期:  民族关系发展和社会变化
笫8课北宋的政治
陈桥兵变和北宋的建立', '["辽宋", "金元", "单元", "北宋", "娈化", "肘期", "民族", "陈桥", "江南地区", "文学艺术"]', 10) ON DUPLICATE KEY UPDATE title='继承传统文化。秦汉以来我国许多领域都处于世界领先地位;  魏晋南北朝时,我国北方民', content='族的融合和江南地区经济的发展;为科学技术及文学艺术的进一步发展奠定了基础。
12
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
第二单元辽宋夏金元肘期:  民族关系发展和社会变化
笫8课北宋的政治
陈桥兵变和北宋的建立', keywords='["辽宋", "金元", "单元", "北宋", "娈化", "肘期", "民族", "陈桥", "江南地区", "文学艺术"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-5', 'history-7b', 8, '北宋的政治', 5, '960年;', '后周禁军的统帅赵匡胤在陈桥兵变后;
夺取后周政权。改国号为宋;
以开封为东京;
作为都城;
史称北宋。赵匡胤就是宋太祖。', '["赵匡胤", "后周", "陈桥", "宋太祖", "兵变", "禁军", "国号", "统帅", "都城", "夺取"]', 10) ON DUPLICATE KEY UPDATE title='960年;', content='后周禁军的统帅赵匡胤在陈桥兵变后;
夺取后周政权。改国号为宋;
以开封为东京;
作为都城;
史称北宋。赵匡胤就是宋太祖。', keywords='["赵匡胤", "后周", "陈桥", "宋太祖", "兵变", "禁军", "国号", "统帅", "都城", "夺取"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-8', 'history-7b', 8, '北宋的政治', 8, '具体措施:', '军事上:  采取杯酒释兵权的方法。解除禁军高级将领的兵权;  任用文臣管理军务; 经常
调换军队将领;
定期换防,切断将领与士兵同地方的联系;
使兵不识将;将不专兵。
政治上: @在中央;
加强君权;
采取分化事权的办法;分割宰相的权力;@在地方;派
文臣担任各地州县的长官;并实施三年任期制;@设置通判,
以分知州的权力; (加强
对地方税收的控制取消节度使收税的权力。
文化上:  注重发展文教事业;
改革和发展科举制。(意义:  科举制度的发展;
为读书人进
入仕途开辟了道路;使北宋政权基础进一步扩大。同时,
政府在全国范围内营造了浓厚
的读书风气,
促进了整个社会文化素养的提高;造就了宋朝科技发达。文化昌盛。人才
辈出的文治局面)', '["权力", "文臣", "文化", "将领", "杯酒释兵权", "使兵", "专兵", "分知", "任期制", "换防"]', 10) ON DUPLICATE KEY UPDATE title='具体措施:', content='军事上:  采取杯酒释兵权的方法。解除禁军高级将领的兵权;  任用文臣管理军务; 经常
调换军队将领;
定期换防,切断将领与士兵同地方的联系;
使兵不识将;将不专兵。
政治上: @在中央;
加强君权;
采取分化事权的办法;分割宰相的权力;@在地方;派
文臣担任各地州县的长官;并实施三年任期制;@设置通判,
以分知州的权力; (加强
对地方税收的控制取消节度使收税的权力。
文化上:  注重发展文教事业;
改革和发展科举制。(意义:  科举制度的发展;
为读书人进
入仕途开辟了道路;使北宋政权基础进一步扩大。同时,
政府在全国范围内营造了浓厚
的读书风气,
促进了整个社会文化素养的提高;造就了宋朝科技发达。文化昌盛。人才
辈出的文治局面)', keywords='["权力", "文臣", "文化", "将领", "杯酒释兵权", "使兵", "专兵", "分知", "任期制", "换防"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-9', 'history-7b', 8, '北宋的政治', 9, '对崇文抑武方针的评价:', '积极:  使文官得到重用;
扭转了五代十国时期尚武轻文的风气。杜绝了武将跋扈和兵娈
政移的情况发生。有利于政权的稳固和社会的安定。
消极:  文臣掌兵;
导致军队战斗力减弱; 政府机构重叠;
相互牵制,
官吏冗余,
人浮于
事;
官员办事效率低下,
增加朝廷财政支出。这些导致北宋统治出现危机。
三
王安石变法', '["武轻文", "政移", "掌兵", "办事效率", "浮于", "财政支出", "五代十国", "王安石", "杜绝", "文臣"]', 10) ON DUPLICATE KEY UPDATE title='对崇文抑武方针的评价:', content='积极:  使文官得到重用;
扭转了五代十国时期尚武轻文的风气。杜绝了武将跋扈和兵娈
政移的情况发生。有利于政权的稳固和社会的安定。
消极:  文臣掌兵;
导致军队战斗力减弱; 政府机构重叠;
相互牵制,
官吏冗余,
人浮于
事;
官员办事效率低下,
增加朝廷财政支出。这些导致北宋统治出现危机。
三
王安石变法', keywords='["武轻文", "政移", "掌兵", "办事效率", "浮于", "财政支出", "五代十国", "王安石", "杜绝", "文臣"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-10', 'history-7b', 8, '北宋的政治', 10, '背景:', '(1)  北宋中期,在边疆战事中。北宋屡次战败。政府官俸和军费开支不断膨胀;给朝廷
财政造成很大负担。
13
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
(2)士地高度集中,赋役不均,弊端丛生,改革呼声日益高涨。', '["北宋", "官俸", "辽宋", "娈化", "士地", "军费开支", "高度集中", "金元", "丛生", "赋役"]', 10) ON DUPLICATE KEY UPDATE title='背景:', content='(1)  北宋中期,在边疆战事中。北宋屡次战败。政府官俸和军费开支不断膨胀;给朝廷
财政造成很大负担。
13
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
(2)士地高度集中,赋役不均,弊端丛生,改革呼声日益高涨。', keywords='["北宋", "官俸", "辽宋", "娈化", "士地", "军费开支", "高度集中", "金元", "丛生", "赋役"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-11', 'history-7b', 8, '北宋的政治', 11, '概况:  1069年,', '宋神宗任用王安石主持变法;
希望摆脱统治危机;
实现富国强兵的目的。壬
安石变法涉及经济。军事和教育等领域。
王安石变法措施举例
措施
内容
目的
领
青苗法
每年青黄不接时;官府向农民提供谷物或贷款; 收获
限制大地主和高利贷者对农民的
^
时;农民付利息偿还
盘剥,
增加政府收入
募役法
征收役钱;用来雇人到官府服役;  原先不服役的官僚
限制权贵的特权。减轻农民劳役
等;
也要交纳役钱
负担;
增加政府收入
方田均
核实士地。按士地的多少 好坏平均征税
避免官僚和大地主隐瞒土地。逃
税法
避赋税;增加政府收入
军
保甲法
把农村人户编制起来;有两个以上成年男子的人户,
加强对民众的控制。稳定统治秩
事
出一人为保丁;  保丁平时种田;农闲-兵
序;
增强国家的军事力量', '["变法", "壬安", "士地", "人户", "农民", "收入", "官僚", "服役", "官府", "地主"]', 10) ON DUPLICATE KEY UPDATE title='概况:  1069年,', content='宋神宗任用王安石主持变法;
希望摆脱统治危机;
实现富国强兵的目的。壬
安石变法涉及经济。军事和教育等领域。
王安石变法措施举例
措施
内容
目的
领
青苗法
每年青黄不接时;官府向农民提供谷物或贷款; 收获
限制大地主和高利贷者对农民的
^
时;农民付利息偿还
盘剥,
增加政府收入
募役法
征收役钱;用来雇人到官府服役;  原先不服役的官僚
限制权贵的特权。减轻农民劳役
等;
也要交纳役钱
负担;
增加政府收入
方田均
核实士地。按士地的多少 好坏平均征税
避免官僚和大地主隐瞒土地。逃
税法
避赋税;增加政府收入
军
保甲法
把农村人户编制起来;有两个以上成年男子的人户,
加强对民众的控制。稳定统治秩
事
出一人为保丁;  保丁平时种田;农闲-兵
序;
增强国家的军事力量', keywords='["变法", "壬安", "士地", "人户", "农民", "收入", "官僚", "服役", "官府", "地主"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-12', 'history-7b', 8, '北宋的政治', 12, '评价:', '(1)  积极作用:  变法收到一
些成效。政府财政收入大幅度增加,
各地兴修水利工程一万
多处。
(2)局限性: -些措施在执行过程中扩大了税收范围,
损害了大地主。权贵的利益;
也
引起激烈争议;
统治集团内部分裂日益严重。宋神宗死后;
新法几乎全部被废除。', '["兴修", "宋神宗", "日益严重", "新法", "权贵", "统治集团", "局限性", "水利工程", "一万", "变法"]', 10) ON DUPLICATE KEY UPDATE title='评价:', content='(1)  积极作用:  变法收到一
些成效。政府财政收入大幅度增加,
各地兴修水利工程一万
多处。
(2)局限性: -些措施在执行过程中扩大了税收范围,
损害了大地主。权贵的利益;
也
引起激烈争议;
统治集团内部分裂日益严重。宋神宗死后;
新法几乎全部被废除。', keywords='["兴修", "宋神宗", "日益严重", "新法", "权贵", "统治集团", "局限性", "水利工程", "一万", "变法"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-15', 'history-7b', 8, '北宋的政治', 15, '分化事权;内外相制。"分权"是宋太祖制定政策的基本原则之一;', '不仅分武将的权;
也分
文官的权。避免任何一个官职。官员权力过重。', '["过重", "武将", "文官", "官职", "权力", "官员"]', 6) ON DUPLICATE KEY UPDATE title='分化事权;内外相制。"分权"是宋太祖制定政策的基本原则之一;', content='不仅分武将的权;
也分
文官的权。避免任何一个官职。官员权力过重。', keywords='["过重", "武将", "文官", "官职", "权力", "官员"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-16', 'history-7b', 8, '北宋的政治', 16, '强干弱枝;', '守内虚外。有利于镇压地方和农民反抗。但造成边防空虚。成为宋朝在对辽
西夏等战争种屡次战败的原因之一。
14
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化', '["辽宋", "娈化", "金元", "边防", "空虚", "西夏", "战败", "宋朝", "单元", "反抗"]', 10) ON DUPLICATE KEY UPDATE title='强干弱枝;', content='守内虚外。有利于镇压地方和农民反抗。但造成边防空虚。成为宋朝在对辽
西夏等战争种屡次战败的原因之一。
14
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化', keywords='["辽宋", "娈化", "金元", "边防", "空虚", "西夏", "战败", "宋朝", "单元", "反抗"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-9-3', 'history-7b', 9, '辽、西夏与北宋并立', 3, '战:', '(1)  宋太宗即位后;
向辽发动两次战争试图夺回燕云地区,
均遭到失败。(2)1004年;
辽军大举攻宋;
一苴打到黄河岸边的澶州城下,
威胁都城东京;宰相寇淮力劝皇帝亲征;宋
真宗萃兵来到澶州城;宋军士气大振;
打退辽军。', '["澶州", "寇淮", "真宗萃", "澶州城", "力劝", "燕云", "大振", "打退", "宋太宗", "亲征"]', 10) ON DUPLICATE KEY UPDATE title='战:', content='(1)  宋太宗即位后;
向辽发动两次战争试图夺回燕云地区,
均遭到失败。(2)1004年;
辽军大举攻宋;
一苴打到黄河岸边的澶州城下,
威胁都城东京;宰相寇淮力劝皇帝亲征;宋
真宗萃兵来到澶州城;宋军士气大振;
打退辽军。', keywords='["澶州", "寇淮", "真宗萃", "澶州城", "力劝", "燕云", "大振", "打退", "宋太宗", "亲征"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-9-4', 'history-7b', 9, '辽、西夏与北宋并立', 4, '和:  澶渊之盟一1005年;', '北宋与辽议和,双方皇帝以兄弟相称,北宋每年送给辽钱物,称
为"岁币"
此后很长肘间;宋辽间保持着和平局面。
三
西夏与北宋的关系', '["北宋", "宋辽间", "岁币", "肘间", "钱物", "相称", "议和", "西夏", "送给", "和平"]', 10) ON DUPLICATE KEY UPDATE title='和:  澶渊之盟一1005年;', content='北宋与辽议和,双方皇帝以兄弟相称,北宋每年送给辽钱物,称
为"岁币"
此后很长肘间;宋辽间保持着和平局面。
三
西夏与北宋的关系', keywords='["北宋", "宋辽间", "岁币", "肘间", "钱物", "相称", "议和", "西夏", "送给", "和平"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-9-6', 'history-7b', 9, '辽、西夏与北宋并立', 6, '利:', '1044年;
北宋与酉夏进行和谈;订立和约;元昊向宋称臣;
宋给酉夏钱物称为"岁赐''
议和后,宋夏虽时有战争。但关系一直较为稳定。
15
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
北宋和辽。酉夏的和约的异同点:
(1)  不同点:  北宋与辽双方皇帝以兄弟相称。酉夏向北宋称臣。
(2) 相同点:  宋辽。宋夏议和都结束了双方大规模的战争状态,
客观上有利于双方和平相
处;  宋王朝都要给对方钱物  ("岁币"岁赐")。
正确认识北宋与少数民族之间的关系:', '["酉夏", "北宋", "宋夏", "钱物", "称臣", "双方", "议和", "和约", "辽宋", "娈化"]', 10) ON DUPLICATE KEY UPDATE title='利:', content='1044年;
北宋与酉夏进行和谈;订立和约;元昊向宋称臣;
宋给酉夏钱物称为"岁赐''
议和后,宋夏虽时有战争。但关系一直较为稳定。
15
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
北宋和辽。酉夏的和约的异同点:
(1)  不同点:  北宋与辽双方皇帝以兄弟相称。酉夏向北宋称臣。
(2) 相同点:  宋辽。宋夏议和都结束了双方大规模的战争状态,
客观上有利于双方和平相
处;  宋王朝都要给对方钱物  ("岁币"岁赐")。
正确认识北宋与少数民族之间的关系:', keywords='["酉夏", "北宋", "宋夏", "钱物", "称臣", "双方", "议和", "和约", "辽宋", "娈化"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-9-7', 'history-7b', 9, '辽、西夏与北宋并立', 7, '宋辽', '宋夏之间有战有和。和战交错。但"和"始终是民族关系发展的主流。', '["宋夏", "之间", "战有", "和战", "交错", "民族"]', 6) ON DUPLICATE KEY UPDATE title='宋辽', content='宋夏之间有战有和。和战交错。但"和"始终是民族关系发展的主流。', keywords='["宋夏", "之间", "战有", "和战", "交错", "民族"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-9-8', 'history-7b', 9, '辽、西夏与北宋并立', 8, '北宋同少数民族政权签订的和约;是一种屈辱性的和约,加重了北宋人民的负担。但从整', '个中华民族的发展史来看;少数民族政权接受中原的先进文化,加速了他们的封建化进程,
促进了民族交融;有利于我国统
-多民族国家的发展。', '["民族", "交融", "发展史", "中华民族", "少数民族", "进程", "政权", "加速", "中原", "南北交流"]', 10) ON DUPLICATE KEY UPDATE title='北宋同少数民族政权签订的和约;是一种屈辱性的和约,加重了北宋人民的负担。但从整', content='个中华民族的发展史来看;少数民族政权接受中原的先进文化,加速了他们的封建化进程,
促进了民族交融;有利于我国统
-多民族国家的发展。', keywords='["民族", "交融", "发展史", "中华民族", "少数民族", "进程", "政权", "加速", "中原", "南北交流"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-10-4', 'history-7b', 10, '金与南宋对峙', 4, '岳飞抗金:', '16
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
(1)  功绩:  岳飞统率的"岳家军"在郾城大败金军主力。并乘胜追击;迫使金军后撤到黄
河以北。
(2)结果:  宋高宗和权臣秦桧害怕抗金力量壮大;
危及他们的统治;
便向金求和。宋高
宗连下诏令命岳飞等班师回朝。宋金达成和议后不久;
宋高宗和秦桧以"莫须有"罪名杀害
岳飞。', '["岳飞", "宋高宗", "秦桧", "金军", "班师回朝", "辽宋", "娈化", "抗金", "宋高", "宗连"]', 10) ON DUPLICATE KEY UPDATE title='岳飞抗金:', content='16
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化
(1)  功绩:  岳飞统率的"岳家军"在郾城大败金军主力。并乘胜追击;迫使金军后撤到黄
河以北。
(2)结果:  宋高宗和权臣秦桧害怕抗金力量壮大;
危及他们的统治;
便向金求和。宋高
宗连下诏令命岳飞等班师回朝。宋金达成和议后不久;
宋高宗和秦桧以"莫须有"罪名杀害
岳飞。', keywords='["岳飞", "宋高宗", "秦桧", "金军", "班师回朝", "辽宋", "娈化", "抗金", "宋高", "宗连"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-10-5', 'history-7b', 10, '金与南宋对峙', 5, '宋金和议:', '(1)  概况: 1141年;
宋金达成和议。南宋向金称臣;
并送钱物;  双方以淮水至大散关一
线划定分界线。
(2)影响:  宋金对峙局面形成。后来;
金为了加强对黄河流域的统治;迂都燕京;改名
中都。南宋统治者满足于现状。偏安江南一隅。
比较宋辽澶渊之盟。宋夏议和。宋金和议
目
双方
主要内容
澶渊之
北宋 辽 (契
宋辽皇帝以兄弟相称;北宋每年送给辽钱物
盟
丹)
宋夏议
北宋  西夏
元昊向宋称臣。宋给西夏钱物
和
宋金和
南宋金
南宋向金称臣;并送钱物;  双方以淮水全大散关一线划定分界线;
以北为金统
议
治区;
以南为宋统治区
共同点
(1)  宋朝都要给少数民族政权钱物。加重了人民的负担。
(2) ''客观上都有利于双方边境相对的和平与稳定。
客观上都有利于双方经济文化的交流与发展。
客观上都有利于民族间的交往与交融。', '["钱物", "宋金", "双方", "南宋", "金称臣", "宋夏", "大散关", "宋辽", "客观", "澶渊"]', 10) ON DUPLICATE KEY UPDATE title='宋金和议:', content='(1)  概况: 1141年;
宋金达成和议。南宋向金称臣;
并送钱物;  双方以淮水至大散关一
线划定分界线。
(2)影响:  宋金对峙局面形成。后来;
金为了加强对黄河流域的统治;迂都燕京;改名
中都。南宋统治者满足于现状。偏安江南一隅。
比较宋辽澶渊之盟。宋夏议和。宋金和议
目
双方
主要内容
澶渊之
北宋 辽 (契
宋辽皇帝以兄弟相称;北宋每年送给辽钱物
盟
丹)
宋夏议
北宋  西夏
元昊向宋称臣。宋给西夏钱物
和
宋金和
南宋金
南宋向金称臣;并送钱物;  双方以淮水全大散关一线划定分界线;
以北为金统
议
治区;
以南为宋统治区
共同点
(1)  宋朝都要给少数民族政权钱物。加重了人民的负担。
(2) ''客观上都有利于双方边境相对的和平与稳定。
客观上都有利于双方经济文化的交流与发展。
客观上都有利于民族间的交往与交融。', keywords='["钱物", "宋金", "双方", "南宋", "金称臣", "宋夏", "大散关", "宋辽", "客观", "澶渊"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-1', 'history-7b', 11, '元朝的统一', 1, '1206年。铁木真完成蒙古草原的统一', '建立蒙古政权。他被拥立为大汗;尊称为成吉思汗。', '["尊称", "拥立", "大汗", "成吉思汗", "蒙古", "政权"]', 6) ON DUPLICATE KEY UPDATE title='1206年。铁木真完成蒙古草原的统一', content='建立蒙古政权。他被拥立为大汗;尊称为成吉思汗。', keywords='["尊称", "拥立", "大汗", "成吉思汗", "蒙古", "政权"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-2', 'history-7b', 11, '元朝的统一', 2, '1227年;', '蒙古军队灭西夏; 1234年;
蒙古灭金。', '["蒙古", "西夏", "军队"]', 3) ON DUPLICATE KEY UPDATE title='1227年;', content='蒙古军队灭西夏; 1234年;
蒙古灭金。', keywords='["蒙古", "西夏", "军队"]', keyword_count=3;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-3', 'history-7b', 11, '元朝的统一', 3, '1260年;', '忽必烈继承汗位。他接受汉人儒臣提出的"行仁政""行汉法""不嗜杀"的建议。施行治
国安民的方略;
广开言路,
整顿吏治;注重农桑。
17
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化', '["汗位", "儒臣", "辽宋", "娈化", "广开言路", "行汉法", "仁政", "农桑", "安民", "金元"]', 10) ON DUPLICATE KEY UPDATE title='1260年;', content='忽必烈继承汗位。他接受汉人儒臣提出的"行仁政""行汉法""不嗜杀"的建议。施行治
国安民的方略;
广开言路,
整顿吏治;注重农桑。
17
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化', keywords='["汗位", "儒臣", "辽宋", "娈化", "广开言路", "行汉法", "仁政", "农桑", "安民", "金元"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-4', 'history-7b', 11, '元朝的统一', 4, '1271年;忽必烈改国号为大元; 1272年定都大都。', '(建立元朝的是忽必烈。统一蒙古草原的是铁木真)
元朝的统', '["元朝", "铁木真", "蒙古草原", "忽必烈", "统一"]', 5) ON DUPLICATE KEY UPDATE title='1271年;忽必烈改国号为大元; 1272年定都大都。', content='(建立元朝的是忽必烈。统一蒙古草原的是铁木真)
元朝的统', keywords='["元朝", "铁木真", "蒙古草原", "忽必烈", "统一"]', keyword_count=5;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-6', 'history-7b', 11, '元朝的统一', 6, '1279年;', '元朝攻灭南宋残部,
完成了全国的统一;
结束了我国历史上长时期多个政权并立的
局面。', '["攻灭", "上长", "并立", "残部", "元朝", "南宋", "政权", "多个", "统一", "全国"]', 10) ON DUPLICATE KEY UPDATE title='1279年;', content='元朝攻灭南宋残部,
完成了全国的统一;
结束了我国历史上长时期多个政权并立的
局面。', keywords='["攻灭", "上长", "并立", "残部", "元朝", "南宋", "政权", "多个", "统一", "全国"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-7', 'history-7b', 11, '元朝的统一', 7, '元朝的疆域范围:', '''北逾阴山,
西极流沙,
东尽辽左,
南越海表"超越汉朝和唐朝。是我国历史
上版图最大的朝代。今天的西北。酉南。东北广大地区和台湾及南海诸岛;都在元朝的统治
范围内。
三
元朝的统治', '["元朝", "西极", "东尽辽", "海表", "酉南", "统治", "南海诸岛", "南越", "流沙", "阴山"]', 10) ON DUPLICATE KEY UPDATE title='元朝的疆域范围:', content='''北逾阴山,
西极流沙,
东尽辽左,
南越海表"超越汉朝和唐朝。是我国历史
上版图最大的朝代。今天的西北。酉南。东北广大地区和台湾及南海诸岛;都在元朝的统治
范围内。
三
元朝的统治', keywords='["元朝", "西极", "东尽辽", "海表", "酉南", "统治", "南海诸岛", "南越", "流沙", "阴山"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-8', 'history-7b', 11, '元朝的统一', 8, '在中央:  设中书省掌管全国的行政事务,', '下分六部。掌管各项政务;  设枢密院负责全国的军
政事务,
调度全国的军队; 设御史台负责监察事务;  设宣政院管理全国宗教和西藏地区军政
事务。', '["事务", "全国", "负责", "宣政院", "西藏地区", "御史台", "调度", "枢密院", "六部", "监察"]', 10) ON DUPLICATE KEY UPDATE title='在中央:  设中书省掌管全国的行政事务,', content='下分六部。掌管各项政务;  设枢密院负责全国的军
政事务,
调度全国的军队; 设御史台负责监察事务;  设宣政院管理全国宗教和西藏地区军政
事务。', keywords='["事务", "全国", "负责", "宣政院", "西藏地区", "御史台", "调度", "枢密院", "六部", "监察"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-9', 'history-7b', 11, '元朝的统一', 9, '在地方:  设行中书省;简称"行省",这一地方行政区划与管理的制度;', '被称为行省制度。
意义:  行省辖区广阔;
军政大权集中
提高了行政效率。行省制度的创立。是我国古代
地方行政制度的重大改革;
成为我国省制的开端。', '["行省", "制度", "省制", "行政效率", "辖区", "大权", "军政", "创立", "行政", "古代"]', 10) ON DUPLICATE KEY UPDATE title='在地方:  设行中书省;简称"行省",这一地方行政区划与管理的制度;', content='被称为行省制度。
意义:  行省辖区广阔;
军政大权集中
提高了行政效率。行省制度的创立。是我国古代
地方行政制度的重大改革;
成为我国省制的开端。', keywords='["行省", "制度", "省制", "行政效率", "辖区", "大权", "军政", "创立", "行政", "古代"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-10', 'history-7b', 11, '元朝的统一', 10, '边疆:', '(1)  东南地区;
在澎湖设置巡检司,加强对台湾的管理;这是历史上中央政府首次在台
湾地区正式建立行政机构。
(2)西北地区,
设置北庭都元帅府等机构;
管理酉域军政事务。
(3)酉藏地区;
设立宣慰使司都元帅府,屯驻军队。从此;中央政府对西藏正式行使行
政筲辖权。
吗  元朝的民族交融', '["中央政府", "元帅", "设置", "酉域", "酉藏", "使司", "北庭", "宣慰", "交融", "澎湖"]', 10) ON DUPLICATE KEY UPDATE title='边疆:', content='(1)  东南地区;
在澎湖设置巡检司,加强对台湾的管理;这是历史上中央政府首次在台
湾地区正式建立行政机构。
(2)西北地区,
设置北庭都元帅府等机构;
管理酉域军政事务。
(3)酉藏地区;
设立宣慰使司都元帅府,屯驻军队。从此;中央政府对西藏正式行使行
政筲辖权。
吗  元朝的民族交融', keywords='["中央政府", "元帅", "设置", "酉域", "酉藏", "使司", "北庭", "宣慰", "交融", "澎湖"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-11', 'history-7b', 11, '元朝的统一', 11, '表现:', '(1)  元朝的统治深受中原文化的影响。各族以中原文化为主的文化认同趋向加强;
(2)元朝还不断加强对边疆地区的开发与治理;朝廷调集大批军民迂移到边疆地区;
(3)边疆各族大量迁入中原和江南;同汊人等杂居相处;
(4)来自中亚。西亚的人移居中国,
同汉。蒙古。畏兀儿等人,
长期杂居相处;
互通婚
姻;逐渐交融;形成新的民族一
回族。
18
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化', '["边疆地区", "杂居", "中原", "文化", "元朝", "迂移", "汊人", "同汉", "辽宋", "娈化"]', 10) ON DUPLICATE KEY UPDATE title='表现:', content='(1)  元朝的统治深受中原文化的影响。各族以中原文化为主的文化认同趋向加强;
(2)元朝还不断加强对边疆地区的开发与治理;朝廷调集大批军民迂移到边疆地区;
(3)边疆各族大量迁入中原和江南;同汊人等杂居相处;
(4)来自中亚。西亚的人移居中国,
同汉。蒙古。畏兀儿等人,
长期杂居相处;
互通婚
姻;逐渐交融;形成新的民族一
回族。
18
笫二单元辽宋夏金元时期:  民族关系发展和社会娈化', keywords='["边疆地区", "杂居", "中原", "文化", "元朝", "迂移", "汊人", "同汉", "辽宋", "娈化"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-11-12', 'history-7b', 11, '元朝的统一', 12, '意义:  元朝境内大规模的人口流动,', '促进了各族经济
文化的交流与发展;加强了各族间的
了解与联系;
对中华民族进一步交融具有重要意义。
比较分封制。都县制。行省制
项目
分封制
县制
行省制
确立朝
西周
秦朝
元朝
代
与中央
诸侯国具有较大的独立性;
都。县是中央政府下属的地方行政机
是中书省的派出机构;
的关系
诸侯的权力和地位可以世袭
构;
郡和县的长官都由朝廷直接任免
行政长官向中书省负责
共同点
都是中国古代重要地方行政管理制度;  都为巩固统治而实行;  都在一定肘期产生过积极作用。
趋势
中央权力不断加强。地方势力逐渐削弱
19', '["分封制", "中书省", "行省", "权力", "行政", "都县", "县制", "肘期", "中央", "派出机构"]', 10) ON DUPLICATE KEY UPDATE title='意义:  元朝境内大规模的人口流动,', content='促进了各族经济
文化的交流与发展;加强了各族间的
了解与联系;
对中华民族进一步交融具有重要意义。
比较分封制。都县制。行省制
项目
分封制
县制
行省制
确立朝
西周
秦朝
元朝
代
与中央
诸侯国具有较大的独立性;
都。县是中央政府下属的地方行政机
是中书省的派出机构;
的关系
诸侯的权力和地位可以世袭
构;
郡和县的长官都由朝廷直接任免
行政长官向中书省负责
共同点
都是中国古代重要地方行政管理制度;  都为巩固统治而实行;  都在一定肘期产生过积极作用。
趋势
中央权力不断加强。地方势力逐渐削弱
19', keywords='["分封制", "中书省", "行省", "权力", "行政", "都县", "县制", "肘期", "中央", "派出机构"]', keyword_count=10;

INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, source_pdf, total_points) VALUES ('geography-7b', 'geography', '7', '下册', '七下地理基础知识清单', '七下地理基础知识清单_结构化版.pdf', 36) ON DUPLICATE KEY UPDATE title='七下地理基础知识清单', source_pdf='七下地理基础知识清单_结构化版.pdf', total_points=36;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-1-1', 'geography-7b', 1, '季风气候显著', 1, '季风气候显著', '季风气候的表现:  冬季盛行偏北风,陆地吹海洋;寒冷干燥;降水较少;  夏季盛行偏南风,
海洋吹向陆地。温暖湿润。降水丰沛。
季风气候的共同特点:  雨热园期;
有利于农业生产;
但是降水不稳定;
容易造成旱涝灾害。
季风气候的分布:  东部和南部 (面积最大。季风特点最为典型)。', '["季风气候", "降水", "陆地", "盛行", "海洋", "雨热园", "偏南风", "偏北风", "旱涝", "季风"]', 10) ON DUPLICATE KEY UPDATE title='季风气候显著', content='季风气候的表现:  冬季盛行偏北风,陆地吹海洋;寒冷干燥;降水较少;  夏季盛行偏南风,
海洋吹向陆地。温暖湿润。降水丰沛。
季风气候的共同特点:  雨热园期;
有利于农业生产;
但是降水不稳定;
容易造成旱涝灾害。
季风气候的分布:  东部和南部 (面积最大。季风特点最为典型)。', keywords='["季风气候", "降水", "陆地", "盛行", "海洋", "雨热园", "偏南风", "偏北风", "旱涝", "季风"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '大陆性气候分布广', 1, '大陆性气候分布广', '分布:  内陆地区。
气候特点:  冬季寒冷夏季温暖;气温日较差和年较差大;降水主要在夏季。', '["夏季", "日较差", "内陆地区", "降水", "气温", "冬季", "气候", "分布"]', 8) ON DUPLICATE KEY UPDATE title='大陆性气候分布广', content='分布:  内陆地区。
气候特点:  冬季寒冷夏季温暖;气温日较差和年较差大;降水主要在夏季。', keywords='["夏季", "日较差", "内陆地区", "降水", "气温", "冬季", "气候", "分布"]', keyword_count=8;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-3-3', 'geography-7b', 3, '气候类型多样 (共9种。没有热带草原气候和温带海洋气候)', 3, '人口密度', '人密度大。东亚。东南亚和南亚是亚洲人口稠密的地区,其中有7个囤家人斤超过1亿。(中
国  日本
印度
印度尼酉巫。孟加拉国
巴基斯坦。菲律宾)', '["尼酉", "印度", "孟加拉国", "人口稠密", "南亚", "巴基斯坦", "菲律宾", "东亚", "东南亚", "家人"]', 10) ON DUPLICATE KEY UPDATE title='人口密度', content='人密度大。东亚。东南亚和南亚是亚洲人口稠密的地区,其中有7个囤家人斤超过1亿。(中
国  日本
印度
印度尼酉巫。孟加拉国
巴基斯坦。菲律宾)', keywords='["尼酉", "印度", "孟加拉国", "人口稠密", "南亚", "巴基斯坦", "菲律宾", "东亚", "东南亚", "家人"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-3-4', 'geography-7b', 3, '气候类型多样 (共9种。没有热带草原气候和温带海洋气候)', 4, '人口增长率', '亚洲的人口增长率略低于世界平均人口增长率;
因此;亚洲占世界人口的比重逐渐降低。
但是;
由于人口基数大;
2011一2020年;
亚洲平均每年新增的人口仍约占世界新增人口的 519。
经济发展快;
地区差异大', '["人口", "亚洲", "增长率", "世界", "新增", "人口基数", "略低于", "比重", "经济"]', 9) ON DUPLICATE KEY UPDATE title='人口增长率', content='亚洲的人口增长率略低于世界平均人口增长率;
因此;亚洲占世界人口的比重逐渐降低。
但是;
由于人口基数大;
2011一2020年;
亚洲平均每年新增的人口仍约占世界新增人口的 519。
经济发展快;
地区差异大', keywords='["人口", "亚洲", "增长率", "世界", "新增", "人口基数", "略低于", "比重", "经济"]', keyword_count=9;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-1-1', 'geography-7b', 1, '重要指标:  国内生产总值 (GDP)', 1, '重要指标:  国内生产总值 (GDP)', '人均国内生产总值的高低能反映人们生活水平的高低。', '["人均", "生产总值", "水平", "人们", "国内", "生活"]', 6) ON DUPLICATE KEY UPDATE title='重要指标:  国内生产总值 (GDP)', content='人均国内生产总值的高低能反映人们生活水平的高低。', keywords='["人均", "生产总值", "水平", "人们", "国内", "生活"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '经济排名:  按经济总量一', 1, '经济排名:  按经济总量一', '亚洲排名第一;  按人日平均-
-亚洲仅高于南美洲和非洲,
远低
于欧洲北美洲和大洋洲。', '["亚洲", "大洋洲", "南美洲", "北美洲", "排名", "非洲", "高于", "欧洲"]', 8) ON DUPLICATE KEY UPDATE title='经济排名:  按经济总量一', content='亚洲排名第一;  按人日平均-
-亚洲仅高于南美洲和非洲,
远低
于欧洲北美洲和大洋洲。', keywords='["亚洲", "大洋洲", "南美洲", "北美洲", "排名", "非洲", "高于", "欧洲"]', keyword_count=8;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '表现:', 1, '地理位置', '日本在我国的东面;是一个与我国隔海相望的国家;
是太平洋西北部的岛国', '["隔海相望", "岛国", "东面", "西北部", "太平洋", "日本", "国家"]', 7) ON DUPLICATE KEY UPDATE title='地理位置', content='日本在我国的东面;是一个与我国隔海相望的国家;
是太平洋西北部的岛国', keywords='["隔海相望", "岛国", "东面", "西北部", "太平洋", "日本", "国家"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-2', 'geography-7b', 2, '表现:', 2, '领土组成', '由北海道。本州。四囤 九州四个大岛及
些邻近的小岛组成。(本州岛面积最大) 首都:  东京。
3。自然环境
日本国土南北狭长;
海岸线曲折,多优良港湾;
山地
丘陵广布。沿海平原狭小。最大平原关东
平原。', '["平原", "本州岛", "北海道", "关东", "大岛", "九州", "港湾", "小岛", "自然环境", "海岸线"]', 10) ON DUPLICATE KEY UPDATE title='领土组成', content='由北海道。本州。四囤 九州四个大岛及
些邻近的小岛组成。(本州岛面积最大) 首都:  东京。
3。自然环境
日本国土南北狭长;
海岸线曲折,多优良港湾;
山地
丘陵广布。沿海平原狭小。最大平原关东
平原。', keywords='["平原", "本州岛", "北海道", "关东", "大岛", "九州", "港湾", "小岛", "自然环境", "海岸线"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-3', 'geography-7b', 2, '表现:', 3, '火山  地震', '日本位于太平洋板块与亚欧板块交界地带 (或处于环太平洋火山地震带上),地壳活跃;
是一个多
火山地震的国家。(富士山活火山)
二
人口老龄化社会', '["火山地震", "太平洋", "亚欧", "富士山", "人口老龄化", "板块", "活火山", "一个多", "交界", "地壳"]', 10) ON DUPLICATE KEY UPDATE title='火山  地震', content='日本位于太平洋板块与亚欧板块交界地带 (或处于环太平洋火山地震带上),地壳活跃;
是一个多
火山地震的国家。(富士山活火山)
二
人口老龄化社会', keywords='["火山地震", "太平洋", "亚欧", "富士山", "人口老龄化", "板块", "活火山", "一个多", "交界", "地壳"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-4', 'geography-7b', 2, '表现:', 4, '含义', '一般来说;
当一个国家65岁及以上人口超过总人口的 79时;这个国家就进入人口老龄化社会。', '["人口老龄化", "总人口", "国家", "一般来说", "人口", "进入", "以上", "超过", "社会"]', 9) ON DUPLICATE KEY UPDATE title='含义', content='一般来说;
当一个国家65岁及以上人口超过总人口的 79时;这个国家就进入人口老龄化社会。', keywords='["人口老龄化", "总人口", "国家", "一般来说", "人口", "进入", "以上", "超过", "社会"]', keyword_count=9;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-1-1', 'geography-7b', 1, '从20世纪70年代开始;', 1, '从20世纪70年代开始;', '日本的新生人口就逐渐减少;
65岁及以上老年人口比重快速增长。', '["老年人", "新生", "快速增长", "比重", "人口", "日本", "以上"]', 7) ON DUPLICATE KEY UPDATE title='从20世纪70年代开始;', content='日本的新生人口就逐渐减少;
65岁及以上老年人口比重快速增长。', keywords='["老年人", "新生", "快速增长", "比重", "人口", "日本", "以上"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 1, '影响', '人C老龄化会导致劳动力短缺。社会保障负担加重
国防兵源不足等问题。', '["兵源", "老龄化", "社会保障", "国防", "加重", "负担", "劳动力", "问题"]', 8) ON DUPLICATE KEY UPDATE title='影响', content='人C老龄化会导致劳动力短缺。社会保障负担加重
国防兵源不足等问题。', keywords='["兵源", "老龄化", "社会保障", "国防", "加重", "负担", "劳动力", "问题"]', keyword_count=8;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-2', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 2, '对策', '日本通过大力实施鼓励生育。推迟领取养老金年龄等措施;
应对人口老龄化带来的诸多问题。', '["人口老龄化", "养老金", "领取", "生育", "推迟", "大力", "诸多", "年龄", "鼓励", "带来"]', 10) ON DUPLICATE KEY UPDATE title='对策', content='日本通过大力实施鼓励生育。推迟领取养老金年龄等措施;
应对人口老龄化带来的诸多问题。', keywords='["人口老龄化", "养老金", "领取", "生育", "推迟", "大力", "诸多", "年龄", "鼓励", "带来"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-3', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 3, '人廿老龄化加剧原因', '日本人的生育意愿不强,新生人口持续下降。加上医疗技术改善。平均寿命延长等;
日本的人口
老龄化问题仍在加剧。
三
对外依赖强的经济', '["人口", "日本", "平均寿命", "老龄化", "生育", "新生", "意愿", "延长", "依赖", "加剧"]', 10) ON DUPLICATE KEY UPDATE title='人廿老龄化加剧原因', content='日本人的生育意愿不强,新生人口持续下降。加上医疗技术改善。平均寿命延长等;
日本的人口
老龄化问题仍在加剧。
三
对外依赖强的经济', keywords='["人口", "日本", "平均寿命", "老龄化", "生育", "新生", "意愿", "延长", "依赖", "加剧"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-4', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 4, '发展条件', '表日本经济发展条件
类型
具体内容
不条件
日本地域狭小;
资源贫乏;
国内供给严重不足;国内市场小等对外依赖十分严重。
有利条件
多优良港湾;  科技发达;  劳动力素质高;  资金充足等。', '["资源贫乏", "日本", "条件", "严重不足", "国内", "具体内容", "有利条件", "港湾", "素质", "地域"]', 10) ON DUPLICATE KEY UPDATE title='发展条件', content='表日本经济发展条件
类型
具体内容
不条件
日本地域狭小;
资源贫乏;
国内供给严重不足;国内市场小等对外依赖十分严重。
有利条件
多优良港湾;  科技发达;  劳动力素质高;  资金充足等。', keywords='["资源贫乏", "日本", "条件", "严重不足", "国内", "具体内容", "有利条件", "港湾", "素质", "地域"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-5', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 5, '工业特点', '大量进几原材料和燃料;并大量出日工业产品 (进口一加工-出口,外向型经济)', '["大量出", "原材料", "燃料", "进口", "加工", "出口", "工业", "大量", "产品", "经济"]', 10) ON DUPLICATE KEY UPDATE title='工业特点', content='大量进几原材料和燃料;并大量出日工业产品 (进口一加工-出口,外向型经济)', keywords='["大量出", "原材料", "燃料", "进口", "加工", "出口", "工业", "大量", "产品", "经济"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-6', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 6, '经济发展变化', '海外投资是日本经济增长的主要动力。日本海外投资的思维导图:
日本 二资金。技术>海外生产和销售基地 <自然资源。劳动力 <世界各地', '["海外投资", "日本", "导图", "自然资源", "世界各地", "思维", "劳动力", "基地", "海外", "动力"]', 10) ON DUPLICATE KEY UPDATE title='经济发展变化', content='海外投资是日本经济增长的主要动力。日本海外投资的思维导图:
日本 二资金。技术>海外生产和销售基地 <自然资源。劳动力 <世界各地', keywords='["海外投资", "日本", "导图", "自然资源", "世界各地", "思维", "劳动力", "基地", "海外", "动力"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-8', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 8, '日本工业集中分布在沿海地区的主要原因', '多优良港湾;港口条件优越;
巨型船舶可以停靠;
城市和人日集中,
是国内最大的消费地;
工厂靠近码头;
海陆交通便利;
沿海平原集中填海造陆价格低。
第二节东南亚
"十字路口"的位置', '["海造陆", "集中", "价格低", "第二节", "停靠", "十字路口", "海陆", "港湾", "靠近", "东南亚"]', 10) ON DUPLICATE KEY UPDATE title='日本工业集中分布在沿海地区的主要原因', content='多优良港湾;港口条件优越;
巨型船舶可以停靠;
城市和人日集中,
是国内最大的消费地;
工厂靠近码头;
海陆交通便利;
沿海平原集中填海造陆价格低。
第二节东南亚
"十字路口"的位置', keywords='["海造陆", "集中", "价格低", "第二节", "停靠", "十字路口", "海陆", "港湾", "靠近", "东南亚"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-9', 'geography-7b', 2, '日本的人日老龄化程度居全球第 ''C', 9, '地理位置', '东南亚位于亚洲东南部。绝大部分位于热带。地处亚洲和大洋洲。太平洋和印度洋之间的"十字路
口', '["十字路", "亚洲", "位于", "大洋洲", "印度洋", "东南亚", "绝大部分", "地处", "东南部", "太平洋"]', 10) ON DUPLICATE KEY UPDATE title='地理位置', content='东南亚位于亚洲东南部。绝大部分位于热带。地处亚洲和大洋洲。太平洋和印度洋之间的"十字路
口', keywords='["十字路", "亚洲", "位于", "大洋洲", "印度洋", "东南亚", "绝大部分", "地处", "东南部", "太平洋"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '马来群岛:  在中南半岛的东南方,有大小岛屿两万多个。是世界最大的群岛。', 1, '十字路口的"咽喉"二一马六甲海峡', '位置:  位于马来半岛和苏门答腊岛之间。
重要性:  马六甲海峡是欧洲。非洲与亚洲太平洋沿岸港日之间最短航线的必经之地;是连接太
平洋与印度洋的海上通道。交通位置非常重要。
二
热带气候与农业生产
1。气候类型及特点
绝大部分属于热带雨林气候和热带季风气候;
全年高温。降水丰沛。
表4东南亚气候类型分布
气候类型
分布地区
热带雨林气候
中南半岛南部和马来群岛大部分
热带季风气候
中南半岛大部分和菲律宾群岛北部', '["气候", "中南半岛", "类型", "热带雨林", "季风气候", "热带", "平洋", "大部分", "马来群岛", "热带气候"]', 10) ON DUPLICATE KEY UPDATE title='十字路口的"咽喉"二一马六甲海峡', content='位置:  位于马来半岛和苏门答腊岛之间。
重要性:  马六甲海峡是欧洲。非洲与亚洲太平洋沿岸港日之间最短航线的必经之地;是连接太
平洋与印度洋的海上通道。交通位置非常重要。
二
热带气候与农业生产
1。气候类型及特点
绝大部分属于热带雨林气候和热带季风气候;
全年高温。降水丰沛。
表4东南亚气候类型分布
气候类型
分布地区
热带雨林气候
中南半岛南部和马来群岛大部分
热带季风气候
中南半岛大部分和菲律宾群岛北部', keywords='["气候", "中南半岛", "类型", "热带雨林", "季风气候", "热带", "平洋", "大部分", "马来群岛", "热带气候"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '热带经济作物:  天然橡胶', 1, '东南亚种植水稻的有利条件', '表5东南亚种植水稻的有利条件
条件
具体肉容
类型
自  然
大河冲积平原。河口三角洲以及沿海地区地形平坦;  士壤肥沃;  有利于水稻种植;  以热带雨林气候
条件
和热带季风气候为主;
气候湿热。适宜水稻生长。
人  文
东南亚居民喜食米饭。水稻需求量大;  种植历史悠久,
经验丰富;  人几稠密;劳动力充足。
条件
三山河相间与城市分布', '["水稻", "种植", "东南亚", "条件", "肉容", "士壤", "喜食", "气候", "米饭", "山河"]', 10) ON DUPLICATE KEY UPDATE title='东南亚种植水稻的有利条件', content='表5东南亚种植水稻的有利条件
条件
具体肉容
类型
自  然
大河冲积平原。河口三角洲以及沿海地区地形平坦;  士壤肥沃;  有利于水稻种植;  以热带雨林气候
条件
和热带季风气候为主;
气候湿热。适宜水稻生长。
人  文
东南亚居民喜食米饭。水稻需求量大;  种植历史悠久,
经验丰富;  人几稠密;劳动力充足。
条件
三山河相间与城市分布', keywords='["水稻", "种植", "东南亚", "条件", "肉容", "士壤", "喜食", "气候", "米饭", "山河"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-2', 'geography-7b', 2, '热带经济作物:  天然橡胶', 2, '山河分布特点', '高山大河由北向南延伸;
形成山河相间。纵列分布的特点。', '["纵列", "由北向南", "山河", "相间", "大河", "高山", "延伸", "分布"]', 8) ON DUPLICATE KEY UPDATE title='山河分布特点', content='高山大河由北向南延伸;
形成山河相间。纵列分布的特点。', keywords='["纵列", "由北向南", "山河", "相间", "大河", "高山", "延伸", "分布"]', keyword_count=8;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-2', 'geography-7b', 2, '城市分布在河流沿岸的原因:  河流沿岸地区地势平坦;士壤肥沃;', 2, '地位', '是南亚面积最犬。人廿最多。经济实力最强的国家。', '["南亚", "实力", "面积", "国家", "经济"]', 5) ON DUPLICATE KEY UPDATE title='地位', content='是南亚面积最犬。人廿最多。经济实力最强的国家。', keywords='["南亚", "实力", "面积", "国家", "经济"]', keyword_count=5;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-3', 'geography-7b', 2, '城市分布在河流沿岸的原因:  河流沿岸地区地势平坦;士壤肥沃;', 3, '地形', '以高原和平原为主。北靠喜马拉雅山脉。中部为恒河平原;南部为德干高原。', '["德干高原", "恒河平原", "喜马拉雅山脉", "高原", "中部", "平原", "南部", "为主"]', 8) ON DUPLICATE KEY UPDATE title='地形', content='以高原和平原为主。北靠喜马拉雅山脉。中部为恒河平原;南部为德干高原。', keywords='["德干高原", "恒河平原", "喜马拉雅山脉", "高原", "中部", "平原", "南部", "为主"]', keyword_count=8;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '人口密度较高。人口分布不均衡。恒河平原及部分沿海地区人口极其稠密。', 1, '热带季风气候', '印度以热带季风气候为主;
一年明显地分为旱。雨两季。
表6印度热带季风气候特征
时间
季片
风向
风源地
降水
10月全次年5月
旱季
东北季风
陆地
降水稀少
6~9月
雨季
西南季风
印度洋
降水丰沛', '["降水", "季风", "季风气候", "热带", "风源", "季片", "印度", "旱季", "两季", "风向"]', 10) ON DUPLICATE KEY UPDATE title='热带季风气候', content='印度以热带季风气候为主;
一年明显地分为旱。雨两季。
表6印度热带季风气候特征
时间
季片
风向
风源地
降水
10月全次年5月
旱季
东北季风
陆地
降水稀少
6~9月
雨季
西南季风
印度洋
降水丰沛', keywords='["降水", "季风", "季风气候", "热带", "风源", "季片", "印度", "旱季", "两季", "风向"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '消极影响:  印度的降水极不稳定;', 1, '印度的有利条件', '印度本国信息技术发展较早。英语普及。劳动力成本较低等优势。', '["信息技术", "普及", "英语", "劳动力", "成本", "优势", "印度"]', 7) ON DUPLICATE KEY UPDATE title='印度的有利条件', content='印度本国信息技术发展较早。英语普及。劳动力成本较低等优势。', keywords='["信息技术", "普及", "英语", "劳动力", "成本", "优势", "印度"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-2', 'geography-7b', 2, '消极影响:  印度的降水极不稳定;', 2, '发展状况', '目前。印度服务外包占世界服务外包市场总额的一半以上。被称为"世界办公室"', '["服务", "外包", "世界", "办公室", "总额", "一半", "印度", "称为", "以上", "目前"]', 10) ON DUPLICATE KEY UPDATE title='发展状况', content='目前。印度服务外包占世界服务外包市场总额的一半以上。被称为"世界办公室"', keywords='["服务", "外包", "世界", "办公室", "总额", "一半", "印度", "称为", "以上", "目前"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-3', 'geography-7b', 2, '消极影响:  印度的降水极不稳定;', 3, '积极影响', '服务外包产业为印度创造了就业机会;
赚取了大量外汇;促进了印度经济的快速发展;
成为印度
经济的支柱产业之一。
笫四节俄罗斯
世界面积最大的国家', '["印度", "四节", "就业机会", "支柱产业", "赚取", "经济", "外汇", "俄罗斯", "创造", "产业"]', 10) ON DUPLICATE KEY UPDATE title='积极影响', content='服务外包产业为印度创造了就业机会;
赚取了大量外汇;促进了印度经济的快速发展;
成为印度
经济的支柱产业之一。
笫四节俄罗斯
世界面积最大的国家', keywords='["印度", "四节", "就业机会", "支柱产业", "赚取", "经济", "外汇", "俄罗斯", "创造", "产业"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-5', 'geography-7b', 2, '消极影响:  印度的降水极不稳定;', 5, '范围', '横跨亚欧大陆的北部。是世界上面积最大的国家。', '["亚欧大陆", "横跨", "北部", "面积", "世界", "国家"]', 6) ON DUPLICATE KEY UPDATE title='范围', content='横跨亚欧大陆的北部。是世界上面积最大的国家。', keywords='["亚欧大陆", "横跨", "北部", "面积", "世界", "国家"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-1-1', 'geography-7b', 1, '特点:  酉部以平原为主;东部多高原', 1, '特点:  酉部以平原为主;东部多高原', '山地。地势总体特征是东高西低;
亚洲部分南高北
低。', '["南高北", "东高西", "地势", "山地", "总体", "亚洲"]', 6) ON DUPLICATE KEY UPDATE title='特点:  酉部以平原为主;东部多高原', content='山地。地势总体特征是东高西低;
亚洲部分南高北
低。', keywords='["南高北", "东高西", "地势", "山地", "总体", "亚洲"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '主要地形区和主要河流 (自北向南):', 1, '气候', '俄罗斯绝大部分地区处于温带和寒带,
以温带大陆性气候为主;冬季寒冷漫长,
夏季温暖短促。', '["温带", "寒带", "大陆性气候", "漫长", "绝大部分", "夏季", "冬季", "俄罗斯", "处于", "为主"]', 10) ON DUPLICATE KEY UPDATE title='气候', content='俄罗斯绝大部分地区处于温带和寒带,
以温带大陆性气候为主;冬季寒冷漫长,
夏季温暖短促。', keywords='["温带", "寒带", "大陆性气候", "漫长", "绝大部分", "夏季", "冬季", "俄罗斯", "处于", "为主"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-2', 'geography-7b', 2, '主要地形区和主要河流 (自北向南):', 2, '耕地', '俄罗斯耕地主要分布在西南部和南部。耕地面积居世界前列。
世界能源大国
1。自然资源特点
自然资源十分丰富。种类多。储量大;
是世界少数几个资源基本自给的大国之一。', '["自然资源", "大国", "世界", "少数几个", "自给", "耕地面积", "前列", "耕地", "储量", "西南部"]', 10) ON DUPLICATE KEY UPDATE title='耕地', content='俄罗斯耕地主要分布在西南部和南部。耕地面积居世界前列。
世界能源大国
1。自然资源特点
自然资源十分丰富。种类多。储量大;
是世界少数几个资源基本自给的大国之一。', keywords='["自然资源", "大国", "世界", "少数几个", "自给", "耕地面积", "前列", "耕地", "储量", "西南部"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-1', 'geography-7b', 2, '分布:  西密东疏。主要集中分布在欧洲部分;', 1, '管道运输', '是俄罗斯运输石油和天然气的基本方式。俄罗斯的管道西部密集,
东部较为稀疏;
气管道被称
为"俄罗斯的生命线''
复习要点总结', '["俄罗斯", "生命线", "气管", "管道", "密集", "天然气", "运输", "东部", "西部", "石油"]', 10) ON DUPLICATE KEY UPDATE title='管道运输', content='是俄罗斯运输石油和天然气的基本方式。俄罗斯的管道西部密集,
东部较为稀疏;
气管道被称
为"俄罗斯的生命线''
复习要点总结', keywords='["俄罗斯", "生命线", "气管", "管道", "密集", "天然气", "运输", "东部", "西部", "石油"]', keyword_count=10;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-3', 'geography-7b', 2, '分布:  西密东疏。主要集中分布在欧洲部分;', 3, '日本是太平洋西北部的岛国;', '多火山地震;
经济为外向型;
工业集中在太平洋沿岸。', '["火山地震", "沿岸", "太平洋", "集中", "工业", "经济"]', 6) ON DUPLICATE KEY UPDATE title='日本是太平洋西北部的岛国;', content='多火山地震;
经济为外向型;
工业集中在太平洋沿岸。', keywords='["火山地震", "沿岸", "太平洋", "集中", "工业", "经济"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-4', 'geography-7b', 2, '分布:  西密东疏。主要集中分布在欧洲部分;', 4, '东南亚地处"十字路口",', '马六甲海峡是重要海上通道,
盛产热带经济作物和水稻。', '["马六甲海峡", "经济作物", "盛产", "水稻", "热带", "通道", "海上"]', 7) ON DUPLICATE KEY UPDATE title='东南亚地处"十字路口",', content='马六甲海峡是重要海上通道,
盛产热带经济作物和水稻。', keywords='["马六甲海峡", "经济作物", "盛产", "水稻", "热带", "通道", "海上"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('geography-7b-2-5', 'geography-7b', 2, '分布:  西密东疏。主要集中分布在欧洲部分;', 5, '印度是世界人口大国;', '热带季风气候显著;
水旱灾害频发;
服务外包产业发达。
5。俄罗斯是世界面积最大的国家;
自然资源丰富; 铁路西密东疏,管道被称为"生命线"
13', '["西密东", "水旱灾害", "生命线", "自然资源", "季风气候", "管道", "热带", "俄罗斯", "发达", "铁路"]', 10) ON DUPLICATE KEY UPDATE title='印度是世界人口大国;', content='热带季风气候显著;
水旱灾害频发;
服务外包产业发达。
5。俄罗斯是世界面积最大的国家;
自然资源丰富; 铁路西密东疏,管道被称为"生命线"
13', keywords='["西密东", "水旱灾害", "生命线", "自然资源", "季风气候", "管道", "热带", "俄罗斯", "发达", "铁路"]', keyword_count=10;

人体的各项生命活动;
离开水都无法进行
人体内的营养物质和尿素等废物都必须溶解在水中才能运输', '["人体", "尿素", "营养物质", "废物", "溶解", "体重", "水中", "体内", "运输", "细胞"]', 10) ON DUPLICATE KEY UPDATE title='水', content='水占人体体重的6096~700,是细胞的主要组成成分
人体的各项生命活动;
离开水都无法进行
人体内的营养物质和尿素等废物都必须溶解在水中才能运输', keywords='["人体", "尿素", "营养物质", "废物", "溶解", "体重", "水中", "体内", "运输", "细胞"]', keyword_count=10;
几种主要无机盐的缺乏症:
钙一儿童缺钙易患佝偻病,
成人缺钙易患骨质疏松症
铁
缺铁性贫血 (乏办  头晕)
碘
地方性甲状腺肿。呆小症
锌
生长发育不良 味觉障碍
3。糖类
作用:  糖类是人体最主要的能源物质;人体正常生命活动所消耗的能量;
主要是由糖类提供的
食物来源:  谷类和薯类等', '["糖类", "缺钙", "人体", "呆小症", "骨质疏松症", "缺乏症", "缺铁性", "甲状腺肿", "佝偻病", "发育不良"]', 10) ON DUPLICATE KEY UPDATE title='无机盐', content='含量:  仅占人体体重的496左右;但其作用十分重要
几种主要无机盐的缺乏症:
钙一儿童缺钙易患佝偻病,
成人缺钙易患骨质疏松症
铁
缺铁性贫血 (乏办  头晕)
碘
地方性甲状腺肿。呆小症
锌
生长发育不良 味觉障碍
3。糖类
作用:  糖类是人体最主要的能源物质;人体正常生命活动所消耗的能量;
主要是由糖类提供的
食物来源:  谷类和薯类等', keywords='["糖类", "缺钙", "人体", "呆小症", "骨质疏松症", "缺乏症", "缺铁性", "甲状腺肿", "佝偻病", "发育不良"]', keyword_count=10;
食物来源:  肉类。花生。芝麻和植物油等', '["贮备", "植物油", "芝麻", "肉类", "体温", "花生", "脂肪", "体内", "调节", "食物"]', 10) ON DUPLICATE KEY UPDATE title='脂肪', content='作用:  脂肪通常作为体内贮备的能源物质。还与体温调节有关
食物来源:  肉类。花生。芝麻和植物油等', keywords='["贮备", "植物油", "芝麻", "肉类", "体温", "花生", "脂肪", "体内", "调节", "食物"]', keyword_count=10;
的原料;
也不是细胞的能量物质;
但它们是维持人体正常新陈代谢所必需的物质
部分维生素的缺乏症:
维生素4
夜盲症。干眼症
维生素B
脚气病
维生素B
口腔馈疡
皮炎 角膜炎等
维生素B12
巨幼红细胞性贫血
维生素C
坏血病
维生素D
佝偻病。骨质疏松症
特别提醒:  维生素D能促进钙。磷的吸收;
因此补钙和补维生素D同肘进行效果最佳。', '["维生素", "馈疡", "巨幼", "物质", "坏血病", "骨质疏松症", "脚气病", "角膜炎", "补钙", "夜盲症"]', 10) ON DUPLICATE KEY UPDATE title='维生素', content='作用:  维生素是一类小分子有机物,可分为水溶性维生素和脂溶性维生素。维生素不是构成人体细胞
的原料;
也不是细胞的能量物质;
但它们是维持人体正常新陈代谢所必需的物质
部分维生素的缺乏症:
维生素4
夜盲症。干眼症
维生素B
脚气病
维生素B
口腔馈疡
皮炎 角膜炎等
维生素B12
巨幼红细胞性贫血
维生素C
坏血病
维生素D
佝偻病。骨质疏松症
特别提醒:  维生素D能促进钙。磷的吸收;
因此补钙和补维生素D同肘进行效果最佳。', keywords='["维生素", "馈疡", "巨幼", "物质", "坏血病", "骨质疏松症", "脚气病", "角膜炎", "补钙", "夜盲症"]', keyword_count=10;
功能:  容纳。磨碎。搅拌和运输食物', '["磨碎", "食管", "大肠", "搅拌", "小肠", "肛门", "口腔", "容纳", "运输", "食物"]', 10) ON DUPLICATE KEY UPDATE title='消化管', content='组成:  口腔 >咽 >食管 >胃 >小肠 >大肠 >肛门
功能:  容纳。磨碎。搅拌和运输食物', keywords='["磨碎", "食管", "大肠", "搅拌", "小肠", "肛门", "口腔", "容纳", "运输", "食物"]', keyword_count=10;
胃腺
肝脏
胰腺。肠腺
功能:  分泌消化液。促进消化管中的食物分解
食物的消化和吸收', '["食物", "肠腺", "胃腺", "唾液腺", "消化管", "胰腺", "消化液", "肝脏", "分泌", "分解"]', 10) ON DUPLICATE KEY UPDATE title='消化腺', content='组成:  唾液腺
胃腺
肝脏
胰腺。肠腺
功能:  分泌消化液。促进消化管中的食物分解
食物的消化和吸收', keywords='["食物", "肠腺", "胃腺", "唾液腺", "消化管", "胰腺", "消化液", "肝脏", "分泌", "分解"]', keyword_count=10;
如葡萄糖。氨基
酸甘油
脂肪酸等;通过消化管黏膜上皮细胞进入血液的过程
吸收的部位:  小肠是人体吸收营养物质的主要器官
三小肠适于消化和吸收营养物质的特点
长:  小肠长5~6米;
是消化管最长的一段
大:  小肠内表面有许多环形的皱襞;皱襞表面有小肠绒毛和微绒毛;大大提高了消化食物和吸收营养
的面积
多:  小肠内消化液的种类多,利于消化
薄:  小肠绒毛壁和毛细血管壁由一层上皮细胞构成;利于吸收
核心总结
小肠内含有多种消化液是小肠利于消化的特点;  而小肠绒毛壁和毛细血管壁很薄是小肠利于吸收的
特点。
食物消化吸收流程图
口腔 (唾液:  淀粉>麦芽糖) >咽 >食管 >胃 (胃液:  蛋白质初步分解) 〉小肠 (胆汁乳化脂
肪。胰液和肠液彻底消化) >大肠 (吸收少量水。无机盐和部分维生素)
>
肛门
笫3节合理膳食与食品安全', '["小肠", "吸收", "消化", "肠绒毛", "利于", "食物", "皱襞", "消化管", "消化液", "上皮细胞"]', 10) ON DUPLICATE KEY UPDATE title='吸收', content='概念:  食物中的水。无机盐。维生素以及食物经过消化后形成的小分子菅养物质,
如葡萄糖。氨基
酸甘油
脂肪酸等;通过消化管黏膜上皮细胞进入血液的过程
吸收的部位:  小肠是人体吸收营养物质的主要器官
三小肠适于消化和吸收营养物质的特点
长:  小肠长5~6米;
是消化管最长的一段
大:  小肠内表面有许多环形的皱襞;皱襞表面有小肠绒毛和微绒毛;大大提高了消化食物和吸收营养
的面积
多:  小肠内消化液的种类多,利于消化
薄:  小肠绒毛壁和毛细血管壁由一层上皮细胞构成;利于吸收
核心总结
小肠内含有多种消化液是小肠利于消化的特点;  而小肠绒毛壁和毛细血管壁很薄是小肠利于吸收的
特点。
食物消化吸收流程图
口腔 (唾液:  淀粉>麦芽糖) >咽 >食管 >胃 (胃液:  蛋白质初步分解) 〉小肠 (胆汁乳化脂
肪。胰液和肠液彻底消化) >大肠 (吸收少量水。无机盐和部分维生素)
>
肛门
笫3节合理膳食与食品安全', keywords='["小肠", "吸收", "消化", "肠绒毛", "利于", "食物", "皱襞", "消化管", "消化液", "上皮细胞"]', keyword_count=10;
第一层 (塔基):  谷类和薯类一主食;
提供能量
笫二层:  蔬莱水果类
提供维生素和无机盐
笫三层:  畜禽肉 鱼虾 蛋类
提供蛋白质
第四层:  奶类。豆类一提供蛋白质和钙
笫五层 (塔顶):  油脂类
提供脂肪。应适量
2。青少年对营养的特殊需求
青少年一天需求量最多的营养物质是糖类;  其次是蛋白质;  需要维生素和无机盐量相对也较多,
特别是
对钙的需要量很多。
三 食品安全
要保证购买的食品或食品原料是安全可靠的。切勿购买腐败变质。过期或来源不明的食品
要保证食品清洁并采用正确的加工方法制作食品
应注意食品保存的方法和肘间', '["食品", "提供", "蛋白质", "塔顶", "无机盐", "青少年", "维生素", "蔬莱", "畜禽肉", "和钙"]', 10) ON DUPLICATE KEY UPDATE title='平衡膳食宝塔', content='从"塔基"到"塔顶"表示五类食物的大致比例:
第一层 (塔基):  谷类和薯类一主食;
提供能量
笫二层:  蔬莱水果类
提供维生素和无机盐
笫三层:  畜禽肉 鱼虾 蛋类
提供蛋白质
第四层:  奶类。豆类一提供蛋白质和钙
笫五层 (塔顶):  油脂类
提供脂肪。应适量
2。青少年对营养的特殊需求
青少年一天需求量最多的营养物质是糖类;  其次是蛋白质;  需要维生素和无机盐量相对也较多,
特别是
对钙的需要量很多。
三 食品安全
要保证购买的食品或食品原料是安全可靠的。切勿购买腐败变质。过期或来源不明的食品
要保证食品清洁并采用正确的加工方法制作食品
应注意食品保存的方法和肘间', keywords='["食品", "提供", "蛋白质", "塔顶", "无机盐", "青少年", "维生素", "蔬莱", "畜禽肉", "和钙"]', keyword_count=10;
型
4B型利0型。', '["血型", "B型", "包括"]', 3) ON DUPLICATE KEY UPDATE title='血型', content='最基本的血型是4B0血型。包括4型
型
4B型利0型。', keywords='["血型", "B型", "包括"]', keyword_count=3;
可输少量异型血', '["情况紧急", "少量", "原则"]', 3) ON DUPLICATE KEY UPDATE title='输血原则', content='以输同型血为原则,情况紧急肘,
可输少量异型血', keywords='["情况紧急", "少量", "原则"]', keyword_count=3;
管腔小;血流速度快
血流方向:  将血液从心脏输送到身体各部位
分布:  多分布在身体较深外;但颈动脉。桡动脉分布较浅', '["血流", "分布", "桡动脉", "管腔", "身体", "颈动脉", "管壁", "输送到", "心脏", "弹性"]', 10) ON DUPLICATE KEY UPDATE title='动脉', content='特点:  管壁较厚。弹性大;
管腔小;血流速度快
血流方向:  将血液从心脏输送到身体各部位
分布:  多分布在身体较深外;但颈动脉。桡动脉分布较浅', keywords='["血流", "分布", "桡动脉", "管腔", "身体", "颈动脉", "管壁", "输送到", "心脏", "弹性"]', keyword_count=10;
弹性小;管腔大;血流速度慢;有的静脉内有防止血液倒流的静脉瓣
血流方向:  将血液从身体各部位送回心脏
分布:  多分布在位置较浅的部位。体表也可看到。如手臂上的"青筋"
毛细血管
特点:  数量最多,分布很广;管壁极薄;
仅由一层上皮细胞构成;  管径极小;红细胞只能单行通过;
血流速度最慢。毛细血管的这些特点有利于血液与组织细胞充分进行物质交换
血流方向:  最小动脉 >毛细血管 >最小静脉
出血和止血', '["血流", "毛细血管", "静脉", "血液", "管壁", "分布", "部位", "管腔", "方向", "管径"]', 10) ON DUPLICATE KEY UPDATE title='静脉', content='特点:  管壁较薄;
弹性小;管腔大;血流速度慢;有的静脉内有防止血液倒流的静脉瓣
血流方向:  将血液从身体各部位送回心脏
分布:  多分布在位置较浅的部位。体表也可看到。如手臂上的"青筋"
毛细血管
特点:  数量最多,分布很广;管壁极薄;
仅由一层上皮细胞构成;  管径极小;红细胞只能单行通过;
血流速度最慢。毛细血管的这些特点有利于血液与组织细胞充分进行物质交换
血流方向:  最小动脉 >毛细血管 >最小静脉
出血和止血', keywords='["血流", "毛细血管", "静脉", "血液", "管壁", "分布", "部位", "管腔", "方向", "管径"]', keyword_count=10;
三
心脏
1。心脏的位置', '["心脏", "心端", "出血量", "按压", "连续不断", "暗红色", "包扎", "止血", "伤口", "出血"]', 10) ON DUPLICATE KEY UPDATE title='静脉出血', content='血液暗红色,连续不断地从伤口流出;出血量逐渐增多。按压或包扎出血血管的远心端止血。
三
心脏
1。心脏的位置', keywords='["心脏", "心端", "出血量", "按压", "连续不断", "暗红色", "包扎", "止血", "伤口", "出血"]', keyword_count=10;
露出口和尾部
安放小鱼:  将小鱼平放在培养皿中。使尾鳍平贴在培养皿上。待鱼安定后;将载玻片盖在尾鳍上
观察:  用低倍显微镜观察尾鳍内血管和血液的流动情况', '["小鱼", "培养皿", "尾鳍", "包裹", "载玻片", "观察", "平贴", "躯干部", "浸湿", "棉絮"]', 10) ON DUPLICATE KEY UPDATE title='方法步骤', content='包裹小鱼:  用浸湿的棉絮将小鱼头部的鳃盖和躯干部包裹起来;
露出口和尾部
安放小鱼:  将小鱼平放在培养皿中。使尾鳍平贴在培养皿上。待鱼安定后;将载玻片盖在尾鳍上
观察:  用低倍显微镜观察尾鳍内血管和血液的流动情况', keywords='["小鱼", "培养皿", "尾鳍", "包裹", "载玻片", "观察", "平贴", "躯干部", "浸湿", "棉絮"]', keyword_count=10;
血流速度:  小动脉 >小静脉 >毛细血管
血流方向:  小动脉 >毛细血管 >小静脉
毛细血管内红细胞呈单行移动,
说明毛细血管管腔很窄', '["毛细血管", "小静脉", "小动脉", "血流", "管腔", "单行", "红细胞", "血管", "移动", "观察"]', 10) ON DUPLICATE KEY UPDATE title='结果分析', content='观察到的血管种类:  小动脉。毛细血管小静脉
血流速度:  小动脉 >小静脉 >毛细血管
血流方向:  小动脉 >毛细血管 >小静脉
毛细血管内红细胞呈单行移动,
说明毛细血管管腔很窄', keywords='["毛细血管", "小静脉", "小动脉", "血流", "管腔", "单行", "红细胞", "血管", "移动", "观察"]', keyword_count=10;
下腔静脉 >右心房
血液成分娈化:  含氧丰富。颜色鲜红的动脉血 >含氧较少 颜色暗红的静脉血
功能:  与组织细胞进行物质交换;为组织细胞运来氧气和营养物质;把细胞产生的二氧化碳等代谢废
物运走
2。肺循环
途径:  右心室 >肺动脉 >肺部的毛细血管网 >肺静脉 >左心房
血液成分变化:  含氧较少 颜色暗红的静脉血>含氧丰富。颜色鲜红的动脉血
功能:  与肺泡进行气体交换;获得氧气排出二氧化碳
巧记:  体循环:  左出右回
动脉血变静脉血;  肺循环:  右出左回,
静脉血变动脉血。
六  心率  心输出量和心脏的锻炼', '["静脉血", "含氧", "动脉血", "颜色", "肺循环", "组织细胞", "毛细血管", "静脉", "氧气", "二氧化碳"]', 10) ON DUPLICATE KEY UPDATE title='体循环', content='途径:  左心室 >主动脉 >全身各级动脉 >全身毛细血管网 >各级静脉 >上
下腔静脉 >右心房
血液成分娈化:  含氧丰富。颜色鲜红的动脉血 >含氧较少 颜色暗红的静脉血
功能:  与组织细胞进行物质交换;为组织细胞运来氧气和营养物质;把细胞产生的二氧化碳等代谢废
物运走
2。肺循环
途径:  右心室 >肺动脉 >肺部的毛细血管网 >肺静脉 >左心房
血液成分变化:  含氧较少 颜色暗红的静脉血>含氧丰富。颜色鲜红的动脉血
功能:  与肺泡进行气体交换;获得氧气排出二氧化碳
巧记:  体循环:  左出右回
动脉血变静脉血;  肺循环:  右出左回,
静脉血变动脉血。
六  心率  心输出量和心脏的锻炼', keywords='["静脉血", "含氧", "动脉血", "颜色", "肺循环", "组织细胞", "毛细血管", "静脉", "氧气", "二氧化碳"]', keyword_count=10;
2。心输出量
心脏每次收缩肘由心室向动脉输出的血量叫做每搏输出量; 心脏每分钟输出的血量叫每分输出量。又称
心输出量。心输出量的多少;是衡量心脏工作能力的一项指标。
七
血压', '["输出量", "心脏", "血量", "每分钟", "输出", "心室", "心率", "成年人", "动脉", "跳动"]', 10) ON DUPLICATE KEY UPDATE title='心率', content='指心脏每分钟跳动的次数。健康成年人在安静状态下平均心率为75次/mi。
2。心输出量
心脏每次收缩肘由心室向动脉输出的血量叫做每搏输出量; 心脏每分钟输出的血量叫每分输出量。又称
心输出量。心输出量的多少;是衡量心脏工作能力的一项指标。
七
血压', keywords='["输出量", "心脏", "血量", "每分钟", "输出", "心室", "心率", "成年人", "动脉", "跳动"]', keyword_count=10;
2。收缩压和舒张压
收缩压:  心室收缩肘。动脉血压达到的最高值叫收缩压
舒张压:  心室舒张肘。动脉血压下降的最低值叫舒张压
10', '["收缩压", "血压", "心室", "动脉", "血管", "侧压力", "最低值", "最高值", "收缩", "血液"]', 10) ON DUPLICATE KEY UPDATE title='概念', content='血液在血管内向前流动肘,对血管壁产生的侧压力叫做血压。
2。收缩压和舒张压
收缩压:  心室收缩肘。动脉血压达到的最高值叫收缩压
舒张压:  心室舒张肘。动脉血压下降的最低值叫舒张压
10', keywords='["收缩压", "血压", "心室", "动脉", "血管", "侧压力", "最低值", "最高值", "收缩", "血液"]', keyword_count=10;
蛋白质为23 kJ
脂肪为38KJ
3。人体生命活动的能量来源
主要来自糖类;
其次为脂肪。
细胞通过呼吸作用释放能量
检验人体呼出气体成分的变化
实验现象及结论
C瓶的蜡烛先熄灭;
说明空气中的氧气含量高于肺部呼出的气体
D瓶申的澄清石灰水变得浑浊。说明肺部呼出的气体中二氧化碳含量高于空气
2。呼吸作用
概念:
生物体细胞内葡萄糖等有机物氧化分解并释放能量的过程
意义:  细胞通过呼吸作用释放的能量,
一部分用于维持体温的恒定;
另一部分用于推动各种生命活
动。
因此;呼吸作用的重要意义是为生命活动提供动力', '["呼吸作用", "能量", "呼出", "释放", "气体", "细胞", "肺部", "生命", "糖类", "脂肪"]', 10) ON DUPLICATE KEY UPDATE title='三类有机物的热价', content='糖类平均为17KJ
蛋白质为23 kJ
脂肪为38KJ
3。人体生命活动的能量来源
主要来自糖类;
其次为脂肪。
细胞通过呼吸作用释放能量
检验人体呼出气体成分的变化
实验现象及结论
C瓶的蜡烛先熄灭;
说明空气中的氧气含量高于肺部呼出的气体
D瓶申的澄清石灰水变得浑浊。说明肺部呼出的气体中二氧化碳含量高于空气
2。呼吸作用
概念:
生物体细胞内葡萄糖等有机物氧化分解并释放能量的过程
意义:  细胞通过呼吸作用释放的能量,
一部分用于维持体温的恒定;
另一部分用于推动各种生命活
动。
因此;呼吸作用的重要意义是为生命活动提供动力', keywords='["呼吸作用", "能量", "呼出", "释放", "气体", "细胞", "肺部", "生命", "糖类", "脂肪"]', keyword_count=10;
可阻挡进入呼吸道的灰尘,
清洁吸入的空气;  鼻黏膜内有丰富的毛细血管和黏液
腺;
黏液腺可以分泌黏液。温暖
湿润吸入的空气
鼻黏膜内有接受气味刺激的嗅觉细胞
2。咽和喉
咽是气体利食物的共同通道。喉由软骨和声带组成;与吞咽和发声有关
呼吸和吞咽不能同肘进行。呼吸肘;
会厌软骨抬起。使空气畅通无阻;  吞咽时;会厌软骨遮住喉的入
口,防止食物通过喉进入气管
气管和支气管
气管壁由C形软骨支撑;
管壁上的黏液腺分泌的黏液能粘住灰尘
管壁内表面有纤毛。纤毛摆动将黏液推向喉的方向。黏液形成的痰通过咳嗽排出体外
三
肺的结构和功能
肺是呼吸系统的主要器官;
是完成气体交换的重要场所
肺泡适于进行气体交换的特点:
肺泡数量多,增大了气体交换的面积
肺泡壁很薄;
只由一层上皮细胞构成;肺泡外面缠绕着丰富的毛细血管和弹性纤维;利于肺泡与
血液进行气体交换
凹  肺与外界的气体交换
1。肺通气与呼吸运动
肺通气:  是指外界与肺泡之闻的气体交换;
是通过呼吸运动实现的
呼吸运动:  是指胸廓的扩大和缩小的运动。包括吸气和呼气两个过程
2。吸气过程
13', '["黏液", "肺泡", "气体", "交换", "呼吸", "管壁", "吞咽", "会厌软骨", "鼻黏膜", "运动"]', 10) ON DUPLICATE KEY UPDATE title='鼻', content='鼻腔内固有鼻毛;
可阻挡进入呼吸道的灰尘,
清洁吸入的空气;  鼻黏膜内有丰富的毛细血管和黏液
腺;
黏液腺可以分泌黏液。温暖
湿润吸入的空气
鼻黏膜内有接受气味刺激的嗅觉细胞
2。咽和喉
咽是气体利食物的共同通道。喉由软骨和声带组成;与吞咽和发声有关
呼吸和吞咽不能同肘进行。呼吸肘;
会厌软骨抬起。使空气畅通无阻;  吞咽时;会厌软骨遮住喉的入
口,防止食物通过喉进入气管
气管和支气管
气管壁由C形软骨支撑;
管壁上的黏液腺分泌的黏液能粘住灰尘
管壁内表面有纤毛。纤毛摆动将黏液推向喉的方向。黏液形成的痰通过咳嗽排出体外
三
肺的结构和功能
肺是呼吸系统的主要器官;
是完成气体交换的重要场所
肺泡适于进行气体交换的特点:
肺泡数量多,增大了气体交换的面积
肺泡壁很薄;
只由一层上皮细胞构成;肺泡外面缠绕着丰富的毛细血管和弹性纤维;利于肺泡与
血液进行气体交换
凹  肺与外界的气体交换
1。肺通气与呼吸运动
肺通气:  是指外界与肺泡之闻的气体交换;
是通过呼吸运动实现的
呼吸运动:  是指胸廓的扩大和缩小的运动。包括吸气和呼气两个过程
2。吸气过程
13', keywords='["黏液", "肺泡", "气体", "交换", "呼吸", "管壁", "吞咽", "会厌软骨", "鼻黏膜", "运动"]', keyword_count=10;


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

-- ============================================
-- 历史七年级下册 缺失知识点补充
-- ============================================

-- ============================================
-- Lesson 7: 隋唐时期的科技与文化 (9个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-20', 'history-7b', 7, '隋唐时期的科技与文化', 1, '雕版印刷术:', '唐朝前期发明雕版印刷术。社会经济的发展使人们对精神文化生活的需求日益增长。雕版印刷术通过丝绸之路传入新罗、日本和波斯。促进了知识和文化的传播，推动社会进步，促进了不同地区文化的交流和文明传播。', '["雕版印刷术", "丝绸之路", "文化传播", "社会进步", "新罗", "日本", "波斯"]', 7) ON DUPLICATE KEY UPDATE title='雕版印刷术:', content='唐朝前期发明雕版印刷术。社会经济的发展使人们对精神文化生活的需求日益增长。雕版印刷术通过丝绸之路传入新罗、日本和波斯。促进了知识和文化的传播，推动社会进步，促进了不同地区文化的交流和文明传播。', keywords='["雕版印刷术", "丝绸之路", "文化传播", "社会进步", "新罗", "日本", "波斯"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-21', 'history-7b', 7, '隋唐时期的科技与文化', 2, '僧一行的天文成就:', '僧一行原名张遂，是唐玄宗时期著名天文学家。他制造黄道游仪和水运浑天仪，制定《大衍历》，并组织实测地球子午线长度，这是世界上首次实测子午线。', '["僧一行", "张遂", "黄道游仪", "水运浑天仪", "大衍历", "子午线", "唐玄宗"]', 7) ON DUPLICATE KEY UPDATE title='僧一行的天文成就:', content='僧一行原名张遂，是唐玄宗时期著名天文学家。他制造黄道游仪和水运浑天仪，制定《大衍历》，并组织实测地球子午线长度，这是世界上首次实测子午线。', keywords='["僧一行", "张遂", "黄道游仪", "水运浑天仪", "大衍历", "子午线", "唐玄宗"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-22', 'history-7b', 7, '隋唐时期的科技与文化', 3, '孙思邈与医药学:', '孙思邈被尊称为"药王"，著有《千金方》，收录500多药方、800多种药物。唐朝医学发展迅速，医学分科越来越细。《唐本草》由苏敬等人主编，是世界上第一部由国家编定颁布的药典。', '["孙思邈", "药王", "千金方", "唐本草", "苏敬", "药典", "医学"]', 7) ON DUPLICATE KEY UPDATE title='孙思邈与医药学:', content='孙思邈被尊称为"药王"，著有《千金方》，收录500多药方、800多种药物。唐朝医学发展迅速，医学分科越来越细。《唐本草》由苏敬等人主编，是世界上第一部由国家编定颁布的药典。', keywords='["孙思邈", "药王", "千金方", "唐本草", "苏敬", "药典", "医学"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-23', 'history-7b', 7, '隋唐时期的科技与文化', 4, '唐诗的繁荣:', '唐朝是诗歌创作的黄金时期，流传下来的诗歌有近5万首。代表诗人有李白、杜甫、白居易。唐诗紧密结合时代背景和现实生活，反映社会的真实面貌和人民的需求。', '["唐诗", "李白", "杜甫", "白居易", "黄金时期", "诗歌", "现实生活"]', 7) ON DUPLICATE KEY UPDATE title='唐诗的繁荣:', content='唐朝是诗歌创作的黄金时期，流传下来的诗歌有近5万首。代表诗人有李白、杜甫、白居易。唐诗紧密结合时代背景和现实生活，反映社会的真实面貌和人民的需求。', keywords='["唐诗", "李白", "杜甫", "白居易", "黄金时期", "诗歌", "现实生活"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-24', 'history-7b', 7, '隋唐时期的科技与文化', 5, '唐朝书法艺术:', '唐朝书法名家辈出，最著名的是颜真卿和柳公权，他们的字被称为"颜筋柳骨"。欧阳询书法严谨工整，代表作《九成宫醴泉铭》。颜真卿书法端正劲美，代表作《颜勤礼碑》。柳公权书法方折峻丽，代表作《玄秘塔碑》。', '["颜真卿", "柳公权", "颜筋柳骨", "欧阳询", "九成宫醴泉铭", "颜勤礼碑", "玄秘塔碑"]', 7) ON DUPLICATE KEY UPDATE title='唐朝书法艺术:', content='唐朝书法名家辈出，最著名的是颜真卿和柳公权，他们的字被称为"颜筋柳骨"。欧阳询书法严谨工整，代表作《九成宫醴泉铭》。颜真卿书法端正劲美，代表作《颜勤礼碑》。柳公权书法方折峻丽，代表作《玄秘塔碑》。', keywords='["颜真卿", "柳公权", "颜筋柳骨", "欧阳询", "九成宫醴泉铭", "颜勤礼碑", "玄秘塔碑"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-25', 'history-7b', 7, '隋唐时期的科技与文化', 6, '唐朝绘画艺术:', '唐朝绘画题材广泛，有人物画、山水画、花鸟画和宗教画。阎立本擅长人物画，形态各异、神形兼备，代表作《步辇图》《历代帝王图》。吴道子被称为"画圣"，落笔雄劲、风格奔放，代表作《送子天王图》。', '["阎立本", "吴道子", "画圣", "步辇图", "历代帝王图", "送子天王图", "人物画"]', 7) ON DUPLICATE KEY UPDATE title='唐朝绘画艺术:', content='唐朝绘画题材广泛，有人物画、山水画、花鸟画和宗教画。阎立本擅长人物画，形态各异、神形兼备，代表作《步辇图》《历代帝王图》。吴道子被称为"画圣"，落笔雄劲、风格奔放，代表作《送子天王图》。', keywords='["阎立本", "吴道子", "画圣", "步辇图", "历代帝王图", "送子天王图", "人物画"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-26', 'history-7b', 7, '隋唐时期的科技与文化', 7, '敦煌莫高窟:', '敦煌莫高窟位于甘肃敦煌，开凿于4世纪到13世纪。莫高窟生动反映了当时的中外交流、民族交往、社会生活、商贸往来和思想文化，是闻名世界的艺术宝库。', '["敦煌莫高窟", "甘肃敦煌", "艺术宝库", "中外交流", "民族交往", "商贸往来"]', 6) ON DUPLICATE KEY UPDATE title='敦煌莫高窟:', content='敦煌莫高窟位于甘肃敦煌，开凿于4世纪到13世纪。莫高窟生动反映了当时的中外交流、民族交往、社会生活、商贸往来和思想文化，是闻名世界的艺术宝库。', keywords='["敦煌莫高窟", "甘肃敦煌", "艺术宝库", "中外交流", "民族交往", "商贸往来"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-27', 'history-7b', 7, '隋唐时期的科技与文化', 8, '赵州桥:', '赵州桥由隋朝工匠李春设计建造，是世界上现存最古老的石拱桥之一，是我国桥梁建筑发展史上的伟大成就。', '["赵州桥", "李春", "隋朝", "石拱桥", "桥梁建筑", "世界最古老"]', 6) ON DUPLICATE KEY UPDATE title='赵州桥:', content='赵州桥由隋朝工匠李春设计建造，是世界上现存最古老的石拱桥之一，是我国桥梁建筑发展史上的伟大成就。', keywords='["赵州桥", "李春", "隋朝", "石拱桥", "桥梁建筑", "世界最古老"]', keyword_count=6;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-7-28', 'history-7b', 7, '隋唐时期的科技与文化', 9, '唐朝科技文化发达的原因:', '国家强盛、经济繁荣为科技文化繁荣奠定坚实基础;开明兼容的文化政策创造有利氛围;对外交往盛况空前，中外科技文化相互交流促进;继承秦汉以来的传统文化，魏晋南北朝民族融合和江南经济发展奠定基础。', '["国家强盛", "经济繁荣", "开明兼容", "对外交往", "传统文化", "民族融合", "江南发展"]', 7) ON DUPLICATE KEY UPDATE title='唐朝科技文化发达的原因:', content='国家强盛、经济繁荣为科技文化繁荣奠定坚实基础;开明兼容的文化政策创造有利氛围;对外交往盛况空前，中外科技文化相互交流促进;继承秦汉以来的传统文化，魏晋南北朝民族融合和江南经济发展奠定基础。', keywords='["国家强盛", "经济繁荣", "开明兼容", "对外交往", "传统文化", "民族融合", "江南发展"]', keyword_count=7;

-- ============================================
-- Lesson 12: 宋元时期经济的繁荣 (8个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-1', 'history-7b', 12, '宋元时期经济的繁荣', 1, '农业的发展:', '占城稻从越南传入并得到推广，水稻产量跃居粮食作物首位，出现"苏湖熟，天下足"的谚语。茶树和棉花种植区域不断扩大。', '["占城稻", "水稻", "苏湖熟", "天下足", "茶树", "棉花", "越南"]', 7) ON DUPLICATE KEY UPDATE title='农业的发展:', content='占城稻从越南传入并得到推广，水稻产量跃居粮食作物首位，出现"苏湖熟，天下足"的谚语。茶树和棉花种植区域不断扩大。', keywords='["占城稻", "水稻", "苏湖熟", "天下足", "茶树", "棉花", "越南"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-2', 'history-7b', 12, '宋元时期经济的繁荣', 2, '元朝的漕运与海运:', '元朝为便利南粮北运，开凿会通河和通惠河，连接大运河全线贯通。同时开通大规模海运航线，从刘家港出发，经黄海、渤海到达直沽。', '["会通河", "通惠河", "大运河", "海运", "南粮北运", "刘家港", "直沽"]', 7) ON DUPLICATE KEY UPDATE title='元朝的漕运与海运:', content='元朝为便利南粮北运，开凿会通河和通惠河，连接大运河全线贯通。同时开通大规模海运航线，从刘家港出发，经黄海、渤海到达直沽。', keywords='["会通河", "通惠河", "大运河", "海运", "南粮北运", "刘家港", "直沽"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-3', 'history-7b', 12, '宋元时期经济的繁荣', 3, '手工业的兴盛:', '南方丝织业兴盛，棉纺织业从海南岛兴起，松江成为元代棉纺织中心。景德镇成为瓷都，元代出现青花瓷。煤铁开采和造船业规模大，海船配备指南针。', '["丝织业", "棉纺织业", "松江", "景德镇", "青花瓷", "指南针", "造船业"]', 7) ON DUPLICATE KEY UPDATE title='手工业的兴盛:', content='南方丝织业兴盛，棉纺织业从海南岛兴起，松江成为元代棉纺织中心。景德镇成为瓷都，元代出现青花瓷。煤铁开采和造船业规模大，海船配备指南针。', keywords='["丝织业", "棉纺织业", "松江", "景德镇", "青花瓷", "指南针", "造船业"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-4', 'history-7b', 12, '宋元时期经济的繁荣', 4, '商业的繁荣:', '宋元时期商业突破坊市时空限制，出现早市和夜市。乡镇形成新的商业区草市。商品种类日益丰富，国内外贸易兴盛。', '["坊市", "早市", "夜市", "草市", "商业繁荣", "贸易兴盛", "商品种类"]', 7) ON DUPLICATE KEY UPDATE title='商业的繁荣:', content='宋元时期商业突破坊市时空限制，出现早市和夜市。乡镇形成新的商业区草市。商品种类日益丰富，国内外贸易兴盛。', keywords='["坊市", "早市", "夜市", "草市", "商业繁荣", "贸易兴盛", "商品种类"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-5', 'history-7b', 12, '宋元时期经济的繁荣', 5, '交子与纸币:', '北宋前期，四川地区出现世界上最早的纸币"交子"。纸币的出现促进了商业的发展，是商品经济繁荣的重要标志。', '["交子", "纸币", "四川", "北宋", "商品经济", "商业发展", "世界最早"]', 7) ON DUPLICATE KEY UPDATE title='交子与纸币:', content='北宋前期，四川地区出现世界上最早的纸币"交子"。纸币的出现促进了商业的发展，是商品经济繁荣的重要标志。', keywords='["交子", "纸币", "四川", "北宋", "商品经济", "商业发展", "世界最早"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-6', 'history-7b', 12, '宋元时期经济的繁荣', 6, '经济重心南移:', '从唐朝中期开始的经济重心南移，到南宋时最后完成。南方人口超过北方，南方经济在农业、手工业和商业上都超过北方，成为全国经济的重心。', '["经济重心", "南移", "南宋", "南方", "北方", "人口", "完成"]', 7) ON DUPLICATE KEY UPDATE title='经济重心南移:', content='从唐朝中期开始的经济重心南移，到南宋时最后完成。南方人口超过北方，南方经济在农业、手工业和商业上都超过北方，成为全国经济的重心。', keywords='["经济重心", "南移", "南宋", "南方", "北方", "人口", "完成"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-7', 'history-7b', 12, '宋元时期经济的繁荣', 7, '东京与临安:', '北宋都城东京（开封）和南宋都城临安（杭州）都是繁华的大都市。城市中坊市界限被打破，出现众多娱乐场所瓦子，市民文化生活丰富。', '["东京", "开封", "临安", "杭州", "瓦子", "坊市", "市民文化"]', 7) ON DUPLICATE KEY UPDATE title='东京与临安:', content='北宋都城东京（开封）和南宋都城临安（杭州）都是繁华的大都市。城市中坊市界限被打破，出现众多娱乐场所瓦子，市民文化生活丰富。', keywords='["东京", "开封", "临安", "杭州", "瓦子", "坊市", "市民文化"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-12-8', 'history-7b', 12, '宋元时期经济的繁荣', 8, '元朝的商业与大都市:', '元大都（今北京）是闻名世界的商业大都市。泉州是当时世界上最大的港口之一，海上贸易极其繁荣。中外商人在大都、泉州等城市云集。', '["元大都", "北京", "泉州", "港口", "海上贸易", "中外商人", "商业大都市"]', 7) ON DUPLICATE KEY UPDATE title='元朝的商业与大都市:', content='元大都（今北京）是闻名世界的商业大都市。泉州是当时世界上最大的港口之一，海上贸易极其繁荣。中外商人在大都、泉州等城市云集。', keywords='["元大都", "北京", "泉州", "港口", "海上贸易", "中外商人", "商业大都市"]', keyword_count=7;

-- ============================================
-- Lesson 13: 宋元时期的对外交流 (5个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-13-1', 'history-7b', 13, '宋元时期的对外交流', 1, '海外贸易的繁荣:', '宋元时期海外贸易超过前代，成为当时世界上从事海外贸易的重要国家。广州、泉州是闻名世界的大商港。中国商船踪迹远达阿拉伯半岛和非洲东海岸。', '["海外贸易", "广州", "泉州", "商港", "阿拉伯半岛", "非洲东海岸", "商船"]', 7) ON DUPLICATE KEY UPDATE title='海外贸易的繁荣:', content='宋元时期海外贸易超过前代，成为当时世界上从事海外贸易的重要国家。广州、泉州是闻名世界的大商港。中国商船踪迹远达阿拉伯半岛和非洲东海岸。', keywords='["海外贸易", "广州", "泉州", "商港", "阿拉伯半岛", "非洲东海岸", "商船"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-13-2', 'history-7b', 13, '宋元时期的对外交流', 2, '市舶司:', '宋朝政府鼓励海外贸易，在主要港口设立市舶司加以管理。市舶司负责管理海外贸易、征收商税、接待外国使节和商人。', '["市舶司", "海外贸易", "港口", "商税", "外国使节", "政府鼓励", "管理"]', 7) ON DUPLICATE KEY UPDATE title='市舶司:', content='宋朝政府鼓励海外贸易，在主要港口设立市舶司加以管理。市舶司负责管理海外贸易、征收商税、接待外国使节和商人。', keywords='["市舶司", "海外贸易", "港口", "商税", "外国使节", "政府鼓励", "管理"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-13-3', 'history-7b', 13, '宋元时期的对外交流', 3, '海上丝绸之路:', '宋元时期海上丝绸之路进入鼎盛时期。中国的瓷器、茶叶、丝绸等商品大量出口，远销亚非欧各国。中外经济文化交流频繁。', '["海上丝绸之路", "鼎盛时期", "瓷器", "茶叶", "丝绸", "亚非欧", "中外交流"]', 7) ON DUPLICATE KEY UPDATE title='海上丝绸之路:', content='宋元时期海上丝绸之路进入鼎盛时期。中国的瓷器、茶叶、丝绸等商品大量出口，远销亚非欧各国。中外经济文化交流频繁。', keywords='["海上丝绸之路", "鼎盛时期", "瓷器", "茶叶", "丝绸", "亚非欧", "中外交流"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-13-4', 'history-7b', 13, '宋元时期的对外交流', 4, '中外文化交流:', '阿拉伯人、波斯人在中国定居，与汉族、蒙古族、畏兀儿族等杂居相处，互通婚姻，逐渐融合形成回族。外来科技和文化也传入中国。', '["阿拉伯人", "波斯人", "回族", "杂居相处", "互通婚姻", "外来科技", "融合"]', 7) ON DUPLICATE KEY UPDATE title='中外文化交流:', content='阿拉伯人、波斯人在中国定居，与汉族、蒙古族、畏兀儿族等杂居相处，互通婚姻，逐渐融合形成回族。外来科技和文化也传入中国。', keywords='["阿拉伯人", "波斯人", "回族", "杂居相处", "互通婚姻", "外来科技", "融合"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-13-5', 'history-7b', 13, '宋元时期的对外交流', 5, '马可·波罗来华:', '意大利旅行家马可·波罗在元朝时来到中国，居住多年。他的《马可·波罗行纪》描述了东方的富庶和繁华，激起了欧洲人对东方的向往。', '["马可·波罗", "意大利", "元朝", "行纪", "东方", "欧洲人", "向往"]', 7) ON DUPLICATE KEY UPDATE title='马可·波罗来华:', content='意大利旅行家马可·波罗在元朝时来到中国，居住多年。他的《马可·波罗行纪》描述了东方的富庶和繁华，激起了欧洲人对东方的向往。', keywords='["马可·波罗", "意大利", "元朝", "行纪", "东方", "欧洲人", "向往"]', keyword_count=7;

-- ============================================
-- Lesson 14: 辽宋夏金元时期的科技与文化 (7个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-14-1', 'history-7b', 14, '辽宋夏金元时期的科技与文化', 1, '活字印刷术:', '北宋毕昇发明泥活字印刷术，提高了印刷效率，降低了成本。活字印刷术后来传入朝鲜、日本、东南亚和欧洲，对人类文明的发展产生了重大影响。', '["毕昇", "活字印刷术", "泥活字", "印刷效率", "朝鲜", "日本", "欧洲"]', 7) ON DUPLICATE KEY UPDATE title='活字印刷术:', content='北宋毕昇发明泥活字印刷术，提高了印刷效率，降低了成本。活字印刷术后来传入朝鲜、日本、东南亚和欧洲，对人类文明的发展产生了重大影响。', keywords='["毕昇", "活字印刷术", "泥活字", "印刷效率", "朝鲜", "日本", "欧洲"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-14-2', 'history-7b', 14, '辽宋夏金元时期的科技与文化', 2, '指南针的应用:', '战国时期发明司南，北宋时制成指南针并开始用于航海事业。南宋时指南针广泛用于航海，并经阿拉伯人传入欧洲，为后来欧洲航海家的环球航行创造了条件。', '["指南针", "司南", "航海", "北宋", "南宋", "阿拉伯人", "欧洲"]', 7) ON DUPLICATE KEY UPDATE title='指南针的应用:', content='战国时期发明司南，北宋时制成指南针并开始用于航海事业。南宋时指南针广泛用于航海，并经阿拉伯人传入欧洲，为后来欧洲航海家的环球航行创造了条件。', keywords='["指南针", "司南", "航海", "北宋", "南宋", "阿拉伯人", "欧洲"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-14-3', 'history-7b', 14, '辽宋夏金元时期的科技与文化', 3, '火药:', '唐朝时中国人已发明火药，唐末开始用于军事。宋元时期火药武器广泛用于战争，有突火枪、火箭、火炮等。火药和火药武器传入阿拉伯和欧洲，推动了世界军事变革。', '["火药", "唐朝", "军事", "突火枪", "火箭", "火炮", "世界军事变革"]', 7) ON DUPLICATE KEY UPDATE title='火药:', content='唐朝时中国人已发明火药，唐末开始用于军事。宋元时期火药武器广泛用于战争，有突火枪、火箭、火炮等。火药和火药武器传入阿拉伯和欧洲，推动了世界军事变革。', keywords='["火药", "唐朝", "军事", "突火枪", "火箭", "火炮", "世界军事变革"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-14-4', 'history-7b', 14, '辽宋夏金元时期的科技与文化', 4, '沈括与《梦溪笔谈》:', '北宋科学家沈括著有《梦溪笔谈》，是一部涉及古代中国自然科学、工艺技术及社会历史现象的综合性笔记体著作，被称为"中国科学史上的里程碑"。', '["沈括", "梦溪笔谈", "科学家", "自然科学", "工艺技术", "里程碑", "笔记体"]', 7) ON DUPLICATE KEY UPDATE title='沈括与《梦溪笔谈》:', content='北宋科学家沈括著有《梦溪笔谈》，是一部涉及古代中国自然科学、工艺技术及社会历史现象的综合性笔记体著作，被称为"中国科学史上的里程碑"。', keywords='["沈括", "梦溪笔谈", "科学家", "自然科学", "工艺技术", "里程碑", "笔记体"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-14-5', 'history-7b', 14, '辽宋夏金元时期的科技与文化', 5, '郭守敬与《授时历》:', '元代科学家郭守敬编制《授时历》，测定一年为365.2425天，与现行公历基本相同，但比现行公历的确立早约300年。他还主持修建了通惠河。', '["郭守敬", "授时历", "元代", "365", "公历", "通惠河", "科学家"]', 7) ON DUPLICATE KEY UPDATE title='郭守敬与《授时历》:', content='元代科学家郭守敬编制《授时历》，测定一年为365.2425天，与现行公历基本相同，但比现行公历的确立早约300年。他还主持修建了通惠河。', keywords='["郭守敬", "授时历", "元代", "365", "公历", "通惠河", "科学家"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-14-6', 'history-7b', 14, '辽宋夏金元时期的科技与文化', 6, '宋词:', '词是宋代主要的文学形式。北宋苏轼开创豪放派，代表作《念奴娇·赤壁怀古》。南宋辛弃疾继承豪放派风格。李清照是婉约派代表。', '["宋词", "苏轼", "豪放派", "辛弃疾", "李清照", "婉约派", "念奴娇"]', 7) ON DUPLICATE KEY UPDATE title='宋词:', content='词是宋代主要的文学形式。北宋苏轼开创豪放派，代表作《念奴娇·赤壁怀古》。南宋辛弃疾继承豪放派风格。李清照是婉约派代表。', keywords='["宋词", "苏轼", "豪放派", "辛弃疾", "李清照", "婉约派", "念奴娇"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-14-7', 'history-7b', 14, '辽宋夏金元时期的科技与文化', 7, '元曲:', '元曲包括散曲和杂剧，是元代文学的代表。关汉卿是元杂剧奠基人，代表作《窦娥冤》。马致远代表作《天净沙·秋思》。元曲通俗易懂，反映社会生活。', '["元曲", "散曲", "杂剧", "关汉卿", "窦娥冤", "马致远", "天净沙"]', 7) ON DUPLICATE KEY UPDATE title='元曲:', content='元曲包括散曲和杂剧，是元代文学的代表。关汉卿是元杂剧奠基人，代表作《窦娥冤》。马致远代表作《天净沙·秋思》。元曲通俗易懂，反映社会生活。', keywords='["元曲", "散曲", "杂剧", "关汉卿", "窦娥冤", "马致远", "天净沙"]', keyword_count=7;

-- ============================================
-- Lesson 15: 明朝的统治 (7个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-15-1', 'history-7b', 15, '明朝的统治', 1, '明朝的建立:', '1368年，朱元璋建立明朝，定都应天府（今南京），他就是明太祖。随后明军攻占大都，结束了元朝的统治。', '["朱元璋", "明太祖", "1368年", "应天府", "南京", "大都", "元朝"]', 7) ON DUPLICATE KEY UPDATE title='明朝的建立:', content='1368年，朱元璋建立明朝，定都应天府（今南京），他就是明太祖。随后明军攻占大都，结束了元朝的统治。', keywords='["朱元璋", "明太祖", "1368年", "应天府", "南京", "大都", "元朝"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-15-2', 'history-7b', 15, '明朝的统治', 2, '强化皇权:', '明太祖废除丞相制度和中书省，提升六部职权，六部直接向皇帝负责。在地方废除行中书省，设立三司（布政使司、按察使司、都指挥使司），分管民政、刑狱和军政。', '["丞相", "中书省", "六部", "三司", "布政使司", "按察使司", "都指挥使司"]', 7) ON DUPLICATE KEY UPDATE title='强化皇权:', content='明太祖废除丞相制度和中书省，提升六部职权，六部直接向皇帝负责。在地方废除行中书省，设立三司（布政使司、按察使司、都指挥使司），分管民政、刑狱和军政。', keywords='["丞相", "中书省", "六部", "三司", "布政使司", "按察使司", "都指挥使司"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-15-3', 'history-7b', 15, '明朝的统治', 3, '特务机构:', '明太祖设锦衣卫，明成祖设东厂，合称"厂卫"。厂卫是皇帝的耳目和爪牙，监视官民，掌管侦察、逮捕、审讯等，是君主专制强化的表现。', '["锦衣卫", "东厂", "厂卫", "明太祖", "明成祖", "监视", "君主专制"]', 7) ON DUPLICATE KEY UPDATE title='特务机构:', content='明太祖设锦衣卫，明成祖设东厂，合称"厂卫"。厂卫是皇帝的耳目和爪牙，监视官民，掌管侦察、逮捕、审讯等，是君主专制强化的表现。', keywords='["锦衣卫", "东厂", "厂卫", "明太祖", "明成祖", "监视", "君主专制"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-15-4', 'history-7b', 15, '明朝的统治', 4, '科举考试的变化:', '明朝严格规定科举考试的题目必须来自"四书""五经"，考生对题目的解释必须以朱熹的《四书集注》为标准，不得随意发挥。答卷文体采用八股文，禁锢思想。', '["四书", "五经", "朱熹", "四书集注", "八股文", "科举", "禁锢思想"]', 7) ON DUPLICATE KEY UPDATE title='科举考试的变化:', content='明朝严格规定科举考试的题目必须来自"四书""五经"，考生对题目的解释必须以朱熹的《四书集注》为标准，不得随意发挥。答卷文体采用八股文，禁锢思想。', keywords='["四书", "五经", "朱熹", "四书集注", "八股文", "科举", "禁锢思想"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-15-5', 'history-7b', 15, '明朝的统治', 5, '经济的发展:', '明朝引进原产于南美洲的玉米、甘薯、马铃薯、花生和向日葵等作物。棉纺织业从南方推向北方，苏州是丝织业中心，景德镇是全国制瓷中心。商品经济活跃，出现全国性的商贸城市。', '["玉米", "甘薯", "马铃薯", "南美洲", "棉纺织业", "苏州", "景德镇"]', 7) ON DUPLICATE KEY UPDATE title='经济的发展:', content='明朝引进原产于南美洲的玉米、甘薯、马铃薯、花生和向日葵等作物。棉纺织业从南方推向北方，苏州是丝织业中心，景德镇是全国制瓷中心。商品经济活跃，出现全国性的商贸城市。', keywords='["玉米", "甘薯", "马铃薯", "南美洲", "棉纺织业", "苏州", "景德镇"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-15-6', 'history-7b', 15, '明朝的统治', 6, '北京城:', '明成祖时修建北京城，1421年迁都北京。北京城有宫城、皇城、内城和外城。紫禁城（今故宫）是北京城的核心，是当时世界上最宏大、最辉煌的皇家建筑群。', '["北京城", "明成祖", "1421年", "紫禁城", "故宫", "宫城", "皇家建筑"]', 7) ON DUPLICATE KEY UPDATE title='北京城:', content='明成祖时修建北京城，1421年迁都北京。北京城有宫城、皇城、内城和外城。紫禁城（今故宫）是北京城的核心，是当时世界上最宏大、最辉煌的皇家建筑群。', keywords='["北京城", "明成祖", "1421年", "紫禁城", "故宫", "宫城", "皇家建筑"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-15-7', 'history-7b', 15, '明朝的统治', 7, '明朝君主专制强化的影响:', '一方面巩固了明王朝的统治，创造了比较安定的政治局面；另一方面皇帝独揽大权，容易形成暴政和腐败，压抑人才，阻碍社会进步。', '["君主专制", "巩固统治", "暴政", "腐败", "压抑人才", "社会进步", "政治局面"]', 7) ON DUPLICATE KEY UPDATE title='明朝君主专制强化的影响:', content='一方面巩固了明王朝的统治，创造了比较安定的政治局面；另一方面皇帝独揽大权，容易形成暴政和腐败，压抑人才，阻碍社会进步。', keywords='["君主专制", "巩固统治", "暴政", "腐败", "压抑人才", "社会进步", "政治局面"]', keyword_count=7;

-- ============================================
-- Lesson 16: 明朝的对外关系 (5个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-16-1', 'history-7b', 16, '明朝的对外关系', 1, '郑和下西洋:', '1405年至1433年，明成祖派郑和七次下西洋，到达亚非30多个国家和地区，最远到达非洲东海岸和红海沿岸。郑和下西洋是世界航海史上的空前壮举，增进了中国与亚非各国的友好往来。', '["郑和", "下西洋", "1405年", "1433年", "明成祖", "非洲东海岸", "红海沿岸"]', 7) ON DUPLICATE KEY UPDATE title='郑和下西洋:', content='1405年至1433年，明成祖派郑和七次下西洋，到达亚非30多个国家和地区，最远到达非洲东海岸和红海沿岸。郑和下西洋是世界航海史上的空前壮举，增进了中国与亚非各国的友好往来。', keywords='["郑和", "下西洋", "1405年", "1433年", "明成祖", "非洲东海岸", "红海沿岸"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-16-2', 'history-7b', 16, '明朝的对外关系', 2, '郑和下西洋的意义:', '郑和下西洋是世界航海史上的空前壮举，比欧洲航海家的远航早半个多世纪。增进了中国与亚非各国的相互了解和友好往来，开创了西太平洋与印度洋之间的亚非海上交通线。', '["航海史", "空前壮举", "亚非各国", "友好往来", "西太平洋", "印度洋", "交通线"]', 7) ON DUPLICATE KEY UPDATE title='郑和下西洋的意义:', content='郑和下西洋是世界航海史上的空前壮举，比欧洲航海家的远航早半个多世纪。增进了中国与亚非各国的相互了解和友好往来，开创了西太平洋与印度洋之间的亚非海上交通线。', keywords='["航海史", "空前壮举", "亚非各国", "友好往来", "西太平洋", "印度洋", "交通线"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-16-3', 'history-7b', 16, '明朝的对外关系', 3, '戚继光抗倭:', '明朝中期，倭寇骚扰我国东南沿海。戚继光组建"戚家军"，在台州九战九捷，平定了浙东地区的倭患。后又进入福建、广东，与其他抗倭将领合作，基本肃清东南沿海的倭寇。', '["戚继光", "抗倭", "戚家军", "台州", "九战九捷", "东南沿海", "倭寇"]', 7) ON DUPLICATE KEY UPDATE title='戚继光抗倭:', content='明朝中期，倭寇骚扰我国东南沿海。戚继光组建"戚家军"，在台州九战九捷，平定了浙东地区的倭患。后又进入福建、广东，与其他抗倭将领合作，基本肃清东南沿海的倭寇。', keywords='["戚继光", "抗倭", "戚家军", "台州", "九战九捷", "东南沿海", "倭寇"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-16-4', 'history-7b', 16, '明朝的对外关系', 4, '葡萄牙攫取澳门居住权:', '1553年，葡萄牙殖民者以晾晒货物为由，攫取了在我国广东澳门的居住权。这是西方殖民者在中国领土上建立据点的开始。', '["葡萄牙", "澳门", "1553年", "居住权", "殖民者", "广东", "据点"]', 7) ON DUPLICATE KEY UPDATE title='葡萄牙攫取澳门居住权:', content='1553年，葡萄牙殖民者以晾晒货物为由，攫取了在我国广东澳门的居住权。这是西方殖民者在中国领土上建立据点的开始。', keywords='["葡萄牙", "澳门", "1553年", "居住权", "殖民者", "广东", "据点"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-16-5', 'history-7b', 16, '明朝的对外关系', 5, '明朝对外关系的变化:', '明朝前期国力强盛，实行积极的对外交往（郑和下西洋）。明朝中后期，海防松弛，出现倭患，对外政策趋向保守，实行海禁政策。', '["前期", "中后期", "海禁", "国力强盛", "对外交往", "海防松弛", "保守"]', 7) ON DUPLICATE KEY UPDATE title='明朝对外关系的变化:', content='明朝前期国力强盛，实行积极的对外交往（郑和下西洋）。明朝中后期，海防松弛，出现倭患，对外政策趋向保守，实行海禁政策。', keywords='["前期", "中后期", "海禁", "国力强盛", "对外交往", "海防松弛", "保守"]', keyword_count=7;

-- ============================================
-- Lesson 17: 明朝的灭亡和清朝的建立 (6个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-17-1', 'history-7b', 17, '明朝的灭亡和清朝的建立', 1, '政治腐败与社会危机:', '明朝中后期，皇帝沉迷享乐，疏于朝政，宦官专权，政治腐败。皇室贵族、宦官、官僚、地主等疯狂兼并土地，赋税沉重，民不聊生，社会矛盾日益尖锐。', '["政治腐败", "宦官专权", "土地兼并", "赋税沉重", "民不聊生", "社会矛盾", "中后期"]', 7) ON DUPLICATE KEY UPDATE title='政治腐败与社会危机:', content='明朝中后期，皇帝沉迷享乐，疏于朝政，宦官专权，政治腐败。皇室贵族、宦官、官僚、地主等疯狂兼并土地，赋税沉重，民不聊生，社会矛盾日益尖锐。', keywords='["政治腐败", "宦官专权", "土地兼并", "赋税沉重", "民不聊生", "社会矛盾", "中后期"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-17-2', 'history-7b', 17, '明朝的灭亡和清朝的建立', 2, '李自成起义:', '明末陕北连年灾荒，李自成率领农民起义军提出"均田免赋"口号，得到广大农民拥护。1644年，李自成攻入北京，明朝末帝崇祯自缢，明朝灭亡。', '["李自成", "均田免赋", "1644年", "北京", "崇祯", "自缢", "明朝灭亡"]', 7) ON DUPLICATE KEY UPDATE title='李自成起义:', content='明末陕北连年灾荒，李自成率领农民起义军提出"均田免赋"口号，得到广大农民拥护。1644年，李自成攻入北京，明朝末帝崇祯自缢，明朝灭亡。', keywords='["李自成", "均田免赋", "1644年", "北京", "崇祯", "自缢", "明朝灭亡"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-17-3', 'history-7b', 17, '明朝的灭亡和清朝的建立', 3, '满洲的兴起:', '明朝后期，活动于我国东北地区的女真族不断发展壮大。1616年，努尔哈赤统一女真各部，建立政权，国号大金，史称后金。', '["满洲", "女真", "努尔哈赤", "1616年", "后金", "东北地区", "统一"]', 7) ON DUPLICATE KEY UPDATE title='满洲的兴起:', content='明朝后期，活动于我国东北地区的女真族不断发展壮大。1616年，努尔哈赤统一女真各部，建立政权，国号大金，史称后金。', keywords='["满洲", "女真", "努尔哈赤", "1616年", "后金", "东北地区", "统一"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-17-4', 'history-7b', 17, '明朝的灭亡和清朝的建立', 4, '清朝的建立:', '1635年，皇太极改族名为满洲。1636年，改国号为清。1644年，清军入关，迁都北京，逐步建立起对全国的统治。', '["皇太极", "满洲", "1636年", "清朝", "清军入关", "1644年", "迁都北京"]', 7) ON DUPLICATE KEY UPDATE title='清朝的建立:', content='1635年，皇太极改族名为满洲。1636年，改国号为清。1644年，清军入关，迁都北京，逐步建立起对全国的统治。', keywords='["皇太极", "满洲", "1636年", "清朝", "清军入关", "1644年", "迁都北京"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-17-5', 'history-7b', 17, '明朝的灭亡和清朝的建立', 5, '明末农民起义爆发的原因:', '政治腐败，宦官专权，土地兼并严重，赋税沉重；陕北连年灾荒，民不聊生；农民起义领袖提出顺应民心的口号，得到广泛响应。', '["政治腐败", "土地兼并", "赋税沉重", "灾荒", "民不聊生", "农民起义", "口号"]', 7) ON DUPLICATE KEY UPDATE title='明末农民起义爆发的原因:', content='政治腐败，宦官专权，土地兼并严重，赋税沉重；陕北连年灾荒，民不聊生；农民起义领袖提出顺应民心的口号，得到广泛响应。', keywords='["政治腐败", "土地兼并", "赋税沉重", "灾荒", "民不聊生", "农民起义", "口号"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-17-6', 'history-7b', 17, '明朝的灭亡和清朝的建立', 6, '明朝灭亡的教训:', '得民心者得天下，失民心者失天下。统治者要勤政爱民，体恤百姓，减轻人民负担，才能维持政权长治久安。', '["得民心", "失民心", "勤政爱民", "体恤百姓", "减轻负担", "长治久安", "教训"]', 7) ON DUPLICATE KEY UPDATE title='明朝灭亡的教训:', content='得民心者得天下，失民心者失天下。统治者要勤政爱民，体恤百姓，减轻人民负担，才能维持政权长治久安。', keywords='["得民心", "失民心", "勤政爱民", "体恤百姓", "减轻负担", "长治久安", "教训"]', keyword_count=7;

-- ============================================
-- Lesson 18: 清朝的边疆治理 (6个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-18-1', 'history-7b', 18, '清朝的边疆治理', 1, '郑成功收复台湾:', '1661年，郑成功率军从金门出发，横渡台湾海峡，于1662年击败荷兰殖民者，收复台湾。郑成功是我国历史上的民族英雄。', '["郑成功", "收复台湾", "1661年", "1662年", "荷兰", "台湾海峡", "民族英雄"]', 7) ON DUPLICATE KEY UPDATE title='郑成功收复台湾:', content='1661年，郑成功率军从金门出发，横渡台湾海峡，于1662年击败荷兰殖民者，收复台湾。郑成功是我国历史上的民族英雄。', keywords='["郑成功", "收复台湾", "1661年", "1662年", "荷兰", "台湾海峡", "民族英雄"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-18-2', 'history-7b', 18, '清朝的边疆治理', 2, '清朝对台湾的管理:', '1683年，清军进入台湾，郑氏军队投降。1684年，清朝设置台湾府，隶属福建省。台湾府的设置，加强了台湾同祖国内地的联系，巩固了祖国的东南海防。', '["1683年", "台湾府", "1684年", "福建省", "东南海防", "内地联系", "郑氏投降"]', 7) ON DUPLICATE KEY UPDATE title='清朝对台湾的管理:', content='1683年，清军进入台湾，郑氏军队投降。1684年，清朝设置台湾府，隶属福建省。台湾府的设置，加强了台湾同祖国内地的联系，巩固了祖国的东南海防。', keywords='["1683年", "台湾府", "1684年", "福建省", "东南海防", "内地联系", "郑氏投降"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-18-3', 'history-7b', 18, '清朝的边疆治理', 3, '册封达赖与班禅:', '顺治帝赐予达赖五世"达赖喇嘛"封号。康熙帝赐予另一位西藏佛教首领"班禅额尔德尼"封号。此后，历代达赖和班禅都必须经过中央政府册封。', '["达赖", "班禅", "顺治帝", "康熙帝", "册封", "达赖喇嘛", "班禅额尔德尼"]', 7) ON DUPLICATE KEY UPDATE title='册封达赖与班禅:', content='顺治帝赐予达赖五世"达赖喇嘛"封号。康熙帝赐予另一位西藏佛教首领"班禅额尔德尼"封号。此后，历代达赖和班禅都必须经过中央政府册封。', keywords='["达赖", "班禅", "顺治帝", "康熙帝", "册封", "达赖喇嘛", "班禅额尔德尼"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-18-4', 'history-7b', 18, '清朝的边疆治理', 4, '驻藏大臣:', '1727年，清朝开始在西藏设置驻藏大臣，监督西藏地方政务。1793年，清朝颁布《钦定藏内善后章程》，明确规定驻藏大臣与达赖、班禅地位平等，共同管理西藏政教事务。', '["驻藏大臣", "1727年", "西藏", "钦定藏内善后章程", "1793年", "达赖", "班禅"]', 7) ON DUPLICATE KEY UPDATE title='驻藏大臣:', content='1727年，清朝开始在西藏设置驻藏大臣，监督西藏地方政务。1793年，清朝颁布《钦定藏内善后章程》，明确规定驻藏大臣与达赖、班禅地位平等，共同管理西藏政教事务。', keywords='["驻藏大臣", "1727年", "西藏", "钦定藏内善后章程", "1793年", "达赖", "班禅"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-18-5', 'history-7b', 18, '清朝的边疆治理', 5, '平定噶尔丹与大小和卓叛乱:', '康熙帝三次率军亲征，平定蒙古族噶尔丹叛乱，稳定了西北部边疆地区。乾隆帝平定回部大小和卓叛乱，设置伊犁将军，管辖包括巴尔喀什湖在内的整个新疆地区。', '["噶尔丹", "康熙帝", "大小和卓", "乾隆帝", "伊犁将军", "新疆", "西北部"]', 7) ON DUPLICATE KEY UPDATE title='平定噶尔丹与大小和卓叛乱:', content='康熙帝三次率军亲征，平定蒙古族噶尔丹叛乱，稳定了西北部边疆地区。乾隆帝平定回部大小和卓叛乱，设置伊犁将军，管辖包括巴尔喀什湖在内的整个新疆地区。', keywords='["噶尔丹", "康熙帝", "大小和卓", "乾隆帝", "伊犁将军", "新疆", "西北部"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-18-6', 'history-7b', 18, '清朝的边疆治理', 6, '土尔扈特部回归:', '1771年，西迁蒙古族土尔扈特部在首领渥巴锡率领下，摆脱沙俄控制，万里东归，返回祖国。土尔扈特部回归为多民族国家的巩固和发展谱写了光辉篇章。', '["土尔扈特部", "渥巴锡", "1771年", "沙俄", "东归", "多民族国家", "回归"]', 7) ON DUPLICATE KEY UPDATE title='土尔扈特部回归:', content='1771年，西迁蒙古族土尔扈特部在首领渥巴锡率领下，摆脱沙俄控制，万里东归，返回祖国。土尔扈特部回归为多民族国家的巩固和发展谱写了光辉篇章。', keywords='["土尔扈特部", "渥巴锡", "1771年", "沙俄", "东归", "多民族国家", "回归"]', keyword_count=7;

-- ============================================
-- Lesson 19: 清朝君主专制的强化 (5个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-19-1', 'history-7b', 19, '清朝君主专制的强化', 1, '军机处的设立:', '雍正年间设立军机处，由皇帝选派亲信大臣组成。军机处是辅助皇帝处理政务的最重要的中枢机构，军政大事完全由皇帝裁决。军机处的设立使君主专制进一步强化。', '["军机处", "雍正", "中枢机构", "皇帝裁决", "亲信大臣", "君主专制", "强化"]', 7) ON DUPLICATE KEY UPDATE title='军机处的设立:', content='雍正年间设立军机处，由皇帝选派亲信大臣组成。军机处是辅助皇帝处理政务的最重要的中枢机构，军政大事完全由皇帝裁决。军机处的设立使君主专制进一步强化。', keywords='["军机处", "雍正", "中枢机构", "皇帝裁决", "亲信大臣", "君主专制", "强化"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-19-2', 'history-7b', 19, '清朝君主专制的强化', 2, '文字狱:', '清朝康熙、雍正、乾隆三朝，从知识分子的文章、诗词中摘取只言片语，加以歪曲解释，制造大批冤狱，称为"文字狱"。文字狱造成社会恐怖，摧残人才，禁锢思想，严重阻碍思想学术的发展。', '["文字狱", "康熙", "雍正", "乾隆", "知识分子", "社会恐怖", "禁锢思想"]', 7) ON DUPLICATE KEY UPDATE title='文字狱:', content='清朝康熙、雍正、乾隆三朝，从知识分子的文章、诗词中摘取只言片语，加以歪曲解释，制造大批冤狱，称为"文字狱"。文字狱造成社会恐怖，摧残人才，禁锢思想，严重阻碍思想学术的发展。', keywords='["文字狱", "康熙", "雍正", "乾隆", "知识分子", "社会恐怖", "禁锢思想"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-19-3', 'history-7b', 19, '清朝君主专制的强化', 3, '文化专制政策:', '清朝提倡尊孔读经，组织人力大规模整理文献和编纂书籍，如《四库全书》。但在编纂过程中，大量收缴和销毁被认为对清朝统治不利的书籍，是文化专制的表现。', '["尊孔读经", "四库全书", "文化专制", "销毁书籍", "编纂", "文献", "统治"]', 7) ON DUPLICATE KEY UPDATE title='文化专制政策:', content='清朝提倡尊孔读经，组织人力大规模整理文献和编纂书籍，如《四库全书》。但在编纂过程中，大量收缴和销毁被认为对清朝统治不利的书籍，是文化专制的表现。', keywords='["尊孔读经", "四库全书", "文化专制", "销毁书籍", "编纂", "文献", "统治"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-19-4', 'history-7b', 19, '清朝君主专制的强化', 4, '闭关锁国政策:', '清朝严格限制对外贸易，只开放广州一处作为对外通商口岸，由广州十三行统一经营管理对外贸易。闭关锁国使中国错失了向西方学习先进技术和思想的机会，逐渐落伍于世界。', '["闭关锁国", "广州", "十三行", "对外贸易", "通商口岸", "西方", "落伍"]', 7) ON DUPLICATE KEY UPDATE title='闭关锁国政策:', content='清朝严格限制对外贸易，只开放广州一处作为对外通商口岸，由广州十三行统一经营管理对外贸易。闭关锁国使中国错失了向西方学习先进技术和思想的机会，逐渐落伍于世界。', keywords='["闭关锁国", "广州", "十三行", "对外贸易", "通商口岸", "西方", "落伍"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-19-5', 'history-7b', 19, '清朝君主专制的强化', 5, '清朝君主专制强化的影响:', '清朝君主专制的极端强化，一方面巩固了统一多民族国家，维持了社会安定；另一方面阻碍了社会进步和科技发展，使中国逐渐落后于世界发展潮流。', '["君主专制", "极端强化", "统一多民族国家", "社会进步", "科技发展", "落后于世界", "潮流"]', 7) ON DUPLICATE KEY UPDATE title='清朝君主专制强化的影响:', content='清朝君主专制的极端强化，一方面巩固了统一多民族国家，维持了社会安定；另一方面阻碍了社会进步和科技发展，使中国逐渐落后于世界发展潮流。', keywords='["君主专制", "极端强化", "统一多民族国家", "社会进步", "科技发展", "落后于世界", "潮流"]', keyword_count=7;

-- ============================================
-- Lesson 20: 明清时期社会经济的发展 (6个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-20-1', 'history-7b', 20, '明清时期社会经济的发展', 1, '农业生产的恢复和发展:', '清初统治者重视农业生产，大力推行垦荒政策，耕地面积不断扩大。改进种植技术，改良新品种，粮食产量大幅提高。经济作物种植面积扩大，形成专业生产区域。', '["垦荒", "耕地面积", "种植技术", "新品种", "粮食产量", "经济作物", "专业生产"]', 7) ON DUPLICATE KEY UPDATE title='农业生产的恢复和发展:', content='清初统治者重视农业生产，大力推行垦荒政策，耕地面积不断扩大。改进种植技术，改良新品种，粮食产量大幅提高。经济作物种植面积扩大，形成专业生产区域。', keywords='["垦荒", "耕地面积", "种植技术", "新品种", "粮食产量", "经济作物", "专业生产"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-20-2', 'history-7b', 20, '明清时期社会经济的发展', 2, '手工业的发展:', '清朝前期丝织业、棉织业、印染业、矿冶业、制瓷业、制糖业、制茶业等手工业都有很大发展。丝织业中心在江宁、苏州、杭州，棉纺织业中心在松江。', '["丝织业", "棉织业", "印染业", "制瓷业", "江宁", "苏州", "松江"]', 7) ON DUPLICATE KEY UPDATE title='手工业的发展:', content='清朝前期丝织业、棉织业、印染业、矿冶业、制瓷业、制糖业、制茶业等手工业都有很大发展。丝织业中心在江宁、苏州、杭州，棉纺织业中心在松江。', keywords='["丝织业", "棉织业", "印染业", "制瓷业", "江宁", "苏州", "松江"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-20-3', 'history-7b', 20, '明清时期社会经济的发展', 3, '商品经济的发展:', '明清时期商品经济进一步发展，商品种类增多，商人资本雄厚，形成晋商、徽商等大商帮。工商业市镇兴起，如吴江县的盛泽镇、湖北的汉口镇等。', '["商品经济", "晋商", "徽商", "商帮", "工商业市镇", "盛泽镇", "汉口镇"]', 7) ON DUPLICATE KEY UPDATE title='商品经济的发展:', content='明清时期商品经济进一步发展，商品种类增多，商人资本雄厚，形成晋商、徽商等大商帮。工商业市镇兴起，如吴江县的盛泽镇、湖北的汉口镇等。', keywords='["商品经济", "晋商", "徽商", "商帮", "工商业市镇", "盛泽镇", "汉口镇"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-20-4', 'history-7b', 20, '明清时期社会经济的发展', 4, '资本主义萌芽:', '明朝中后期，在苏州、松江等地的纺织业中，出现"机户出资、机工出力"的生产方式。机户是早期资本家，机工是早期雇佣工人，他们之间是雇佣与被雇佣的关系，这是资本主义萌芽的表现。', '["资本主义萌芽", "机户", "机工", "雇佣", "纺织业", "苏州", "松江"]', 7) ON DUPLICATE KEY UPDATE title='资本主义萌芽:', content='明朝中后期，在苏州、松江等地的纺织业中，出现"机户出资、机工出力"的生产方式。机户是早期资本家，机工是早期雇佣工人，他们之间是雇佣与被雇佣的关系，这是资本主义萌芽的表现。', keywords='["资本主义萌芽", "机户", "机工", "雇佣", "纺织业", "苏州", "松江"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-20-5', 'history-7b', 20, '明清时期社会经济的发展', 5, '人口的增长:', '明朝鼎盛时期全国人口达到1亿多。康熙时人口1.5亿，乾隆末年发展到3亿，占当时世界总人口的三分之一。人口的快速增长反映了经济的发展和社会的稳定。', '["人口增长", "1亿", "1.5亿", "3亿", "康熙", "乾隆", "世界人口"]', 7) ON DUPLICATE KEY UPDATE title='人口的增长:', content='明朝鼎盛时期全国人口达到1亿多。康熙时人口1.5亿，乾隆末年发展到3亿，占当时世界总人口的三分之一。人口的快速增长反映了经济的发展和社会的稳定。', keywords='["人口增长", "1亿", "1.5亿", "3亿", "康熙", "乾隆", "世界人口"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-20-6', 'history-7b', 20, '明清时期社会经济的发展', 6, '明清经济发展的特点:', '农耕文明高度发达，传统农业、手工业和商业都达到很高水平。但资本主义萌芽发展缓慢，受到封建制度的严重束缚，未能突破自然经济的框架。', '["农耕文明", "资本主义萌芽", "封建制度", "自然经济", "束缚", "手工业", "商业"]', 7) ON DUPLICATE KEY UPDATE title='明清经济发展的特点:', content='农耕文明高度发达，传统农业、手工业和商业都达到很高水平。但资本主义萌芽发展缓慢，受到封建制度的严重束缚，未能突破自然经济的框架。', keywords='["农耕文明", "资本主义萌芽", "封建制度", "自然经济", "束缚", "手工业", "商业"]', keyword_count=7;

-- ============================================
-- Lesson 21: 明清时期的科技与文化 (6个)
-- ============================================
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-21-1', 'history-7b', 21, '明清时期的科技与文化', 1, '李时珍与《本草纲目》:', '明朝医药学家李时珍历时27年编成《本草纲目》，全书收录药物1800多种，药方11000多个，总结了我国古代药物学成就，被誉为"东方医药巨典"。', '["李时珍", "本草纲目", "医药学家", "药物", "药方", "药物学", "东方医药巨典"]', 7) ON DUPLICATE KEY UPDATE title='李时珍与《本草纲目》:', content='明朝医药学家李时珍历时27年编成《本草纲目》，全书收录药物1800多种，药方11000多个，总结了我国古代药物学成就，被誉为"东方医药巨典"。', keywords='["李时珍", "本草纲目", "医药学家", "药物", "药方", "药物学", "东方医药巨典"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-21-2', 'history-7b', 21, '明清时期的科技与文化', 2, '宋应星与《天工开物》:', '明朝科学家宋应星编写《天工开物》，全面系统地记述了中国古代农业和手工业的生产技术和经验，被誉为"中国17世纪的工艺百科全书"。', '["宋应星", "天工开物", "科学家", "农业", "手工业", "生产技术", "工艺百科全书"]', 7) ON DUPLICATE KEY UPDATE title='宋应星与《天工开物》:', content='明朝科学家宋应星编写《天工开物》，全面系统地记述了中国古代农业和手工业的生产技术和经验，被誉为"中国17世纪的工艺百科全书"。', keywords='["宋应星", "天工开物", "科学家", "农业", "手工业", "生产技术", "工艺百科全书"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-21-3', 'history-7b', 21, '明清时期的科技与文化', 3, '徐光启与《农政全书》:', '明朝科学家徐光启编写《农政全书》，是一部有关国计民生的科技名著，全面总结了我国古代农业生产的先进经验和技术革新，还介绍了欧洲的水利技术。', '["徐光启", "农政全书", "科学家", "国计民生", "农业", "欧洲", "水利技术"]', 7) ON DUPLICATE KEY UPDATE title='徐光启与《农政全书》:', content='明朝科学家徐光启编写《农政全书》，是一部有关国计民生的科技名著，全面总结了我国古代农业生产的先进经验和技术革新，还介绍了欧洲的水利技术。', keywords='["徐光启", "农政全书", "科学家", "国计民生", "农业", "欧洲", "水利技术"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-21-4', 'history-7b', 21, '明清时期的科技与文化', 4, '明朝的长城与北京城:', '明长城东起鸭绿江边，西至嘉峪关，总长万余里，是世界奇迹之一。明朝北京城有宫城、皇城、内城和外城，紫禁城是世界建筑之林的瑰宝。', '["明长城", "鸭绿江", "嘉峪关", "北京城", "紫禁城", "世界奇迹", "建筑瑰宝"]', 7) ON DUPLICATE KEY UPDATE title='明朝的长城与北京城:', content='明长城东起鸭绿江边，西至嘉峪关，总长万余里，是世界奇迹之一。明朝北京城有宫城、皇城、内城和外城，紫禁城是世界建筑之林的瑰宝。', keywords='["明长城", "鸭绿江", "嘉峪关", "北京城", "紫禁城", "世界奇迹", "建筑瑰宝"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-21-5', 'history-7b', 21, '明清时期的科技与文化', 5, '明清小说:', '明清时期小说创作繁荣。罗贯中《三国演义》是我国最早的长篇历史小说。施耐庵《水浒传》是第一部以农民起义为题材的长篇小说。吴承恩《西游记》是浪漫主义长篇神话小说。曹雪芹《红楼梦》是古典小说的高峰。', '["三国演义", "水浒传", "西游记", "红楼梦", "罗贯中", "曹雪芹", "小说"]', 7) ON DUPLICATE KEY UPDATE title='明清小说:', content='明清时期小说创作繁荣。罗贯中《三国演义》是我国最早的长篇历史小说。施耐庵《水浒传》是第一部以农民起义为题材的长篇小说。吴承恩《西游记》是浪漫主义长篇神话小说。曹雪芹《红楼梦》是古典小说的高峰。', keywords='["三国演义", "水浒传", "西游记", "红楼梦", "罗贯中", "曹雪芹", "小说"]', keyword_count=7;
INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) VALUES ('history-7b-21-6', 'history-7b', 21, '明清时期的科技与文化', 6, '昆曲与京剧:', '昆曲原是流行于苏州昆山一带的昆山腔，明朝时经改良成为一个全国性的剧种，代表作有汤显祖的《牡丹亭》。清朝中后期，京剧形成并逐渐成为最主要的剧种，被称为"国粹"。', '["昆曲", "昆山腔", "京剧", "汤显祖", "牡丹亭", "国粹", "剧种"]', 7) ON DUPLICATE KEY UPDATE title='昆曲与京剧:', content='昆曲原是流行于苏州昆山一带的昆山腔，明朝时经改良成为一个全国性的剧种，代表作有汤显祖的《牡丹亭》。清朝中后期，京剧形成并逐渐成为最主要的剧种，被称为"国粹"。', keywords='["昆曲", "昆山腔", "京剧", "汤显祖", "牡丹亭", "国粹", "剧种"]', keyword_count=7;

-- 更新历史七年级下册知识点总数
INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, source_pdf, total_points) VALUES ('history-7b', 'history', '7', '下册', '历史七年级下册知识提纲', '历史七年级下册知识提纲.pdf', 127) ON DUPLICATE KEY UPDATE title='历史七年级下册知识提纲', source_pdf='历史七年级下册知识提纲.pdf', total_points=127;
