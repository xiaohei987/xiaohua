import '../../models/challenge/question.dart';

/// 历史题目本地数据 — 全部41课，每课5题，共205题
const Map<String, List<Question>> historyQuestions = {
  // ========== 七年级上册 ==========

  '7a-history-u1-s1': [
    Question(id: '7a-history-u1-s1-q1', type: QuestionType.choice, content: '我国境内目前已知最早的古人类之一是？', options: ['北京人', '元谋人', '山顶洞人', '蓝田人'], correctAnswer: '元谋人', explanation: '元谋人发现于云南元谋，距今约170万年，是我国境内目前已知最早的古人类之一。', score: 10),
    Question(id: '7a-history-u1-s1-q2', type: QuestionType.fillBlank, content: '北京人生活在距今约_________万年至_________万年前。', correctAnswer: '70 20', explanation: '北京人距今约70万—20万年，保留了猿的某些特征，但能直立行走。', score: 10),
    Question(id: '7a-history-u1-s1-q3', type: QuestionType.choice, content: '发现第一个完整北京人头盖骨化石的中国学者是？', options: ['贾兰坡', '裴文中', '李济', '郭沫若'], correctAnswer: '裴文中', explanation: '1929年，我国学者裴文中在北京周口店龙骨山发现第一个完整的北京人头盖骨化石。', score: 10),
    Question(id: '7a-history-u1-s1-q4', type: QuestionType.trueFalse, content: '蓝田人距今约160万年，发现于陕西蓝田。', correctAnswer: '正确', explanation: '蓝田人发现于陕西蓝田，考古学家发掘出一个完整头骨化石，距今约160万年。', score: 10),
    Question(id: '7a-history-u1-s1-q5', type: QuestionType.choice, content: '研究古人类历史的主要依据是什么？', options: ['神话传说', '历史文献', '考古发现和化石', '民间故事'], correctAnswer: '考古发现和化石', explanation: '化石和考古发现是研究古人类历史和古环境变迁的重要证据。', score: 10),
  ],

  '7a-history-u1-s2': [
    Question(id: '7a-history-u1-s2-q1', type: QuestionType.choice, content: '河姆渡遗址位于今天的哪个省？', options: ['陕西', '浙江', '山西', '湖北'], correctAnswer: '浙江', explanation: '河姆渡遗址位于浙江余姚，属于长江下游地区，距今约7000年。', score: 10),
    Question(id: '7a-history-u1-s2-q2', type: QuestionType.fillBlank, content: '河姆渡人的主要农作物是_________。', correctAnswer: '水稻', explanation: '河姆渡遗址位于长江下游地区，是我国稻作农业经济的发源地之一。', score: 10),
    Question(id: '7a-history-u1-s2-q3', type: QuestionType.choice, content: '半坡居民居住的房屋类型是？', options: ['干栏式建筑', '半地穴式房屋', '窑洞', '帐篷'], correctAnswer: '半地穴式房屋', explanation: '半坡遗址位于黄河流域（陕西西安），半坡居民住半地穴式房屋以适应北方寒冷气候。', score: 10),
    Question(id: '7a-history-u1-s2-q4', type: QuestionType.trueFalse, content: '河姆渡人和半坡居民都已经开始饲养家畜。', correctAnswer: '正确', explanation: '河姆渡人以猪、狗为主饲养家畜，半坡居民也饲养猪、狗等家畜。', score: 10),
    Question(id: '7a-history-u1-s2-q5', type: QuestionType.fillBlank, content: '半坡居民制作的典型彩陶代表是_________。', correctAnswer: '人面鱼纹彩陶盆', explanation: '人面鱼纹彩陶盆是半坡遗址出土的最具代表性的彩陶器物。', score: 10),
  ],

  '7a-history-u1-s3': [
    Question(id: '7a-history-u1-s3-q1', type: QuestionType.choice, content: '良渚古城遗址位于今天的哪个省？', options: ['山西', '湖北', '浙江', '陕西'], correctAnswer: '浙江', explanation: '良渚古城遗址位于浙江余杭，距今约5300—4300年。', score: 10),
    Question(id: '7a-history-u1-s3-q2', type: QuestionType.fillBlank, content: '被尊奉为中华民族_________的是炎帝和黄帝。', correctAnswer: '人文初祖', explanation: '炎帝和黄帝被后人尊奉为中华民族的人文初祖，是华夏族的共同祖先。', score: 10),
    Question(id: '7a-history-u1-s3-q3', type: QuestionType.trueFalse, content: '陶寺古城遗址的考古发现表明当时黄河中游地区已经出现了早期国家。', correctAnswer: '正确', explanation: '陶寺古城出土了宫城、大型墓葬和青铜器，表明已出现早期国家形态。', score: 10),
    Question(id: '7a-history-u1-s3-q4', type: QuestionType.choice, content: '尧舜禹时期部落联盟首领的传承方式是什么？', options: ['世袭制', '禅让制', '分封制', '科举制'], correctAnswer: '禅让制', explanation: '尧舜禹时期实行禅让制，即将部落联盟首领之位传给贤德之人。', score: 10),
    Question(id: '7a-history-u1-s3-q5', type: QuestionType.shortAnswer, content: '为什么说中华文明的起源具有"多元一体"的特征？请简要说明。', correctAnswer: '中华文明在黄河、长江、西辽河等多个流域同时或先后起源发展，各有特色（多元），最终以中原地区为核心走向融合统一（一体）。', explanation: '良渚、陶寺、红山等文化各有特色，但最终汇聚中原形成文明新格局。', score: 10),
  ],

  '7a-history-u2-s1': [
    Question(id: '7a-history-u2-s1-q1', type: QuestionType.choice, content: '中国历史上第一个王朝是？', options: ['商朝', '西周', '夏朝', '秦朝'], correctAnswer: '夏朝', explanation: '约公元前2070年，禹建立夏朝，这是我国历史上第一个王朝。', score: 10),
    Question(id: '7a-history-u2-s1-q2', type: QuestionType.fillBlank, content: '约公元前_________年，禹建立夏朝。', correctAnswer: '2070', explanation: '约公元前2070年，禹建立夏朝，定都阳城。', score: 10),
    Question(id: '7a-history-u2-s1-q3', type: QuestionType.choice, content: '西周建立于哪一年？', options: ['约公元前1600年', '公元前1046年', '约公元前2070年', '公元前770年'], correctAnswer: '公元前1046年', explanation: '公元前1046年，周武王在牧野之战中灭商，建立西周。', score: 10),
    Question(id: '7a-history-u2-s1-q4', type: QuestionType.fillBlank, content: '西周实行_________制，将宗亲和功臣分封到各地。', correctAnswer: '分封', explanation: '周王室根据血缘关系和功劳大小，将宗亲和功臣分封到各地建立诸侯国。', score: 10),
    Question(id: '7a-history-u2-s1-q5', type: QuestionType.trueFalse, content: '禹死后，他的儿子启继承王位，世袭制代替了禅让制。', correctAnswer: '正确', explanation: '禹的儿子启继承了王位，从此"公天下"变为"家天下"，世袭制开始。', score: 10),
  ],

  '7a-history-u2-s2': [
    Question(id: '7a-history-u2-s2-q1', type: QuestionType.choice, content: '辅佐齐桓公成就霸业的政治家是？', options: ['商鞅', '管仲', '孙武', '苏秦'], correctAnswer: '管仲', explanation: '管仲辅佐齐桓公对内改革、对外"尊王攘夷"，使齐国成为春秋第一个霸主。', score: 10),
    Question(id: '7a-history-u2-s2-q2', type: QuestionType.fillBlank, content: '春秋时期，_________农具和牛耕得到推广，生产力显著提高。', correctAnswer: '铁制', explanation: '春秋时期铁制农具和牛耕的推广是生产力发展的重要标志。', score: 10),
    Question(id: '7a-history-u2-s2-q3', type: QuestionType.trueFalse, content: '春秋时期周王室的权威日益增强，牢牢控制着各诸侯国。', correctAnswer: '错误', explanation: '春秋时期周王室衰微，诸侯国势力强大，各诸侯不再听从周天子的命令。', score: 10),
    Question(id: '7a-history-u2-s2-q4', type: QuestionType.choice, content: '下列哪一位不属于"春秋五霸"？', options: ['齐桓公', '晋文公', '楚庄王', '秦始皇'], correctAnswer: '秦始皇', explanation: '秦始皇是秦朝的建立者，战国末期才出现，不属于春秋时期的霸主。', score: 10),
    Question(id: '7a-history-u2-s2-q5', type: QuestionType.fillBlank, content: '春秋争霸战争中，各诸侯以_________为旗号争夺霸权。', correctAnswer: '尊王攘夷', explanation: '齐桓公提出"尊王攘夷"的口号，表面尊崇周天子，实际争夺霸权。', score: 10),
  ],

  '7a-history-u2-s3': [
    Question(id: '7a-history-u2-s3-q1', type: QuestionType.choice, content: '商鞅变法发生在哪个国家？', options: ['齐国', '楚国', '秦国', '赵国'], correctAnswer: '秦国', explanation: '公元前356年，秦孝公任用商鞅主持变法，使秦国逐渐强大。', score: 10),
    Question(id: '7a-history-u2-s3-q2', type: QuestionType.fillBlank, content: '战国时期势力较强的七个国家被称为_________。', correctAnswer: '战国七雄', explanation: '战国七雄指的是齐、楚、燕、韩、赵、魏、秦七个强国。', score: 10),
    Question(id: '7a-history-u2-s3-q3', type: QuestionType.trueFalse, content: '商鞅变法废除了旧的土地制度，允许土地自由买卖。', correctAnswer: '正确', explanation: '商鞅变法的重要内容之一就是废除旧的土地制度，承认土地私有，允许自由买卖。', score: 10),
    Question(id: '7a-history-u2-s3-q4', type: QuestionType.choice, content: '战国时期修建的著名水利工程都江堰位于今天的？', options: ['湖北', '湖南', '四川', '陕西'], correctAnswer: '四川', explanation: '都江堰由秦国蜀郡太守李冰父子主持修建，位于今天的四川成都平原。', score: 10),
    Question(id: '7a-history-u2-s3-q5', type: QuestionType.shortAnswer, content: '商鞅变法的主要内容有哪些？（列举三点即可）', correctAnswer: '（1）废除旧的土地制度，允许土地自由买卖；（2）奖励耕织，生产多可免徭役；（3）奖励军功，按功授爵；（4）确立县制，由国君派官吏管理。', explanation: '商鞅变法从经济、军事、政治等方面全面改革秦国。', score: 10),
  ],

  '7a-history-u2-s4': [
    Question(id: '7a-history-u2-s4-q1', type: QuestionType.choice, content: '儒家学派的创始人是？', options: ['老子', '孔子', '孟子', '荀子'], correctAnswer: '孔子', explanation: '孔子是儒家学派的创始人，核心思想是"仁"。', score: 10),
    Question(id: '7a-history-u2-s4-q2', type: QuestionType.fillBlank, content: '老子是_________学派的创始人，主张"无为而治"。', correctAnswer: '道家', explanation: '老子是道家学派的创始人，著有《道德经》，主张顺应自然，无为而治。', score: 10),
    Question(id: '7a-history-u2-s4-q3', type: QuestionType.choice, content: '法家学说的集大成者是？', options: ['墨子', '孟子', '韩非', '庄子'], correctAnswer: '韩非', explanation: '韩非是法家学说的集大成者，主张以法治国，建立中央集权的封建国家。', score: 10),
    Question(id: '7a-history-u2-s4-q4', type: QuestionType.fillBlank, content: '孔子主张"_________"，即不分贵贱，人人都有受教育的权利。', correctAnswer: '有教无类', explanation: '孔子创办私学，主张有教无类，打破了贵族对教育的垄断。', score: 10),
    Question(id: '7a-history-u2-s4-q5', type: QuestionType.trueFalse, content: '墨家学派主张"兼爱""非攻"，反对不义战争。', correctAnswer: '正确', explanation: '墨子创立墨家学派，主张兼爱（无差别地爱所有人）和非攻（反对不正义的战争）。', score: 10),
  ],

  '7a-history-u2-s5': [
    Question(id: '7a-history-u2-s5-q1', type: QuestionType.choice, content: '中国已发现的最早的成体系的文字是？', options: ['小篆', '甲骨文', '金文', '隶书'], correctAnswer: '甲骨文', explanation: '甲骨文是商周时期刻写在龟甲和兽骨上的文字，是中国已发现的最早的成体系的文字。', score: 10),
    Question(id: '7a-history-u2-s5-q2', type: QuestionType.fillBlank, content: '世界上出土的最重的青铜器之一是_________。', correctAnswer: '司母戊鼎', explanation: '司母戊鼎（又称后母戊鼎）是商朝后期的青铜器，是世界上已出土的最重的青铜器之一。', score: 10),
    Question(id: '7a-history-u2-s5-q3', type: QuestionType.trueFalse, content: '我国有文字可考的历史从夏朝开始。', correctAnswer: '错误', explanation: '我国有文字可考的历史从商朝开始，因为甲骨文主要出现于商朝。', score: 10),
    Question(id: '7a-history-u2-s5-q4', type: QuestionType.choice, content: '扁鹊总结出的诊断疾病的四种方法是？', options: ['望闻问切', '针灸推拿', '内服外敷', '阴阳调和'], correctAnswer: '望闻问切', explanation: '扁鹊是春秋战国之际的名医，总结出望、闻、问、切四种诊断方法。', score: 10),
    Question(id: '7a-history-u2-s5-q5', type: QuestionType.fillBlank, content: '战国时期人们已定出_________节气。', correctAnswer: '二十四', explanation: '战国时期，人们根据太阳的运行规律和气候变化，已定出二十四节气。', score: 10),
  ],

  '7a-history-u3-s1': [
    Question(id: '7a-history-u3-s1-q1', type: QuestionType.choice, content: '秦统一全国是在哪一年？', options: ['公元前230年', '公元前221年', '公元前209年', '公元前202年'], correctAnswer: '公元前221年', explanation: '公元前221年，秦王嬴政统一全国，定都咸阳。', score: 10),
    Question(id: '7a-history-u3-s1-q2', type: QuestionType.fillBlank, content: '秦始皇在地方推行_________制，加强中央对地方的控制。', correctAnswer: '郡县', explanation: '秦朝在地方废除分封制，推行郡县制，由国君直接派官吏管理地方。', score: 10),
    Question(id: '7a-history-u3-s1-q3', type: QuestionType.choice, content: '秦始皇统一文字后使用的标准字体是？', options: ['隶书', '小篆', '甲骨文', '金文'], correctAnswer: '小篆', explanation: '秦始皇命李斯统一文字，以小篆作为全国通用的标准文字。', score: 10),
    Question(id: '7a-history-u3-s1-q4', type: QuestionType.fillBlank, content: '秦朝在中央设置_________（官职）掌管军事。', correctAnswer: '太尉', explanation: '秦朝在中央设丞相（行政）、太尉（军事）、御史大夫（监察）。', score: 10),
    Question(id: '7a-history-u3-s1-q5', type: QuestionType.trueFalse, content: '秦朝是我国历史上第一个统一的多民族的封建国家。', correctAnswer: '正确', explanation: '公元前221年秦统一全国，建立了中国历史上第一个统一的多民族的封建国家。', score: 10),
  ],

  '7a-history-u3-s2': [
    Question(id: '7a-history-u3-s2-q1', type: QuestionType.choice, content: '我国历史上第一次大规模农民起义是？', options: ['刘邦起义', '项羽起义', '陈胜吴广起义', '张角黄巾起义'], correctAnswer: '陈胜吴广起义', explanation: '公元前209年，陈胜、吴广在大泽乡发动起义，是我国历史上第一次大规模农民起义。', score: 10),
    Question(id: '7a-history-u3-s2-q2', type: QuestionType.fillBlank, content: '秦朝灭亡于公元前_________年。', correctAnswer: '207', explanation: '公元前207年，刘邦率军直逼咸阳，秦朝灭亡。', score: 10),
    Question(id: '7a-history-u3-s2-q3', type: QuestionType.trueFalse, content: '秦始皇实行"焚书坑儒"政策，促进了文化的发展。', correctAnswer: '错误', explanation: '焚书坑儒摧残了文化，钳制了思想，是中国文化史上的一场浩劫。', score: 10),
    Question(id: '7a-history-u3-s2-q4', type: QuestionType.choice, content: '巨鹿之战中大败秦军主力的将领是？', options: ['刘邦', '项羽', '韩信', '张良'], correctAnswer: '项羽', explanation: '公元前207年，项羽在巨鹿之战中以少胜多，大败秦军主力。', score: 10),
    Question(id: '7a-history-u3-s2-q5', type: QuestionType.fillBlank, content: '陈胜吴广起义的口号是"_________"。', correctAnswer: '王侯将相宁有种乎', explanation: '"王侯将相宁有种乎"是陈胜在大泽乡起义时喊出的口号。', score: 10),
  ],

  '7a-history-u3-s3': [
    Question(id: '7a-history-u3-s3-q1', type: QuestionType.choice, content: '西汉的建立者是？', options: ['刘邦', '刘秀', '刘彻', '刘备'], correctAnswer: '刘邦', explanation: '公元前202年，刘邦（汉高祖）建立汉朝，定都长安，史称西汉。', score: 10),
    Question(id: '7a-history-u3-s3-q2', type: QuestionType.fillBlank, content: '西汉初年，汉高祖实行_________政策，恢复社会经济。', correctAnswer: '休养生息', explanation: '汉初经济凋敝，汉高祖实行休养生息政策，让士兵还乡务农，减轻赋税。', score: 10),
    Question(id: '7a-history-u3-s3-q3', type: QuestionType.trueFalse, content: '"文景之治"指的是汉文帝和汉景帝时期的盛世局面。', correctAnswer: '正确', explanation: '汉文帝和汉景帝继续推行休养生息政策，社会稳定、经济发展，史称"文景之治"。', score: 10),
    Question(id: '7a-history-u3-s3-q4', type: QuestionType.choice, content: '西汉的都城是？', options: ['洛阳', '长安', '咸阳', '邯郸'], correctAnswer: '长安', explanation: '公元前202年，刘邦建立汉朝，定都长安，即今天的西安。', score: 10),
    Question(id: '7a-history-u3-s3-q5', type: QuestionType.shortAnswer, content: '汉初为什么要实行休养生息政策？', correctAnswer: '秦末连年战争使社会经济遭到严重破坏，人口锐减，人民生活困苦。为了恢复和发展社会经济，稳定统治，汉高祖刘邦实行休养生息政策。', explanation: '汉初面临经济凋敝的现实，需要恢复生产、安定民生。', score: 10),
  ],

  '7a-history-u3-s4': [
    Question(id: '7a-history-u3-s4-q1', type: QuestionType.choice, content: '向汉武帝提出"推恩令"建议的是？', options: ['董仲舒', '主父偃', '卫青', '张骞'], correctAnswer: '主父偃', explanation: '主父偃向汉武帝建议颁布"推恩令"，削弱诸侯国势力。', score: 10),
    Question(id: '7a-history-u3-s4-q2', type: QuestionType.fillBlank, content: '汉武帝采纳董仲舒的建议，实行"_________，独尊儒术"。', correctAnswer: '罢黜百家', explanation: '董仲舒建议将儒家学说立为正统思想，排斥其他学说，从此儒学成为中国古代正统思想。', score: 10),
    Question(id: '7a-history-u3-s4-q3', type: QuestionType.choice, content: '汉武帝派谁出使西域？', options: ['卫青', '霍去病', '张骞', '班超'], correctAnswer: '张骞', explanation: '汉武帝两次派张骞出使西域，开辟了通往西域的道路。', score: 10),
    Question(id: '7a-history-u3-s4-q4', type: QuestionType.fillBlank, content: '汉武帝将_________经营权收归国家，增加财政收入。', correctAnswer: '盐铁', explanation: '汉武帝实行盐铁官营政策，将盐和铁的经营权收归国家，增加中央财政收入。', score: 10),
    Question(id: '7a-history-u3-s4-q5', type: QuestionType.trueFalse, content: '汉武帝时期的"推恩令"加大了诸侯国的势力。', correctAnswer: '错误', explanation: '推恩令要求诸侯将封地分给子弟，从而使诸侯国越分越小，削弱了诸侯国势力。', score: 10),
  ],

  '7a-history-u3-s5': [
    Question(id: '7a-history-u3-s5-q1', type: QuestionType.choice, content: '东汉的建立者是？', options: ['刘邦', '刘彻', '刘秀', '刘备'], correctAnswer: '刘秀', explanation: '公元25年，刘秀（光武帝）重建汉朝，定都洛阳，史称东汉。', score: 10),
    Question(id: '7a-history-u3-s5-q2', type: QuestionType.fillBlank, content: '184年，_________领导的黄巾起义动摇了东汉的统治基础。', correctAnswer: '张角', explanation: '184年，张角以"太平道"组织群众，发动黄巾起义，动摇了东汉统治。', score: 10),
    Question(id: '7a-history-u3-s5-q3', type: QuestionType.choice, content: '光武中兴指的是哪位皇帝时期的统治？', options: ['汉高祖', '汉武帝', '光武帝', '汉文帝'], correctAnswer: '光武帝', explanation: '光武帝刘秀在位时期，减轻农民负担、释放奴婢、整顿吏治，史称"光武中兴"。', score: 10),
    Question(id: '7a-history-u3-s5-q4', type: QuestionType.trueFalse, content: '东汉后期出现了外戚和宦官交替专权的局面。', correctAnswer: '正确', explanation: '东汉后期皇帝大多年幼即位，皇太后临朝，外戚专权，皇帝长大后依靠宦官夺权，形成交替专权。', score: 10),
    Question(id: '7a-history-u3-s5-q5', type: QuestionType.choice, content: '东汉的都城是？', options: ['长安', '洛阳', '咸阳', '建业'], correctAnswer: '洛阳', explanation: '公元25年刘秀建立东汉，定都洛阳。洛阳在长安以东，故称"东汉"。', score: 10),
  ],

  '7a-history-u3-s6': [
    Question(id: '7a-history-u3-s6-q1', type: QuestionType.choice, content: '张骞第一次出使西域的目的是什么？', options: ['开辟商路', '联络大月氏夹击匈奴', '传播佛教', '购买良马'], correctAnswer: '联络大月氏夹击匈奴', explanation: '汉武帝派张骞出使西域，目的是联络大月氏，共同夹击匈奴。', score: 10),
    Question(id: '7a-history-u3-s6-q2', type: QuestionType.fillBlank, content: '公元前60年，西汉设置_________，标志着今新疆地区正式归属中央政权管辖。', correctAnswer: '西域都护', explanation: '公元前60年西汉设置西域都护，标志着今新疆地区正式归属中央政权管辖。', score: 10),
    Question(id: '7a-history-u3-s6-q3', type: QuestionType.trueFalse, content: '丝绸之路只运输丝绸，不运输其他商品。', correctAnswer: '错误', explanation: '丝绸之路上交易的商品种类繁多，中国输出丝绸、漆器、冶铁技术等，西域传入良马、葡萄、石榴、核桃等。', score: 10),
    Question(id: '7a-history-u3-s6-q4', type: QuestionType.choice, content: '下列哪项不是从西域传入中国的？', options: ['葡萄', '石榴', '核桃', '茶叶'], correctAnswer: '茶叶', explanation: '茶叶是中国的特产，通过丝绸之路传往西方。葡萄、石榴、核桃等是从西域传入中国的。', score: 10),
    Question(id: '7a-history-u3-s6-q5', type: QuestionType.shortAnswer, content: '简述丝绸之路的历史意义。', correctAnswer: '丝绸之路是古代东西方往来的大动脉，促进了中国与中亚、西亚乃至欧洲的经济文化交流，丰富了各国人民的物质文化生活。', explanation: '丝绸之路极大地促进了东西方文明的互通。', score: 10),
  ],

  '7a-history-u3-s7': [
    Question(id: '7a-history-u3-s7-q1', type: QuestionType.choice, content: '改进造纸术的东汉发明家是？', options: ['张衡', '蔡伦', '毕昇', '华佗'], correctAnswer: '蔡伦', explanation: '东汉时蔡伦改进了造纸术，用树皮、破布等原料造纸，纸的质量大大提高。', score: 10),
    Question(id: '7a-history-u3-s7-q2', type: QuestionType.fillBlank, content: '东汉末年名医张仲景著有《_________》，被尊为"医圣"。', correctAnswer: '伤寒杂病论', explanation: '张仲景的《伤寒杂病论》系统论述了多种疾病的治疗方法，为中医临床医学奠定了基础。', score: 10),
    Question(id: '7a-history-u3-s7-q3', type: QuestionType.choice, content: '我国第一部纪传体通史是什么？', options: ['《资治通鉴》', '《史记》', '《汉书》', '《春秋》'], correctAnswer: '《史记》', explanation: '司马迁所著《史记》记述了从黄帝到汉武帝约3000年的历史，是我国第一部纪传体通史。', score: 10),
    Question(id: '7a-history-u3-s7-q4', type: QuestionType.fillBlank, content: '华佗发明的"_________"是世界上最早的麻醉剂。', correctAnswer: '麻沸散', explanation: '华佗发明"麻沸散"，比西方早1600多年，是世界上最早的麻醉剂。', score: 10),
    Question(id: '7a-history-u3-s7-q5', type: QuestionType.trueFalse, content: '佛教约在西汉末年传入中国。', correctAnswer: '正确', explanation: '佛教约在西汉末年（约公元前1世纪）通过丝绸之路传入中国。', score: 10),
  ],

  '7a-history-u4-s1': [
    Question(id: '7a-history-u4-s1-q1', type: QuestionType.choice, content: '为曹操统一北方奠定基础的战役是？', options: ['赤壁之战', '淝水之战', '官渡之战', '巨鹿之战'], correctAnswer: '官渡之战', explanation: '200年官渡之战，曹操以少胜多大败袁绍，为统一北方奠定了基础。', score: 10),
    Question(id: '7a-history-u4-s1-q2', type: QuestionType.fillBlank, content: '208年发生的_________之战奠定了三国鼎立的基础。', correctAnswer: '赤壁', explanation: '赤壁之战中孙刘联军采用火攻大败曹操，为三国鼎立奠定了基础。', score: 10),
    Question(id: '7a-history-u4-s1-q3', type: QuestionType.choice, content: '三国中，魏国的建立者是？', options: ['曹操', '曹丕', '曹植', '曹冲'], correctAnswer: '曹丕', explanation: '220年曹操病死，其子曹丕废汉献帝，自立为帝，建立魏国。', score: 10),
    Question(id: '7a-history-u4-s1-q4', type: QuestionType.fillBlank, content: '蜀汉的建立者是_________。', correctAnswer: '刘备', explanation: '221年刘备在成都称帝，建立蜀汉政权。', score: 10),
    Question(id: '7a-history-u4-s1-q5', type: QuestionType.trueFalse, content: '赤壁之战中曹操取得了决定性胜利。', correctAnswer: '错误', explanation: '赤壁之战中曹操被孙刘联军火攻击败，大败而归。', score: 10),
  ],

  '7a-history-u4-s2': [
    Question(id: '7a-history-u4-s2-q1', type: QuestionType.choice, content: '西晋的建立者是？', options: ['司马懿', '司马昭', '司马炎', '司马睿'], correctAnswer: '司马炎', explanation: '266年司马炎取代曹魏政权，建立西晋，定都洛阳。', score: 10),
    Question(id: '7a-history-u4-s2-q2', type: QuestionType.fillBlank, content: '西晋统一全国是在_________年灭吴后。', correctAnswer: '280', explanation: '280年西晋灭吴，结束了三国分裂局面，统一全国。', score: 10),
    Question(id: '7a-history-u4-s2-q3', type: QuestionType.trueFalse, content: '"八王之乱"发生在西晋晋惠帝时期，严重削弱了西晋的统治力量。', correctAnswer: '正确', explanation: '晋惠帝时期发生八王之乱，皇族之间为争夺权力相互攻杀，使西晋元气大伤。', score: 10),
    Question(id: '7a-history-u4-s2-q4', type: QuestionType.choice, content: '下列不属于"五胡"的是？', options: ['匈奴', '鲜卑', '突厥', '羯'], correctAnswer: '突厥', explanation: '五胡指匈奴、鲜卑、羯、氐、羌五个北方游牧民族，突厥兴起于南北朝后期。', score: 10),
    Question(id: '7a-history-u4-s2-q5', type: QuestionType.fillBlank, content: '316年，西晋被内迁的_________人所灭。', correctAnswer: '匈奴', explanation: '316年，匈奴人刘曜攻入长安，西晋灭亡。', score: 10),
  ],

  '7a-history-u4-s3': [
    Question(id: '7a-history-u4-s3-q1', type: QuestionType.choice, content: '东晋的建立者是？', options: ['司马炎', '司马睿', '司马昭', '司马懿'], correctAnswer: '司马睿', explanation: '317年司马睿在南方建康（今南京）重建晋朝，史称东晋。', score: 10),
    Question(id: '7a-history-u4-s3-q2', type: QuestionType.fillBlank, content: '南朝包括宋、齐、_________、陈四个王朝。', correctAnswer: '梁', explanation: '420—589年，南方先后经历宋、齐、梁、陈四个朝代，合称南朝。', score: 10),
    Question(id: '7a-history-u4-s3-q3', type: QuestionType.trueFalse, content: '江南地区在东晋南朝时期得到了大规模开发。', correctAnswer: '正确', explanation: '北方人口大量南迁，带来了劳动力和先进技术，江南地区得到大规模开发。', score: 10),
    Question(id: '7a-history-u4-s3-q4', type: QuestionType.choice, content: '东晋南朝时期江南开发的主要原因是什么？', options: ['南方自然条件差', '北方人口大量南迁', '南方战争频繁', '北方经济发达'], correctAnswer: '北方人口大量南迁', explanation: '北方战乱，大量人口南迁，带来了充足的劳动力和先进的生产技术，促进了江南开发。', score: 10),
    Question(id: '7a-history-u4-s3-q5', type: QuestionType.shortAnswer, content: '江南地区开发有什么历史意义？', correctAnswer: '江南地区开发使南方经济地位逐渐提高，为后来中国经济重心南移奠定了基础。', explanation: '江南的开发改变了南贫北富的经济格局。', score: 10),
  ],

  '7a-history-u4-s4': [
    Question(id: '7a-history-u4-s4-q1', type: QuestionType.choice, content: '北魏是由哪个民族建立的？', options: ['匈奴', '鲜卑', '羯', '羌'], correctAnswer: '鲜卑', explanation: '4世纪后期，鲜卑族拓跋部迅速崛起，建立北魏。', score: 10),
    Question(id: '7a-history-u4-s4-q2', type: QuestionType.fillBlank, content: '北魏孝文帝将都城从平城迁到了_________。', correctAnswer: '洛阳', explanation: '孝文帝为推行汉化改革，将都城南迁至洛阳，加强对中原地区的统治。', score: 10),
    Question(id: '7a-history-u4-s4-q3', type: QuestionType.choice, content: '孝文帝改革中提到"禁用_________语"，要求官员在朝廷上说汉语。', options: ['匈奴', '鲜卑', '羯', '羌'], correctAnswer: '鲜卑', explanation: '孝文帝规定在朝廷上使用汉语，禁用鲜卑语，以促进民族融合。', score: 10),
    Question(id: '7a-history-u4-s4-q4', type: QuestionType.fillBlank, content: '北魏孝文帝将皇室姓氏拓跋改为汉姓_________。', correctAnswer: '元', explanation: '孝文帝以身作则，将拓跋改为元，推动鲜卑贵族改汉姓。', score: 10),
    Question(id: '7a-history-u4-s4-q5', type: QuestionType.trueFalse, content: '孝文帝改革阻碍了北方民族之间的交融。', correctAnswer: '错误', explanation: '孝文帝改革促进了北方民族大交融，增强了北魏实力，加快社会经济发展。', score: 10),
  ],

  '7a-history-u4-s5': [
    Question(id: '7a-history-u4-s5-q1', type: QuestionType.choice, content: '将圆周率精确到小数点后第七位的数学家是？', options: ['刘徽', '祖冲之', '张衡', '沈括'], correctAnswer: '祖冲之', explanation: '南朝祖冲之将圆周率π精确到3.1415926—3.1415927之间，领先世界近千年。', score: 10),
    Question(id: '7a-history-u4-s5-q2', type: QuestionType.fillBlank, content: '北朝贾思勰所著《_________》是我国现存最早的一部完整农书。', correctAnswer: '齐民要术', explanation: '《齐民要术》系统总结了北方农牧业生产经验，是我国现存最早完整的农书。', score: 10),
    Question(id: '7a-history-u4-s5-q3', type: QuestionType.choice, content: '被誉为"书圣"的东晋书法家是？', options: ['颜真卿', '王羲之', '柳公权', '欧阳询'], correctAnswer: '王羲之', explanation: '王羲之被后人誉为"书圣"，其代表作《兰亭集序》被称为"天下第一行书"。', score: 10),
    Question(id: '7a-history-u4-s5-q4', type: QuestionType.fillBlank, content: '东晋画家_________的代表作有《女史箴图》和《洛神赋图》。', correctAnswer: '顾恺之', explanation: '顾恺之是东晋最著名的画家，擅长人物画，代表作有《女史箴图》和《洛神赋图》。', score: 10),
    Question(id: '7a-history-u4-s5-q5', type: QuestionType.trueFalse, content: '云冈石窟位于河南洛阳。', correctAnswer: '错误', explanation: '云冈石窟位于山西大同，龙门石窟位于河南洛阳。二者都是北魏时期开凿的著名石窟。', score: 10),
  ],

  // ========== 七年级下册 ==========

  '7b-history-u1-s1': [
    Question(id: '7b-history-u1-s1-q1', type: QuestionType.choice, content: '隋朝统一全国是在哪一年？', options: ['581年', '589年', '618年', '626年'], correctAnswer: '589年', explanation: '589年隋文帝灭陈，统一全国，结束了南北朝长期分裂的局面。', score: 10),
    Question(id: '7b-history-u1-s1-q2', type: QuestionType.fillBlank, content: '隋炀帝开凿的大运河连接了_________大水系。', correctAnswer: '五', explanation: '大运河连接了海河、黄河、淮河、长江和钱塘江五大水系，全长两千多公里。', score: 10),
    Question(id: '7b-history-u1-s1-q3', type: QuestionType.trueFalse, content: '科举制度是在隋朝创立的。', correctAnswer: '正确', explanation: '隋文帝创立科举取士制度，隋炀帝设进士科，科举制正式形成。', score: 10),
    Question(id: '7b-history-u1-s1-q4', type: QuestionType.choice, content: '隋朝灭亡的原因最主要是什么？', options: ['外族入侵', '自然灾害', '隋炀帝暴政', '疆域过大'], correctAnswer: '隋炀帝暴政', explanation: '隋炀帝穷奢极欲，开凿大运河、修建东都洛阳、频繁征战，劳民伤财导致农民起义。', score: 10),
    Question(id: '7b-history-u1-s1-q5', type: QuestionType.fillBlank, content: '581年，_________夺取北周政权建立隋朝。', correctAnswer: '杨坚', explanation: '杨坚即隋文帝，581年夺取北周政权建立隋朝，定都长安。', score: 10),
  ],

  '7b-history-u1-s2': [
    Question(id: '7b-history-u1-s2-q1', type: QuestionType.choice, content: '唐太宗在位时期开创的盛世局面被称为？', options: ['文景之治', '开元盛世', '贞观之治', '光武中兴'], correctAnswer: '贞观之治', explanation: '唐太宗李世民在位期间（年号贞观），政治清明，经济发展，史称"贞观之治"。', score: 10),
    Question(id: '7b-history-u1-s2-q2', type: QuestionType.fillBlank, content: '唐太宗善于纳谏，最敢于向他直谏的大臣是_________。', correctAnswer: '魏征', explanation: '魏征是唐太宗时期著名的谏臣，敢于直言，唐太宗将他比作一面"镜子"。', score: 10),
    Question(id: '7b-history-u1-s2-q3', type: QuestionType.trueFalse, content: '唐朝建立于626年，由李世民建立。', correctAnswer: '错误', explanation: '唐朝建立于618年，由李渊建立。626年李世民即皇帝位，即唐太宗。', score: 10),
    Question(id: '7b-history-u1-s2-q4', type: QuestionType.choice, content: '"房谋杜断"中的"房"和"杜"分别指谁？', options: ['房玄龄和杜牧', '房琯和杜甫', '房玄龄和杜如晦', '房融和杜审言'], correctAnswer: '房玄龄和杜如晦', explanation: '"房谋杜断"指房玄龄善于谋略，杜如晦能断大事，两人都是唐太宗时期的名相。', score: 10),
    Question(id: '7b-history-u1-s2-q5', type: QuestionType.shortAnswer, content: '唐太宗为什么能开创"贞观之治"？', correctAnswer: '（1）吸取隋亡教训，勤于政事；（2）虚心纳谏，重用贤才；（3）完善三省六部制；（4）推行均田制和租庸调制，减轻人民负担。', explanation: '唐太宗的一系列明君举措共同促成了盛世局面。', score: 10),
  ],

  '7b-history-u1-s3': [
    Question(id: '7b-history-u1-s3-q1', type: QuestionType.choice, content: '"开元盛世"出现在哪位皇帝统治时期？', options: ['唐太宗', '唐高宗', '武则天', '唐玄宗'], correctAnswer: '唐玄宗', explanation: '唐玄宗统治前期年号"开元"，任用贤相，励精图治，史称"开元盛世"。', score: 10),
    Question(id: '7b-history-u1-s3-q2', type: QuestionType.fillBlank, content: '唐朝时期发明的新的耕地农具是_________。', correctAnswer: '曲辕犁', explanation: '曲辕犁是唐朝发明的耕作农具，操作灵活，极大提高了耕作效率。', score: 10),
    Question(id: '7b-history-u1-s3-q3', type: QuestionType.choice, content: '唐朝长安城的布局特点是什么？', options: ['坊市不分', '坊市分离', '完全没有规划', '仿照日本都城修建'], correctAnswer: '坊市分离', explanation: '长安城内分为坊（住宅区）和市（商业区），实行坊市分离制度。', score: 10),
    Question(id: '7b-history-u1-s3-q4', type: QuestionType.fillBlank, content: '唐玄宗前期任用的两位著名贤相是_________和_________。', correctAnswer: '姚崇 宋璟', explanation: '唐玄宗前期任用姚崇、宋璟为相，励精图治，开创了开元盛世。', score: 10),
    Question(id: '7b-history-u1-s3-q5', type: QuestionType.trueFalse, content: '开元盛世是唐朝由盛转衰的转折点。', correctAnswer: '错误', explanation: '安史之乱才是唐朝由盛转衰的转折点，开元盛世是唐朝的鼎盛时期。', score: 10),
  ],

  '7b-history-u1-s4': [
    Question(id: '7b-history-u1-s4-q1', type: QuestionType.choice, content: '安史之乱发生在哪一年？', options: ['713年', '755年', '875年', '907年'], correctAnswer: '755年', explanation: '755年安禄山在范阳起兵叛乱，后史思明继续作乱，史称"安史之乱"。', score: 10),
    Question(id: '7b-history-u1-s4-q2', type: QuestionType.fillBlank, content: '907年，_________灭唐建立后梁，唐朝灭亡。', correctAnswer: '朱温', explanation: '907年朱温灭唐建立后梁，唐朝彻底灭亡，中国进入五代十国时期。', score: 10),
    Question(id: '7b-history-u1-s4-q3', type: QuestionType.choice, content: '安史之乱对唐朝最大的影响是什么？', options: ['唐朝更加强盛', '唐朝由盛转衰', '唐朝统一全国', '唐朝迁都洛阳'], correctAnswer: '唐朝由盛转衰', explanation: '安史之乱持续八年，对社会经济造成极大破坏，唐朝从此由盛转衰。', score: 10),
    Question(id: '7b-history-u1-s4-q4', type: QuestionType.trueFalse, content: '五代指的是黄河流域先后出现的后梁、后唐、后晋、后汉、后周五个朝代。', correctAnswer: '正确', explanation: '907—960年间，黄河流域先后经历了这五个朝代，史称"五代"。', score: 10),
    Question(id: '7b-history-u1-s4-q5', type: QuestionType.fillBlank, content: '875年爆发的农民起义中，主要领导人是_________和黄巢。', correctAnswer: '王仙芝', explanation: '875年王仙芝、黄巢先后领导农民起义，沉重打击了唐朝统治。', score: 10),
  ],

  '7b-history-u1-s5': [
    Question(id: '7b-history-u1-s5-q1', type: QuestionType.choice, content: '641年，唐太宗将哪位公主嫁给吐蕃赞普松赞干布？', options: ['金城公主', '文成公主', '太平公主', '长乐公主'], correctAnswer: '文成公主', explanation: '641年，唐太宗将文成公主嫁给松赞干布，促进了汉藏友好关系和吐蕃社会的发展。', score: 10),
    Question(id: '7b-history-u1-s5-q2', type: QuestionType.fillBlank, content: '唐蕃会盟碑位于拉萨_________寺前。', correctAnswer: '大昭', explanation: '823年立唐蕃会盟碑在拉萨大昭寺前，标志着唐蕃友好的历史见证。', score: 10),
    Question(id: '7b-history-u1-s5-q3', type: QuestionType.trueFalse, content: '唐朝实行闭关锁国的民族政策。', correctAnswer: '错误', explanation: '唐朝实行开明的民族政策，尊重各民族风俗习惯，与周边民族交往密切。', score: 10),
    Question(id: '7b-history-u1-s5-q4', type: QuestionType.choice, content: '下列哪个民族与唐朝的关系最为友好密切？', options: ['匈奴', '契丹', '吐蕃', '突厥'], correctAnswer: '吐蕃', explanation: '唐朝与吐蕃有两次和亲（文成公主、金城公主），双方关系最为密切。', score: 10),
    Question(id: '7b-history-u1-s5-q5', type: QuestionType.shortAnswer, content: '文成公主入藏有什么历史意义？', correctAnswer: '促进了唐朝与吐蕃的友好关系，带去了中原先进的文化和生产技术，推动了吐蕃社会经济的发展，加强了汉藏之间的交流与融合。', explanation: '文成公主入藏是汉藏友好交流的里程碑。', score: 10),
  ],

  '7b-history-u1-s6': [
    Question(id: '7b-history-u1-s6-q1', type: QuestionType.choice, content: '历经六次东渡到达日本的高僧是？', options: ['玄奘', '鉴真', '法显', '义净'], correctAnswer: '鉴真', explanation: '鉴真应日本僧人邀请，历经六次东渡才成功到达日本，传播佛教和中国文化。', score: 10),
    Question(id: '7b-history-u1-s6-q2', type: QuestionType.fillBlank, content: '玄奘西行取经的目的地是_________（今印度）。', correctAnswer: '天竺', explanation: '玄奘前往天竺（今印度）取经，在那烂陀寺学习佛法，回国后翻译了大量佛经。', score: 10),
    Question(id: '7b-history-u1-s6-q3', type: QuestionType.choice, content: '玄奘根据西行见闻所著的书籍是？', options: ['《西游记》', '《大唐西域记》', '《西行漫记》', '《西域列传》'], correctAnswer: '《大唐西域记》', explanation: '《大唐西域记》记载了玄奘西行途中的见闻，是研究古代中亚和印度历史的重要文献。', score: 10),
    Question(id: '7b-history-u1-s6-q4', type: QuestionType.fillBlank, content: '日本多次派_________来中国学习，将唐朝的制度文化带回日本。', correctAnswer: '遣唐使', explanation: '日本派出多批遣唐使来中国学习先进文化，对日本社会变革产生了深远影响。', score: 10),
    Question(id: '7b-history-u1-s6-q5', type: QuestionType.trueFalse, content: '鉴真在日本被人民誉为"文化恩人"。', correctAnswer: '正确', explanation: '鉴真在日本传播佛教、医药、文学、书法、建筑等中国文化，深受日本人民尊敬。', score: 10),
  ],

  '7b-history-u1-s7': [
    Question(id: '7b-history-u1-s7-q1', type: QuestionType.choice, content: '被誉为"诗仙"的唐代诗人是？', options: ['杜甫', '白居易', '李白', '王维'], correctAnswer: '李白', explanation: '李白是唐代伟大的浪漫主义诗人，被誉为"诗仙"。', score: 10),
    Question(id: '7b-history-u1-s7-q2', type: QuestionType.fillBlank, content: '_________和_________的书法被称为"颜筋柳骨"。', correctAnswer: '颜真卿 柳公权', explanation: '颜真卿的书法被称为"颜体"，柳公权被称为"柳体"，各有特点，后人合称"颜筋柳骨"。', score: 10),
    Question(id: '7b-history-u1-s7-q3', type: QuestionType.choice, content: '被誉为"画圣"的唐代画家是？', options: ['阎立本', '顾恺之', '吴道子', '展子虔'], correctAnswer: '吴道子', explanation: '吴道子是唐代最著名的画家之一，被后世尊为"画圣"，擅长宗教和人物画。', score: 10),
    Question(id: '7b-history-u1-s7-q4', type: QuestionType.trueFalse, content: '雕版印刷术发明于宋朝。', correctAnswer: '错误', explanation: '雕版印刷术发明于隋唐时期，是世界上最早的印刷技术。868年的《金刚经》是现存最早的雕版印刷品。', score: 10),
    Question(id: '7b-history-u1-s7-q5', type: QuestionType.fillBlank, content: '被誉为"诗圣"的现实主义诗人是_________。', correctAnswer: '杜甫', explanation: '杜甫的诗作反映了唐代社会的真实面貌，被后人尊称为"诗圣"。', score: 10),
  ],

  '7b-history-u2-s1': [
    Question(id: '7b-history-u2-s1-q1', type: QuestionType.choice, content: '北宋的建立者是？', options: ['赵构', '赵匡胤', '赵光义', '赵普'], correctAnswer: '赵匡胤', explanation: '960年赵匡胤发动陈桥兵变（黄袍加身），建立宋朝，定都开封。', score: 10),
    Question(id: '7b-history-u2-s1-q2', type: QuestionType.fillBlank, content: '宋太祖通过"_________"解除了禁军将领的兵权。', correctAnswer: '杯酒释兵权', explanation: '宋太祖设宴款待大将，委婉劝说他们交出兵权，史称"杯酒释兵权"。', score: 10),
    Question(id: '7b-history-u2-s1-q3', type: QuestionType.trueFalse, content: '北宋实行重武轻文政策，军人地位很高。', correctAnswer: '错误', explanation: '北宋实行重文轻武政策，文人地位空前提高，武将在政治上受到压制。', score: 10),
    Question(id: '7b-history-u2-s1-q4', type: QuestionType.choice, content: '北宋的都城是？', options: ['临安', '东京（开封）', '大都', '上京'], correctAnswer: '东京（开封）', explanation: '960年赵匡胤建立北宋后，定都开封（又称东京、汴京）。', score: 10),
    Question(id: '7b-history-u2-s1-q5', type: QuestionType.fillBlank, content: '北宋派_________监督知州，加强中央对地方的控制。', correctAnswer: '通判', explanation: '北宋设通判一职，与知州共同管理地方事务，且有权监督知州。', score: 10),
  ],

  '7b-history-u2-s2': [
    Question(id: '7b-history-u2-s2-q1', type: QuestionType.choice, content: '辽朝是由哪个民族建立的？', options: ['党项族', '女真族', '契丹族', '蒙古族'], correctAnswer: '契丹族', explanation: '916年契丹族首领耶律阿保机建立契丹国，后改称辽。', score: 10),
    Question(id: '7b-history-u2-s2-q2', type: QuestionType.fillBlank, content: '1005年宋辽签订"_________"，此后维持了百余年的和平。', correctAnswer: '澶渊之盟', explanation: '澶渊之盟规定宋辽为兄弟之国，宋每年向辽提供银和绢作为"岁币"。', score: 10),
    Question(id: '7b-history-u2-s2-q3', type: QuestionType.choice, content: '1038年建立西夏的党项族首领是？', options: ['耶律阿保机', '元昊', '完颜阿骨打', '铁木真'], correctAnswer: '元昊', explanation: '1038年党项族首领元昊称帝，建立西夏政权，定都兴庆府（今银川）。', score: 10),
    Question(id: '7b-history-u2-s2-q4', type: QuestionType.trueFalse, content: '澶渊之盟后，北宋与辽之间战争不断。', correctAnswer: '错误', explanation: '澶渊之盟后宋辽边境维持了百余年的和平，双方在边境开设榷场进行贸易。', score: 10),
    Question(id: '7b-history-u2-s2-q5', type: QuestionType.fillBlank, content: '澶渊之盟中，宋真宗在_________（大臣名）劝说下亲自到澶州督战。', correctAnswer: '寇准', explanation: '宰相寇准力劝宋真宗亲自到澶州督战，宋军士气大振，奠定了和议的基础。', score: 10),
  ],

  '7b-history-u2-s3': [
    Question(id: '7b-history-u2-s3-q1', type: QuestionType.choice, content: '1127年金军攻破开封掳走宋徽宗、宋钦宗，史称什么？', options: ['安史之乱', '靖难之役', '靖康之变', '土木之变'], correctAnswer: '靖康之变', explanation: '1127年金军攻破东京，掳走徽宗、钦宗北去，北宋灭亡，史称"靖康之变"。', score: 10),
    Question(id: '7b-history-u2-s3-q2', type: QuestionType.fillBlank, content: '南宋抗金名将_________被以"莫须有"的罪名杀害。', correctAnswer: '岳飞', explanation: '岳飞率领的"岳家军"纪律严明，作战英勇，后被宋高宗和秦桧以"莫须有"罪名杀害。', score: 10),
    Question(id: '7b-history-u2-s3-q3', type: QuestionType.choice, content: '金朝是由哪个民族建立的？', options: ['契丹族', '党项族', '女真族', '蒙古族'], correctAnswer: '女真族', explanation: '1115年女真族首领完颜阿骨打在会宁建立金朝。', score: 10),
    Question(id: '7b-history-u2-s3-q4', type: QuestionType.fillBlank, content: '南宋定都_________（今杭州）。', correctAnswer: '临安', explanation: '1127年赵构在临安（今杭州）重建宋朝，史称南宋。', score: 10),
    Question(id: '7b-history-u2-s3-q5', type: QuestionType.trueFalse, content: '岳飞是主张投降金朝的主和派将领。', correctAnswer: '错误', explanation: '岳飞是坚定的抗金将领，力主北伐收复失地，与主和派势不两立。', score: 10),
  ],

  '7b-history-u2-s4': [
    Question(id: '7b-history-u2-s4-q1', type: QuestionType.choice, content: '统一蒙古各部的首领是？', options: ['忽必烈', '铁木真', '窝阔台', '蒙哥'], correctAnswer: '铁木真', explanation: '1206年铁木真统一蒙古各部，被推举为大汗，尊称"成吉思汗"。', score: 10),
    Question(id: '7b-history-u2-s4-q2', type: QuestionType.fillBlank, content: '元朝实行_________制度管理地方行政事务。', correctAnswer: '行省', explanation: '元朝在全国设置行中书省（简称行省），对后世地方行政管理产生深远影响。', score: 10),
    Question(id: '7b-history-u2-s4-q3', type: QuestionType.choice, content: '元朝管辖西藏地区的机构是？', options: ['安西都护府', '宣政院', '驻藏大臣', '理藩院'], correctAnswer: '宣政院', explanation: '元朝设置宣政院，负责管理西藏地区事务和全国佛教事务。', score: 10),
    Question(id: '7b-history-u2-s4-q4', type: QuestionType.trueFalse, content: '元朝首次在全国范围内设置行省制度。', correctAnswer: '正确', explanation: '行省制度是元朝的首创，对后来的地方行政制度影响深远。', score: 10),
    Question(id: '7b-history-u2-s4-q5', type: QuestionType.fillBlank, content: '元朝设置_________巡检司，管辖澎湖和台湾。', correctAnswer: '澎湖', explanation: '元朝设置澎湖巡检司，标志着中央政府对台湾地区正式行使管辖。', score: 10),
  ],

  '7b-history-u2-s5': [
    Question(id: '7b-history-u2-s5-q1', type: QuestionType.choice, content: '世界上最早的纸币叫什么？', options: ['银票', '交子', '会子', '宝钞'], correctAnswer: '交子', explanation: '"交子"是北宋前期在四川地区出现的纸币，是世界上最早的纸币。', score: 10),
    Question(id: '7b-history-u2-s5-q2', type: QuestionType.fillBlank, content: '宋代谚语"_________，天下足"反映了江南农业的发达。', correctAnswer: '苏湖熟', explanation: '"苏湖熟，天下足"说明苏州和湖州（太湖流域）已成为全国最重要的粮食产区。', score: 10),
    Question(id: '7b-history-u2-s5-q3', type: QuestionType.choice, content: '宋代管理海外贸易的机构是？', options: ['市舶司', '市易司', '榷场', '织造局'], correctAnswer: '市舶司', explanation: '市舶司是宋代在主要港口设立的机构，专门管理海外贸易事务。', score: 10),
    Question(id: '7b-history-u2-s5-q4', type: QuestionType.trueFalse, content: '北宋时从越南传入的占城稻在南方得到推广。', correctAnswer: '正确', explanation: '占城稻从越南传入中国，因生长周期短、适应性强在南方大量推广种植。', score: 10),
    Question(id: '7b-history-u2-s5-q5', type: QuestionType.fillBlank, content: '南宋时期，中国经济重心南移_________。', correctAnswer: '完成', explanation: '南宋时南方人口和经济总量均超过北方，经济重心南移基本完成。', score: 10),
  ],

  '7b-history-u2-s6': [
    Question(id: '7b-history-u2-s6-q1', type: QuestionType.choice, content: '元代来到中国的意大利旅行家是？', options: ['哥伦布', '利玛窦', '马可·波罗', '白求恩'], correctAnswer: '马可·波罗', explanation: '马可·波罗在元朝时来到中国，任职17年，著有《马可·波罗游记》。', score: 10),
    Question(id: '7b-history-u2-s6-q2', type: QuestionType.fillBlank, content: '宋代出口的商品以_________和瓷器为主。', correctAnswer: '丝绸', explanation: '丝绸和瓷器是中国传统的出口商品，宋代通过海上丝绸之路大量运往海外。', score: 10),
    Question(id: '7b-history-u2-s6-q3', type: QuestionType.trueFalse, content: '宋元时期中国四大发明先后传入欧洲，对世界文明产生了深远影响。', correctAnswer: '正确', explanation: '造纸术、印刷术、火药和指南针在宋元时期先后传入欧洲，推动了世界文明的发展。', score: 10),
    Question(id: '7b-history-u2-s6-q4', type: QuestionType.choice, content: '宋代海外贸易最远可到达？', options: ['日本', '东南亚', '印度', '非洲东海岸'], correctAnswer: '非洲东海岸', explanation: '宋代海外贸易航线远达非洲东海岸和阿拉伯地区，海上丝绸之路十分繁忙。', score: 10),
    Question(id: '7b-history-u2-s6-q5', type: QuestionType.fillBlank, content: '《_________》一书记述了马可·波罗在东方的见闻。', correctAnswer: '马可·波罗游记', explanation: '《马可·波罗游记》在欧洲引起巨大反响，激发了欧洲人对东方的向往。', score: 10),
  ],

  '7b-history-u2-s7': [
    Question(id: '7b-history-u2-s7-q1', type: QuestionType.choice, content: '活字印刷术的发明者是？', options: ['蔡伦', '毕昇', '沈括', '王祯'], correctAnswer: '毕昇', explanation: '北宋毕昇发明了活字印刷术，比欧洲早约400年，大大提高了印刷效率。', score: 10),
    Question(id: '7b-history-u2-s7-q2', type: QuestionType.fillBlank, content: '北宋史学家司马光主编的《_________》是一部编年体通史。', correctAnswer: '资治通鉴', explanation: '《资治通鉴》记载了从战国到五代共1362年的历史，是一部编年体通史巨著。', score: 10),
    Question(id: '7b-history-u2-s7-q3', type: QuestionType.choice, content: '被尊为"豪放派"代表的北宋词人是？', options: ['李清照', '柳永', '苏轼', '晏殊'], correctAnswer: '苏轼', explanation: '苏轼（苏东坡）是豪放词派的代表，其词气势磅礴、雄浑豪放。', score: 10),
    Question(id: '7b-history-u2-s7-q4', type: QuestionType.fillBlank, content: '元代最著名的剧作家关汉卿的代表作是《_________》。', correctAnswer: '窦娥冤', explanation: '关汉卿是元代最伟大的杂剧作家，《窦娥冤》揭露了当时社会的黑暗。', score: 10),
    Question(id: '7b-history-u2-s7-q5', type: QuestionType.trueFalse, content: '李清照是宋代豪放派词人的代表。', correctAnswer: '错误', explanation: '李清照是婉约派词人的杰出代表，她的词作细腻婉约。豪放派代表是苏轼。', score: 10),
  ],

  '7b-history-u3-s1': [
    Question(id: '7b-history-u3-s1-q1', type: QuestionType.choice, content: '明朝的建立者是？', options: ['朱棣', '朱元璋', '朱由检', '朱允炆'], correctAnswer: '朱元璋', explanation: '1368年朱元璋（明太祖）称帝，建立明朝。', score: 10),
    Question(id: '7b-history-u3-s1-q2', type: QuestionType.fillBlank, content: '明太祖废除了_________制度，将权力直接收归于皇帝。', correctAnswer: '丞相', explanation: '朱元璋废除丞相和中书省，六部直接对皇帝负责，这是中国政治制度的重要变革。', score: 10),
    Question(id: '7b-history-u3-s1-q3', type: QuestionType.trueFalse, content: '明朝科举考试实行八股取士，有利于培养独立思考的人才。', correctAnswer: '错误', explanation: '八股取士要求严格按固定格式答题，内容限于四书五经，严重束缚了人的思想和创造性。', score: 10),
    Question(id: '7b-history-u3-s1-q4', type: QuestionType.choice, content: '由皇帝直接指挥，负责监控百官的明朝特务机构是？', options: ['东厂', '锦衣卫', '西厂', '大理寺'], correctAnswer: '锦衣卫', explanation: '朱元璋设立锦衣卫，由皇帝直接指挥，专门负责监控百官和搜集情报。', score: 10),
    Question(id: '7b-history-u3-s1-q5', type: QuestionType.fillBlank, content: '明成祖_________迁都北京。', correctAnswer: '朱棣', explanation: '明成祖朱棣通过"靖难之役"夺取皇位后，将都城从南京迁往北京。', score: 10),
  ],

  '7b-history-u3-s2': [
    Question(id: '7b-history-u3-s2-q1', type: QuestionType.choice, content: '郑和下西洋起止时间是多少？', options: ['1405—1433年', '1492—1502年', '1340—1368年', '1500—1533年'], correctAnswer: '1405—1433年', explanation: '1405—1433年，郑和率领船队先后七次下西洋。', score: 10),
    Question(id: '7b-history-u3-s2-q2', type: QuestionType.fillBlank, content: '明朝中期，_________组建"戚家军"抗击倭寇。', correctAnswer: '戚继光', explanation: '戚继光组建纪律严明的"戚家军"，训练有素，多次大败倭寇，基本肃清倭患。', score: 10),
    Question(id: '7b-history-u3-s2-q3', type: QuestionType.trueFalse, content: '郑和下西洋是世界航海史上的壮举，比哥伦布发现美洲早半个多世纪。', correctAnswer: '正确', explanation: '郑和首次下西洋在1405年，哥伦布到达美洲在1492年，早了近90年。', score: 10),
    Question(id: '7b-history-u3-s2-q4', type: QuestionType.choice, content: '郑和下西洋最远到达哪里？', options: ['东南亚', '印度', '非洲东海岸和红海沿岸', '欧洲'], correctAnswer: '非洲东海岸和红海沿岸', explanation: '郑和船队最远到达非洲东海岸和红海沿岸，途经30多个国家和地区。', score: 10),
    Question(id: '7b-history-u3-s2-q5', type: QuestionType.shortAnswer, content: '郑和下西洋有什么历史意义？', correctAnswer: '郑和下西洋是世界航海史上的壮举，促进了中国与亚非各国的友好往来和经济文化交流，扩大了中国在世界上的影响。', explanation: '郑和远航将中国的声威和文化传播到亚非各地。', score: 10),
  ],

  '7b-history-u3-s3': [
    Question(id: '7b-history-u3-s3-q1', type: QuestionType.choice, content: '李自成起义提出的口号是？', options: ['王侯将相宁有种乎', '均田免赋', '替天行道', '反清复明'], correctAnswer: '均田免赋', explanation: '李自成提出"均田免赋"的口号，深受饱受赋役之苦的农民拥护。', score: 10),
    Question(id: '7b-history-u3-s3-q2', type: QuestionType.fillBlank, content: '1644年_________（人物）率军攻入北京，明朝灭亡。', correctAnswer: '李自成', explanation: '1644年李自成率领起义军攻入北京，崇祯皇帝在煤山自缢，明朝灭亡。', score: 10),
    Question(id: '7b-history-u3-s3-q3', type: QuestionType.choice, content: '后金的建立者是？', options: ['努尔哈赤', '皇太极', '多尔衮', '康熙'], correctAnswer: '努尔哈赤', explanation: '1616年努尔哈赤统一女真各部，建立后金政权。', score: 10),
    Question(id: '7b-history-u3-s3-q4', type: QuestionType.fillBlank, content: '1636年_________改国号为大清，改族名为满洲。', correctAnswer: '皇太极', explanation: '皇太极是努尔哈赤的儿子，改国号为大清，加速了清政权的封建化进程。', score: 10),
    Question(id: '7b-history-u3-s3-q5', type: QuestionType.trueFalse, content: '清军入关后得到明朝将领吴三桂的帮助。', correctAnswer: '正确', explanation: '1644年，吴三桂打开山海关引清军入关，帮助清军击败李自成农民军。', score: 10),
  ],

  '7b-history-u3-s4': [
    Question(id: '7b-history-u3-s4-q1', type: QuestionType.choice, content: '1662年从荷兰殖民者手中收复台湾的是？', options: ['戚继光', '郑和', '郑成功', '施琅'], correctAnswer: '郑成功', explanation: '1662年郑成功率军驱逐荷兰殖民者，收复台湾，是我国历史上的民族英雄。', score: 10),
    Question(id: '7b-history-u3-s4-q2', type: QuestionType.fillBlank, content: '清朝在西藏设立的_________代表中央管理西藏事务。', correctAnswer: '驻藏大臣', explanation: '1727年雍正帝在西藏设立驻藏大臣，代表中央与达赖、班禅共同管理西藏。', score: 10),
    Question(id: '7b-history-u3-s4-q3', type: QuestionType.choice, content: '清朝设置伊犁将军是为了加强对哪一地区的管辖？', options: ['西藏', '新疆', '蒙古', '台湾'], correctAnswer: '新疆', explanation: '乾隆帝平定大小和卓叛乱后，设置伊犁将军管辖新疆地区。', score: 10),
    Question(id: '7b-history-u3-s4-q4', type: QuestionType.fillBlank, content: '1684年清朝设_________府，隶属福建省，加强了中央对台湾的管辖。', correctAnswer: '台湾', explanation: '1684年清朝设置台湾府，隶属福建省，加强了对台湾的有效管辖。', score: 10),
    Question(id: '7b-history-u3-s4-q5', type: QuestionType.trueFalse, content: '顺治帝册封五世班禅为"班禅额尔德尼"。', correctAnswer: '错误', explanation: '顺治帝册封的是五世达赖为"达赖喇嘛"，康熙帝册封五世班禅为"班禅额尔德尼"。', score: 10),
  ],

  '7b-history-u3-s5': [
    Question(id: '7b-history-u3-s5-q1', type: QuestionType.choice, content: '标志我国封建君主专制达到顶峰的是？', options: ['废除丞相', '设立内阁', '设立军机处', '设立锦衣卫'], correctAnswer: '设立军机处', explanation: '雍正帝设立军机处，军政大权完全集中于皇帝一人之手，君主专制达到顶峰。', score: 10),
    Question(id: '7b-history-u3-s5-q2', type: QuestionType.fillBlank, content: '清朝实行_________政策，严格限制对外贸易。', correctAnswer: '闭关锁国', explanation: '闭关锁国政策严格限制对外贸易，仅留广州一处由十三行统一管理。', score: 10),
    Question(id: '7b-history-u3-s5-q3', type: QuestionType.trueFalse, content: '文字狱是清朝统治者迫害文人的手段，严重禁锢了思想。', correctAnswer: '正确', explanation: '文字狱从文人著作中摘取字句罗织罪名，造成社会恐怖，严重禁锢了思想。', score: 10),
    Question(id: '7b-history-u3-s5-q4', type: QuestionType.choice, content: '清朝唯一的外贸通商口岸是？', options: ['广州', '泉州', '宁波', '上海'], correctAnswer: '广州', explanation: '清朝实行闭关锁国政策，仅留广州一处对外通商，由十三行管理。', score: 10),
    Question(id: '7b-history-u3-s5-q5', type: QuestionType.fillBlank, content: '军机处是在_________（皇帝）时期设立的。', correctAnswer: '雍正', explanation: '雍正帝时设立军机处，军机大臣由皇帝选派的亲信大臣担任。', score: 10),
  ],

  '7b-history-u3-s6': [
    Question(id: '7b-history-u3-s6-q1', type: QuestionType.choice, content: '明代从美洲引进的农作物不包括？', options: ['玉米', '甘薯', '水稻', '马铃薯'], correctAnswer: '水稻', explanation: '水稻在中国已有数千年栽培历史，不是从美洲引进的。玉米、甘薯等为明代从美洲引进。', score: 10),
    Question(id: '7b-history-u3-s6-q2', type: QuestionType.fillBlank, content: '明代中后期，苏州等地的纺织业出现了"_________出资，机工出力"的雇佣关系。', correctAnswer: '机户', explanation: '"机户出资，机工出力"反映了资本主义生产关系的萌芽。', score: 10),
    Question(id: '7b-history-u3-s6-q3', type: QuestionType.choice, content: '下面哪两个商帮在明清时期最为著名？', options: ['浙商和苏商', '晋商和徽商', '闽商和粤商', '鲁商和豫商'], correctAnswer: '晋商和徽商', explanation: '晋商（山西商人）和徽商（安徽商人）是明清时期实力最强的两大商帮。', score: 10),
    Question(id: '7b-history-u3-s6-q4', type: QuestionType.trueFalse, content: '清代前期人口迅速增长，乾隆时期全国人口达到约3亿。', correctAnswer: '正确', explanation: '清朝前中期社会稳定，农业发展，人口从清初的数千万迅速增长到约3亿。', score: 10),
    Question(id: '7b-history-u3-s6-q5', type: QuestionType.shortAnswer, content: '什么是资本主义萌芽？明代晚期在什么行业出现了其表现？', correctAnswer: '资本主义萌芽指在封建社会中出现的雇佣与被雇佣的生产关系。明代晚期在苏州等地的纺织业（丝织业）中，机户出资购买织机、原料，雇佣机工进行生产，按日付给工资，形成了早期的雇佣劳动关系。', explanation: '机户与机工的关系是一种新型的生产关系。', score: 10),
  ],

  '7b-history-u3-s7': [
    Question(id: '7b-history-u3-s7-q1', type: QuestionType.choice, content: '被誉称为"东方医学巨典"的著作是？', options: ['《黄帝内经》', '《伤寒杂病论》', '《本草纲目》', '《千金方》'], correctAnswer: '《本草纲目》', explanation: '明代李时珍所著《本草纲目》共记载药物1800多种，被称为"东方医学巨典"。', score: 10),
    Question(id: '7b-history-u3-s7-q2', type: QuestionType.fillBlank, content: '明代宋应星所著的《_________》被誉为"中国17世纪的工艺百科全书"。', correctAnswer: '天工开物', explanation: '《天工开物》详细记载了农业和手工业的生产技术，图文并茂，是世界科技史上的重要著作。', score: 10),
    Question(id: '7b-history-u3-s7-q3', type: QuestionType.choice, content: '明长城的东、西起止点分别是？', options: ['鸭绿江和嘉峪关', '山海关和嘉峪关', '鸭绿江和玉门关', '山海关和玉门关'], correctAnswer: '鸭绿江和嘉峪关', explanation: '明长城东起鸭绿江，西至嘉峪关，全长约6300多公里。', score: 10),
    Question(id: '7b-history-u3-s7-q4', type: QuestionType.fillBlank, content: '四大文学名著中描写封建家族兴衰的作品是《_________》。', correctAnswer: '红楼梦', explanation: '《红楼梦》由曹雪芹著，以贾宝玉、林黛玉的爱情悲剧为主线，描写了贾史王薛四大家族的兴衰。', score: 10),
    Question(id: '7b-history-u3-s7-q5', type: QuestionType.trueFalse, content: '《西游记》是罗贯中所著的长篇神魔小说。', correctAnswer: '错误', explanation: '《西游记》是吴承恩所著。《三国演义》才是罗贯中的作品，施耐庵著《水浒传》。', score: 10),
  ],
};
