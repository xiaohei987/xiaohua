import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../data/biology/biology_knowledge.dart';
import '../../data/geography/geography_knowledge.dart';
import '../../data/history/history_knowledge.dart';
import '../../data/politics/politics_knowledge.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../models/challenge/lesson.dart';
import '../../models/challenge/textbook.dart';
import '../../models/challenge/unit.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class LessonListPage extends StatefulWidget {
  final String gradeId;
  final String subjectId;
  final String bookId;

  const LessonListPage({
    super.key,
    required this.gradeId,
    required this.subjectId,
    required this.bookId,
  });

  @override
  State<LessonListPage> createState() => _LessonListPageState();
}

class _LessonListPageState extends State<LessonListPage> {
  Textbook? _textbook;
  Set<String> _completedLessonIds = {};
  Set<String> _lockedLessonIds = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    Textbook? book;
    if (widget.subjectId == 'history') {
      book = _buildHistoryTextbook();
    } else if (widget.subjectId == 'politics') {
      book = _buildPoliticsTextbook();
    } else if (widget.subjectId == 'biology') {
      book = _buildBiologyTextbook();
    } else if (widget.subjectId == 'geography') {
      book = _buildGeographyTextbook();
    }
    // 本地数据缺失时回退到 API
    book ??= await LessonRepository.I.getTextbookWithUnits(widget.bookId, gradeId: widget.gradeId, subjectId: widget.subjectId);
    final completed = await QuizStorage.I.getPassedLessonIds();
    final isAdmin = await UnlockService.I.isAdmin();
    if (mounted) {
      if (book != null) {
        final orderedIds = <String>[];
        final sortedUnits = List<Unit>.from(book.units)
          ..sort((a, b) => a.order.compareTo(b.order));
        for (final unit in sortedUnits) {
          for (final lesson in unit.lessons) {
            orderedIds.add(lesson.id);
          }
        }
        final locked = <String>{};
        if (!isAdmin) {
          for (int i = 1; i < orderedIds.length; i++) {
            if (!completed.contains(orderedIds[i - 1])) {
              locked.add(orderedIds[i]);
            }
          }
        }
        setState(() {
          _textbook = book;
          _completedLessonIds = completed;
          _lockedLessonIds = locked;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = '加载失败，请检查网络';
          _isLoading = false;
        });
      }
    }
  }

  Textbook? _buildHistoryTextbook() => _buildLocalTextbook(
    subjectId: 'history', lessonType: LessonType.history,
    publisher: '人民教育出版社',
    structure: historyTextbookStructure, lessons: historyLessons,
  );

  Textbook? _buildPoliticsTextbook() => _buildLocalTextbook(
    subjectId: 'politics', lessonType: LessonType.politics,
    publisher: '人民教育出版社',
    structure: politicsTextbookStructure, lessons: politicsLessons,
  );

  Textbook? _buildBiologyTextbook() => _buildLocalTextbook(
    subjectId: 'biology', lessonType: LessonType.biology,
    publisher: '北京师范大学出版社',
    structure: biologyTextbookStructure, lessons: biologyLessons,
  );

  Textbook? _buildGeographyTextbook() => _buildLocalTextbook(
    subjectId: 'geography', lessonType: LessonType.geography,
    publisher: '人民教育出版社',
    structure: geographyTextbookStructure, lessons: geographyLessons,
  );

  /// Build a Textbook from local data maps.
  /// All subject UnitMeta/LessonMeta classes share the same shape
  /// (unitId/name/order/lessonIds and title/description), so we use
  /// a single helper to avoid 100+ lines of duplication.
  Textbook? _buildLocalTextbook({
    required String subjectId,
    required LessonType lessonType,
    required String publisher,
    required Map<String, List<dynamic>> structure,
    required Map<String, dynamic> lessons,
  }) {
    final unitsMeta = structure[widget.bookId];
    if (unitsMeta == null) return null;
    final units = unitsMeta.map((um) {
      final lessonIds = (um.lessonIds as List).cast<String>();
      return Unit(
        id: um.unitId as String,
        name: um.name as String,
        order: um.order as int,
        lessons: lessonIds.map((lid) {
          final meta = lessons[lid];
          return Lesson(
            id: lid,
            title: meta?.title as String? ?? '',
            author: '',
            type: lessonType,
            unitId: um.unitId as String,
            bookId: widget.bookId,
            description: meta?.description as String?,
            questions: const [],
          );
        }).toList(),
      );
    }).toList();
    return Textbook(
      id: widget.bookId,
      name: widget.bookId.startsWith('7a') ? '七年级上册' : '七年级下册',
      gradeId: '7', subjectId: subjectId,
      publisher: publisher,
      semester: widget.bookId.startsWith('7a') ? '上册' : '下册',
      units: units,
    );
  }

  String _subjectName(String subjectId) {
    switch (subjectId) {
      case 'math': return '数学';
      case 'english': return '英语';
      case 'history': return '历史';
      case 'geography': return '地理';
      case 'politics': return '政治';
      case 'biology': return '生物';
      default: return '语文';
    }
  }

  /// 提取单元显示名称：优先按中文冒号分割，否则按空格分割（数学/地理等科目）。
  String _unitDisplayName(String unitName) {
    if (unitName.contains('：')) {
      return unitName.split('：').skip(1).join('：');
    }
    if (unitName.contains(' ')) {
      return unitName.split(' ').skip(1).join(' ');
    }
    return unitName;
  }

  @override
  Widget build(BuildContext context) {
    final book = _textbook;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.subjectId == 'math' ? '章节学习' : '课文列表',
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(Icons.error_outline, size: 40, color: Colors.red.shade300),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _error!,
                            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _loadData,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('重试'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    )
                  : CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${book!.name} · ${_subjectName(widget.subjectId)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '共 ${book.lessonCount} ${widget.subjectId == 'math' ? '个小节' : '篇课文'}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ...book.units.map((unit) => _buildUnitSection(unit)),
                        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _buildUnitSection(Unit unit) {
    final firstLocked = unit.lessons.isNotEmpty &&
        _lockedLessonIds.contains(unit.lessons.first.id);
    final allDone = unit.lessons.isNotEmpty &&
        unit.lessons.every((l) => _completedLessonIds.contains(l.id));

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: firstLocked
                      ? [Colors.grey.shade400, Colors.grey.shade500]
                      : const [AppColors.secondary, AppColors.secondaryLight],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.subjectId == 'math' ? '第${unit.order}章' : '第${unit.order}单元',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _unitDisplayName(unit.name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (allDone)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.check_circle, color: Colors.white, size: 18),
                    )
                  else if (firstLocked)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.lock, color: Colors.white, size: 16),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ...unit.lessons.map((lesson) => _LessonItem(
                  lesson: lesson,
                  isCompleted: _completedLessonIds.contains(lesson.id),
                  isLocked: _lockedLessonIds.contains(lesson.id),
                  onTap: () async {
                    final route = widget.subjectId == 'math'
                        ? '/challenge/lesson/${lesson.id}/math-knowledge'
                        : widget.subjectId == 'history'
                            ? '/challenge/lesson/${lesson.id}/history-read'
                            : widget.subjectId == 'politics'
                                ? '/challenge/lesson/${lesson.id}/politics-read'
                                : widget.subjectId == 'biology'
                                    ? '/challenge/lesson/${lesson.id}/biology-read'
                                    : widget.subjectId == 'geography'
                                        ? '/challenge/lesson/${lesson.id}/geography-read'
                                        : '/challenge/lesson/${lesson.id}/read';
                    await context.push(route);
                    if (mounted) _loadData();
                  },
                )),
          ],
        ),
      ),
    );
  }
}

class _LessonItem extends StatelessWidget {
  final Lesson lesson;
  final bool isCompleted;
  final bool isLocked;
  final VoidCallback? onTap;

  const _LessonItem({
    required this.lesson,
    required this.isCompleted,
    required this.isLocked,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color typeColor;
    if (lesson.type == LessonType.modern) {
      typeColor = AppColors.subjectEnglish;
    } else if (lesson.type == LessonType.math) {
      typeColor = AppColors.secondary;
    } else if (lesson.type == LessonType.history) {
      typeColor = AppColors.subjectHistory;
    } else if (lesson.type == LessonType.politics) {
      typeColor = AppColors.subjectPolitics;
    } else if (lesson.type == LessonType.geography) {
      typeColor = AppColors.subjectGeography;
    } else {
      typeColor = AppColors.typeRecitation;
    }

    final effectiveColor = isLocked ? Colors.grey.shade400 : typeColor;

    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: Opacity(
        opacity: isLocked ? 0.55 : 1.0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isLocked
                ? Colors.grey.shade100
                : Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isCompleted
                  ? AppColors.secondary.withOpacity(0.3)
                  : Colors.white.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: effectiveColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  lesson.typeLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: effectiveColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isLocked
                            ? Colors.grey.shade500
                            : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lesson.author,
                      style: TextStyle(
                        fontSize: 12,
                        color: isLocked
                            ? Colors.grey.shade400
                            : AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLocked)
                Icon(Icons.lock, color: Colors.grey.shade400, size: 20)
              else if (isCompleted)
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.secondary,
                  ),
                )
              else
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
          ],
        ),
      ),
      ),
    );
  }
}
