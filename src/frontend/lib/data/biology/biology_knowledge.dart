/// 生物知识点本地数据 — 七八年级全部课程
/// 提取自 初中生物学核心知识点2025
class BiologyLessonMeta {
  final String lessonId;
  final String title;
  final String description;
  final String contentJson;

  const BiologyLessonMeta({
    required this.lessonId,
    required this.title,
    required this.description,
    required this.contentJson,
  });
}

const Map<String, BiologyLessonMeta> biologyLessons = {
  // ============================
  // 七年级上册
  // ============================

  '7a-biology-u1-s1': BiologyLessonMeta(
    lessonId: '7a-biology-u1-s1',
    title: '第一单元 认识生物圈',
    description: '了解生物学研究对象，认识生物的特征和生物圈的范围。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["理解生物学是研究生命现象和生命活动规律的科学","了解生物的基本特征","认识生物圈的范围和组成","理解生态系统的概念"]},{"type":"concept","title":"核心知识","content":"生物学是研究生命现象和生命活动规律的科学。生物具有以下特征：1.生物的生活需要营养；2.生物能进行呼吸；3.生物能排出体内产生的废物；4.生物能对外界刺激做出反应；5.生物能生长和繁殖；6.生物都有遗传和变异。\\n\\n生物圈是地球上所有生物与其环境的总和，范围包括大气圈的底部、水圈的大部和岩石圈的表面。生态系统由生物部分和非生物部分组成。"},{"type":"key_points","title":"要点总结","items":["生物学研究生命现象和生命活动规律","生物的六大特征：需要营养、呼吸、排泄、应激、生长繁殖、遗传变异","生物圈范围：大气圈底部、水圈大部、岩石圈表面","生态系统=生物部分+非生物部分"]}]}',
  ),

  '7a-biology-u2-s1': BiologyLessonMeta(
    lessonId: '7a-biology-u2-s1',
    title: '第二单元 生物体的结构层次',
    description: '了解细胞的结构和功能，认识生物体的结构层次。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["理解细胞是生物体结构和功能的基本单位","掌握植物细胞和动物细胞的结构","了解细胞分裂和分化","认识生物体的结构层次"]},{"type":"concept","title":"核心知识","content":"细胞是生物体结构和功能的基本单位。植物细胞的结构包括：细胞壁、细胞膜、细胞质（液泡、叶绿体、线粒体）、细胞核。动物细胞没有细胞壁、液泡和叶绿体。\\n\\n细胞分裂使细胞数量增多，细胞生长使细胞体积增大，细胞分化形成不同的组织。生物体的结构层次：细胞→组织→器官→系统→个体。"},{"type":"key_points","title":"要点总结","items":["细胞是生物体结构和功能的基本单位","植物细胞特有：细胞壁、液泡、叶绿体","细胞核中有遗传信息（DNA）","动物：细胞→组织→器官→系统→个体","植物：细胞→组织→器官→个体（无系统）"]}]}',
  ),

  '7a-biology-u3-s1': BiologyLessonMeta(
    lessonId: '7a-biology-u3-s1',
    title: '第三单元 生物圈中的绿色植物',
    description: '了解绿色植物的分类、种子的萌发和植物的生长。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["了解藻类植物、苔藓植物、蕨类植物和种子植物","理解种子的结构和萌发条件","掌握植物的光合作用和呼吸作用","认识植物的蒸腾作用"]},{"type":"concept","title":"核心知识","content":"绿色植物分为四大类：藻类植物、苔藓植物、蕨类植物、种子植物。种子植物又分为裸子植物和被子植物。\\n\\n种子萌发的条件：自身条件（胚完整、有活力）和外界条件（适宜的温度、充足的水分和空气）。根的生长：分生区细胞分裂使根加长，伸长区细胞生长使根快速伸长。\\n\\n光合作用：在叶绿体中进行，利用光能把二氧化碳和水转化成有机物，释放氧气。呼吸作用：在线粒体中进行，分解有机物，释放能量。"},{"type":"key_points","title":"要点总结","items":["绿色植物四大类：藻类、苔藓、蕨类、种子植物","种子结构：种皮、胚（胚根、胚芽、胚轴、子叶）","光合作用：叶绿体，光能+二氧化碳+水→有机物+氧气","呼吸作用：线粒体，有机物+氧气→二氧化碳+水+能量","蒸腾作用：气孔，散失水分"]}]}',
  ),

  // ============================
  // 七年级下册
  // ============================

  '7b-biology-u1-s1': BiologyLessonMeta(
    lessonId: '7b-biology-u1-s1',
    title: '第四单元 人体的营养',
    description: '了解人体需要的营养物质，认识消化系统的组成和功能。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["了解人体需要的六大营养物质","理解消化系统的组成","掌握食物的消化和营养物质的吸收","认识合理营养的重要性"]},{"type":"concept","title":"核心知识","content":"人体需要的营养物质：糖类、脂肪、蛋白质、水、无机盐、维生素。其中糖类、脂肪、蛋白质是三大供能物质。\\n\\n消化系统由消化道和消化腺组成。消化道包括：口腔、咽、食道、胃、小肠、大肠、肛门。消化腺包括：唾液腺、胃腺、肠腺、肝脏（分泌胆汁）、胰腺。\\n\\n小肠是消化和吸收的主要场所，小肠内表面有大量的小肠绒毛，增大了吸收面积。"},{"type":"key_points","title":"要点总结","items":["六大营养物质：糖类、脂肪、蛋白质、水、无机盐、维生素","消化道：口腔→咽→食道→胃→小肠→大肠→肛门","消化腺：唾液腺、胃腺、肠腺、肝脏、胰腺","小肠是消化吸收的主要场所","合理营养：按时进餐、不偏食不挑食"]}]}',
  ),

  '7b-biology-u2-s1': BiologyLessonMeta(
    lessonId: '7b-biology-u2-s1',
    title: '第四单元 人体的呼吸',
    description: '了解呼吸系统的组成和功能，理解肺与外界的气体交换。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["了解呼吸系统的组成","理解肺的结构特点","掌握肺泡与血液的气体交换","认识呼吸的意义"]},{"type":"concept","title":"核心知识","content":"呼吸系统由呼吸道和肺组成。呼吸道包括：鼻、咽、喉、气管、支气管。呼吸道的作用：清洁、温暖、湿润空气。\\n\\n肺是气体交换的场所。肺泡外包绕着毛细血管，肺泡壁和毛细血管壁都很薄，只有一层上皮细胞构成，适于气体交换。\\n\\n呼吸的全过程包括：肺的通气、肺泡与血液的气体交换、血液运输气体、组织里的气体交换。"},{"type":"key_points","title":"要点总结","items":["呼吸道：鼻→咽→喉→气管→支气管","呼吸道作用：清洁、温暖、湿润空气","肺泡是气体交换的场所","肺泡壁和毛细血管壁都只有一层细胞","呼吸过程：肺通气→肺泡气体交换→血液运输→组织气体交换"]}]}',
  ),

  '7b-biology-u3-s1': BiologyLessonMeta(
    lessonId: '7b-biology-u3-s1',
    title: '第四单元 人体内物质的运输',
    description: '了解血液循环系统的组成，理解血液循环的途径。',
    contentJson: '{"version":1,"sections":[{"type":"learning_objectives","title":"学习目标","items":["了解血液的组成和功能","认识血管的种类和特点","理解心脏的结构","掌握血液循环的途径"]},{"type":"concept","title":"核心知识","content":"血液由血浆和血细胞组成。血细胞包括：红细胞（运输氧气）、白细胞（防御病菌）、血小板（止血凝血）。\\n\\n血管分为动脉、静脉和毛细血管。动脉：管壁厚、弹性大、血流速度快；静脉：管壁薄、有静脉瓣、血流速度慢；毛细血管：管壁最薄，只有一层细胞，血流速度最慢，是物质交换的场所。\\n\\n血液循环包括体循环和肺循环。体循环：左心室→主动脉→全身毛细血管→上下腔静脉→右心房。肺循环：右心室→肺动脉→肺部毛细血管→肺静脉→左心房。"},{"type":"key_points","title":"要点总结","items":["血液=血浆+血细胞（红细胞、白细胞、血小板）","动脉：管壁厚，离心；静脉：管壁薄，回心","毛细血管：最薄，一层细胞，物质交换场所","体循环：左心室出发回到右心房（动脉血→静脉血）","肺循环：右心室出发回到左心房（静脉血→动脉血）"]}]}',
  ),

  // 八年级的内容可以继续添加...
};

/// 生物课本结构 — 单元和课文编排
const Map<String, List<BiologyUnitMeta>> biologyTextbookStructure = {
  '7a-biology': [
    BiologyUnitMeta('7a-biology-u1', '第一单元：认识生物圈', 1, [
      '7a-biology-u1-s1',
    ]),
    BiologyUnitMeta('7a-biology-u2', '第二单元：生物体的结构层次', 2, [
      '7a-biology-u2-s1',
    ]),
    BiologyUnitMeta('7a-biology-u3', '第三单元：生物圈中的绿色植物', 3, [
      '7a-biology-u3-s1',
    ]),
  ],
  '7b-biology': [
    BiologyUnitMeta('7b-biology-u1', '第四单元：人体的营养和呼吸', 1, [
      '7b-biology-u1-s1',
      '7b-biology-u2-s1',
    ]),
    BiologyUnitMeta('7b-biology-u3', '第四单元：人体内物质的运输', 2, [
      '7b-biology-u3-s1',
    ]),
  ],
};

class BiologyUnitMeta {
  final String unitId;
  final String name;
  final int order;
  final List<String> lessonIds;
  const BiologyUnitMeta(this.unitId, this.name, this.order, this.lessonIds);
}
