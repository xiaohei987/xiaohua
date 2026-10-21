/// 政治知识点本地数据 — 七八年级全部课程
/// 提取自 中考道法最最最重点知识梳理2025
class PoliticsLessonMeta {
  final String lessonId;
  final String title;
  final String description;
  final String contentJson;

  const PoliticsLessonMeta({
    required this.lessonId,
    required this.title,
    required this.description,
    required this.contentJson,
  });
}

const Map<String, PoliticsLessonMeta> politicsLessons = {
  '7a-politics-u1-s1': PoliticsLessonMeta(
    lessonId: '7a-politics-u1-s1',
    title: '第一单元 成长的节拍',
    description: '了解中学时代的意义，认识学习的重要性。',
    contentJson: '{"version":1}',
  ),
};

const Map<String, List<PoliticsUnitMeta>> politicsTextbookStructure = {
  '7a-politics': [
    PoliticsUnitMeta('7a-politics-u1', '第一单元：成长的节拍', 1, ['7a-politics-u1-s1']),
  ],
};

class PoliticsUnitMeta {
  final String unitId;
  final String name;
  final int order;
  final List<String> lessonIds;
  const PoliticsUnitMeta(this.unitId, this.name, this.order, this.lessonIds);
}
