import '../../models/challenge/question.dart';

/// 生物题目本地数据 — 七年级上下册全部33课，每课5题，共165题
const Map<String, List<Question>> biologyQuestions = {
  // ========== 七年级上册 ==========

  '7a-biology-u1-s1': [
    Question(id: '7a-biology-u1-s1-q1', type: QuestionType.choice, content: '下列哪一项不是生物的共同特征？', options: ['能进行光合作用', '能生长和繁殖', '需要营养', '能对外界刺激作出反应'], correctAnswer: '能进行光合作用', explanation: '能进行光合作用只是绿色植物的特征，不是所有生物的共同特征。动物和大多数微生物都不能进行光合作用。', score: 10),
    Question(id: '7a-biology-u1-s1-q2', type: QuestionType.choice, content: '下列属于微生物的是？', options: ['蝴蝶', '柳树', '大肠杆菌', '金鱼'], correctAnswer: '大肠杆菌', explanation: '大肠杆菌是一种细菌，属于微生物。蝴蝶和金鱼是动物，柳树是植物。', score: 10),
    Question(id: '7a-biology-u1-s1-q3', type: QuestionType.fillBlank, content: '除_________外，生物都由细胞构成。', correctAnswer: '病毒', explanation: '病毒没有细胞结构，它只有蛋白质外壳和内部的遗传物质，但病毒属于生物。', score: 10),
    Question(id: '7a-biology-u1-s1-q4', type: QuestionType.trueFalse, content: '植物是生态系统中的生产者，能进行光合作用制造有机物。', correctAnswer: '正确', explanation: '植物通过光合作用将无机物转化为有机物，是生态系统中的生产者。', score: 10),
    Question(id: '7a-biology-u1-s1-q5', type: QuestionType.shortAnswer, content: '请列举生物的三个共同特征。', correctAnswer: '（1）生物的生活需要营养；（2）生物能进行呼吸；（3）生物能生长和繁殖。（其他如由细胞构成、能排泄废物、能应激、有遗传变异等均可）', explanation: '生物具有多个共同特征，这些特征可以用来判断一个物体是否属于生物。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u1-s2': [
    Question(id: '7a-biology-u1-s2-q1', type: QuestionType.choice, content: '生物学研究的对象是？', options: ['生命现象和生命活动规律', '化学反应', '天体运动', '岩石形成'], correctAnswer: '生命现象和生命活动规律', explanation: '生物学是研究生命现象和生命活动规律的科学，是自然科学的一个分支。', score: 10),
    Question(id: '7a-biology-u1-s2-q2', type: QuestionType.choice, content: '被誉为"杂交水稻之父"的我国科学家是？', options: ['钱学森', '袁隆平', '屠呦呦', '李时珍'], correctAnswer: '袁隆平', explanation: '袁隆平培育出杂交水稻，大幅度提高了水稻产量，为解决我国粮食问题做出了巨大贡献。', score: 10),
    Question(id: '7a-biology-u1-s2-q3', type: QuestionType.fillBlank, content: '17世纪_________的发明使人们看到了细胞。', correctAnswer: '显微镜', explanation: '显微镜的发明使人们第一次看到了细胞等微观结构，开创了微观生物学时代。', score: 10),
    Question(id: '7a-biology-u1-s2-q4', type: QuestionType.trueFalse, content: '达尔文提出了自然选择学说，解释了生物进化的原因。', correctAnswer: '正确', explanation: '19世纪，达尔文在《物种起源》中提出了自然选择学说，科学地解释了生物进化的原因。', score: 10),
    Question(id: '7a-biology-u1-s2-q5', type: QuestionType.shortAnswer, content: '我国在生物学领域取得了哪些重要成就？请列举两个。', correctAnswer: '袁隆平培育出杂交水稻；屠呦呦发现青蒿素（治疗疟疾）；我国科学家参与完成人类基因组计划等。', explanation: '我国在农业、医药、基因组学等生物学领域取得了世界瞩目的成就。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u1-s3': [
    Question(id: '7a-biology-u1-s3-q1', type: QuestionType.choice, content: '科学探究的第一步通常是？', options: ['得出结论', '实施实验', '提出问题', '表达交流'], correctAnswer: '提出问题', explanation: '科学探究的一般过程从发现问题、提出问题开始，然后才能作出假设和设计实验。', score: 10),
    Question(id: '7a-biology-u1-s3-q2', type: QuestionType.choice, content: '在设计对照实验时，应遵循的原则是？', options: ['多变量原则', '单一变量原则', '无变量原则', '随机变量原则'], correctAnswer: '单一变量原则', explanation: '对照实验要遵循单一变量原则，确保只有一个条件不同，这样才能确定这个条件是否影响实验结果。', score: 10),
    Question(id: '7a-biology-u1-s3-q3', type: QuestionType.fillBlank, content: '科学探究的一般过程包括：提出问题、_________、制定计划、实施实验、得出结论、表达与交流。', correctAnswer: '作出假设', explanation: '作出假设是根据已有知识和经验对问题提出可能的解释，是科学探究的重要步骤。', score: 10),
    Question(id: '7a-biology-u1-s3-q4', type: QuestionType.trueFalse, content: '在实验中，对照组和实验组的所有条件都应该完全相同。', correctAnswer: '错误', explanation: '对照组和实验组应该只有一个条件（变量）不同，其他条件都相同。如果完全一样就无法比较了。', score: 10),
    Question(id: '7a-biology-u1-s3-q5', type: QuestionType.shortAnswer, content: '什么是"单一变量原则"？请简要说明。', correctAnswer: '单一变量原则是指在设计对照实验时，除要研究的那个条件（变量）不同外，其他条件都应该相同且适宜。这样才能确保实验结果是由该变量引起的。', explanation: '单一变量原则是设计科学实验的基本原则，确保实验结论的可靠性。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u2-s1': [
    Question(id: '7a-biology-u2-s1-q1', type: QuestionType.choice, content: '植物细胞具有而动物细胞不具有的结构是？', options: ['细胞膜', '细胞质', '细胞核', '细胞壁'], correctAnswer: '细胞壁', explanation: '细胞壁是植物细胞特有的结构，起保护和支持作用。动物细胞没有细胞壁。', score: 10),
    Question(id: '7a-biology-u2-s1-q2', type: QuestionType.choice, content: '细胞中被称为"控制中心"的结构是？', options: ['细胞膜', '细胞质', '细胞核', '叶绿体'], correctAnswer: '细胞核', explanation: '细胞核含有遗传物质DNA，控制着细胞的生长、发育、繁殖等生命活动，是细胞的控制中心。', score: 10),
    Question(id: '7a-biology-u2-s1-q3', type: QuestionType.fillBlank, content: '植物细胞进行光合作用的场所是_________。', correctAnswer: '叶绿体', explanation: '叶绿体含有叶绿素，能够吸收光能进行光合作用，将无机物转化为有机物。', score: 10),
    Question(id: '7a-biology-u2-s1-q4', type: QuestionType.trueFalse, content: '所有植物细胞都有叶绿体。', correctAnswer: '错误', explanation: '不是所有植物细胞都有叶绿体。例如，根尖细胞和洋葱鳞片叶内表皮细胞没有叶绿体。', score: 10),
    Question(id: '7a-biology-u2-s1-q5', type: QuestionType.fillBlank, content: '细胞膜的主要功能是_________物质进出细胞。', correctAnswer: '控制', explanation: '细胞膜具有选择透过性，能让有用物质进入细胞，把无用物质挡在外面，同时排出细胞产生的废物。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u2-s2': [
    Question(id: '7a-biology-u2-s2-q1', type: QuestionType.choice, content: '细胞中的能量转换器不包括？', options: ['叶绿体', '线粒体', '细胞核', '无，叶绿体和线粒体都是'], correctAnswer: '细胞核', explanation: '细胞核是控制中心，不是能量转换器。叶绿体和线粒体才是细胞中的能量转换器。', score: 10),
    Question(id: '7a-biology-u2-s2-q2', type: QuestionType.choice, content: '线粒体的主要功能是？', options: ['进行光合作用', '释放有机物中的能量', '储存遗传物质', '控制物质进出'], correctAnswer: '释放有机物中的能量', explanation: '线粒体通过呼吸作用将有机物中的化学能释放出来，供细胞生命活动利用。', score: 10),
    Question(id: '7a-biology-u2-s2-q3', type: QuestionType.fillBlank, content: '细胞中的有机物主要包括糖类、脂质、_________和核酸。', correctAnswer: '蛋白质', explanation: '细胞中的有机物有糖类、脂质、蛋白质和核酸（DNA和RNA），都是含碳的化合物。', score: 10),
    Question(id: '7a-biology-u2-s2-q4', type: QuestionType.trueFalse, content: '动物细胞中既没有叶绿体也没有线粒体。', correctAnswer: '错误', explanation: '动物细胞虽然没有叶绿体，但有线粒体。线粒体是所有活细胞都有的能量转换器。', score: 10),
    Question(id: '7a-biology-u2-s2-q5', type: QuestionType.shortAnswer, content: '为什么说细胞是生命活动的基本单位？', correctAnswer: '因为细胞能独立完成物质交换、能量转换、生长繁殖等生命活动。单细胞生物的一个细胞就是一个完整的生物体，多细胞生物的每个细胞也都能独立进行生命活动。', explanation: '细胞是生物体结构和功能的基本单位，所有生命活动都在细胞中进行。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u2-s3': [
    Question(id: '7a-biology-u2-s3-q1', type: QuestionType.choice, content: '细胞分裂时，最先发生的变化是？', options: ['细胞质分裂', '细胞核分裂', '形成新的细胞壁', '细胞膜凹陷'], correctAnswer: '细胞核分裂', explanation: '细胞分裂时，细胞核先由一个分成两个，然后细胞质再分裂。', score: 10),
    Question(id: '7a-biology-u2-s3-q2', type: QuestionType.fillBlank, content: '细胞分裂时，_________先复制加倍，再平均分配到两个新细胞中。', correctAnswer: '染色体', explanation: '染色体复制加倍后平均分配，保证了新细胞含有与原来细胞相同的遗传物质。', score: 10),
    Question(id: '7a-biology-u2-s3-q3', type: QuestionType.choice, content: '细胞分裂对生物体的意义不包括？', options: ['促进生长', '繁殖后代', '更新衰老细胞', '制造有机物'], correctAnswer: '制造有机物', explanation: '制造有机物是光合作用的功能，不是细胞分裂的意义。细胞分裂的意义是促进生长、更新细胞和繁殖后代。', score: 10),
    Question(id: '7a-biology-u2-s3-q4', type: QuestionType.trueFalse, content: '细胞分裂后产生的新细胞中的遗传物质是原来的一半。', correctAnswer: '错误', explanation: '细胞分裂时染色体先复制加倍再平均分配，所以新细胞的遗传物质与原来细胞完全相同。', score: 10),
    Question(id: '7a-biology-u2-s3-q5', type: QuestionType.shortAnswer, content: '植物细胞和动物细胞的分裂有什么不同？', correctAnswer: '动物细胞分裂时细胞膜从中间凹陷缢裂成两个新细胞；植物细胞分裂时在原细胞中央形成新的细胞膜和细胞壁，将细胞隔成两个。', explanation: '由于植物细胞有细胞壁，不能像动物细胞那样凹陷，所以分裂方式有所不同。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u2-s4': [
    Question(id: '7a-biology-u2-s4-q1', type: QuestionType.choice, content: '覆盖在身体表面和器官内表面的组织是？', options: ['结缔组织', '上皮组织', '肌肉组织', '神经组织'], correctAnswer: '上皮组织', explanation: '上皮组织具有保护功能，覆盖在身体表面和体内各种管腔壁的内表面。', score: 10),
    Question(id: '7a-biology-u2-s4-q2', type: QuestionType.choice, content: '血液属于哪种组织？', options: ['上皮组织', '肌肉组织', '神经组织', '结缔组织'], correctAnswer: '结缔组织', explanation: '血液属于结缔组织，具有营养、运输等功能。结缔组织的种类很多，骨组织、软骨、血液等都属于结缔组织。', score: 10),
    Question(id: '7a-biology-u2-s4-q3', type: QuestionType.fillBlank, content: '由形态相似、结构和功能相同的细胞联合在一起形成的细胞群叫做_________。', correctAnswer: '组织', explanation: '组织是细胞分化的结果，由形态相似、结构和功能相同的细胞构成。', score: 10),
    Question(id: '7a-biology-u2-s4-q4', type: QuestionType.trueFalse, content: '肌肉组织主要由肌细胞构成，具有收缩和舒张的功能。', correctAnswer: '正确', explanation: '肌肉组织由肌细胞构成，能够收缩和舒张，从而产生运动。', score: 10),
    Question(id: '7a-biology-u2-s4-q5', type: QuestionType.fillBlank, content: '植物体内运输水分和无机盐的管道是_________。', correctAnswer: '导管', explanation: '导管属于输导组织，自下而上运输水分和无机盐。筛管运输有机物，自上而下运输。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u2-s5': [
    Question(id: '7a-biology-u2-s5-q1', type: QuestionType.choice, content: '生物体的结构层次中，植物体没有的是？', options: ['细胞', '组织', '器官', '系统'], correctAnswer: '系统', explanation: '植物体的结构层次是细胞→组织→器官→个体，没有系统这一层次。动物体才有系统。', score: 10),
    Question(id: '7a-biology-u2-s5-q2', type: QuestionType.choice, content: '下列不属于植物营养器官的是？', options: ['根', '茎', '叶', '花'], correctAnswer: '花', explanation: '花、果实、种子是植物的生殖器官，根、茎、叶是营养器官。', score: 10),
    Question(id: '7a-biology-u2-s5-q3', type: QuestionType.fillBlank, content: '由不同组织按照一定次序结合在一起构成的结构叫做_________。', correctAnswer: '器官', explanation: '器官是由不同组织构成的，能行使一定的功能。如胃、心脏、叶等都是器官。', score: 10),
    Question(id: '7a-biology-u2-s5-q4', type: QuestionType.trueFalse, content: '人体的消化系统包括口腔、咽、食道、胃、小肠、大肠等器官。', correctAnswer: '正确', explanation: '消化系统由多个消化器官按一定次序组成，共同完成消化和吸收功能。', score: 10),
    Question(id: '7a-biology-u2-s5-q5', type: QuestionType.shortAnswer, content: '请按从微观到宏观的顺序，说出人体的结构层次。', correctAnswer: '细胞 → 组织 → 器官 → 系统 → 个体。', explanation: '这是多细胞动物体的结构层次，人体按照这个层次由小到大组织起来。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s1': [
    Question(id: '7a-biology-u3-s1-q1', type: QuestionType.choice, content: '光合作用的原料是？', options: ['有机物和氧气', '二氧化碳和水', '有机物和二氧化碳', '水和氧气'], correctAnswer: '二氧化碳和水', explanation: '光合作用以二氧化碳和水为原料，在光能和叶绿体的作用下，产生有机物和氧气。', score: 10),
    Question(id: '7a-biology-u3-s1-q2', type: QuestionType.choice, content: '光合作用的意义不包括？', options: ['提供有机物', '产生氧气', '消耗二氧化碳', '释放能量'], correctAnswer: '释放能量', explanation: '释放能量是呼吸作用的功能。光合作用储存能量，呼吸作用释放能量。', score: 10),
    Question(id: '7a-biology-u3-s1-q3', type: QuestionType.fillBlank, content: '光合作用的场所是_________。', correctAnswer: '叶绿体', explanation: '叶绿体含有叶绿素，能吸收光能进行光合作用。光合作用必须在叶绿体中进行。', score: 10),
    Question(id: '7a-biology-u3-s1-q4', type: QuestionType.fillBlank, content: '光合作用将_________能转变为化学能储存在有机物中。', correctAnswer: '光', explanation: '光合作用是将光能转化为化学能的过程，化学能储存在制造的有机物中。', score: 10),
    Question(id: '7a-biology-u3-s1-q5', type: QuestionType.trueFalse, content: '光合作用只在白天进行，呼吸作用只在夜晚进行。', correctAnswer: '错误', explanation: '光合作用确实只在有光时进行，但呼吸作用白天黑夜都在进行，是活细胞每时每刻都在进行的生命活动。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s2': [
    Question(id: '7a-biology-u3-s2-q1', type: QuestionType.choice, content: '呼吸作用的主要场所是？', options: ['叶绿体', '线粒体', '细胞核', '液泡'], correctAnswer: '线粒体', explanation: '呼吸作用主要在线粒体中进行，线粒体被称为细胞的"动力工厂"。', score: 10),
    Question(id: '7a-biology-u3-s2-q2', type: QuestionType.fillBlank, content: '呼吸作用将有机物中的_________能释放出来。', correctAnswer: '化学', explanation: '呼吸作用分解有机物，将有机物中储存的化学能释放出来供细胞使用。', score: 10),
    Question(id: '7a-biology-u3-s2-q3', type: QuestionType.choice, content: '关于呼吸作用和光合作用的比较，正确的是？', options: ['两者都在叶绿体中进行', '两者都产生氧气', '呼吸作用释放能量，光合作用储存能量', '两者都只在白天进行'], correctAnswer: '呼吸作用释放能量，光合作用储存能量', explanation: '呼吸作用是释放能量的过程，光合作用是储存能量的过程。两者场所不同、条件不同。', score: 10),
    Question(id: '7a-biology-u3-s2-q4', type: QuestionType.trueFalse, content: '植物白天只进行光合作用，夜晚只进行呼吸作用。', correctAnswer: '错误', explanation: '植物白天同时进行光合作用和呼吸作用，夜晚只进行呼吸作用。呼吸作用每时每刻都在进行。', score: 10),
    Question(id: '7a-biology-u3-s2-q5', type: QuestionType.shortAnswer, content: '为什么说光合作用和呼吸作用是相互依存的关系？', correctAnswer: '光合作用制造的有机物和储存的能量是呼吸作用的物质和能量来源；呼吸作用释放的能量为光合作用等生命活动提供动力；两者在物质上也有联系——光合作用吸收的CO₂来自呼吸作用，放出的O₂被呼吸作用利用。', explanation: '光合作用和呼吸作用是生物圈中最重要的两个生理过程，它们相互依存、相互联系。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s3': [
    Question(id: '7a-biology-u3-s3-q1', type: QuestionType.choice, content: '根吸收水分和无机盐的主要部位是？', options: ['根冠', '分生区', '伸长区', '成熟区'], correctAnswer: '成熟区', explanation: '成熟区有大量根毛，大大增加了吸收面积，是吸收水分和无机盐的主要部位。', score: 10),
    Question(id: '7a-biology-u3-s3-q2', type: QuestionType.choice, content: '下列哪种无机盐能促进植物茎秆健壮？', options: ['含氮无机盐', '含磷无机盐', '含钾无机盐', '含铁无机盐'], correctAnswer: '含钾无机盐', explanation: '钾肥能促进茎秆健壮，增加抗倒伏能力。氮肥促进叶片生长，磷肥促进开花结果。', score: 10),
    Question(id: '7a-biology-u3-s3-q3', type: QuestionType.fillBlank, content: '当根毛细胞的细胞液浓度_________周围土壤溶液浓度时，细胞吸水。', correctAnswer: '大于', explanation: '水分从低浓度流向高浓度。当细胞液浓度大于土壤溶液浓度时，水从土壤进入细胞。', score: 10),
    Question(id: '7a-biology-u3-s3-q4', type: QuestionType.trueFalse, content: '给植物一次施肥过多会导致"烧苗"，是因为根细胞失水。', correctAnswer: '正确', explanation: '施肥过多使土壤溶液浓度大于根毛细胞液浓度，根细胞失水萎蔫，造成"烧苗"。', score: 10),
    Question(id: '7a-biology-u3-s3-q5', type: QuestionType.fillBlank, content: '植物需要量最多的三种无机盐分别是含氮、含磷和含_________的无机盐。', correctAnswer: '钾', explanation: '氮、磷、钾是植物生长需要量最多的三种无机盐，被称为"肥料三要素"。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s4': [
    Question(id: '7a-biology-u3-s4-q1', type: QuestionType.choice, content: '植物体内运输水分和无机盐的结构是？', options: ['筛管', '导管', '形成层', '表皮'], correctAnswer: '导管', explanation: '导管位于木质部，自下而上运输水分和无机盐。筛管运输有机物，方向自上而下。', score: 10),
    Question(id: '7a-biology-u3-s4-q2', type: QuestionType.fillBlank, content: '植物体内运输有机物的管道是_________。', correctAnswer: '筛管', explanation: '筛管位于韧皮部，运输光合作用制造的有机物，方向是自上而下。', score: 10),
    Question(id: '7a-biology-u3-s4-q3', type: QuestionType.choice, content: '水分在植物体内向上运输的主要动力来自？', options: ['光合作用', '呼吸作用', '蒸腾作用', '吸收作用'], correctAnswer: '蒸腾作用', explanation: '蒸腾作用产生蒸腾拉力，是水分向上运输的主要动力。', score: 10),
    Question(id: '7a-biology-u3-s4-q4', type: QuestionType.trueFalse, content: '导管细胞是活细胞，具有完整的细胞结构。', correctAnswer: '错误', explanation: '导管细胞是死细胞，没有细胞质和细胞核，上下细胞之间的细胞壁消失，形成中空的管道。', score: 10),
    Question(id: '7a-biology-u3-s4-q5', type: QuestionType.shortAnswer, content: '请从结构和功能上区分导管和筛管。', correctAnswer: '导管位于木质部，由死细胞构成，运输水和无机盐，方向自下而上；筛管位于韧皮部，由活细胞构成，运输有机物，方向自上而下。', explanation: '导管和筛管是植物体内两种重要的输导组织，结构和功能各不相同。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s5': [
    Question(id: '7a-biology-u3-s5-q1', type: QuestionType.choice, content: '蒸腾作用的主要通道是？', options: ['导管', '筛管', '气孔', '根毛'], correctAnswer: '气孔', explanation: '气孔是蒸腾作用的主要通道，也是气体交换的门户。气孔由保卫细胞围成。', score: 10),
    Question(id: '7a-biology-u3-s5-q2', type: QuestionType.fillBlank, content: '气孔由一对_________形的保卫细胞围成。', correctAnswer: '半月', explanation: '保卫细胞呈半月形，吸水膨胀时气孔张开，失水收缩时气孔关闭。', score: 10),
    Question(id: '7a-biology-u3-s5-q3', type: QuestionType.choice, content: '蒸腾作用的意义不包括？', options: ['促进水和无机盐运输', '降低植物体温度', '制造有机物', '参与水循环'], correctAnswer: '制造有机物', explanation: '制造有机物是光合作用的功能。蒸腾作用的意义是促进运输、降低温度和参与水循环。', score: 10),
    Question(id: '7a-biology-u3-s5-q4', type: QuestionType.trueFalse, content: '一般情况下，气孔白天张开，夜晚关闭。', correctAnswer: '正确', explanation: '一般白天光照充足时气孔张开进行气体交换和蒸腾，夜晚关闭减少水分流失。', score: 10),
    Question(id: '7a-biology-u3-s5-q5', type: QuestionType.shortAnswer, content: '为什么植物在干旱环境中会通过关闭气孔或落叶来适应？', correctAnswer: '关闭气孔和落叶可以减少水分通过蒸腾作用散失，帮助植物在干旱条件下保存水分，维持生命活动。', explanation: '这是植物适应干旱环境的重要方式。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s6': [
    Question(id: '7a-biology-u3-s6-q1', type: QuestionType.choice, content: '植物在生物圈中最重要的作用是？', options: ['提供建材', '作为生产者制造有机物和氧气', '美化环境', '提供燃料'], correctAnswer: '作为生产者制造有机物和氧气', explanation: '植物作为生产者，通过光合作用为生物圈提供有机物和氧气，这是最根本的作用。', score: 10),
    Question(id: '7a-biology-u3-s6-q2', type: QuestionType.choice, content: '被称为"活化石"的我国珍稀植物是？', options: ['珙桐', '水杉', '银杏', '金钱松'], correctAnswer: '银杏', explanation: '银杏是我国特有的珍稀植物，被称为"活化石"。珙桐被称为"鸽子树"。', score: 10),
    Question(id: '7a-biology-u3-s6-q3', type: QuestionType.fillBlank, content: '绿色植物通过_________作用维持大气中的碳-氧平衡。', correctAnswer: '光合', explanation: '光合作用吸收CO₂，释放O₂，与呼吸作用共同维持大气中CO₂和O₂含量的相对稳定。', score: 10),
    Question(id: '7a-biology-u3-s6-q4', type: QuestionType.trueFalse, content: '保护植物资源只需要建立自然保护区就够了。', correctAnswer: '错误', explanation: '保护植物资源需要多种措施配合：建立自然保护区、迁地保护、法律保护、宣传教育等。', score: 10),
    Question(id: '7a-biology-u3-s6-q5', type: QuestionType.fillBlank, content: '绿色植物通过_________作用参与生物圈的水循环。', correctAnswer: '蒸腾', explanation: '蒸腾作用使水分从植物体散失到大气中，增加空气湿度，参与水循环，促进降水。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s7': [
    Question(id: '7a-biology-u3-s7-q1', type: QuestionType.choice, content: '种子萌发时最先突破种皮的是？', options: ['胚芽', '胚轴', '胚根', '子叶'], correctAnswer: '胚根', explanation: '种子萌发时，胚根最先突破种皮，向地生长，发育成植物的根。', score: 10),
    Question(id: '7a-biology-u3-s7-q2', type: QuestionType.choice, content: '种子萌发不需要的条件是？', options: ['适量水分', '充足空气', '适宜温度', '光照'], correctAnswer: '光照', explanation: '大多数种子萌发不需要光照。种子萌发需要适量的水分、充足的空气（氧气）和适宜的温度。', score: 10),
    Question(id: '7a-biology-u3-s7-q3', type: QuestionType.fillBlank, content: '双子叶植物种子的营养物质储存在_________中。', correctAnswer: '子叶', explanation: '双子叶植物如菜豆，有两片子叶，营养物质储存在子叶中。单子叶植物的营养物质储存在胚乳中。', score: 10),
    Question(id: '7a-biology-u3-s7-q4', type: QuestionType.trueFalse, content: '所有完整的种子在任何条件下都能萌发。', correctAnswer: '错误', explanation: '即使种子完整，如果处于休眠期或环境条件不适宜（缺水、缺氧气、温度不适），也不能萌发。', score: 10),
    Question(id: '7a-biology-u3-s7-q5', type: QuestionType.fillBlank, content: '胚由胚芽、_________、胚根和子叶四部分组成。', correctAnswer: '胚轴', explanation: '胚是种子的主要部分，由胚芽、胚轴、胚根和子叶组成，是新植物的幼体。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s8': [
    Question(id: '7a-biology-u3-s8-q1', type: QuestionType.choice, content: '根生长的关键部位是？', options: ['根冠和成熟区', '分生区和伸长区', '成熟区和分生区', '根冠和伸长区'], correctAnswer: '分生区和伸长区', explanation: '分生区细胞分裂增加细胞数目，伸长区细胞伸长增加细胞体积，两者共同使根生长。', score: 10),
    Question(id: '7a-biology-u3-s8-q2', type: QuestionType.fillBlank, content: '使茎不断长高的芽是_________。', correctAnswer: '顶芽', explanation: '顶芽位于茎的顶端，含有分生组织，其生长使茎向上长高。', score: 10),
    Question(id: '7a-biology-u3-s8-q3', type: QuestionType.choice, content: '使茎加粗生长的结构是？', options: ['表皮', '形成层', '木质部', '韧皮部'], correctAnswer: '形成层', explanation: '形成层是分生组织，细胞分裂向外产生韧皮部、向内产生木质部，使茎不断加粗。', score: 10),
    Question(id: '7a-biology-u3-s8-q4', type: QuestionType.trueFalse, content: '根冠的主要功能是吸收水分和无机盐。', correctAnswer: '错误', explanation: '根冠的功能是保护根尖的分生区。吸收水分和无机盐是成熟区（根毛区）的功能。', score: 10),
    Question(id: '7a-biology-u3-s8-q5', type: QuestionType.shortAnswer, content: '为什么根能不断长长？请从结构和功能两个角度说明。', correctAnswer: '根尖的分生区细胞具有分裂能力，不断产生新细胞；伸长区细胞迅速伸长，使根尖向前推进。这两者的共同作用使根不断长长。', explanation: '分生区提供新细胞来源，伸长区使细胞变长，根因此不断生长。', score: 10),
  ],

  // ========== 七年级上册 ==========

  '7a-biology-u3-s9': [
    Question(id: '7a-biology-u3-s9-q1', type: QuestionType.choice, content: '花的主要结构是？', options: ['花萼和花冠', '雄蕊和雌蕊', '花柄和花托', '花瓣和花蕊'], correctAnswer: '雄蕊和雌蕊', explanation: '雄蕊和雌蕊与果实和种子的形成直接相关，是花的主要结构。花萼和花冠起保护作用。', score: 10),
    Question(id: '7a-biology-u3-s9-q2', type: QuestionType.fillBlank, content: '花粉从花药落到雌蕊柱头上的过程叫做_________。', correctAnswer: '传粉', explanation: '传粉是受精的前提，花粉只有落到柱头上才能萌发形成花粉管完成受精。', score: 10),
    Question(id: '7a-biology-u3-s9-q3', type: QuestionType.choice, content: '受精后，发育成果实的是？', options: ['胚珠', '子房', '子房壁', '柱头'], correctAnswer: '子房', explanation: '受精后子房发育成果实，子房壁发育成果皮，胚珠发育成种子。', score: 10),
    Question(id: '7a-biology-u3-s9-q4', type: QuestionType.fillBlank, content: '虫媒花一般具有鲜艳的花冠和芳香的_________。', correctAnswer: '气味', explanation: '虫媒花依靠昆虫传粉，鲜艳的颜色和芳香的气味能吸引昆虫前来采蜜传粉。', score: 10),
    Question(id: '7a-biology-u3-s9-q5', type: QuestionType.trueFalse, content: '我们吃的桃子果肉是由子房壁发育而来的。', correctAnswer: '正确', explanation: '桃是真果，果肉（中果皮）由子房壁发育而来。我们吃的桃肉就是果皮的一部分。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s1': [
    Question(id: '7b-biology-u4-s1-q1', type: QuestionType.choice, content: '人体最主要的供能物质是？', options: ['蛋白质', '脂肪', '糖类', '维生素'], correctAnswer: '糖类', explanation: '糖类是人体最主要的供能物质，约占人体所需能量的60%-70%。', score: 10),
    Question(id: '7b-biology-u4-s1-q2', type: QuestionType.fillBlank, content: '缺乏维生素C容易患_________。', correctAnswer: '坏血病', explanation: '维生素C参与胶原蛋白的合成，缺乏维生素C会导致毛细血管脆性增加，出现牙龈出血等症状，即坏血病。', score: 10),
    Question(id: '7b-biology-u4-s1-q3', type: QuestionType.choice, content: '构成人体细胞的基本物质是？', options: ['糖类', '脂肪', '蛋白质', '水'], correctAnswer: '蛋白质', explanation: '蛋白质是构成细胞的基本物质，也是人体生长发育和组织更新的重要原料。', score: 10),
    Question(id: '7b-biology-u4-s1-q4', type: QuestionType.fillBlank, content: '人体内含量最多的物质是_________。', correctAnswer: '水', explanation: '水约占成年人体重的60%-70%，参与体内物质运输、体温调节等多种生理功能。', score: 10),
    Question(id: '7b-biology-u4-s1-q5', type: QuestionType.trueFalse, content: '维生素能为人体提供能量。', correctAnswer: '错误', explanation: '维生素既不是构成细胞的主要原料，也不能为人体提供能量。人体对维生素需求量很少，但不可缺少。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s2': [
    Question(id: '7b-biology-u4-s2-q1', type: QuestionType.choice, content: '消化和吸收的主要场所是？', options: ['口腔', '胃', '小肠', '大肠'], correctAnswer: '小肠', explanation: '小肠长5-6米，内壁有皱襞和绒毛，是消化和吸收的主要场所。', score: 10),
    Question(id: '7b-biology-u4-s2-q2', type: QuestionType.fillBlank, content: '淀粉最终被消化成_________才能被人体吸收。', correctAnswer: '葡萄糖', explanation: '淀粉在口腔初步消化为麦芽糖，到小肠最终消化为葡萄糖才能被吸收。', score: 10),
    Question(id: '7b-biology-u4-s2-q3', type: QuestionType.choice, content: '关于胆汁的说法，正确的是？', options: ['由胆囊分泌', '含有消化酶', '能乳化脂肪', '分泌到小肠消化脂肪'], correctAnswer: '能乳化脂肪', explanation: '胆汁由肝脏分泌（胆囊储存），不含消化酶，但能乳化脂肪增大与酶的接触面积。', score: 10),
    Question(id: '7b-biology-u4-s2-q4', type: QuestionType.trueFalse, content: '蛋白质在胃中被彻底消化为氨基酸。', correctAnswer: '错误', explanation: '蛋白质在胃中只被胃蛋白酶初步消化，彻底的消化和吸收主要在小肠中完成。', score: 10),
    Question(id: '7b-biology-u4-s2-q5', type: QuestionType.fillBlank, content: '小肠绒毛壁和毛细血管壁都只由_________层上皮细胞构成。', correctAnswer: '一', explanation: '绒毛壁和毛细血管壁都很薄，只有一层上皮细胞，有利于营养物质的吸收。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s3': [
    Question(id: '7b-biology-u4-s3-q1', type: QuestionType.choice, content: '在平衡膳食宝塔中，每天应该摄入最多的是？', options: ['油脂类', '鱼肉蛋类', '蔬菜水果', '谷类'], correctAnswer: '谷类', explanation: '谷类食物（米饭、面食等）是主食，为人体提供主要能量，在膳食宝塔底层，应摄入最多。', score: 10),
    Question(id: '7b-biology-u4-s3-q2', type: QuestionType.choice, content: '青少年应特别注意补充哪些营养物质？', options: ['脂肪和糖类', '蛋白质和钙', '维生素和油脂', '糖类和水'], correctAnswer: '蛋白质和钙', explanation: '青少年处于生长发育期，蛋白质是细胞组成的基本物质，钙有利于骨骼生长。', score: 10),
    Question(id: '7b-biology-u4-s3-q3', type: QuestionType.fillBlank, content: '购买食品时应注意查看是否有生产许可证、生产日期和_________。', correctAnswer: '保质期', explanation: '食品安全要求关注食品的保质期，过了保质期的食品可能已经变质，不能再食用。', score: 10),
    Question(id: '7b-biology-u4-s3-q4', type: QuestionType.trueFalse, content: '不吃早餐有助于减肥，是一种健康的生活方式。', correctAnswer: '错误', explanation: '不吃早餐不利于健康，可能导致上午精力不足、注意力不集中，反而可能引起中午暴饮暴食。', score: 10),
    Question(id: '7b-biology-u4-s3-q5', type: QuestionType.shortAnswer, content: '请简要说明合理膳食的基本原则。', correctAnswer: '营养全面（不偏食挑食），比例适当（主食为主、荤素搭配），饮食有规律（按时进餐、不暴饮暴食）。', explanation: '合理膳食是健康生活的基础，对青少年生长发育尤为重要。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s4': [
    Question(id: '7b-biology-u4-s4-q1', type: QuestionType.choice, content: '具有运输氧气功能的血细胞是？', options: ['红细胞', '白细胞', '血小板', '血浆'], correctAnswer: '红细胞', explanation: '红细胞含有血红蛋白，能结合并运输氧气。红细胞数量不足会引起贫血。', score: 10),
    Question(id: '7b-biology-u4-s4-q2', type: QuestionType.fillBlank, content: '人体有炎症时，血液中_________数量会增多。', correctAnswer: '白细胞', explanation: '白细胞能吞噬病菌，当身体有炎症时白细胞数量会明显增多。', score: 10),
    Question(id: '7b-biology-u4-s4-q3', type: QuestionType.choice, content: '具有止血和凝血功能的是？', options: ['红细胞', '白细胞', '血小板', '血浆'], correctAnswer: '血小板', explanation: '血小板是最小的血细胞，没有细胞核，具有止血和加速凝血的功能。', score: 10),
    Question(id: '7b-biology-u4-s4-q4', type: QuestionType.trueFalse, content: '成熟的红细胞和白细胞的细胞核都在细胞成熟后退化消失了。', correctAnswer: '错误', explanation: '成熟的红细胞没有细胞核，但白细胞有细胞核。血小板也没有细胞核。', score: 10),
    Question(id: '7b-biology-u4-s4-q5', type: QuestionType.fillBlank, content: '输血时应以输_________型血为原则。', correctAnswer: '同', explanation: '输血原则是输同型血。紧急情况下O型可少量输给其他血型，AB型可少量接受其他血型。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s5': [
    Question(id: '7b-biology-u4-s5-q1', type: QuestionType.choice, content: '心脏四个腔中，壁最厚的是？', options: ['左心房', '左心室', '右心房', '右心室'], correctAnswer: '左心室', explanation: '左心室负责将血液泵入主动脉输送到全身，射血距离最远，需要更大的力量，所以壁最厚。', score: 10),
    Question(id: '7b-biology-u4-s5-q2', type: QuestionType.fillBlank, content: '体循环的起点是_________。', correctAnswer: '左心室', explanation: '体循环从左心室开始，血液经主动脉流向全身各处。', score: 10),
    Question(id: '7b-biology-u4-s5-q3', type: QuestionType.choice, content: '肺循环中，血液流经肺部后发生的变化是？', options: ['动脉血变静脉血', '静脉血变动脉血', '不变化', '血液量减少'], correctAnswer: '静脉血变动脉血', explanation: '肺循环中血液在肺部排出二氧化碳、获得氧气，静脉血变为动脉血。', score: 10),
    Question(id: '7b-biology-u4-s5-q4', type: QuestionType.trueFalse, content: '静脉血管内有静脉瓣，可以防止血液倒流。', correctAnswer: '正确', explanation: '静脉内有静脉瓣，只允许血液向心脏方向流动，防止倒流。动脉内没有瓣膜。', score: 10),
    Question(id: '7b-biology-u4-s5-q5', type: QuestionType.fillBlank, content: '毛细血管壁只由_________层上皮细胞构成，有利于物质交换。', correctAnswer: '一', explanation: '毛细血管壁很薄，血流速度很慢，有利于血液与组织细胞之间进行物质交换。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s6': [
    Question(id: '7b-biology-u4-s6-q1', type: QuestionType.choice, content: '人体主要的直接供能物质是？', options: ['蛋白质', '脂肪', '糖类', '维生素'], correctAnswer: '糖类', explanation: '糖类是人体主要的供能物质，最先被消耗利用。脂肪是备用能源，蛋白质一般不作供能。', score: 10),
    Question(id: '7b-biology-u4-s6-q2', type: QuestionType.choice, content: '等量的下列物质中，含能量最多的是？', options: ['糖类', '蛋白质', '脂肪', '水'], correctAnswer: '脂肪', explanation: '脂肪是高效的储能物质，同等质量下脂肪所含能量约为糖类或蛋白质的两倍多。', score: 10),
    Question(id: '7b-biology-u4-s6-q3', type: QuestionType.fillBlank, content: '人体内的有机物氧化分解是在_________（填"高温"或"温和"）条件下进行的。', correctAnswer: '温和', explanation: '体内呼吸作用在37°C左右的温和条件下由酶催化进行，与体外燃烧的高温条件不同。', score: 10),
    Question(id: '7b-biology-u4-s6-q4', type: QuestionType.trueFalse, content: '人体生命活动所需的能量全部来自糖类。', correctAnswer: '错误', explanation: '糖类是主要供能物质，但脂肪和蛋白质在特定情况下也能为人体供能。', score: 10),
    Question(id: '7b-biology-u4-s6-q5', type: QuestionType.shortAnswer, content: '人体内的有机物氧化分解与体外燃烧有什么异同？', correctAnswer: '相同点：都需要氧气，都产生二氧化碳和水，都释放能量。不同点：体内是温和条件下酶催化的逐步反应，能量逐步释放；体外燃烧是高温剧烈反应，能量一下子释放。', explanation: '两者原理相同但发生方式不同，体内呼吸作用更高效、更安全。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s7': [
    Question(id: '7b-biology-u4-s7-q1', type: QuestionType.choice, content: '气体交换的场所是？', options: ['鼻', '气管', '肺', '支气管'], correctAnswer: '肺', explanation: '肺是呼吸系统的主要器官，是进行气体交换的场所。肺泡是肺进行气体交换的结构单位。', score: 10),
    Question(id: '7b-biology-u4-s7-q2', type: QuestionType.fillBlank, content: '吸气时，肋间肌和膈肌_________（填"收缩"或"舒张"）。', correctAnswer: '收缩', explanation: '吸气时肋间肌和膈肌收缩，胸腔容积增大，肺扩张，肺内气压降低，外界空气被吸入。', score: 10),
    Question(id: '7b-biology-u4-s7-q3', type: QuestionType.choice, content: '肺泡适于气体交换的特点不包括？', options: ['壁薄仅一层细胞', '数量多', '外有丰富毛细血管', '壁厚有弹性'], correctAnswer: '壁厚有弹性', explanation: '肺泡壁很薄（只有一层上皮细胞），不是壁厚。其他特点都是肺泡适于气体交换的结构特征。', score: 10),
    Question(id: '7b-biology-u4-s7-q4', type: QuestionType.trueFalse, content: '在肺泡处，氧气从血液进入肺泡，二氧化碳从肺泡进入血液。', correctAnswer: '错误', explanation: '在肺泡处正好相反：氧气从肺泡进入血液（肺泡中氧气浓度高），二氧化碳从血液进入肺泡（血液中二氧化碳浓度高）。', score: 10),
    Question(id: '7b-biology-u4-s7-q5', type: QuestionType.fillBlank, content: '呼吸道不仅是气体进出的通道，还能_________、湿润和清洁吸入的空气。', correctAnswer: '温暖', explanation: '呼吸道黏膜内有丰富的毛细血管，能温暖吸入的冷空气，保护肺部不受寒冷空气的刺激。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s8': [
    Question(id: '7b-biology-u4-s8-q1', type: QuestionType.choice, content: '下列属于排泄的是？', options: ['排便', '排尿', '吐痰', '流鼻涕'], correctAnswer: '排尿', explanation: '排尿是排泄（排出代谢废物尿素等）。排便属于排遗（食物残渣未参与细胞代谢）。', score: 10),
    Question(id: '7b-biology-u4-s8-q2', type: QuestionType.fillBlank, content: '二氧化碳主要通过_________系统排出体外。', correctAnswer: '呼吸', explanation: '二氧化碳是细胞呼吸产生的代谢废物，通过呼吸系统（肺）排出体外。', score: 10),
    Question(id: '7b-biology-u4-s8-q3', type: QuestionType.choice, content: '排泄的最主要途径是？', options: ['呼吸系统', '皮肤出汗', '泌尿系统', '消化系统'], correctAnswer: '泌尿系统', explanation: '泌尿系统通过形成尿液排出绝大部分的代谢废物（尿素、多余水和无机盐），是排泄的主要途径。', score: 10),
    Question(id: '7b-biology-u4-s8-q4', type: QuestionType.trueFalse, content: '粪便的排出属于排泄。', correctAnswer: '错误', explanation: '粪便排出属于排遗，因为粪便中的食物残渣没有进入人体细胞参与代谢。排泄专指代谢废物的排出。', score: 10),
    Question(id: '7b-biology-u4-s8-q5', type: QuestionType.fillBlank, content: '汗液中含有水、无机盐和少量_________。', correctAnswer: '尿素', explanation: '皮肤通过汗腺分泌汗液，排出水、无机盐和少量尿素等代谢废物。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s9': [
    Question(id: '7b-biology-u4-s9-q1', type: QuestionType.choice, content: '肾脏的结构和功能单位是？', options: ['肾小体', '肾小球', '肾单位', '肾小管'], correctAnswer: '肾单位', explanation: '每个肾脏约有100万个肾单位，每个肾单位由肾小体和肾小管组成，是尿液形成的基本单位。', score: 10),
    Question(id: '7b-biology-u4-s9-q2', type: QuestionType.fillBlank, content: '尿的形成包括肾小球的_________作用和肾小管的重吸收作用。', correctAnswer: '滤过', explanation: '肾小球将血液中除血细胞和大分子蛋白质外的物质滤出形成原尿。', score: 10),
    Question(id: '7b-biology-u4-s9-q3', type: QuestionType.choice, content: '原尿与血液相比，不含有的成分是？', options: ['水', '葡萄糖', '血细胞和大分子蛋白质', '无机盐'], correctAnswer: '血细胞和大分子蛋白质', explanation: '肾小球的滤过作用不允许血细胞和大分子蛋白质通过，所以原尿中不含这两种成分。', score: 10),
    Question(id: '7b-biology-u4-s9-q4', type: QuestionType.trueFalse, content: '正常人的尿液中不含葡萄糖是因为葡萄糖被肾小管全部重吸收了。', correctAnswer: '正确', explanation: '健康人原尿中的葡萄糖被肾小管全部重吸收回血液，所以终尿中不含葡萄糖。', score: 10),
    Question(id: '7b-biology-u4-s9-q5', type: QuestionType.shortAnswer, content: '如果某人的尿液中出现蛋白质，可能是什么部位出了问题？', correctAnswer: '可能是肾小球发生了病变，导致大分子蛋白质通过肾小球滤出到原尿中，超出了肾小管的重吸收能力。', explanation: '正常情况下大分子蛋白质不能通过肾小球，如果肾小球通透性增大就会出现蛋白尿。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s10': [
    Question(id: '7b-biology-u4-s10-q1', type: QuestionType.choice, content: '皮肤中具有分裂能力的细胞位于？', options: ['角质层', '生发层', '真皮', '皮下组织'], correctAnswer: '生发层', explanation: '表皮的生发层细胞具有分裂能力，不断产生新细胞补充脱落的角质层细胞。', score: 10),
    Question(id: '7b-biology-u4-s10-q2', type: QuestionType.fillBlank, content: '皮肤通过_________分泌皮脂来滋润皮肤和毛发。', correctAnswer: '皮脂腺', explanation: '皮脂腺分泌皮脂，有滋润皮肤和毛发、防止水分过度蒸发的作用。', score: 10),
    Question(id: '7b-biology-u4-s10-q3', type: QuestionType.choice, content: '皮肤的功能不包括？', options: ['保护', '感觉', '消化吸收', '调节体温'], correctAnswer: '消化吸收', explanation: '皮肤有保护、感觉、调节体温、排泄和分泌等功能，但没有消化吸收功能。', score: 10),
    Question(id: '7b-biology-u4-s10-q4', type: QuestionType.trueFalse, content: '皮肤的表皮层含有丰富的血管和神经。', correctAnswer: '错误', explanation: '表皮层没有血管和神经（所以表皮擦伤不出血、不疼）。血管和神经位于真皮层。', score: 10),
    Question(id: '7b-biology-u4-s10-q5', type: QuestionType.fillBlank, content: '天热时皮肤出汗，汗液_________带走热量，起到降温作用。', correctAnswer: '蒸发', explanation: '汗液蒸发是一个吸热过程，能带走身体热量，帮助维持体温恒定。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s11': [
    Question(id: '7b-biology-u4-s11-q1', type: QuestionType.choice, content: '神经系统结构和功能的基本单位是？', options: ['细胞体', '神经元', '神经纤维', '反射弧'], correctAnswer: '神经元', explanation: '神经元即神经细胞，是神经系统结构和功能的基本单位，能感受刺激和传导兴奋。', score: 10),
    Question(id: '7b-biology-u4-s11-q2', type: QuestionType.fillBlank, content: '反射弧由感受器、传入神经、_________、传出神经和效应器组成。', correctAnswer: '神经中枢', explanation: '反射弧是完成反射的结构基础，五个部分缺一不可。', score: 10),
    Question(id: '7b-biology-u4-s11-q3', type: QuestionType.choice, content: '被称为"生命中枢"，调节心跳、呼吸的结构是？', options: ['大脑', '小脑', '脑干', '脊髓'], correctAnswer: '脑干', explanation: '脑干调节心跳、呼吸、血压等基本生命活动，损伤后可能危及生命。', score: 10),
    Question(id: '7b-biology-u4-s11-q4', type: QuestionType.trueFalse, content: '小脑的主要功能是维持身体平衡和协调随意运动。', correctAnswer: '正确', explanation: '小脑位于大脑后方，主要维持身体平衡，协调随意运动。小脑受损会出现走路不稳等症状。', score: 10),
    Question(id: '7b-biology-u4-s11-q5', type: QuestionType.shortAnswer, content: '请解释"缩手反射"的反射弧过程。', correctAnswer: '手部皮肤感受器感受到烫的刺激→传入神经将信号传到脊髓神经中枢→传出神经将指令传回手臂肌肉（效应器）→肌肉收缩、手缩回。', explanation: '缩手反射是一种简单的脊髓反射，通过反射弧完成，速度快且不需要大脑参与。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s12': [
    Question(id: '7b-biology-u4-s12-q1', type: QuestionType.choice, content: '眼球中能折射光线的结构主要是？', options: ['角膜', '瞳孔', '晶状体', '视网膜'], correctAnswer: '晶状体', explanation: '晶状体像凸透镜，能折射光线使物体成像在视网膜上。角膜也有折射作用但晶状体是主要的。', score: 10),
    Question(id: '7b-biology-u4-s12-q2', type: QuestionType.fillBlank, content: '视觉最终是在大脑的_________中枢形成的。', correctAnswer: '视觉', explanation: '视网膜只是成像的"屏幕"，真正的视觉是在大脑的视觉中枢形成的。', score: 10),
    Question(id: '7b-biology-u4-s12-q3', type: QuestionType.choice, content: '近视眼需要配戴什么透镜矫正？', options: ['凸透镜', '凹透镜', '平面镜', '凸面镜'], correctAnswer: '凹透镜', explanation: '近视是成像在视网膜前，凹透镜使光线发散，让成像后移落在视网膜上。', score: 10),
    Question(id: '7b-biology-u4-s12-q4', type: QuestionType.fillBlank, content: '中耳的三块听小骨起到_________声波振动的作用。', correctAnswer: '放大', explanation: '鼓膜的振动通过三块听小骨传递并放大后送入内耳。', score: 10),
    Question(id: '7b-biology-u4-s12-q5', type: QuestionType.trueFalse, content: '近视是由晶状体曲度过小导致的。', correctAnswer: '错误', explanation: '近视通常是由晶状体曲度过大或眼球前后径过长导致的，远处物体成像在视网膜前方。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s13': [
    Question(id: '7b-biology-u4-s13-q1', type: QuestionType.choice, content: '分泌生长激素的内分泌腺是？', options: ['甲状腺', '垂体', '胰岛', '肾上腺'], correctAnswer: '垂体', explanation: '垂体被称为"内分泌腺之王"，分泌生长激素等多种激素，调节生长发育。', score: 10),
    Question(id: '7b-biology-u4-s13-q2', type: QuestionType.fillBlank, content: '胰岛素由_________分泌，作用是降低血糖浓度。', correctAnswer: '胰岛', explanation: '胰岛是散布在胰腺中的内分泌细胞团，分泌胰岛素调节血糖。胰岛素不足会导致糖尿病。', score: 10),
    Question(id: '7b-biology-u4-s13-q3', type: QuestionType.choice, content: '幼年时甲状腺激素分泌不足会患？', options: ['侏儒症', '巨人症', '呆小症', '糖尿病'], correctAnswer: '呆小症', explanation: '呆小症是幼年甲状腺激素分泌不足导致的，智力低下、身材矮小。侏儒症是生长激素不足。', score: 10),
    Question(id: '7b-biology-u4-s13-q4', type: QuestionType.trueFalse, content: '外分泌腺有导管，激素通过导管排出。', correctAnswer: '错误', explanation: '内分泌腺没有导管，激素直接进入血液。外分泌腺（如汗腺、唾液腺）有导管，但分泌的不是激素。', score: 10),
    Question(id: '7b-biology-u4-s13-q5', type: QuestionType.fillBlank, content: '神经调节快速准确但范围_________，激素调节缓慢持久但范围广泛。', correctAnswer: '局限', explanation: '神经调节通过神经纤维传导，速度快但只作用于特定目标。激素通过血液遍布全身，作用范围广。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s14': [
    Question(id: '7b-biology-u4-s14-q1', type: QuestionType.choice, content: '人体骨骼中具有造血功能的结构是？', options: ['骨膜', '骨质', '骨髓', '关节'], correctAnswer: '骨髓', explanation: '红骨髓位于骨松质的腔隙内和长骨的骨髓腔内，具有造血功能。', score: 10),
    Question(id: '7b-biology-u4-s14-q2', type: QuestionType.fillBlank, content: '骨中含有_________物使骨坚硬，含有有机物使骨有韧性。', correctAnswer: '无机', explanation: '无机物主要是钙盐，使骨坚硬；有机物主要是骨胶原蛋白，使骨有韧性。两者结合使骨既坚硬又有韧性。', score: 10),
    Question(id: '7b-biology-u4-s14-q3', type: QuestionType.choice, content: '关节腔内含有滑液的作用是？', options: ['造血', '营养骨', '减少摩擦', '连接骨'], correctAnswer: '减少摩擦', explanation: '滑液由关节囊内壁分泌，起润滑作用，减少关节运动时的摩擦力。', score: 10),
    Question(id: '7b-biology-u4-s14-q4', type: QuestionType.trueFalse, content: '老年人骨中有机物含量高，所以容易骨折。', correctAnswer: '错误', explanation: '恰恰相反，老年人骨中无机物含量相对高（脆性大），有机物减少，所以容易骨折。', score: 10),
    Question(id: '7b-biology-u4-s14-q5', type: QuestionType.fillBlank, content: '骨膜含有丰富的_________和神经，对骨的营养和再生有重要作用。', correctAnswer: '血管', explanation: '骨膜内的血管为骨组织提供营养，骨膜内的成骨细胞对骨折后的再生修复起重要作用。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s15': [
    Question(id: '7b-biology-u4-s15-q1', type: QuestionType.choice, content: '骨骼肌中具有收缩功能的部分是？', options: ['肌腹', '肌腱', '关节', '骨骼'], correctAnswer: '肌腹', explanation: '肌腹主要由肌细胞构成，是肌肉的收缩部分。肌腱是结缔组织，连接肌肉和骨骼。', score: 10),
    Question(id: '7b-biology-u4-s15-q2', type: QuestionType.fillBlank, content: '屈肘时肱二头肌_________，肱三头肌舒张。', correctAnswer: '收缩', explanation: '屈肘时肱二头肌收缩提供力量，肱三头肌舒张配合。伸肘时相反。', score: 10),
    Question(id: '7b-biology-u4-s15-q3', type: QuestionType.choice, content: '关于骨骼肌的说法，错误的是？', options: ['受刺激会收缩', '由肌腹和肌腱组成', '能单独完成一个动作', '肌腱附着在骨骼上'], correctAnswer: '能单独完成一个动作', explanation: '任何动作都是由两组或多组肌肉协同完成的，没有一块肌肉能单独完成动作。', score: 10),
    Question(id: '7b-biology-u4-s15-q4', type: QuestionType.trueFalse, content: '体育锻炼能使肌细胞变粗，肌肉力量增强。', correctAnswer: '正确', explanation: '体育锻炼促进肌肉毛细血管增加，肌细胞变粗，肌肉力量增强。长期不运动则肌肉萎缩。', score: 10),
    Question(id: '7b-biology-u4-s15-q5', type: QuestionType.fillBlank, content: '骨骼肌接受的刺激来自_________传来的兴奋。', correctAnswer: '神经', explanation: '运动神经末梢与骨骼肌相连，神经传来的兴奋刺激骨骼肌收缩。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-biology-u4-s16': [
    Question(id: '7b-biology-u4-s16-q1', type: QuestionType.choice, content: '在运动中起杠杆作用的是？', options: ['骨', '关节', '骨骼肌', '肌腱'], correctAnswer: '骨', explanation: '在运动中，骨起杠杆作用，关节起支点作用，骨骼肌提供动力。', score: 10),
    Question(id: '7b-biology-u4-s16-q2', type: QuestionType.fillBlank, content: '骨折后能愈合是因为_________内的成骨细胞能形成新骨。', correctAnswer: '骨膜', explanation: '骨膜内有血管和成骨细胞，对骨的营养和再生（包括骨折愈合）起重要作用。', score: 10),
    Question(id: '7b-biology-u4-s16-q3', type: QuestionType.choice, content: '运动前热身的作用不包括？', options: ['防止肌肉拉伤', '防止关节损伤', '增加肌肉供能', '使骨变硬'], correctAnswer: '使骨变硬', explanation: '热身不能改变骨的硬度。热身可以促进血液循环，使肌肉和关节准备好运动状态，防止损伤。', score: 10),
    Question(id: '7b-biology-u4-s16-q4', type: QuestionType.trueFalse, content: '运动只需要骨骼和肌肉参与，关节不重要。', correctAnswer: '错误', explanation: '运动需要骨、关节和骨骼肌三者协调配合。骨为杠杆，关节为支点，肌肉为动力，缺一不可。', score: 10),
    Question(id: '7b-biology-u4-s16-q5', type: QuestionType.fillBlank, content: '关节脱臼是指_________从关节窝中滑脱出来。', correctAnswer: '关节头', explanation: '关节由关节头和关节窝组成。当受到外力时关节头从关节窝滑出即脱臼，需要及时复位。', score: 10),
  ],

};