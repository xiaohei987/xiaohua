import 'dart:math';
import '../../models/poem.dart';

class PoemData {
  PoemData._();
  static final PoemData I = PoemData._();

  static const List<Poem> _allPoems = [
    // ========================================
    // 七年级上册（12首）
    // ========================================
    Poem(
      id: '7a-1',
      title: '观沧海',
      author: '曹操',
      dynasty: '东汉',
      semester: '上册',
      lines: [
        '东临碣石，以观沧海。',
        '水何澹澹，山岛竦峙。',
        '树木丛生，百草丰茂。',
        '秋风萧瑟，洪波涌起。',
        '日月之行，若出其中；',
        '星汉灿烂，若出其里。',
        '幸甚至哉，歌以咏志。',
      ],
      keywords: ['东临', '碣石', '沧海', '澹澹', '竦峙', '丛生', '丰茂', '萧瑟', '洪波', '日月', '星汉', '咏志'],
    ),
    Poem(
      id: '7a-2',
      title: '次北固山下',
      author: '王湾',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '客路青山外，行舟绿水前。',
        '潮平两岸阔，风正一帆悬。',
        '海日生残夜，江春入旧年。',
        '乡书何处达？归雁洛阳边。',
      ],
      keywords: ['客路', '青山', '绿水', '潮平', '两岸', '风正', '帆悬', '海日', '残夜', '江春', '归雁', '洛阳'],
    ),
    Poem(
      id: '7a-3',
      title: '闻王昌龄左迁龙标遥有此寄',
      author: '李白',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '杨花落尽子规啼，闻道龙标过五溪。',
        '我寄愁心与明月，随君直到夜郎西。',
      ],
      keywords: ['杨花', '子规', '龙标', '五溪', '愁心', '明月', '夜郎'],
    ),
    Poem(
      id: '7a-4',
      title: '天净沙·秋思',
      author: '马致远',
      dynasty: '元',
      semester: '上册',
      lines: [
        '枯藤老树昏鸦，小桥流水人家，古道西风瘦马。',
        '夕阳西下，断肠人在天涯。',
      ],
      keywords: ['枯藤', '老树', '昏鸦', '小桥', '流水', '人家', '古道', '西风', '瘦马', '夕阳', '断肠', '天涯'],
    ),
    Poem(
      id: '7a-5',
      title: '峨眉山月歌',
      author: '李白',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '峨眉山月半轮秋，影入平羌江水流。',
        '夜发清溪向三峡，思君不见下渝州。',
      ],
      keywords: ['峨眉山', '半轮秋', '平羌', '清溪', '三峡', '渝州'],
    ),
    Poem(
      id: '7a-6',
      title: '江南逢李龟年',
      author: '杜甫',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '岐王宅里寻常见，崔九堂前几度闻。',
        '正是江南好风景，落花时节又逢君。',
      ],
      keywords: ['岐王', '崔九', '江南', '落花', '时节', '逢君'],
    ),
    Poem(
      id: '7a-7',
      title: '行军九日思长安故园',
      author: '岑参',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '强欲登高去，无人送酒来。',
        '遥怜故园菊，应傍战场开。',
      ],
      keywords: ['登高', '送酒', '故园', '菊花', '战场'],
    ),
    Poem(
      id: '7a-8',
      title: '夜上受降城闻笛',
      author: '李益',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '回乐烽前沙似雪，受降城外月如霜。',
        '不知何处吹芦管，一夜征人尽望乡。',
      ],
      keywords: ['回乐烽', '沙似雪', '受降城', '月如霜', '芦管', '征人', '望乡'],
    ),
    Poem(
      id: '7a-9',
      title: '秋词（其一）',
      author: '刘禹锡',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '自古逢秋悲寂寥，我言秋日胜春朝。',
        '晴空一鹤排云上，便引诗情到碧霄。',
      ],
      keywords: ['寂寥', '秋日', '春朝', '晴空', '一鹤', '碧霄'],
    ),
    Poem(
      id: '7a-10',
      title: '夜雨寄北',
      author: '李商隐',
      dynasty: '唐',
      semester: '上册',
      lines: [
        '君问归期未有期，巴山夜雨涨秋池。',
        '何当共剪西窗烛，却话巴山夜雨时。',
      ],
      keywords: ['归期', '巴山', '夜雨', '秋池', '西窗', '烛'],
    ),
    Poem(
      id: '7a-11',
      title: '十一月四日风雨大作（其二）',
      author: '陆游',
      dynasty: '南宋',
      semester: '上册',
      lines: [
        '僵卧孤村不自哀，尚思为国戍轮台。',
        '夜阑卧听风吹雨，铁马冰河入梦来。',
      ],
      keywords: ['僵卧', '孤村', '戍轮台', '风吹雨', '铁马', '冰河', '入梦'],
    ),
    Poem(
      id: '7a-12',
      title: '潼关',
      author: '谭嗣同',
      dynasty: '清',
      semester: '上册',
      lines: [
        '终古高云簇此城，秋风吹散马蹄声。',
        '河流大野犹嫌束，山入潼关不解平。',
      ],
      keywords: ['高云', '秋风', '马蹄', '河流', '大野', '潼关'],
    ),

    // ========================================
    // 七年级下册（13首）
    // ========================================
    Poem(
      id: '7b-1',
      title: '登幽州台歌',
      author: '陈子昂',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '前不见古人，后不见来者。',
        '念天地之悠悠，独怆然而涕下！',
      ],
      keywords: ['古人', '来者', '天地', '悠悠', '怆然', '涕下'],
    ),
    Poem(
      id: '7b-2',
      title: '望岳',
      author: '杜甫',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '岱宗夫如何？齐鲁青未了。',
        '造化钟神秀，阴阳割昏晓。',
        '荡胸生曾云，决眦入归鸟。',
        '会当凌绝顶，一览众山小。',
      ],
      keywords: ['岱宗', '齐鲁', '造化', '神秀', '阴阳', '昏晓', '曾云', '归鸟', '绝顶', '众山'],
    ),
    Poem(
      id: '7b-3',
      title: '登飞来峰',
      author: '王安石',
      dynasty: '北宋',
      semester: '下册',
      lines: [
        '飞来山上千寻塔，闻说鸡鸣见日升。',
        '不畏浮云遮望眼，自缘身在最高层。',
      ],
      keywords: ['千寻塔', '鸡鸣', '日升', '浮云', '遮望眼', '最高层'],
    ),
    Poem(
      id: '7b-4',
      title: '游山西村',
      author: '陆游',
      dynasty: '南宋',
      semester: '下册',
      lines: [
        '莫笑农家腊酒浑，丰年留客足鸡豚。',
        '山重水复疑无路，柳暗花明又一村。',
        '箫鼓追随春社近，衣冠简朴古风存。',
        '从今若许闲乘月，拄杖无时夜叩门。',
      ],
      keywords: ['农家', '腊酒', '鸡豚', '山重', '水复', '柳暗花明', '箫鼓', '春社', '拄杖', '叩门'],
    ),
    Poem(
      id: '7b-5',
      title: '己亥杂诗（其五）',
      author: '龚自珍',
      dynasty: '清',
      semester: '下册',
      lines: [
        '浩荡离愁白日斜，吟鞭东指即天涯。',
        '落红不是无情物，化作春泥更护花。',
      ],
      keywords: ['离愁', '白日', '吟鞭', '天涯', '落红', '春泥', '护花'],
    ),
    Poem(
      id: '7b-6',
      title: '竹里馆',
      author: '王维',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '独坐幽篁里，弹琴复长啸。',
        '深林人不知，明月来相照。',
      ],
      keywords: ['幽篁', '弹琴', '长啸', '深林', '明月', '相照'],
    ),
    Poem(
      id: '7b-7',
      title: '春夜洛城闻笛',
      author: '李白',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '谁家玉笛暗飞声，散入春风满洛城。',
        '此夜曲中闻折柳，何人不起故园情。',
      ],
      keywords: ['玉笛', '飞声', '春风', '洛城', '折柳', '故园'],
    ),
    Poem(
      id: '7b-8',
      title: '逢入京使',
      author: '岑参',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '故园东望路漫漫，双袖龙钟泪不干。',
        '马上相逢无纸笔，凭君传语报平安。',
      ],
      keywords: ['故园', '龙钟', '纸笔', '传语', '平安'],
    ),
    Poem(
      id: '7b-9',
      title: '晚春',
      author: '韩愈',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '草树知春不久归，百般红紫斗芳菲。',
        '杨花榆荚无才思，惟解漫天作雪飞。',
      ],
      keywords: ['草树', '红紫', '芳菲', '杨花', '榆荚', '漫天', '雪飞'],
    ),
    Poem(
      id: '7b-10',
      title: '泊秦淮',
      author: '杜牧',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '烟笼寒水月笼沙，夜泊秦淮近酒家。',
        '商女不知亡国恨，隔江犹唱后庭花。',
      ],
      keywords: ['烟笼', '寒水', '月笼沙', '秦淮', '酒家', '商女', '亡国', '后庭花'],
    ),
    Poem(
      id: '7b-11',
      title: '贾生',
      author: '李商隐',
      dynasty: '唐',
      semester: '下册',
      lines: [
        '宣室求贤访逐臣，贾生才调更无伦。',
        '可怜夜半虚前席，不问苍生问鬼神。',
      ],
      keywords: ['宣室', '逐臣', '才调', '前席', '苍生', '鬼神'],
    ),
    Poem(
      id: '7b-12',
      title: '过松源晨炊漆公店（其五）',
      author: '杨万里',
      dynasty: '南宋',
      semester: '下册',
      lines: [
        '莫言下岭便无难，赚得行人错喜欢。',
        '政入万山围子里，一山放出一山拦。',
      ],
      keywords: ['下岭', '行人', '万山', '围子', '一山', '拦'],
    ),
    Poem(
      id: '7b-13',
      title: '约客',
      author: '赵师秀',
      dynasty: '南宋',
      semester: '下册',
      lines: [
        '黄梅时节家家雨，青草池塘处处蛙。',
        '有约不来过夜半，闲敲棋子落灯花。',
      ],
      keywords: ['黄梅', '家家雨', '池塘', '处处蛙', '棋子', '灯花'],
    ),
  ];

  List<Poem> getPoems({String? semester}) {
    if (semester == null || semester == 'all') {
      return List.unmodifiable(_allPoems);
    }
    return _allPoems.where((p) => p.semester == semester).toList();
  }

  Poem? getPoemById(String id) {
    try {
      return _allPoems.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Poem getRandomPoem({String? semester}) {
    final pool = getPoems(semester: semester);
    final rng = Random();
    return pool[rng.nextInt(pool.length)];
  }

  List<Poem> get allPoems => List.unmodifiable(_allPoems);
}
