/// 地理知识点本地数据 — 七八年级全部课程
/// 提取自 人教地理2025
class GeographyLessonMeta {
  final String lessonId;
  final String title;
  final String description;
  final String contentJson;

  const GeographyLessonMeta({
    required this.lessonId,
    required this.title,
    required this.description,
    required this.contentJson,
  });
}

const Map<String, GeographyLessonMeta> geographyLessons = {
  // ============================
  // 七年级上册
  // ============================

  '7a-geography-u1-s1': GeographyLessonMeta(
    lessonId: '7a-geography-u1-s1',
    title: '第一章 地球和地图',
    description: '了解地球的形状、大小和经纬网，学会使用地图。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["了解地球的形状和大小","理解经线和纬线的特点","掌握经纬网定位","学会使用地图三要素"]},{"type":"concept","title":"核心知识","content":"地球是一个两极稍扁、赤道略鼓的不规则球体。地球平均半径6371千米，赤道周长约4万千米，表面积5.1亿平方千米。\\n\\n经线和纬线：经线连接南北两极，指示南北方向；纬线与经线垂直，指示东西方向。经度从0°经线（本初子午线）向东西各分180°，纬度从赤道向南北各分90°。\\n\\n地图三要素：比例尺、方向、图例和注记。比例尺越大，表示的范围越小，内容越详细。"},{"type":"key_points","title":"要点总结","items":["地球平均半径：6371千米","经线：连接南北两极，指示南北方向","纬线：与经线垂直，指示东西方向","经度：0°经线向东西各180°（东经E、西经W）","纬度：赤道0°向南北各90°（北纬N、南纬S）","地图三要素：比例尺、方向、图例"]}]}',
  ),

  '7a-geography-u2-s1': GeographyLessonMeta(
    lessonId: '7a-geography-u2-s1',
    title: '第二章 陆地和海洋',
    description: '了解世界海陆分布和地形特征。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["了解世界海陆分布","认识七大洲和四大洋","理解板块构造学说","掌握世界主要地形类型"]},{"type":"concept","title":"核心知识","content":"地球表面71%是海洋，29%是陆地。世界分为七大洲：亚洲、非洲、北美洲、南美洲、南极洲、欧洲、大洋洲。四大洋：太平洋、大西洋、印度洋、北冰洋。\\n\\n板块构造学说认为：地球表层由六大板块组成，板块内部相对稳定，板块交界处地壳活跃，多火山、地震。\\n\\n地形分为五种基本类型：平原、高原、山地、丘陵、盆地。"},{"type":"key_points","title":"要点总结","items":["海陆比例：三分陆地七分海洋","七大洲：亚非北南美、南极欧大洋","四大洋：太平洋最大、北冰洋最小","板块交界处：多火山、地震","五种地形：平原、高原、山地、丘陵、盆地"]}]}',
  ),

  '7a-geography-u3-s1': GeographyLessonMeta(
    lessonId: '7a-geography-u3-s1',
    title: '第三章 天气与气候',
    description: '了解天气和气候的区别，理解影响气候的因素。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["区分天气和气候","了解气温和降水的测量","理解影响气候的主要因素","认识世界主要气候类型"]},{"type":"concept","title":"核心知识","content":"天气是短时间内的大气状况，多变；气候是多年平均的大气状况，相对稳定。\\n\\n影响气候的主要因素：纬度位置（决定太阳辐射）、海陆位置（距海远近）、地形地势（海拔高度）。\\n\\n世界主要气候类型：热带雨林气候、热带季风气候、热带草原气候、热带沙漠气候、亚热带季风气候、温带季风气候、温带大陆性气候、温带海洋性气候、地中海气候、极地气候、高原山地气候等。"},{"type":"key_points","title":"要点总结","items":["天气：短时间，多变；气候：长时间，稳定","影响气候因素：纬度、海陆位置、地形","气温日较差：一天中最高温与最低温的差值","气温年较差：一年中最热月与最冷月平均气温的差值","降水主要形式：对流雨、地形雨、锋面雨"]}]}',
  ),

  // ============================
  // 七年级下册
  // ============================

  '7b-geography-u1-s1': GeographyLessonMeta(
    lessonId: '7b-geography-u1-s1',
    title: '第六章 我们生活的大洲——亚洲',
    description: '了解亚洲的地理位置、地形和气候特征。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["了解亚洲的地理位置","认识亚洲的地形特征","理解亚洲的气候特点","了解亚洲的河流分布"]},{"type":"concept","title":"核心知识","content":"亚洲是世界第一大洲，地跨寒、温、热三带，东临太平洋，南临印度洋，北临北冰洋。\\n\\n亚洲地形特征：地势中部高、四周低；地形复杂多样，以高原、山地为主。世界最高峰珠穆朗玛峰（8844.43米）位于亚洲。\\n\\n亚洲气候特征：复杂多样，季风气候显著，大陆性气候分布广。"},{"type":"key_points","title":"要点总结","items":["亚洲是世界第一大洲","地势中部高、四周低","地形以高原、山地为主","气候复杂多样、季风气候显著","河流多发源于中部高原山地，呈放射状流向周边海洋"]}]}',
  ),
};

/// 地理课本结构 — 单元和课文编排
const Map<String, List<GeographyUnitMeta>> geographyTextbookStructure = {
  '7a-geography': [
    GeographyUnitMeta('7a-geography-u1', '第一章：地球和地图', 1, [
      '7a-geography-u1-s1',
    ]),
    GeographyUnitMeta('7a-geography-u2', '第二章：陆地和海洋', 2, [
      '7a-geography-u2-s1',
    ]),
    GeographyUnitMeta('7a-geography-u3', '第三章：天气与气候', 3, [
      '7a-geography-u3-s1',
    ]),
  ],
  '7b-geography': [
    GeographyUnitMeta('7b-geography-u1', '第六章：我们生活的大洲——亚洲', 1, [
      '7b-geography-u1-s1',
    ]),
  ],
};

class GeographyUnitMeta {
  final String unitId;
  final String name;
  final int order;
  final List<String> lessonIds;
  const GeographyUnitMeta(this.unitId, this.name, this.order, this.lessonIds);
}
