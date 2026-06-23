#!/usr/bin/env python3
"""生成学习闯关数据SQL脚本"""

import json

# 七年级上册数据
textbooks = [
    {"book_id": "7a", "name": "七年级上册", "grade_id": "7", "subject_id": "chinese", "publisher": "人民教育出版社", "semester": "上册"},
    {"book_id": "7b", "name": "七年级下册", "grade_id": "7", "subject_id": "chinese", "publisher": "人民教育出版社", "semester": "下册"},
]

units_7a = [
    {"unit_id": "u1", "book_id": "7a", "name": "第一单元：四季美景", "unit_order": 1},
    {"unit_id": "u2", "book_id": "7a", "name": "第二单元：至爱亲情", "unit_order": 2},
    {"unit_id": "u3", "book_id": "7a", "name": "第三单元：学习生活", "unit_order": 3},
    {"unit_id": "u4", "book_id": "7a", "name": "第四单元：人生之舟", "unit_order": 4},
    {"unit_id": "u5", "book_id": "7a", "name": "第五单元：动物与人", "unit_order": 5},
    {"unit_id": "u6", "book_id": "7a", "name": "第六单元：想象之翼", "unit_order": 6},
]

units_7b = [
    {"unit_id": "u1", "book_id": "7b", "name": "第一单元：杰出人物", "unit_order": 1},
    {"unit_id": "u2", "book_id": "7b", "name": "第二单元：家国情怀", "unit_order": 2},
    {"unit_id": "u3", "book_id": "7b", "name": "第三单元：凡人小事", "unit_order": 3},
    {"unit_id": "u4", "book_id": "7b", "name": "第四单元：中华美德", "unit_order": 4},
    {"unit_id": "u5", "book_id": "7b", "name": "第五单元：生活哲理", "unit_order": 5},
    {"unit_id": "u6", "book_id": "7b", "name": "第六单元：科幻探险", "unit_order": 6},
]

lessons_7a = [
    {"lesson_id": "7a-u1-1", "title": "春", "author": "朱自清", "lesson_type": 1, "unit_id": "u1", "book_id": "7a", "description": "描绘了春天的美好景象，表达了对春天的热爱和赞美。"},
    {"lesson_id": "7a-u1-2", "title": "济南的冬天", "author": "老舍", "lesson_type": 1, "unit_id": "u1", "book_id": "7a", "description": "描绘了济南冬天温晴的特点，表达了对济南冬天的喜爱。"},
    {"lesson_id": "7a-u1-3", "title": "雨的四季", "author": "刘湛秋", "lesson_type": 1, "unit_id": "u1", "book_id": "7a", "description": "描绘了春夏秋冬四季雨的不同特点，表达了对雨的喜爱。"},
    {"lesson_id": "7a-u1-4", "title": "古代诗歌四首", "author": "曹操/王湾/李白/马致远", "lesson_type": 2, "unit_id": "u1", "book_id": "7a", "description": "《观沧海》《次北固山下》《闻王昌龄左迁龙标遥有此寄》《天净沙·秋思》"},
    {"lesson_id": "7a-u2-1", "title": "秋天的怀念", "author": "史铁生", "lesson_type": 1, "unit_id": "u2", "book_id": "7a", "description": "回忆母亲在自己双腿瘫痪后对自己的关爱，表达了对母亲深深的怀念和愧疚。"},
    {"lesson_id": "7a-u2-2", "title": "散步", "author": "莫怀戚", "lesson_type": 1, "unit_id": "u2", "book_id": "7a", "description": "记叙了一家三代人散步的平凡小事，表现了尊老爱幼的传统美德。"},
    {"lesson_id": "7a-u2-3", "title": "散文诗二首", "author": "泰戈尔/冰心", "lesson_type": 1, "unit_id": "u2", "book_id": "7a", "description": "《金色花》《荷叶·母亲》"},
    {"lesson_id": "7a-u2-4", "title": "《世说新语》二则", "author": "刘义庆", "lesson_type": 2, "unit_id": "u2", "book_id": "7a", "description": "《咏雪》《陈太丘与友期行》"},
    {"lesson_id": "7a-u3-1", "title": "从百草园到三味书屋", "author": "鲁迅", "lesson_type": 1, "unit_id": "u3", "book_id": "7a", "description": "回忆了童年在百草园的快乐生活和在三味书屋的读书经历。"},
    {"lesson_id": "7a-u3-2", "title": "往事依依", "author": "于漪", "lesson_type": 1, "unit_id": "u3", "book_id": "7a", "description": "回忆了少年时代读书生活的往事，表达了对读书的热爱。"},
    {"lesson_id": "7a-u3-3", "title": "再塑生命的人", "author": "海伦·凯勒", "lesson_type": 1, "unit_id": "u3", "book_id": "7a", "description": "回忆了莎莉文老师教自己认识事物的过程，表达了对老师的感激。"},
    {"lesson_id": "7a-u3-4", "title": "《论语》十二章", "author": "孔子及其弟子", "lesson_type": 2, "unit_id": "u3", "book_id": "7a", "description": "选自《论语》，记录了孔子及其弟子关于学习、修身、处世的言论。"},
    {"lesson_id": "7a-u4-1", "title": "纪念白求恩", "author": "毛泽东", "lesson_type": 1, "unit_id": "u4", "book_id": "7a", "description": "赞扬了白求恩同志毫不利己专门利人的精神，号召全党学习白求恩精神。"},
    {"lesson_id": "7a-u4-2", "title": "回忆我的母亲", "author": "朱德", "lesson_type": 1, "unit_id": "u4", "book_id": "7a", "description": "回忆了母亲勤劳的一生，表达了对母亲深深的敬爱和怀念。"},
    {"lesson_id": "7a-u4-3", "title": "梅岭三章", "author": "陈毅", "lesson_type": 1, "unit_id": "u4", "book_id": "7a", "description": "陈毅在梅岭被围困时所作的三首诗，表现了革命者视死如归的英雄气概。"},
    {"lesson_id": "7a-u4-4", "title": "诫子书", "author": "诸葛亮", "lesson_type": 2, "unit_id": "u4", "book_id": "7a", "description": "诸葛亮写给儿子的家书，告诫儿子要修身养性、勤学立志。"},
    {"lesson_id": "7a-u5-1", "title": "猫", "author": "郑振铎", "lesson_type": 1, "unit_id": "u5", "book_id": "7a", "description": "通过三次养猫的经历，表达了对弱小者的同情和对生命的尊重。"},
    {"lesson_id": "7a-u5-2", "title": "我的白鸽", "author": "陈忠实", "lesson_type": 1, "unit_id": "u5", "book_id": "7a", "description": "描写了白鸽的成长过程，表达了对生命的关爱和对和平的向往。"},
    {"lesson_id": "7a-u5-3", "title": "大雁归来", "author": "利奥波德", "lesson_type": 1, "unit_id": "u5", "book_id": "7a", "description": "描写了大雁迁徙的情景，表达了对野生动物的喜爱和对自然的敬畏。"},
    {"lesson_id": "7a-u5-4", "title": "狼", "author": "蒲松龄", "lesson_type": 2, "unit_id": "u5", "book_id": "7a", "description": "描写了屠户与狼斗智斗勇的故事，揭示了狼贪婪凶残的本性。"},
    {"lesson_id": "7a-u6-1", "title": "小圣施威降大圣", "author": "吴承恩", "lesson_type": 2, "unit_id": "u6", "book_id": "7a", "description": "选自《西游记》，描写了二郎神与孙悟空斗法的故事。"},
    {"lesson_id": "7a-u6-2", "title": "皇帝的新装", "author": "安徒生", "lesson_type": 1, "unit_id": "u6", "book_id": "7a", "description": "讲述了一个皇帝被两个骗子欺骗，赤身裸体游行的故事，讽刺了虚伪和愚蠢。"},
    {"lesson_id": "7a-u6-3", "title": "女娲造人", "author": "袁珂", "lesson_type": 1, "unit_id": "u6", "book_id": "7a", "description": "根据中国古代神话改编，讲述了女娲创造人类的故事。"},
    {"lesson_id": "7a-u6-4", "title": "寓言四则", "author": "《伊索寓言》/《吕氏春秋》/《列子》", "lesson_type": 2, "unit_id": "u6", "book_id": "7a", "description": "《赫耳墨斯和雕像者》《蚊子和狮子》《穿井得一人》《杞人忧天》"},
]

lessons_7b = [
    {"lesson_id": "7b-u1-1", "title": "邓稼先", "author": "杨振宁", "lesson_type": 1, "unit_id": "u1", "book_id": "7b", "description": "介绍了"两弹一星"元勋邓稼先的生平事迹，赞扬了他的爱国精神和奉献精神。"},
    {"lesson_id": "7b-u1-2", "title": "说和做——记闻一多先生言行片段", "author": "臧克家", "lesson_type": 1, "unit_id": "u1", "book_id": "7b", "description": "通过具体事例展现了闻一多先生作为学者和革命家的两种不同形象。"},
    {"lesson_id": "7b-u1-3", "title": "列夫·托尔斯泰", "author": "茨威格", "lesson_type": 1, "unit_id": "u1", "book_id": "7b", "description": "描绘了托尔斯泰的外貌特征，展现了他深邃的精神世界。"},
    {"lesson_id": "7b-u1-4", "title": "孙权劝学", "author": "《资治通鉴》", "lesson_type": 2, "unit_id": "u1", "book_id": "7b", "description": "讲述了孙权劝说吕蒙学习，吕蒙学有所成的故事。"},
    {"lesson_id": "7b-u2-1", "title": "黄河颂", "author": "光未然", "lesson_type": 1, "unit_id": "u2", "book_id": "7b", "description": "以豪迈的笔触歌颂了黄河的雄伟气势，表达了对中华民族的热爱。"},
    {"lesson_id": "7b-u2-2", "title": "老山界", "author": "陆定一", "lesson_type": 1, "unit_id": "u2", "book_id": "7b", "description": "记叙了红军长征途中翻越老山界的经过，表现了红军不怕困难的革命精神。"},
    {"lesson_id": "7b-u2-3", "title": "谁是最可爱的人", "author": "魏巍", "lesson_type": 1, "unit_id": "u2", "book_id": "7b", "description": "通过三个典型事例，热情歌颂了志愿军战士的革命英雄主义精神。"},
    {"lesson_id": "7b-u2-4", "title": "土地的誓言", "author": "端木蕻良", "lesson_type": 1, "unit_id": "u2", "book_id": "7b", "description": "表达了作者对故乡土地深深的眷恋和对侵略者的愤恨。"},
    {"lesson_id": "7b-u2-5", "title": "木兰诗", "author": "北朝民歌", "lesson_type": 2, "unit_id": "u2", "book_id": "7b", "description": "叙述了木兰女扮男装、代父从军的故事，表现了木兰的勇敢和孝顺。"},
    {"lesson_id": "7b-u3-1", "title": "阿长与《山海经》", "author": "鲁迅", "lesson_type": 1, "unit_id": "u3", "book_id": "7b", "description": "回忆了保姆阿长，特别是她为"我"买来《山海经》的往事，表达了对普通劳动妇女的怀念。"},
    {"lesson_id": "7b-u3-2", "title": "山地回忆", "author": "孙犁", "lesson_type": 1, "unit_id": "u3", "book_id": "7b", "description": "回忆了抗日战争时期在山区的一段生活，表现了军民鱼水情。"},
    {"lesson_id": "7b-u3-3", "title": "台阶", "author": "李森祥", "lesson_type": 1, "unit_id": "u3", "book_id": "7b", "description": "通过父亲建造高台阶新屋的故事，表现了中国农民勤劳坚韧的品格。"},
    {"lesson_id": "7b-u3-4", "title": "卖油翁", "author": "欧阳修", "lesson_type": 2, "unit_id": "u3", "book_id": "7b", "description": "通过卖油翁酌油的故事，说明了熟能生巧的道理。"},
    {"lesson_id": "7b-u4-1", "title": "驿路梨花", "author": "彭荆风", "lesson_type": 1, "unit_id": "u4", "book_id": "7b", "description": "通过寻找小茅屋主人的故事，歌颂了雷锋精神和助人为乐的美德。"},
    {"lesson_id": "7b-u4-2", "title": "青春之光", "author": "祝红蕾", "lesson_type": 1, "unit_id": "u4", "book_id": "7b", "description": "歌颂了新时代青年的奋斗精神和青春风采。"},
    {"lesson_id": "7b-u4-3", "title": "有为有不为", "author": "季羡林", "lesson_type": 1, "unit_id": "u4", "book_id": "7b", "description": "论述了做人应该有所为有所不为的道理，表达了作者的处世哲学。"},
    {"lesson_id": "7b-u4-4", "title": "短文两篇", "author": "刘禹锡/周敦颐", "lesson_type": 2, "unit_id": "u4", "book_id": "7b", "description": "《陋室铭》《爱莲说》"},
    {"lesson_id": "7b-u5-1", "title": "井冈翠竹", "author": "袁鹰", "lesson_type": 1, "unit_id": "u5", "book_id": "7b", "description": "通过对井冈山翠竹的描写，歌颂了井冈山人民的革命精神。"},
    {"lesson_id": "7b-u5-2", "title": "紫藤萝瀑布", "author": "宗璞", "lesson_type": 1, "unit_id": "u5", "book_id": "7b", "description": "通过对紫藤萝花的描写，表达了对生命的感悟和对生活的热爱。"},
    {"lesson_id": "7b-u5-3", "title": "外国诗二首", "author": "普希金/弗罗斯特", "lesson_type": 1, "unit_id": "u5", "book_id": "7b", "description": "《假如生活欺骗了你》《未选择的路》"},
    {"lesson_id": "7b-u5-4", "title": "古代诗歌五首", "author": "陈子昂/杜甫/王安石/陆游/龚自珍", "lesson_type": 2, "unit_id": "u5", "book_id": "7b", "description": "《登幽州台歌》《望岳》《登飞来峰》《游山西村》《己亥杂诗》"},
    {"lesson_id": "7b-u6-1", "title": "太空一日", "author": "杨利伟", "lesson_type": 1, "unit_id": "u6", "book_id": "7b", "description": "记叙了中国首位航天员杨利伟乘坐神舟五号飞船进入太空的经历。"},
    {"lesson_id": "7b-u6-2", "title": ""蛟龙"探海", "author": "许晨", "lesson_type": 1, "unit_id": "u6", "book_id": "7b", "description": "介绍了"蛟龙号"载人潜水器深海探测的故事，展现了中国的深海科技实力。"},
    {"lesson_id": "7b-u6-3", "title": "带上她的眼睛", "author": "刘慈欣", "lesson_type": 1, "unit_id": "u6", "book_id": "7b", "description": "科幻小说，讲述了"我"带着一位被困地心的女宇航员的"眼睛"去旅行的故事。"},
    {"lesson_id": "7b-u6-4", "title": "活板", "author": "沈括", "lesson_type": 2, "unit_id": "u6", "book_id": "7b", "description": "介绍了毕昇发明的活字印刷术，是中国古代四大发明之一。"},
]

questions_7a = [
    # 春
    {"qid": "7a-u1-1-q1", "lid": "7a-u1-1", "type": 1, "content": "《春》的作者是哪位现代著名散文家？", "options": json.dumps(["老舍", "朱自清", "鲁迅", "巴金"], ensure_ascii=False), "answer": "朱自清", "explanation": "《春》是现代著名散文家朱自清的经典作品，创作于1933年。"},
    {"qid": "7a-u1-1-q2", "lid": "7a-u1-1", "type": 2, "content": "盼望着，盼望着，东风来了，_________。", "answer": "春天的脚步近了", "explanation": "这是文章开头的经典句子，运用反复修辞表达了作者对春天的急切盼望。"},
    {"qid": "7a-u1-1-q3", "lid": "7a-u1-1", "type": 1, "content": "作者把春天比作"刚落地的娃娃""小姑娘""健壮的青年"，主要运用的修辞手法是？", "options": json.dumps(["排比和拟人", "比喻和排比", "夸张和比喻", "对比和拟人"], ensure_ascii=False), "answer": "比喻和排比", "explanation": "作者用三个比喻构成排比，从不同角度赞美春天的"新""美""力"。"},
    {"qid": "7a-u1-1-q4", "lid": "7a-u1-1", "type": 2, "content": "小草偷偷地从土里_________，嫩嫩的，绿绿的。", "answer": "钻出来", "explanation": ""钻"字生动地写出了小草顽强不屈的生命力。"},
    {"qid": "7a-u1-1-q5", "lid": "7a-u1-1", "type": 1, "content": "下列对课文内容理解不正确的一项是？", "options": json.dumps(["文章描绘了春草图、春花图、春风图、春雨图、迎春图五幅画面", ""红的像火，粉的像霞，白的像雪"描写的是春花的颜色", ""吹面不寒杨柳风"出自志南和尚的《绝句》", "文章表达了对冬天的留恋之情"], ensure_ascii=False), "answer": "文章表达了对冬天的留恋之情", "explanation": "文章表达的是对春天的热爱和赞美，而非对冬天的留恋。"},
    # 济南的冬天
    {"qid": "7a-u1-2-q1", "lid": "7a-u1-2", "type": 1, "content": "《济南的冬天》的作者老舍，原名是什么？", "options": json.dumps(["周树人", "舒庆春", "沈德鸿", "李尧棠"], ensure_ascii=False), "answer": "舒庆春", "explanation": "老舍，原名舒庆春，字舍予，北京人，现代著名作家。"},
    {"qid": "7a-u1-2-q2", "lid": "7a-u1-2", "type": 2, "content": "济南的冬天是_________的。", "answer": "温晴", "explanation": ""温晴"是济南冬天最突出的特点，也是全文描写的中心。"},
    {"qid": "7a-u1-2-q3", "lid": "7a-u1-2", "type": 1, "content": "作者把济南比作什么，来表现其温暖安适的特点？", "options": json.dumps(["摇篮", "小摇篮", "母亲", "婴儿"], ensure_ascii=False), "answer": "小摇篮", "explanation": "作者把济南四周的小山比作"小摇篮"，生动形象地写出了济南的地形特点和温暖安适的环境。"},
    {"qid": "7a-u1-2-q4", "lid": "7a-u1-2", "type": 2, "content": "天儿越晴，水藻越绿，就凭这些绿的精神，水也_________。", "answer": "不忍得冻上", "explanation": "运用拟人手法，写出了济南冬天水的温柔多情。"},
    {"qid": "7a-u1-2-q5", "lid": "7a-u1-2", "type": 1, "content": "下列对课文理解正确的一项是？", "options": json.dumps(["济南的冬天是寒冷的", "作者认为济南的冬天是响晴的", "文章主要描写了济南的雪景", "作者对济南的冬天没有特别的感情"], ensure_ascii=False), "answer": "作者认为济南的冬天是响晴的", "explanation": "文章开篇即说"济南的冬天是响晴的"，全文围绕这一特点展开描写。"},
    # 雨的四季
    {"qid": "7a-u1-3-q1", "lid": "7a-u1-3", "type": 1, "content": "《雨的四季》中，作者认为夏天的雨有什么特点？", "options": json.dumps(["温柔而娇媚", "热烈而粗犷", "端庄而沉思", "自然而平静"], ensure_ascii=False), "answer": "热烈而粗犷", "explanation": "作者用"热烈而粗犷"来形容夏雨，突出夏雨来得急、去得快的特点。"},
    {"qid": "7a-u1-3-q2", "lid": "7a-u1-3", "type": 2, "content": "春雨的特点是_________而_________。", "answer": "温柔 娇媚", "explanation": "作者用"温柔而娇媚"来形容春雨，写出了春雨细柔、滋润万物的特点。"},
    {"qid": "7a-u1-3-q3", "lid": "7a-u1-3", "type": 1, "content": "下列对课文内容理解不正确的一项是？", "options": json.dumps(["作者喜欢雨，因为雨给他的生命带来活力", "秋雨的特点是"端庄而沉思"", "冬雨的特点是"自然而平静"", "作者只喜欢春天的雨"], ensure_ascii=False), "answer": "作者只喜欢春天的雨", "explanation": "作者喜爱四季的雨，不同季节的雨有不同的美。"},
    {"qid": "7a-u1-3-q4", "lid": "7a-u1-3", "type": 2, "content": "雨，似乎也像_________，降临在探索者的心头。", "answer": "出嫁生了孩子的妇人", "explanation": "作者用比喻手法写出了秋雨的成熟稳重。"},
    # 古代诗歌四首
    {"qid": "7a-u1-4-q1", "lid": "7a-u1-4", "type": 4, "content": "请默写出下句", "answer": "水何澹澹，山岛竦峙。", "explanation": "出自曹操《观沧海》，描写大海的壮阔景象。", "prev": "东临碣石，以观沧海。", "next": "水何澹澹，山岛竦峙。"},
    {"qid": "7a-u1-4-q2", "lid": "7a-u1-4", "type": 4, "content": "请默写出下句", "answer": "海日生残夜，江春入旧年。", "explanation": "出自王湾《次北固山下》，蕴含新旧交替的哲理。", "prev": "潮平两岸阔，风正一帆悬。", "next": "海日生残夜，江春入旧年。"},
    {"qid": "7a-u1-4-q3", "lid": "7a-u1-4", "type": 1, "content": ""我寄愁心与明月，随君直到夜郎西"表达了诗人怎样的情感？", "options": json.dumps(["对朋友的思念与担忧", "对故乡的思念", "对美景的赞美", "对功名的渴望"], ensure_ascii=False), "answer": "对朋友的思念与担忧", "explanation": "李白得知王昌龄被贬，写下此诗表达对友人的深切关怀。"},
    {"qid": "7a-u1-4-q4", "lid": "7a-u1-4", "type": 4, "content": "请默写出下句", "answer": "夕阳西下，断肠人在天涯。", "explanation": "出自马致远《天净沙·秋思》，被誉为"秋思之祖"。", "prev": "枯藤老树昏鸦，小桥流水人家，古道西风瘦马。", "next": "夕阳西下，断肠人在天涯。"},
    {"qid": "7a-u1-4-q5", "lid": "7a-u1-4", "type": 1, "content": "《观沧海》的作者是？", "options": json.dumps(["刘备", "孙权", "曹操", "诸葛亮"], ensure_ascii=False), "answer": "曹操", "explanation": "《观沧海》是东汉末年政治家、军事家、诗人曹操的名作。"},
    {"qid": "7a-u1-4-q6", "lid": "7a-u1-4", "type": 4, "content": "请默写出下句", "answer": "我寄愁心与明月，随君直到夜郎西。", "explanation": "出自李白《闻王昌龄左迁龙标遥有此寄》。", "prev": "杨花落尽子规啼，闻道龙标过五溪。", "next": "我寄愁心与明月，随君直到夜郎西。"},
    # 秋天的怀念
    {"qid": "7a-u2-1-q1", "lid": "7a-u2-1", "type": 1, "content": "《秋天的怀念》的作者史铁生，在文中回忆的是谁？", "options": json.dumps(["父亲", "母亲", "奶奶", "姐姐"], ensure_ascii=False), "answer": "母亲", "explanation": "文章回忆了母亲在自己双腿瘫痪后默默付出的伟大母爱。"},
    {"qid": "7a-u2-1-q2", "lid": "7a-u2-1", "type": 2, "content": "母亲扑过来抓住我的手，忍住哭声说："咱娘儿俩在一块儿，_________。"", "answer": "好好儿活，好好儿活", "explanation": ""好好儿活"是全文的关键语句，体现了母亲对儿子的期望和生命的坚韧。"},
    {"qid": "7a-u2-1-q3", "lid": "7a-u2-1", "type": 1, "content": "文章标题"秋天的怀念"中，"秋天"有什么含义？", "options": json.dumps(["只指故事发生的季节", "象征作者生命的成熟与对母亲的怀念", "暗示天气变冷", "与春天的希望形成对比"], ensure_ascii=False), "answer": "象征作者生命的成熟与对母亲的怀念", "explanation": ""秋天"既指母亲去世的季节，也象征着作者在经历磨难后的生命成熟。"},
    {"qid": "7a-u2-1-q4", "lid": "7a-u2-1", "type": 2, "content": "黄色的花淡雅，白色的花高洁，紫红色的花热烈而深沉，_________。", "answer": "泼泼洒洒，秋风中正开得烂漫", "explanation": "作者借菊花描写，表达了对母亲的怀念和对生命的领悟。"},
    {"qid": "7a-u2-1-q5", "lid": "7a-u2-1", "type": 1, "content": "下列对课文理解不正确的一项是？", "options": json.dumps(["文章表达了对母亲深深的怀念和愧疚", ""我"双腿瘫痪后脾气变得暴躁", "母亲一直隐瞒自己的病情", "作者认为母亲不理解自己"], ensure_ascii=False), "answer": "作者认为母亲不理解自己", "explanation": "母亲非常理解儿子，小心翼翼地呵护着儿子脆弱的内心。"},
    # 散步
    {"qid": "7a-u2-2-q1", "lid": "7a-u2-2", "type": 1, "content": "《散步》一文中，走大路还是走小路的分歧发生在谁之间？", "options": json.dumps(["夫妻之间", "母子之间", "祖孙之间", "父子之间"], ensure_ascii=False), "answer": "祖孙之间", "explanation": "母亲想走大路，儿子想走小路，体现了老一辈和晚辈的不同需求。"},
    {"qid": "7a-u2-2-q2", "lid": "7a-u2-2", "type": 2, "content": "但我和妻子都是慢慢地，稳稳地，走得很仔细，好像我背上的同她背上的加起来，就是_________。", "answer": "整个世界", "explanation": ""整个世界"形象地说明了中年一代肩负的责任——上有老下有小。"},
    {"qid": "7a-u2-2-q3", "lid": "7a-u2-2", "type": 1, "content": "文章的主题是？", "options": json.dumps(["描写春天的美景", "表现尊老爱幼的传统美德", "批评现代社会的人际关系", "探讨人生的意义"], ensure_ascii=False), "answer": "表现尊老爱幼的传统美德", "explanation": "文章通过一家三代散步的小事，表现了中华民族尊老爱幼的传统美德。"},
    {"qid": "7a-u2-2-q4", "lid": "7a-u2-2", "type": 2, "content": "我的母亲虽然高大，然而很瘦，_________。", "answer": "自然不算重", "explanation": "作者通过对比，写出了照顾老小的责任感。"},
    # 散文诗二首
    {"qid": "7a-u2-3-q1", "lid": "7a-u2-3", "type": 1, "content": "《金色花》的作者是？", "options": json.dumps(["冰心", "泰戈尔", "鲁迅", "老舍"], ensure_ascii=False), "answer": "泰戈尔", "explanation": "《金色花》是印度诗人泰戈尔的作品，表达了对母亲的依恋。"},
    {"qid": "7a-u2-3-q2", "lid": "7a-u2-3", "type": 1, "content": "《荷叶·母亲》中，作者把母亲比作什么？", "options": json.dumps(["荷花", "荷叶", "红莲", "白莲"], ensure_ascii=False), "answer": "荷叶", "explanation": "作者借雨中荷叶庇护红莲的景象，联想到母亲对子女的呵护。"},
    {"qid": "7a-u2-3-q3", "lid": "7a-u2-3", "type": 2, "content": "母亲啊！你是_________，我是红莲，心中的雨点来了，除了你，谁是我在无遮拦天空下的荫蔽？", "answer": "荷叶", "explanation": "运用比喻手法，表达了母亲对子女的庇护之情。"},
    {"qid": "7a-u2-3-q4", "lid": "7a-u2-3", "type": 1, "content": "《金色花》中，孩子变成金色花后做了哪些事？", "options": json.dumps(["只在枝头跳舞", "在母亲祷告时散发香气，在母亲读书时投影", "到处飞来飞去", "帮助母亲做家务"], ensure_ascii=False), "answer": "在母亲祷告时散发香气，在母亲读书时投影", "explanation": "孩子变成金色花，默默地陪伴着母亲，表达了对母亲的依恋和爱。"},
    # 世说新语二则
    {"qid": "7a-u2-4-q1", "lid": "7a-u2-4", "type": 4, "content": "请默写出下句", "answer": "俄而雪骤，公欣然曰："白雪纷纷何所似？"", "explanation": "出自《咏雪》，描写了谢太傅与儿女讨论雪景的雅事。", "prev": "谢太傅寒雪日内集，与儿女讲论文义。", "next": "俄而雪骤，公欣然曰："白雪纷纷何所似？""},
    {"qid": "7a-u2-4-q2", "lid": "7a-u2-4", "type": 1, "content": ""未若柳絮因风起"是谁说的？", "options": json.dumps(["谢太傅", "胡儿", "谢道韫", "陈太丘"], ensure_ascii=False), "answer": "谢道韫", "explanation": "谢道韫用"柳絮因风起"比喻雪花，被誉为"咏絮之才"。"},
    {"qid": "7a-u2-4-q3", "lid": "7a-u2-4", "type": 4, "content": "请默写出下句", "answer": "元方时年七岁，门外戏。", "explanation": "出自《陈太丘与友期行》，交代了元方的年龄和当时的情境。", "prev": "陈太丘与友期行，期日中。过中不至，太丘舍去，去后乃至。", "next": "元方时年七岁，门外戏。"},
    {"qid": "7a-u2-4-q4", "lid": "7a-u2-4", "type": 1, "content": "《陈太丘与友期行》中，元方反驳友人的两个依据是什么？", "options": json.dumps(["友人不守信、对子骂父", "友人迟到、态度傲慢", "友人不请自来、言语粗鲁", "友人失信、不讲礼貌"], ensure_ascii=False), "answer": "友人不守信、对子骂父", "explanation": "元方指出友人"日中不至，则是无信；对子骂父，则是无礼"。"},
    {"qid": "7a-u2-4-q5", "lid": "7a-u2-4", "type": 2, "content": "兄子胡儿曰："撒盐空中差可拟。"兄女曰："_________。"", "answer": "未若柳絮因风起", "explanation": ""咏絮之才"的典故即来源于此。"},
    # 从百草园到三味书屋
    {"qid": "7a-u3-1-q1", "lid": "7a-u3-1", "type": 1, "content": "《从百草园到三味书屋》的作者鲁迅，原名是？", "options": json.dumps(["周作人", "周树人", "周建人", "沈从文"], ensure_ascii=False), "answer": "周树人", "explanation": "鲁迅，原名周树人，字豫才，浙江绍兴人，伟大的文学家、思想家、革命家。"},
    {"qid": "7a-u3-1-q2", "lid": "7a-u3-1", "type": 2, "content": "不必说碧绿的菜畦，光滑的石井栏，高大的皂荚树，_________。", "answer": "紫红的桑椹", "explanation": "运用排比手法，写出了百草园景物的丰富多彩。"},
    {"qid": "7a-u3-1-q3", "lid": "7a-u3-1", "type": 1, "content": "文中"美女蛇"的故事有什么作用？", "options": json.dumps(["增加了百草园的神秘色彩", "说明百草园很危险", "批评封建迷信", "表现长妈妈的愚昧"], ensure_ascii=False), "answer": "增加了百草园的神秘色彩", "explanation": ""美女蛇"的故事增添了百草园的神秘感，符合儿童的好奇心理。"},
    {"qid": "7a-u3-1-q4", "lid": "7a-u3-1", "type": 2, "content": "三味书屋后面也有一个园，虽然小，但在那里也可以_________。", "answer": "爬上花坛去折腊梅花", "explanation": "写出了即使在规矩森严的书屋，孩子们也能找到乐趣。"},
    {"qid": "7a-u3-1-q5", "lid": "7a-u3-1", "type": 1, "content": "下列对课文理解不正确的一项是？", "options": json.dumps(["百草园是作者童年的乐园", "三味书屋是完全枯燥无味的地方", "寿镜吾先生是一位严而不厉的老师", "文章表达了对童年生活的怀念"], ensure_ascii=False), "answer": "三味书屋是完全枯燥无味的地方", "explanation": "三味书屋虽然规矩多，但作者也在其中找到了一些乐趣，并非完全枯燥。"},
    # 往事依依
    {"qid": "7a-u3-2-q1", "lid": "7a-u3-2", "type": 1, "content": ""往事依依"中的"依依"是什么意思？", "options": json.dumps(["依依不舍", "萦绕胸怀，十分留恋", "模糊不清", "遥远"], ensure_ascii=False), "answer": "萦绕胸怀，十分留恋", "explanation": ""依依"形容萦绕胸怀、十分留恋的样子，表达了对往事的深切怀念。"},
    {"qid": "7a-u3-2-q2", "lid": "7a-u3-2", "type": 2, "content": "往事依依，_________。", "answer": "历历在目", "explanation": "作者回忆往事，仿佛就在眼前。"},
    {"qid": "7a-u3-2-q3", "lid": "7a-u3-2", "type": 1, "content": "作者回忆了哪些往事？", "options": json.dumps(["只看山水画", "看山水画、读《水浒传》、听国文老师讲课等", "只读《水浒传》", "只听国文老师讲课"], ensure_ascii=False), "answer": "看山水画、读《水浒传》、听国文老师讲课等", "explanation": "作者回忆了多件往事，这些往事都对她的成长产生了深远影响。"},
    {"qid": "7a-u3-2-q4", "lid": "7a-u3-2", "type": 2, "content": "书，给我以广阔的天地，_________。", "answer": "而其中编织我童年美丽的生活花环的", "explanation": "作者将书比作编织童年生活的材料，表达了对读书的热爱。"},
    # 再塑生命的人
    {"qid": "7a-u3-3-q1", "lid": "7a-u3-3", "type": 1, "content": "《再塑生命的人》的作者海伦·凯勒是哪国人？", "options": json.dumps(["英国", "法国", "美国", "德国"], ensure_ascii=False), "answer": "美国", "explanation": "海伦·凯勒是美国著名女作家、教育家、慈善家、社会活动家。"},
    {"qid": "7a-u3-3-q2", "lid": "7a-u3-3", "type": 2, "content": "莎莉文老师来到我家的这一天，是我_________。", "answer": "一生中最重要的一天", "explanation": "莎莉文老师的到来改变了海伦·凯勒的命运。"},
    {"qid": "7a-u3-3-q3", "lid": "7a-u3-3", "type": 1, "content": ""水唤醒了我的灵魂，并给予我光明、希望、快乐和自由"这句话的含义是？", "options": json.dumps(["水是生命之源", "通过"水"这个事物，作者明白了事物的名称和概念", "作者喜欢喝水", "水让作者感到凉爽"], ensure_ascii=False), "answer": "通过"水"这个事物，作者明白了事物的名称和概念", "explanation": ""水"是海伦认识世界的起点，从此她明白了文字与事物的联系。"},
    {"qid": "7a-u3-3-q4", "lid": "7a-u3-3", "type": 2, "content": "啊！世界上还有比我更幸福的孩子吗？_________。", "answer": "没有", "explanation": "表达了作者遇到好老师后的幸福感。"},
    # 论语十二章
    {"qid": "7a-u3-4-q1", "lid": "7a-u3-4", "type": 4, "content": "请默写出下句", "answer": "有朋自远方来，不亦乐乎？", "explanation": "《论语》开篇第一章，表达了对学习和友谊的重视。", "prev": "学而时习之，不亦说乎？", "next": "有朋自远方来，不亦乐乎？"},
    {"qid": "7a-u3-4-q2", "lid": "7a-u3-4", "type": 4, "content": "请默写出下句", "answer": "思而不学则殆。", "explanation": "强调学习与思考要相结合。", "prev": "学而不思则罔，", "next": "思而不学则殆。"},
    {"qid": "7a-u3-4-q3", "lid": "7a-u3-4", "type": 1, "content": ""温故而知新，可以为师矣"的意思是？", "options": json.dumps(["复习旧知识就能成为老师", "温习旧知识能有新体会，就可以做老师了", "老师要经常复习旧知识", "新知识比旧知识更重要"], ensure_ascii=False), "answer": "温习旧知识能有新体会，就可以做老师了", "explanation": "这句话强调复习旧知识的重要性，并从中获得新的理解和体会。"},
    {"qid": "7a-u3-4-q4", "lid": "7a-u3-4", "type": 4, "content": "请默写出下句", "answer": "择其善者而从之，其不善者而改之。", "explanation": "表达了虚心向他人学习的态度。", "prev": "三人行，必有我师焉。", "next": "择其善者而从之，其不善者而改之。"},
    {"qid": "7a-u3-4-q5", "lid": "7a-u3-4", "type": 2, "content": "知之者不如好之者，_________。", "answer": "好之者不如乐之者", "explanation": "强调以学习为乐的重要性。"},
    {"qid": "7a-u3-4-q6", "lid": "7a-u3-4", "type": 1, "content": ""不义而富且贵，于我如浮云"体现了孔子怎样的态度？", "options": json.dumps(["鄙视财富", "反对通过不正当手段获取财富", "认为富贵不重要", "喜欢过贫穷的生活"], ensure_ascii=False), "answer": "反对通过不正当手段获取财富", "explanation": "孔子反对的是不义之财，而非富贵本身。"},
    # 纪念白求恩
    {"qid": "7a-u4-1-q1", "lid": "7a-u4-1", "type": 1, "content": "白求恩是哪国人？", "options": json.dumps(["中国", "美国", "加拿大", "英国"], ensure_ascii=False), "answer": "加拿大", "explanation": "诺尔曼·白求恩是加拿大共产党员，著名的胸外科医生。"},
    {"qid": "7a-u4-1-q2", "lid": "7a-u4-1", "type": 2, "content": "白求恩同志是加拿大共产党员，_________，为了帮助中国的抗日战争，受加拿大共产党和美国共产党的派遣，不远万里，来到中国。", "answer": "五十多岁了", "explanation": "毛泽东在文中介绍了白求恩来到中国援助抗日的情况。"},
    {"qid": "7a-u4-1-q3", "lid": "7a-u4-1", "type": 1, "content": "毛泽东号召学习白求恩的什么精神？", "options": json.dumps(["毫不利己专门利人的精神", "吃苦耐劳的精神", "勇敢战斗的精神", "勤俭节约的精神"], ensure_ascii=False), "answer": "毫不利己专门利人的精神", "explanation": "文章的核心是赞扬白求恩"毫不利己专门利人"的国际主义精神。"},
    {"qid": "7a-u4-1-q4", "lid": "7a-u4-1", "type": 2, "content": "一个人能力有大小，但只要有这点精神，就是一个高尚的人，一个纯粹的人，一个有道德的人，一个脱离了低级趣味的人，_________。", "answer": "一个有益于人民的人", "explanation": "这是文章的经典结尾，连用五个"一个"，气势恢宏。"},
    {"qid": "7a-u4-1-q5", "lid": "7a-u4-1", "type": 1, "content": "下列对白求恩精神品质概括不准确的一项是？", "options": json.dumps(["热爱祖国、无私奉献", "严谨治学、勇于探索", "追求名利、贪图享受", "身先士卒、不怕牺牲"], ensure_ascii=False), "answer": "追求名利、贪图享受", "explanation": "白求恩隐姓埋名数十年，不求名利，为中国核事业做出了巨大贡献。"},
    # 回忆我的母亲
    {"qid": "7a-u4-2-q1", "lid": "7a-u4-2", "type": 1, "content": "《回忆我的母亲》的作者朱德是中国人民解放军的？", "options": json.dumps(["元帅", "大将", "上将", "中将"], ensure_ascii=False), "answer": "元帅", "explanation": "朱德是中国人民解放军的缔造者之一，十大元帅之首。"},
    {"qid": "7a-u4-2-q2", "lid": "7a-u4-2", "type": 2, "content": "母亲最大的特点是_________。", "answer": "一生不曾脱离过劳动", "explanation": "勤劳是母亲最突出的品质，也是全文歌颂的重点。"},
    {"qid": "7a-u4-2-q3", "lid": "7a-u4-2", "type": 1, "content": "作者回忆母亲，主要表现了她哪些品质？", "options": json.dumps(["只表现了勤劳", "勤劳、善良、支持革命", "只表现了支持革命", "只表现了善良"], ensure_ascii=False), "answer": "勤劳、善良、支持革命", "explanation": "作者从多个角度回忆母亲，展现了一位普通劳动妇女的伟大品格。"},
    {"qid": "7a-u4-2-q4", "lid": "7a-u4-2", "type": 2, "content": "母亲是一个平凡的人，她只是中国千百万劳动人民中的一员，但是，_________。", "answer": "正是这千百万人创造了和创造着中国的历史", "explanation": "作者由对母亲的爱升华到对劳动人民的爱，深化了主题。"},
    # 梅岭三章
    {"qid": "7a-u4-3-q1", "lid": "7a-u4-3", "type": 1, "content": "《梅岭三章》的作者陈毅是？", "options": json.dumps(["元帅", "大将", "诗人", "以上都是"], ensure_ascii=False), "answer": "以上都是", "explanation": "陈毅既是十大元帅之一，也是著名的"元帅诗人"。"},
    {"qid": "7a-u4-3-q2", "lid": "7a-u4-3", "type": 4, "content": "请默写出下句", "answer": "旌旗十万斩阎罗。", "explanation": "第一章，表现了诗人视死如归的革命精神。", "prev": "此去泉台招旧部，", "next": "旌旗十万斩阎罗。"},
    {"qid": "7a-u4-3-q3", "lid": "7a-u4-3", "type": 4, "content": "请默写出下句", "answer": "此头须向国门悬。", "explanation": "第二章，借用伍子胥典故，表达了诗人对革命胜利的渴望。", "prev": "南国烽烟正十年，", "next": "此头须向国门悬。"},
    {"qid": "7a-u4-3-q4", "lid": "7a-u4-3", "type": 4, "content": "请默写出下句", "answer": "血雨腥风应有涯。", "explanation": "第三章，表达了对革命必胜的坚定信念。", "prev": "投身革命即为家，", "next": "血雨腥风应有涯。"},
    {"qid": "7a-u4-3-q5", "lid": "7a-u4-3", "type": 2, "content": "取义成仁今日事，_________。", "answer": "人间遍种自由花", "explanation": "第三章结尾，表达了对美好未来的向往。"},
    # 诫子书
    {"qid": "7a-u4-4-q1", "lid": "7a-u4-4", "type": 4, "content": "请默写出下句", "answer": "非淡泊无以明志，非宁静无以致远。", "explanation": "诸葛亮告诫儿子要通过淡泊宁静来修养身心。", "prev": "夫君子之行，静以修身，俭以养德。", "next": "非淡泊无以明志，非宁静无以致远。"},
    {"qid": "7a-u4-4-q2", "lid": "7a-u4-4", "type": 1, "content": ""非学无以广才，非志无以成学"强调了什么关系？", "options": json.dumps(["学习与才能的关系", "志向与学习的关系", "学习与志向相互促进的关系", "才能与志向的关系"], ensure_ascii=False), "answer": "学习与志向相互促进的关系", "explanation": "诸葛亮认为学习增长才干，志向成就学业，二者相辅相成。"},
    {"qid": "7a-u4-4-q3", "lid": "7a-u4-4", "type": 4, "content": "请默写出下句", "answer": "年与时驰，意与日去，遂成枯落，多不接世，悲守穷庐，将复何及！", "explanation": "诸葛亮告诫儿子要珍惜时间，否则会一事无成。", "prev": "淫慢则不能励精，险躁则不能治性。", "next": "年与时驰，意与日去，遂成枯落，多不接世，悲守穷庐，将复何及！"},
    {"qid": "7a-u4-4-q4", "lid": "7a-u4-4", "type": 2, "content": "夫学须静也，才须学也，_________，非志无以成学。", "answer": "非学无以广才", "explanation": "强调了学习、才能、志向三者之间的关系。"},
    {"qid": "7a-u4-4-q5", "lid": "7a-u4-4", "type": 1, "content": "《诫子书》的中心内容是什么？", "options": json.dumps(["告诫儿子要勤俭节约", "告诫儿子要修身养性、勤学立志", "告诫儿子要忠于国家", "告诫儿子要孝顺父母"], ensure_ascii=False), "answer": "告诫儿子要修身养性、勤学立志", "explanation": "全文围绕"修身""养德""勤学""立志"展开，是一篇家训名篇。"},
    # 猫
    {"qid": "7a-u5-1-q1", "lid": "7a-u5-1", "type": 1, "content": "《猫》的作者郑振铎是哪里人？", "options": json.dumps(["浙江温州", "福建长乐", "江苏苏州", "广东汕头"], ensure_ascii=False), "answer": "福建长乐", "explanation": "郑振铎，福建长乐人，现代作家、翻译家、文学史家。"},
    {"qid": "7a-u5-1-q2", "lid": "7a-u5-1", "type": 1, "content": "作者一共养了几只猫？", "options": json.dumps(["两只", "三只", "四只", "五只"], ensure_ascii=False), "answer": "三只", "explanation": "作者先后养了三只猫，第三只猫的遭遇是全文的重点。"},
    {"qid": "7a-u5-1-q3", "lid": "7a-u5-1", "type": 2, "content": "我对于它的亡失，比以前的两只猫的亡失，更_________。", "answer": "难过得多", "explanation": "因为第三只猫的亡失与"我"的偏见和武断有关，所以作者更加内疚。"},
    {"qid": "7a-u5-1-q4", "lid": "7a-u5-1", "type": 1, "content": "文章表达了作者怎样的情感？", "options": json.dumps(["只表达了对猫的喜爱", "对弱小者的同情和对自己偏见的反省", "对养猫的厌倦", "对家人的不满"], ensure_ascii=False), "answer": "对弱小者的同情和对自己偏见的反省", "explanation": "文章通过第三只猫的遭遇，表达了对弱小生命的同情和对自身过失的深深自责。"},
    {"qid": "7a-u5-1-q5", "lid": "7a-u5-1", "type": 2, "content": "我心里十分地难过，真的，我的良心受伤了，我没有判断明白，便_________。", "answer": "妄下断语", "explanation": ""妄下断语"是作者深刻反省自己错误的关键词。"},
    # 我的白鸽
    {"qid": "7a-u5-2-q1", "lid": "7a-u5-2", "type": 1, "content": "《我的白鸽》的作者陈忠实是哪部著名长篇小说的作者？", "options": json.dumps(["《平凡的世界》", "《白鹿原》", "《活着》", "《尘埃落定》"], ensure_ascii=False), "answer": "《白鹿原》", "explanation": "陈忠实是著名作家，代表作《白鹿原》获得茅盾文学奖。"},
    {"qid": "7a-u5-2-q2", "lid": "7a-u5-2", "type": 2, "content": "白鸽是人类的朋友，_________。", "answer": "和平的象征", "explanation": "白鸽象征着和平与纯洁，这也是文章的主题之一。"},
    {"qid": "7a-u5-2-q3", "lid": "7a-u5-2", "type": 1, "content": "文章主要描写了白鸽的什么过程？", "options": json.dumps(["从出生到成长飞翔", "从捕捉到放飞", "从受伤到康复", "从迷路到回家"], ensure_ascii=False), "answer": "从出生到成长飞翔", "explanation": "文章细致描写了白鸽从孵化到学会飞翔的成长过程。"},
    {"qid": "7a-u5-2-q4", "lid": "7a-u5-2", "type": 2, "content": "看着白鸽飞上蓝天，我的心情_________。", "answer": "无比激动", "explanation": "白鸽飞翔象征着生命的自由和美好。"},
    # 大雁归来
    {"qid": "7a-u5-3-q1", "lid": "7a-u5-3", "type": 1, "content": "《大雁归来》的作者利奥波德是哪国人？", "options": json.dumps(["英国", "法国", "美国", "德国"], ensure_ascii=False), "answer": "美国", "explanation": "奥尔多·利奥波德是美国著名生态学家、环境保护主义者。"},
    {"qid": "7a-u5-3-q2", "lid": "7a-u5-3", "type": 2, "content": "一只燕子的来临说明不了春天，但当一群大雁冲破了3月暖流的雾霭时，_________。", "answer": "春天就来到了", "explanation": "大雁归来是春天到来的标志。"},
    {"qid": "7a-u5-3-q3", "lid": "7a-u5-3", "type": 1, "content": "文章表达了作者怎样的观点？", "options": json.dumps(["大雁只是普通的鸟类", "要保护野生动物，与自然和谐相处", "大雁的迁徙没有意义", "人类应该征服自然"], ensure_ascii=False), "answer": "要保护野生动物，与自然和谐相处", "explanation": "文章体现了利奥波德的"土地伦理"思想，呼吁人与自然和谐共处。"},
    {"qid": "7a-u5-3-q4", "lid": "7a-u5-3", "type": 2, "content": "在这种每年一度的迁徙中，整个大陆所获得的是从3月的天空洒下来的一首_________。", "answer": "有益无损的带着野性的诗歌", "explanation": "作者将大雁的鸣叫比作诗歌，表达了对大雁的赞美。"},
    # 狼
    {"qid": "7a-u5-4-q1", "lid": "7a-u5-4", "type": 1, "content": "《狼》选自哪部文言小说集？", "options": json.dumps(["《聊斋志异》", "《搜神记》", "《世说新语》", "《阅微草堂笔记》"], ensure_ascii=False), "answer": "《聊斋志异》", "explanation": "《狼》选自清代蒲松龄的《聊斋志异》，是一部优秀的文言短篇小说集。"},
    {"qid": "7a-u5-4-q2", "lid": "7a-u5-4", "type": 4, "content": "请默写出下句", "answer": "途中两狼，缀行甚远。", "explanation": "交代了故事的起因。", "prev": "一屠晚归，担中肉尽，止有剩骨。", "next": "途中两狼，缀行甚远。"},
    {"qid": "7a-u5-4-q3", "lid": "7a-u5-4", "type": 1, "content": ""其一犬坐于前"中"犬"的用法是？", "options": json.dumps(["名词作动词", "名词作状语", "动词作名词", "形容词作名词"], ensure_ascii=False), "answer": "名词作状语", "explanation": ""犬"在这里是名词作状语，表示"像狗一样"，是文言文中的词类活用。"},
    {"qid": "7a-u5-4-q4", "lid": "7a-u5-4", "type": 2, "content": "狼亦黠矣，而顷刻两毙，_________？", "answer": "禽兽之变诈几何哉", "explanation": "文章结尾的议论，点明了主旨。"},
    {"qid": "7a-u5-4-q5", "lid": "7a-u5-4", "type": 1, "content": "这个故事告诉我们什么道理？", "options": json.dumps(["狼是可怕的动物", "对待像狼一样的恶人，不能妥协退让，要敢于斗争、善于斗争", "不要晚上出门", "屠夫比狼厉害"], ensure_ascii=False), "answer": "对待像狼一样的恶人，不能妥协退让，要敢于斗争、善于斗争", "explanation": "文章借屠户杀狼的故事，告诫人们对恶势力不能妥协，要勇于斗争。"},
    {"qid": "7a-u5-4-q6", "lid": "7a-u5-4", "type": 4, "content": "请默写出下句", "answer": "屠大窘，恐前后受其敌。", "explanation": "写出了屠户面临的危急处境。", "prev": "骨已尽矣，而两狼之并驱如故。", "next": "屠大窘，恐前后受其敌。"},
    # 小圣施威降大圣
    {"qid": "7a-u6-1-q1", "lid": "7a-u6-1", "type": 1, "content": ""小圣"指的是谁？", "options": json.dumps(["孙悟空", "二郎神", "哪吒", "太上老君"], ensure_ascii=False), "answer": "二郎神", "explanation": ""小圣"指二郎神杨戬，"大圣"指孙悟空。"},
    {"qid": "7a-u6-1-q2", "lid": "7a-u6-1", "type": 1, "content": "孙悟空和二郎神斗法时，孙悟空先后变成了哪些事物？", "options": json.dumps(["只变成了一只鸟", "麻雀、大鹚老、鱼儿、水蛇、花鸨、土地庙", "只变成了一条鱼", "只变成了一座庙"], ensure_ascii=False), "answer": "麻雀、大鹚老、鱼儿、水蛇、花鸨、土地庙", "explanation": "孙悟空七十二变，变化多端，二郎神则变化相随。"},
    {"qid": "7a-u6-1-q3", "lid": "7a-u6-1", "type": 2, "content": "二郎神即灌口二郎，亦称_________。", "answer": "杨戬", "explanation": "二郎神是中国神话中著名的神仙人物。"},
    {"qid": "7a-u6-1-q4", "lid": "7a-u6-1", "type": 1, "content": "这个故事出自哪部古典名著？", "options": json.dumps(["《三国演义》", "《水浒传》", "《西游记》", "《红楼梦》"], ensure_ascii=False), "answer": "《西游记》", "explanation": "选自《西游记》第六回，描写了孙悟空大闹天宫时的精彩斗法场面。"},
    # 皇帝的新装
    {"qid": "7a-u6-2-q1", "lid": "7a-u6-2", "type": 1, "content": "《皇帝的新装》的作者安徒生是哪国人？", "options": json.dumps(["英国", "法国", "丹麦", "德国"], ensure_ascii=False), "answer": "丹麦", "explanation": "安徒生是丹麦著名童话作家，被誉为"世界儿童文学的太阳"。"},
    {"qid": "7a-u6-2-q2", "lid": "7a-u6-2", "type": 2, "content": "任何不称职的或者愚蠢得不可救药的人，都_________。", "answer": "看不见这衣服", "explanation": "这是骗子设下的圈套，也是推动情节发展的关键。"},
    {"qid": "7a-u6-2-q3", "lid": "7a-u6-2", "type": 1, "content": "最后是谁说出了真相？", "options": json.dumps(["大臣", "皇帝", "小孩子", "侍卫"], ensure_ascii=False), "answer": "小孩子", "explanation": "天真无邪的小孩子敢于说出真相，与成人的虚伪形成鲜明对比。"},
    {"qid": "7a-u6-2-q4", "lid": "7a-u6-2", "type": 2, "content": "可是他什么衣服也没有穿呀！_________。", "answer": "一个小孩子最后叫了出来", "explanation": "孩子的天真话语揭开了谎言的面纱。"},
    {"qid": "7a-u6-2-q5", "lid": "7a-u6-2", "type": 1, "content": "这个故事讽刺了什么？", "options": json.dumps(["讽刺了皇帝的奢侈", "讽刺了成人世界的虚伪和愚蠢", "讽刺了骗子的狡猾", "讽刺了小孩子的无知"], ensure_ascii=False), "answer": "讽刺了成人世界的虚伪和愚蠢", "explanation": "故事深刻揭露了封建统治阶级的虚伪、愚蠢和自欺欺人。"},
    # 女娲造人
    {"qid": "7a-u6-3-q1", "lid": "7a-u6-3", "type": 1, "content": "女娲造人的神话属于哪个民族？", "options": json.dumps(["汉族", "藏族", "蒙古族", "维吾尔族"], ensure_ascii=False), "answer": "汉族", "explanation": "女娲造人是中国古代汉族创世神话之一。"},
    {"qid": "7a-u6-3-q2", "lid": "7a-u6-3", "type": 2, "content": "女娲用_________仿照自己的样子造出了人。", "answer": "黄泥", "explanation": "神话中女娲用黄泥捏人，后来用藤条蘸泥甩出更多人。"},
    {"qid": "7a-u6-3-q3", "lid": "7a-u6-3", "type": 1, "content": "女娲为什么造人？", "options": json.dumps(["为了统治世界", "因为世间荒凉寂寞", "为了显示自己的本领", "为了报复其他神仙"], ensure_ascii=False), "answer": "因为世间荒凉寂寞", "explanation": "女娲看到世间荒凉寂寞，于是产生了造人的想法。"},
    {"qid": "7a-u6-3-q4", "lid": "7a-u6-3", "type": 2, "content": "她把那些小人儿分为男女，让男人和女人_________。", "answer": "配合起来", "explanation": "女娲让人类可以自行繁衍，体现了古代先民的生殖崇拜。"},
    # 寓言四则
    {"qid": "7a-u6-4-q1", "lid": "7a-u6-4", "type": 1, "content": "《赫耳墨斯和雕像者》选自？", "options": json.dumps(["《吕氏春秋》", "《列子》", "《伊索寓言》", "《韩非子》"], ensure_ascii=False), "answer": "《伊索寓言》", "explanation": "《赫耳墨斯和雕像者》和《蚊子和狮子》都选自《伊索寓言》。"},
    {"qid": "7a-u6-4-q2", "lid": "7a-u6-4", "type": 1, "content": ""穿井得一人"这个故事告诉我们什么道理？", "options": json.dumps(["挖井可以得到人", "传言不可轻信，语言表达要准确", "挖井很费力", "古代人口很少"], ensure_ascii=False), "answer": "传言不可轻信，语言表达要准确", "explanation": "故事揭示了以讹传讹的危害，告诫人们对传言要核实。"},
    {"qid": "7a-u6-4-q3", "lid": "7a-u6-4", "type": 4, "content": "请默写出下句", "answer": "及其家穿井，告人曰："吾穿井得一人。"", "explanation": "出自《穿井得一人》，选自《吕氏春秋》。", "prev": "宋之丁氏，家无井而出溉汲，常一人居外。", "next": "及其家穿井，告人曰："吾穿井得一人。""},
    {"qid": "7a-u6-4-q4", "lid": "7a-u6-4", "type": 1, "content": "《杞人忧天》讽刺了什么样的人？", "options": json.dumps(["勇敢的人", "为不必要的事情忧虑的人", "勤劳的人", "聪明的人"], ensure_ascii=False), "answer": "为不必要的事情忧虑的人", "explanation": "成语"杞人忧天"比喻为不必要忧虑的事情而忧虑。"},
    {"qid": "7a-u6-4-q5", "lid": "7a-u6-4", "type": 2, "content": "《蚊子和狮子》中，蚊子战胜了狮子，却被_________消灭了。", "answer": "蜘蛛网", "explanation": "寓意是骄傲自满没有好下场，即使战胜了强大的对手，也可能败在小事上。"},
]

questions_7b = [
    # 邓稼先
    {"qid": "7b-u1-1-q1", "lid": "7b-u1-1", "type": 1, "content": "邓稼先被誉为什么？", "options": json.dumps(["中国航天之父", "两弹元勋", "杂交水稻之父", "中国天眼之父"], ensure_ascii=False), "answer": "两弹元勋", "explanation": "邓稼先是中国核武器研制的奠基人之一，被誉为"两弹元勋"。"},
    {"qid": "7b-u1-1-q2", "lid": "7b-u1-1", "type": 2, "content": "邓稼先是中国研制和发展核武器的重要技术领导人，为中国成功研制_________做出了重大贡献。", "answer": "原子弹、氢弹", "explanation": "邓稼先领导了中国的原子弹和氢弹研制工作。"},
    {"qid": "7b-u1-1-q3", "lid": "7b-u1-1", "type": 1, "content": "作者杨振宁与邓稼先是什么关系？", "options": json.dumps(["父子", "兄弟", "同学", "师生"], ensure_ascii=False), "answer": "同学", "explanation": "杨振宁与邓稼先曾是西南联大的同学，有着深厚的友谊。"},
    {"qid": "7b-u1-1-q4", "lid": "7b-u1-1", "type": 2, "content": "邓稼先的一生，是_________的一生，是默默奉献的一生。", "answer": "鞠躬尽瘁 死而后已", "explanation": "邓稼先为中国的核事业奉献了毕生精力，甚至在病中仍坚持工作。"},
    {"qid": "7b-u1-1-q5", "lid": "7b-u1-1", "type": 1, "content": "下列对邓稼先精神品质概括不准确的一项是？", "options": json.dumps(["热爱祖国、无私奉献", "严谨治学、勇于探索", "追求名利、贪图享受", "身先士卒、不怕牺牲"], ensure_ascii=False), "answer": "追求名利、贪图享受", "explanation": "邓稼先隐姓埋名数十年，不求名利，为中国核事业做出了巨大贡献。"},
    # 说和做
    {"qid": "7b-u1-2-q1", "lid": "7b-u1-2", "type": 1, "content": "闻一多先生作为学者时的特点是什么？", "options": json.dumps(["慷慨激昂", "做了再说，做了不说", "言行一致", "无所畏惧"], ensure_ascii=False), "answer": "做了再说，做了不说", "explanation": "作为学者，闻一多先生潜心钻研，"做了再说，做了不说"。"},
    {"qid": "7b-u1-2-q2", "lid": "7b-u1-2", "type": 2, "content": "他，是_________。他，是_________。", "answer": "口的巨人 行的高标", "explanation": "这是对闻一多先生作为革命家的最高评价。"},
    {"qid": "7b-u1-2-q3", "lid": "7b-u1-2", "type": 1, "content": "闻一多先生作为革命家时的特点是什么？", "options": json.dumps(["沉默寡言", "说了就做，言行一致", "只做不说", "只做不说"], ensure_ascii=False), "answer": "说了就做，言行一致", "explanation": "作为革命家，闻一多先生"说了就做"，最后为此献出了生命。"},
    {"qid": "7b-u1-2-q4", "lid": "7b-u1-2", "type": 2, "content": "他要给我们衰微的民族开一剂_________。", "answer": "救济的文化药方", "explanation": "闻一多先生研究古代典籍，是为了寻找振兴民族文化的方法。"},
    # 列夫托尔斯泰
    {"qid": "7b-u1-3-q1", "lid": "7b-u1-3", "type": 1, "content": "列夫·托尔斯泰是哪国作家？", "options": json.dumps(["英国", "法国", "俄国", "德国"], ensure_ascii=False), "answer": "俄国", "explanation": "列夫·托尔斯泰是19世纪俄国伟大的批判现实主义作家。"},
    {"qid": "7b-u1-3-q2", "lid": "7b-u1-3", "type": 2, "content": "托尔斯泰的代表作有《_________》《安娜·卡列尼娜》《复活》等。", "answer": "战争与和平", "explanation": "《战争与和平》是托尔斯泰最著名的长篇小说之一。"},
    {"qid": "7b-u1-3-q3", "lid": "7b-u1-3", "type": 1, "content": "文章对托尔斯泰外貌的描写有什么特点？", "options": json.dumps(["只描写了他英俊的外貌", "先抑后扬，外貌平庸但眼睛深邃", "只描写了他的眼睛", "描写了他的衣着华丽"], ensure_ascii=False), "answer": "先抑后扬，外貌平庸但眼睛深邃", "explanation": "文章先描写托尔斯泰平凡甚至丑陋的外貌，再突出他眼睛的深邃和敏锐。"},
    {"qid": "7b-u1-3-q4", "lid": "7b-u1-3", "type": 2, "content": "托尔斯泰这对眼睛里有一百只_________。", "answer": "眼珠", "explanation": "夸张地表现了托尔斯泰眼睛的敏锐和洞察力。"},
    # 孙权劝学
    {"qid": "7b-u1-4-q1", "lid": "7b-u1-4", "type": 4, "content": "请默写出下句", "answer": "蒙辞以军中多务。", "explanation": "开篇交代了孙权劝学的背景和吕蒙推辞的理由。", "prev": "初，权谓吕蒙曰："卿今当涂掌事，不可不学！"", "next": "蒙辞以军中多务。"},
    {"qid": "7b-u1-4-q2", "lid": "7b-u1-4", "type": 1, "content": ""刮目相待"这个成语出自本文，它的意思是？", "options": json.dumps(["擦亮眼睛仔细看", "用新的眼光看待", "刮去眼睛的污垢", "眼睛受伤需要治疗"], ensure_ascii=False), "answer": "用新的眼光看待", "explanation": "鲁肃对吕蒙的进步感到十分惊讶，说"士别三日，即更刮目相待"。"},
    {"qid": "7b-u1-4-q3", "lid": "7b-u1-4", "type": 4, "content": "请默写出下句", "answer": "但当涉猎，见往事耳。", "explanation": "孙权告诉吕蒙，读书不是为了做学问，而是为了了解历史。", "prev": "孤岂欲卿治经为博士邪！", "next": "但当涉猎，见往事耳。"},
    {"qid": "7b-u1-4-q4", "lid": "7b-u1-4", "type": 1, "content": "这个故事告诉我们什么道理？", "options": json.dumps(["只有将军才需要学习", "学习可以改变人，任何时候开始都不晚", "读书只是为了做官", "学习是年轻人的事"], ensure_ascii=False), "answer": "学习可以改变人，任何时候开始都不晚", "explanation": "吕蒙从军后才读书，却取得了很大进步，说明学习永远不嫌晚。"},
    {"qid": "7b-u1-4-q5", "lid": "7b-u1-4", "type": 2, "content": "士别三日，_________，大兄何见事之晚乎！", "answer": "即更刮目相待", "explanation": "吕蒙用这个成语表达自己进步很大，已经不是原来的自己了。"},
    # 黄河颂
    {"qid": "7b-u2-1-q1", "lid": "7b-u2-1", "type": 1, "content": "《黄河颂》是一首什么体裁的作品？", "options": json.dumps(["散文", "诗歌", "小说", "戏剧"], ensure_ascii=False), "answer": "诗歌", "explanation": "《黄河颂》是组诗《黄河大合唱》的第二乐章，是一首颂歌。"},
    {"qid": "7b-u2-1-q2", "lid": "7b-u2-1", "type": 2, "content": "啊！黄河！你是中华民族的_________！", "answer": "摇篮", "explanation": "黄河是中华民族的母亲河，是中华文明的发源地。"},
    {"qid": "7b-u2-1-q3", "lid": "7b-u2-1", "type": 1, "content": "诗人从哪些方面赞美了黄河？", "options": json.dumps(["只赞美了黄河的风景", "黄河的自然特点、地理意义、历史贡献", "只赞美了黄河的历史", "只赞美了黄河的长度"], ensure_ascii=False), "answer": "黄河的自然特点、地理意义、历史贡献", "explanation": "诗人从多角度歌颂黄河，将黄河与中华民族的苦难和抗争联系在一起。"},
    {"qid": "7b-u2-1-q4", "lid": "7b-u2-1", "type": 2, "content": "我们祖国的英雄儿女，将要学习你的榜样，像你一样的伟大_________！", "answer": "坚强", "explanation": "诗人号召中华儿女学习黄河伟大坚强的精神。"},
    # 老山界
    {"qid": "7b-u2-2-q1", "lid": "7b-u2-2", "type": 1, "content": "老山界是红军长征途中翻越的一座什么山？", "options": json.dumps(["雪山", "高山", "草地", "沼泽"], ensure_ascii=False), "answer": "高山", "explanation": "老山界是五岭之一越城岭的最高峰，海拔约2100米。"},
    {"qid": "7b-u2-2-q2", "lid": "7b-u2-2", "type": 2, "content": "满天都是星光，火把也亮起来了。从山脚向上望，只见火把排成许多"_________"字形。", "answer": "之", "explanation": "生动描写了红军夜行军时火把蜿蜒而上的壮观景象。"},
    {"qid": "7b-u2-2-q3", "lid": "7b-u2-2", "type": 1, "content": "文章表现了红军怎样的精神？", "options": json.dumps(["贪图安逸", "不怕困难、乐观向上", "畏惧艰险", "抱怨环境"], ensure_ascii=False), "answer": "不怕困难、乐观向上", "explanation": "文章通过描写红军翻山的艰难和战士们的乐观态度，展现了革命精神。"},
    {"qid": "7b-u2-2-q4", "lid": "7b-u2-2", "type": 2, "content": "耳朵里有不可捉摸的声响，极远的又是极近的，极洪大的又是极细切的，像春蚕在咀嚼桑叶，像野马在平原上奔驰，像_________，像波涛在澎湃。", "answer": "山泉在呜咽", "explanation": "运用比喻和排比手法，描写了深山中各种奇特的声音。"},
    # 谁是最可爱的人
    {"qid": "7b-u2-3-q1", "lid": "7b-u2-3", "type": 1, "content": "《谁是最可爱的人》写的是哪支军队？", "options": json.dumps(["八路军", "新四军", "中国人民志愿军", "解放军"], ensure_ascii=False), "answer": "中国人民志愿军", "explanation": "文章写的是抗美援朝战争中中国人民志愿军的英雄事迹。"},
    {"qid": "7b-u2-3-q2", "lid": "7b-u2-3", "type": 2, "content": "谁是我们最可爱的人呢？我们的战士，我感到他们是最可爱的人。他们的品质是那样的纯洁和高尚，他们的意志是那样的_________。", "answer": "坚韧和刚强", "explanation": "这是文章的经典段落，歌颂了志愿军战士的优秀品质。"},
    {"qid": "7b-u2-3-q3", "lid": "7b-u2-3", "type": 1, "content": "文章写了哪三个典型事例？", "options": json.dumps(["松骨峰战斗、马玉祥救朝鲜儿童、防空洞谈话", "渡江战役、上甘岭战役、长津湖战役", "红军长征、抗日战争、解放战争", "黄继光堵枪眼、邱少云烧死、董存瑞炸碉堡"], ensure_ascii=False), "answer": "松骨峰战斗、马玉祥救朝鲜儿童、防空洞谈话", "explanation": "这三个事例分别从战斗、救人、思想三个角度展现了志愿军战士的伟大。"},
    {"qid": "7b-u2-3-q4", "lid": "7b-u2-3", "type": 2, "content": "朋友，你是否意识到你是在幸福之中呢？请你意识到这是一种幸福吧，因为只有你意识到这一点，_________。", "answer": "你才能更深刻了解我们的战士", "explanation": "作者通过与读者的对话，引导读者珍惜和平生活，理解战士的牺牲。"},
    # 土地的誓言
    {"qid": "7b-u2-4-q1", "lid": "7b-u2-4", "type": 1, "content": "《土地的誓言》的作者端木蕻良是什么时代的作家？", "options": json.dumps(["唐代", "宋代", "现代", "当代"], ensure_ascii=False), "answer": "现代", "explanation": "端木蕻良是现代著名作家，东北作家群代表人物之一。"},
    {"qid": "7b-u2-4-q2", "lid": "7b-u2-4", "type": 2, "content": "我必定为她而战斗到底。土地，原野，我的家乡，你必须被解放！_________！", "answer": "你必须站立", "explanation": "表达了作者对家乡解放的坚定信念和决心。"},
    {"qid": "7b-u2-4-q3", "lid": "7b-u2-4", "type": 1, "content": "文章的"誓言"是指什么？", "options": json.dumps(["向土地发誓", "作者为了解放故乡而战斗的誓言", "不离开故乡的誓言", "保护环境的誓言"], ensure_ascii=False), "answer": "作者为了解放故乡而战斗的誓言", "explanation": ""土地的誓言"是指作者面对被侵占的土地，发誓要为解放故乡而战斗。"},
    {"qid": "7b-u2-4-q4", "lid": "7b-u2-4", "type": 2, "content": "在那田垄里埋葬过我的欢笑，_________。", "answer": "在那稻棵上我捉过蚱蜢", "explanation": "回忆了童年在故乡的快乐生活，与现在的沦陷形成对比。"},
    # 木兰诗
    {"qid": "7b-u2-5-q1", "lid": "7b-u2-5", "type": 4, "content": "请默写出下句", "answer": "不闻机杼声，唯闻女叹息。", "explanation": "开篇交代了木兰停机叹息的情景，设置悬念。", "prev": "唧唧复唧唧，木兰当户织。", "next": "不闻机杼声，唯闻女叹息。"},
    {"qid": "7b-u2-5-q2", "lid": "7b-u2-5", "type": 4, "content": "请默写出下句", "answer": "朔气传金柝，寒光照铁衣。", "explanation": "描写了木兰行军途中的艰苦和战斗生活的紧张。", "prev": "万里赴戎机，关山度若飞。", "next": "朔气传金柝，寒光照铁衣。"},
    {"qid": "7b-u2-5-q3", "lid": "7b-u2-5", "type": 1, "content": ""雄兔脚扑朔，雌兔眼迷离；双兔傍地走，安能辨我是雄雌？"运用了什么修辞手法？", "options": json.dumps(["比喻", "拟人", "对偶", "比喻和反问"], ensure_ascii=False), "answer": "比喻和反问", "explanation": "以兔为喻，巧妙回答了木兰女扮男装不被发现的奥秘，富有生活情趣。"},
    {"qid": "7b-u2-5-q4", "lid": "7b-u2-5", "type": 2, "content": "将军百战死，_________。", "answer": "壮士十年归", "explanation": "运用互文手法，表现了战争的旷日持久和惨烈。"},
    {"qid": "7b-u2-5-q5", "lid": "7b-u2-5", "type": 1, "content": "下列对《木兰诗》理解不正确的一项是？", "options": json.dumps(["木兰代父从军表现了孝顺和勇敢", "木兰不愿做官，只想回家与家人团聚", "诗中运用了很多排比和互文手法", "木兰从军是为了追求功名"], ensure_ascii=False), "answer": "木兰从军是为了追求功名", "explanation": "木兰代父从军是为了尽孝，胜利后不慕荣利，表现了她的高尚品格。"},
    {"qid": "7b-u2-5-q6", "lid": "7b-u2-5", "type": 4, "content": "请默写出下句", "answer": "脱我战时袍，著我旧时裳。", "explanation": "描写了木兰回家后恢复女儿装的喜悦。", "prev": "开我东阁门，坐我西阁床。", "next": "脱我战时袍，著我旧时裳。"},
    # 阿长与山海经
    {"qid": "7b-u3-1-q1", "lid": "7b-u3-1", "type": 1, "content": "阿长是鲁迅家的什么人？", "options": json.dumps(["母亲", "姐姐", "保姆", "老师"], ensure_ascii=False), "answer": "保姆", "explanation": "阿长是鲁迅儿时的保姆，一个普通的劳动妇女。"},
    {"qid": "7b-u3-1-q2", "lid": "7b-u3-1", "type": 2, "content": "别人不肯做，或不能做的事，她却能够做成功。她确有伟大的神力。_________。", "answer": "谋害隐鼠的怨恨，从此完全消灭了", "explanation": "阿长为"我"买来《山海经》，让"我"对她产生了由衷的敬意。"},
    {"qid": "7b-u3-1-q3", "lid": "7b-u3-1", "type": 1, "content": "阿长有哪些让"我"不满的习惯？", "options": json.dumps(["爱讲故事、爱睡觉", "喜欢切切察察、睡相不好、有许多规矩", "不做家务、不照顾孩子", "太爱干净、太讲究"], ensure_ascii=False), "answer": "喜欢切切察察、睡相不好、有许多规矩", "explanation": "文章先写阿长的缺点，后写她的善良，运用了欲扬先抑的手法。"},
    {"qid": "7b-u3-1-q4", "lid": "7b-u3-1", "type": 2, "content": "仁厚黑暗的地母呵，愿在你怀里_________！", "answer": "永安她的魂灵", "explanation": "文章结尾，鲁迅深情地祝福阿长，表达了对这位普通劳动妇女的深切怀念。"},
    # 山地回忆
    {"qid": "7b-u3-2-q1", "lid": "7b-u3-2", "type": 1, "content": "《山地回忆》的作者孙犁是什么流派的代表作家？", "options": json.dumps(["山药蛋派", "荷花淀派", "伤痕文学", "朦胧诗派"], ensure_ascii=False), "answer": "荷花淀派", "explanation": "孙犁是"荷花淀派"（也称"白洋淀派"）的创始人，作品风格清新。"},
    {"qid": "7b-u3-2-q2", "lid": "7b-u3-2", "type": 2, "content": "那是个冬天，我去一个_________采访。", "answer": "小村庄", "explanation": "文章以第一人称回忆了在山区村庄的经历。"},
    {"qid": "7b-u3-2-q3", "lid": "7b-u3-2", "type": 1, "content": "文章主要表现了什么主题？", "options": json.dumps(["战争的残酷", "军民鱼水情", "农村生活的美好", "个人的成长"], ensure_ascii=False), "answer": "军民鱼水情", "explanation": "文章通过回忆山区人民对八路军的支持，表现了军民之间的深厚感情。"},
    {"qid": "7b-u3-2-q4", "lid": "7b-u3-2", "type": 2, "content": "山地的人们，在战争中表现得_________。", "answer": "那样坚强和乐观", "explanation": "文章歌颂了山区人民在战争中的坚强和乐观精神。"},
    # 台阶
    {"qid": "7b-u3-3-q1", "lid": "7b-u3-3", "type": 1, "content": "《台阶》中的父亲为什么想建高台阶的新屋？", "options": json.dumps(["为了攀比", "为了显示自己的地位", "为了家人住得更舒服", "台阶高代表地位高，是父亲一生的追求"], ensure_ascii=False), "answer": "台阶高代表地位高，是父亲一生的追求", "explanation": "在当地，台阶高代表家庭地位高，父亲为此奋斗了大半辈子。"},
    {"qid": "7b-u3-3-q2", "lid": "7b-u3-3", "type": 2, "content": "父亲总觉得我们家的台阶_________。", "answer": "低", "explanation": ""台阶低"是父亲心中的遗憾，也是他奋斗的动力。"},
    {"qid": "7b-u3-3-q3", "lid": "7b-u3-3", "type": 1, "content": "新屋建成后，父亲为什么反而觉得不自在？", "options": json.dumps(["新屋不好", "他习惯了低台阶的生活", "台阶太高上不去", "村里人嫉妒"], ensure_ascii=False), "answer": "他习惯了低台阶的生活", "explanation": "父亲为建台阶付出了太多，建成后发现自己的青春和力气都已耗尽。"},
    {"qid": "7b-u3-3-q4", "lid": "7b-u3-3", "type": 2, "content": "父亲的两手没处放似的，抄着不是，贴在胯骨上也不是。他仿佛觉得有许多目光在望他，就尽力把胸挺得高些，无奈，他的背是_________。", "answer": "驼惯了的", "explanation": "父亲的形象令人心酸，他付出了毕生精力，却未能获得真正的尊严。"},
    # 卖油翁
    {"qid": "7b-u3-4-q1", "lid": "7b-u3-4", "type": 4, "content": "请默写出下句", "answer": "尝射于家圃，有卖油翁释担而立，睨之久而不去。", "explanation": "交代了陈尧咨善射和卖油翁出现的情景。", "prev": "陈康肃公善射，当世无双，公亦以此自矜。", "next": "尝射于家圃，有卖油翁释担而立，睨之久而不去。"},
    {"qid": "7b-u3-4-q2", "lid": "7b-u3-4", "type": 1, "content": "卖油翁对陈尧咨射箭的态度是怎样的？", "options": json.dumps(["非常崇拜", "非常不屑", "只是微微点头，表示不过如此", "非常嫉妒"], ensure_ascii=False), "answer": "只是微微点头，表示不过如此", "explanation": "卖油翁"但微颔之"，意思是只不过手熟罢了，没什么了不起。"},
    {"qid": "7b-u3-4-q3", "lid": "7b-u3-4", "type": 2, "content": "乃取一葫芦置于地，以钱覆其口，徐以杓酌油沥之，_________。", "answer": "自钱孔入，而钱不湿", "explanation": "卖油翁通过这个绝技，展示了熟能生巧的道理。"},
    {"qid": "7b-u3-4-q4", "lid": "7b-u3-4", "type": 1, "content": "这个故事说明了什么道理？", "options": json.dumps(["射箭不难", "熟能生巧", "卖油比射箭难", "不要骄傲"], ensure_ascii=False), "answer": "熟能生巧", "explanation": ""我亦无他，惟手熟尔"点明了文章主旨：任何技艺，只要勤学苦练，都能达到精熟的程度。"},
    # 驿路梨花
    {"qid": "7b-u4-1-q1", "lid": "7b-u4-1", "type": 1, "content": "《驿路梨花》的标题有什么含义？", "options": json.dumps(["指路边的梨花树", "既指自然界的梨花，也指梨花姑娘和雷锋精神", "指一个叫梨花的人", "指春天的景色"], ensure_ascii=False), "answer": "既指自然界的梨花，也指梨花姑娘和雷锋精神", "explanation": ""驿路梨花"一语双关，既写梨花美景，又象征助人为乐的雷锋精神。"},
    {"qid": "7b-u4-1-q2", "lid": "7b-u4-1", "type": 2, "content": "白色梨花开满枝头，多么美丽的一片梨树林啊！_________。", "answer": "老余说："这里有梨树，前边就会有人家。"", "explanation": "梨花林给迷路的人带来了希望。"},
    {"qid": "7b-u4-1-q3", "lid": "7b-u4-1", "type": 1, "content": "小茅屋的主人到底是谁？", "options": json.dumps(["只有梨花姑娘", "只有瑶族老人", "解放军、梨花姑娘、哈尼族姑娘等许多人", "只有解放军"], ensure_ascii=False), "answer": "解放军、梨花姑娘、哈尼族姑娘等许多人", "explanation": "小茅屋是许多人接力建造和维护的，体现了雷锋精神的传承。"},
    {"qid": "7b-u4-1-q4", "lid": "7b-u4-1", "type": 2, "content": "驿路梨花处处开，_________。", "answer": "雷锋精神代代传", "explanation": "文章结尾点题，歌颂了雷锋精神的广泛传播。"},
    # 青春之光
    {"qid": "7b-u4-2-q1", "lid": "7b-u4-2", "type": 1, "content": "《青春之光》主要歌颂了什么？", "options": json.dumps(["青春的美好时光", "新时代青年的奋斗精神", "爱情的美好", "友谊的珍贵"], ensure_ascii=False), "answer": "新时代青年的奋斗精神", "explanation": "文章歌颂了新时代青年在各自岗位上发光发热的精神风貌。"},
    {"qid": "7b-u4-2-q2", "lid": "7b-u4-2", "type": 2, "content": "青春是用来_________的。", "answer": "奋斗", "explanation": "文章的主题是青春与奋斗。"},
    {"qid": "7b-u4-2-q3", "lid": "7b-u4-2", "type": 1, "content": "文章中的"青春之光"指的是什么？", "options": json.dumps(["太阳的光芒", "青年人的理想和担当", "灯光", "星光"], ensure_ascii=False), "answer": "青年人的理想和担当", "explanation": ""青春之光"象征着青年人的理想、担当和奉献精神。"},
    {"qid": "7b-u4-2-q4", "lid": "7b-u4-2", "type": 2, "content": "让青春在_________中绽放光彩。", "answer": "奋斗", "explanation": "号召青年人在奋斗中实现人生价值。"},
    # 有为有不为
    {"qid": "7b-u4-3-q1", "lid": "7b-u4-3", "type": 1, "content": "《有为有不为》的作者季羡林是什么领域的著名学者？", "options": json.dumps(["物理学", "语言学、历史学", "数学", "化学"], ensure_ascii=False), "answer": "语言学、历史学", "explanation": "季羡林是著名的语言学家、历史学家、佛学家，被誉为"国学大师"。"},
    {"qid": "7b-u4-3-q2", "lid": "7b-u4-3", "type": 2, "content": "人生在世，应当_________，有所不为。", "answer": "有所为", "explanation": ""有所为有所不为"是文章的题目和中心论点。"},
    {"qid": "7b-u4-3-q3", "lid": "7b-u4-3", "type": 1, "content": "作者认为"为"与"不为"的标准是什么？", "options": json.dumps(["个人利益", "社会道德和良心", "法律法规", "他人评价"], ensure_ascii=False), "answer": "社会道德和良心", "explanation": "作者认为要以道德和良心为标尺，判断什么事该做、什么事不该做。"},
    {"qid": "7b-u4-3-q4", "lid": "7b-u4-3", "type": 2, "content": "凡事应当_________，不能随心所欲。", "answer": "三思而行", "explanation": "作者劝诫人们做事要谨慎思考，不能任性妄为。"},
    # 短文两篇
    {"qid": "7b-u4-4-q1", "lid": "7b-u4-4", "type": 4, "content": "请默写出下句", "answer": "斯是陋室，惟吾德馨。", "explanation": "出自刘禹锡《陋室铭》，开篇点明了文章主旨。", "prev": "山不在高，有仙则名。水不在深，有龙则灵。", "next": "斯是陋室，惟吾德馨。"},
    {"qid": "7b-u4-4-q2", "lid": "7b-u4-4", "type": 4, "content": "请默写出下句", "answer": "濯清涟而不妖。", "explanation": "出自周敦颐《爱莲说》，描写了莲花的高洁品格。", "prev": "予独爱莲之出淤泥而不染，", "next": "濯清涟而不妖。"},
    {"qid": "7b-u4-4-q3", "lid": "7b-u4-4", "type": 1, "content": "《陋室铭》中"何陋之有"出自哪里？", "options": json.dumps(["《论语》", "《孟子》", "《诗经》", "《尚书》"], ensure_ascii=False), "answer": "《论语》", "explanation": ""何陋之有"出自《论语·子罕》，孔子说"君子居之，何陋之有"。"},
    {"qid": "7b-u4-4-q4", "lid": "7b-u4-4", "type": 2, "content": "莲，花之_________者也。", "answer": "君子", "explanation": "作者将莲花比作君子，赞美其高洁品格。"},
    {"qid": "7b-u4-4-q5", "lid": "7b-u4-4", "type": 1, "content": "下列对两篇文章理解正确的一项是？", "options": json.dumps(["《陋室铭》表达了作者对豪华住宅的向往", "《爱莲说》批评了菊花和牡丹", "两篇文章都表现了作者不慕名利、洁身自好的品格", "《陋室铭》作者是周敦颐"], ensure_ascii=False), "answer": "两篇文章都表现了作者不慕名利、洁身自好的品格", "explanation": "刘禹锡和周敦颐都通过托物言志，表达了自己高洁的品格和不慕名利的态度。"},
    {"qid": "7b-u4-4-q6", "lid": "7b-u4-4", "type": 4, "content": "请默写出下句", "answer": "谈笑有鸿儒，往来无白丁。", "explanation": "描写了陋室环境的清幽和交往人物的高雅。", "prev": "苔痕上阶绿，草色入帘青。", "next": "谈笑有鸿儒，往来无白丁。"},
    # 井冈翠竹
    {"qid": "7b-u5-1-q1", "lid": "7b-u5-1", "type": 1, "content": "《井冈翠竹》中，翠竹象征了什么？", "options": json.dumps(["井冈山的自然风光", "井冈山人民的革命精神", "竹子的经济价值", "竹子的美丽"], ensure_ascii=False), "answer": "井冈山人民的革命精神", "explanation": "翠竹象征了井冈山人民坚贞不屈、英勇斗争的革命精神。"},
    {"qid": "7b-u5-1-q2", "lid": "7b-u5-1", "type": 2, "content": "井冈山的竹子，是革命的竹子！_________。", "answer": "它们从来不曾屈服", "explanation": "文章借竹子歌颂了井冈山人民在革命斗争中的不屈精神。"},
    {"qid": "7b-u5-1-q3", "lid": "7b-u5-1", "type": 1, "content": "文章运用的主要写作手法是什么？", "options": json.dumps(["夸张", "象征", "对比", "拟人"], ensure_ascii=False), "answer": "象征", "explanation": "文章以翠竹象征井冈山人民，是典型的象征手法。"},
    {"qid": "7b-u5-1-q4", "lid": "7b-u5-1", "type": 2, "content": "翠竹的生命力是那样的_________。", "answer": "顽强", "explanation": "描写了翠竹顽强的生命力，隐喻革命精神永不磨灭。"},
    # 紫藤萝瀑布
    {"qid": "7b-u5-2-q1", "lid": "7b-u5-2", "type": 1, "content": "《紫藤萝瀑布》的作者宗璞原名是什么？", "options": json.dumps(["冯钟璞", "杨沫", "冰心", "萧红"], ensure_ascii=False), "answer": "冯钟璞", "explanation": "宗璞，原名冯钟璞，著名女作家，哲学家冯友兰之女。"},
    {"qid": "7b-u5-2-q2", "lid": "7b-u5-2", "type": 2, "content": "花和人都会遇到各种各样的不幸，但是_________。", "answer": "生命的长河是无止境的", "explanation": "这是文章的中心句，表达了作者对生命的深刻感悟。"},
    {"qid": "7b-u5-2-q3", "lid": "7b-u5-2", "type": 1, "content": "作者从紫藤萝花中感悟到了什么？", "options": json.dumps(["花比人幸福", "生命是永恒的，要乐观面对生活", "人应该多赏花", "紫藤萝花很美丽"], ensure_ascii=False), "answer": "生命是永恒的，要乐观面对生活", "explanation": "作者由花及人，感悟到生命的美好和永恒，要珍惜生命、热爱生活。"},
    {"qid": "7b-u5-2-q4", "lid": "7b-u5-2", "type": 2, "content": "我只是伫立凝望，觉得这一条紫藤萝瀑布不只在我眼前，也在我心上缓缓流过。流着流着，它带走了这些时一直压在我心上的_________。", "answer": "焦虑和悲痛", "explanation": "紫藤萝花的生命力让作者从悲痛中解脱出来，获得了心灵的慰藉。"},
    # 外国诗二首
    {"qid": "7b-u5-3-q1", "lid": "7b-u5-3", "type": 4, "content": "请默写出下句", "answer": "不要悲伤，不要心急！", "explanation": "出自普希金《假如生活欺骗了你》，这是一首著名的哲理诗。", "prev": "假如生活欺骗了你，", "next": "不要悲伤，不要心急！"},
    {"qid": "7b-u5-3-q2", "lid": "7b-u5-3", "type": 1, "content": "《未选择的路》的作者弗罗斯特是哪国人？", "options": json.dumps(["英国", "俄国", "美国", "法国"], ensure_ascii=False), "answer": "美国", "explanation": "罗伯特·弗罗斯特是20世纪美国最受欢迎的诗人和散文家之一。"},
    {"qid": "7b-u5-3-q3", "lid": "7b-u5-3", "type": 4, "content": "请默写出下句", "answer": "可惜我不能同时去涉足。", "explanation": "出自弗罗斯特《未选择的路》，表达了对人生选择的思考。", "prev": "黄色的树林里分出两条路，", "next": "可惜我不能同时去涉足。"},
    {"qid": "7b-u5-3-q4", "lid": "7b-u5-3", "type": 1, "content": "《假如生活欺骗了你》表达了怎样的人生态度？", "options": json.dumps(["悲观消极", "乐观积极", "愤怒不满", "冷漠淡然"], ensure_ascii=False), "answer": "乐观积极", "explanation": "普希金劝慰人们在逆境中保持乐观，相信快乐的日子将会来临。"},
    {"qid": "7b-u5-3-q5", "lid": "7b-u5-3", "type": 2, "content": "而那过去了的，就会成为_________。", "answer": "亲切的怀恋", "explanation": "普希金认为，经历过苦难后回首，那些经历会成为珍贵的回忆。"},
    # 古代诗歌五首
    {"qid": "7b-u5-4-q1", "lid": "7b-u5-4", "type": 4, "content": "请默写出下句", "answer": "念天地之悠悠，独怆然而涕下！", "explanation": "出自陈子昂《登幽州台歌》，表达了孤独和悲凉的情感。", "prev": "前不见古人，后不见来者。", "next": "念天地之悠悠，独怆然而涕下！"},
    {"qid": "7b-u5-4-q2", "lid": "7b-u5-4", "type": 4, "content": "请默写出下句", "answer": "一览众山小。", "explanation": "出自杜甫《望岳》，表达了诗人不怕困难、敢于攀登绝顶、俯视一切的雄心和气概。", "prev": "会当凌绝顶，", "next": "一览众山小。"},
    {"qid": "7b-u5-4-q3", "lid": "7b-u5-4", "type": 1, "content": ""不畏浮云遮望眼，自缘身在最高层"出自谁的诗？", "options": json.dumps(["杜甫", "王安石", "陆游", "龚自珍"], ensure_ascii=False), "answer": "王安石", "explanation": "出自王安石《登飞来峰》，表达了站得高看得远的哲理。"},
    {"qid": "7b-u5-4-q4", "lid": "7b-u5-4", "type": 4, "content": "请默写出下句", "answer": "柳暗花明又一村。", "explanation": "出自陆游《游山西村》，蕴含了困境中总有希望的哲理。", "prev": "山重水复疑无路，", "next": "柳暗花明又一村。"},
    {"qid": "7b-u5-4-q5", "lid": "7b-u5-4", "type": 2, "content": "落红不是无情物，_________。", "answer": "化作春泥更护花", "explanation": "出自龚自珍《己亥杂诗》，表达了无私奉献的精神。"},
    {"qid": "7b-u5-4-q6", "lid": "7b-u5-4", "type": 1, "content": "下列诗句与作者对应不正确的一项是？", "options": json.dumps(["《登幽州台歌》——陈子昂", "《望岳》——杜甫", "《游山西村》——李白", "《己亥杂诗》——龚自珍"], ensure_ascii=False), "answer": "《游山西村》——李白", "explanation": "《游山西村》的作者是陆游，不是李白。"},
    # 太空一日
    {"qid": "7b-u6-1-q1", "lid": "7b-u6-1", "type": 1, "content": "杨利伟是中国第几位进入太空的航天员？", "options": json.dumps(["第一位", "第二位", "第三位", "第四位"], ensure_ascii=False), "answer": "第一位", "explanation": "杨利伟是中国进入太空的第一人，2003年乘坐神舟五号飞船升空。"},
    {"qid": "7b-u6-1-q2", "lid": "7b-u6-1", "type": 2, "content": "2003年10月15日，神舟五号飞船载着杨利伟飞向了_________。", "answer": "太空", "explanation": "这一天是中国航天史上的里程碑。"},
    {"qid": "7b-u6-1-q3", "lid": "7b-u6-1", "type": 1, "content": "文章中杨利伟在太空中看到了什么景象？", "options": json.dumps(["只有黑暗", "地球的美丽弧线和浩瀚星空", "外星人", "其他飞船"], ensure_ascii=False), "answer": "地球的美丽弧线和浩瀚星空", "explanation": "杨利伟在太空中看到了地球的弧线和宇宙的浩瀚，感到非常震撼。"},
    {"qid": "7b-u6-1-q4", "lid": "7b-u6-1", "type": 2, "content": "杨利伟的太空之行，标志着中国成为世界上第_________个能够独立开展载人航天活动的国家。", "answer": "三", "explanation": "中国成为继苏联（俄罗斯）和美国之后第三个独立掌握载人航天技术的国家。"},
    # 蛟龙探海
    {"qid": "7b-u6-2-q1", "lid": "7b-u6-2", "type": 1, "content": ""蛟龙号"是什么类型的潜水器？", "options": json.dumps(["无人潜水器", "载人潜水器", "遥控潜水器", "自动潜水器"], ensure_ascii=False), "answer": "载人潜水器", "explanation": ""蛟龙号"是中国自主研制的载人潜水器，最大下潜深度达7062米。"},
    {"qid": "7b-u6-2-q2", "lid": "7b-u6-2", "type": 2, "content": ""蛟龙号"深潜的意义在于探索_________的奥秘。", "answer": "深海", "explanation": ""蛟龙号"使中国具备了深海探测的能力。"},
    {"qid": "7b-u6-2-q3", "lid": "7b-u6-2", "type": 1, "content": ""蛟龙"探海体现了什么精神？", "options": json.dumps(["冒险精神", "科学探索精神", "商业精神", "娱乐精神"], ensure_ascii=False), "answer": "科学探索精神", "explanation": ""蛟龙号"的深海探测体现了中国科学家勇于探索、追求卓越的精神。"},
    {"qid": "7b-u6-2-q4", "lid": "7b-u6-2", "type": 2, "content": "中国深海探测事业_________。", "answer": "不断取得新突破", "explanation": ""蛟龙号"是中国深海科技发展的重要里程碑。"},
    # 带上她的眼睛
    {"qid": "7b-u6-3-q1", "lid": "7b-u6-3", "type": 1, "content": "《带上她的眼睛》的作者刘慈欣最著名的作品是什么？", "options": json.dumps(["《流浪地球》", "《三体》", "《球状闪电》", "《超新星纪元》"], ensure_ascii=False), "answer": "《三体》", "explanation": "刘慈欣是中国最著名的科幻作家之一，《三体》系列获得雨果奖。"},
    {"qid": "7b-u6-3-q2", "lid": "7b-u6-3", "type": 2, "content": ""眼睛"实际上是一种_________装置。", "answer": "传感", "explanation": ""眼睛"是一种可以让地心的宇航员看到地面景象的传感装置。"},
    {"qid": "7b-u6-3-q3", "lid": "7b-u6-3", "type": 1, "content": "故事中的女宇航员被困在哪里？", "options": json.dumps(["月球", "火星", "地心", "太空站"], ensure_ascii=False), "answer": "地心", "explanation": "女宇航员在执行地心探测任务时被困，再也无法返回地面。"},
    {"qid": "7b-u6-3-q4", "lid": "7b-u6-3", "type": 2, "content": "小说表达了对_________的渴望和对牺牲者的敬意。", "answer": "自由", "explanation": "被困地心的女宇航员对地面世界的渴望令人动容。"},
    # 活板
    {"qid": "7b-u6-4-q1", "lid": "7b-u6-4", "type": 1, "content": "《活板》的作者沈括是哪朝的科学家？", "options": json.dumps(["唐朝", "宋朝", "明朝", "清朝"], ensure_ascii=False), "answer": "宋朝", "explanation": "沈括是北宋著名的科学家、政治家，著有《梦溪笔谈》。"},
    {"qid": "7b-u6-4-q2", "lid": "7b-u6-4", "type": 4, "content": "请默写出下句", "answer": "自冯瀛王始印五经，已后典籍皆为板本。", "explanation": "交代了雕版印刷的历史背景。", "prev": "板印书籍，唐人尚未盛为之。", "next": "自冯瀛王始印五经，已后典籍皆为板本。"},
    {"qid": "7b-u6-4-q3", "lid": "7b-u6-4", "type": 1, "content": "活字印刷术的发明者是谁？", "options": json.dumps(["沈括", "毕昇", "蔡伦", "鲁班"], ensure_ascii=False), "answer": "毕昇", "explanation": "毕昇在北宋庆历年间（1041-1048年）发明了活字印刷术。"},
    {"qid": "7b-u6-4-q4", "lid": "7b-u6-4", "type": 2, "content": "用胶泥刻字，薄如钱唇，每字为一印，_________。", "answer": "火烧令坚", "explanation": "介绍了制作活字的方法：用胶泥刻字，火烧使其坚硬。"},
    {"qid": "7b-u6-4-q5", "lid": "7b-u6-4", "type": 1, "content": "活字印刷术比雕版印刷有哪些优点？", "options": json.dumps(["只能印一次", "活字可以重复使用，更加灵活", "制作更复杂", "成本更高"], ensure_ascii=False), "answer": "活字可以重复使用，更加灵活", "explanation": "活字印刷的最大优点是活字可以重复使用，大大提高了印刷效率。"},
]


def escape_sql(value):
    if value is None:
        return "NULL"
    return "'" + str(value).replace("'", "''").replace("\\", "\\\\") + "'"


def generate_sql():
    lines = []
    lines.append("USE xiaohua_class;")
    lines.append("")
    lines.append("-- 清空旧数据")
    lines.append("DELETE FROM questions;")
    lines.append("DELETE FROM lessons;")
    lines.append("DELETE FROM units;")
    lines.append("DELETE FROM textbooks;")
    lines.append("")

    # textbooks
    lines.append("-- 课本数据")
    for t in textbooks:
        lines.append(f"INSERT INTO textbooks (book_id, name, grade_id, subject_id, publisher, semester) VALUES ({escape_sql(t['book_id'])}, {escape_sql(t['name'])}, {escape_sql(t['grade_id'])}, {escape_sql(t['subject_id'])}, {escape_sql(t['publisher'])}, {escape_sql(t['semester'])});")
    lines.append("")

    # units
    lines.append("-- 单元数据")
    for u in units_7a + units_7b:
        lines.append(f"INSERT INTO units (unit_id, book_id, name, unit_order) VALUES ({escape_sql(u['unit_id'])}, {escape_sql(u['book_id'])}, {escape_sql(u['name'])}, {u['unit_order']});")
    lines.append("")

    # lessons
    lines.append("-- 课文数据")
    for l in lessons_7a + lessons_7b:
        lines.append(f"INSERT INTO lessons (lesson_id, title, author, lesson_type, unit_id, book_id, description) VALUES ({escape_sql(l['lesson_id'])}, {escape_sql(l['title'])}, {escape_sql(l['author'])}, {l['lesson_type']}, {escape_sql(l['unit_id'])}, {escape_sql(l['book_id'])}, {escape_sql(l['description'])});")
    lines.append("")

    # questions
    lines.append("-- 题目数据")
    for q in questions_7a + questions_7b:
        lines.append(f"INSERT INTO questions (question_id, lesson_id, question_type, content, options, correct_answer, hint, score, explanation, previous_line, next_line) VALUES ({escape_sql(q['qid'])}, {escape_sql(q['lid'])}, {q['type']}, {escape_sql(q['content'])}, {escape_sql(q.get('options'))}, {escape_sql(q['answer'])}, NULL, 10, {escape_sql(q.get('explanation'))}, {escape_sql(q.get('prev'))}, {escape_sql(q.get('next'))});")
    lines.append("")

    return "\n".join(lines)


if __name__ == "__main__":
    sql = generate_sql()
    with open("data.sql", "w", encoding="utf-8") as f:
        f.write(sql)
    print(f"已生成 data.sql，共 {len(questions_7a) + len(questions_7b)} 道题目")
