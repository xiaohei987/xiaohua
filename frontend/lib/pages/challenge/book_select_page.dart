import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/grade_7/textbook_7a.dart';
import '../../config/app_colors.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../models/challenge/textbook.dart';
import '../../services/api_client.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class BookSelectPage extends StatefulWidget {
  final String gradeId;
  final String subjectId;
  const BookSelectPage({super.key, required this.gradeId, required this.subjectId});

  @override
  State<BookSelectPage> createState() => _BookSelectPageState();
}

class _BookSelectPageState extends State<BookSelectPage> {
  List<Textbook> _textbooks = [];
  bool _isLoading = true;
  bool _isLowerBookLocked = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTextbooks();
  }

  Future<void> _loadTextbooks() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final textbooks = await LessonRepository.I.getTextbooks(widget.gradeId, widget.subjectId);
      final completedIds = await QuizStorage.I.getPassedLessonIds();
      final isAdmin = await UnlockService.I.isAdmin();

      bool lockLower = true;
      if (isAdmin) {
        lockLower = false;
      } else if (textbooks.length >= 2) {
        final firstBookId = textbooks[0].id;
        if (widget.subjectId == 'chinese') {
          final allFirstBookIds = _collectLessonIds(textbook7A);
          lockLower = !allFirstBookIds.every((id) => completedIds.contains(id));
        } else {
          try {
            final allFirstBookIds = await LessonRepository.I.getBookLessonIds(firstBookId);
            lockLower = allFirstBookIds.isNotEmpty &&
                !allFirstBookIds.every((id) => completedIds.contains(id));
          } catch (_) {
            lockLower = false;
          }
        }
      } else {
        lockLower = false;
      }

      if (mounted) {
        setState(() {
          _textbooks = textbooks;
          _isLoading = false;
          _isLowerBookLocked = lockLower;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = describeError(e);
        });
      }
    }
  }

  String _gradeName(String gradeId) {
    switch (gradeId) {
      case '7': return '七年级';
      case '8': return '八年级';
      case '9': return '九年级';
      default: return '七年级';
    }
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

  Set<String> _collectLessonIds(Textbook book) {
    final ids = <String>{};
    for (final unit in book.units) {
      for (final lesson in unit.lessons) {
        ids.add(lesson.id);
      }
    }
    return ids;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '选择课本',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  '${_gradeName(widget.gradeId)} · ${_subjectName(widget.subjectId)} · 请选择课本',
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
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
                                    onPressed: _loadTextbooks,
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
                          : ListView.separated(
                              itemCount: _textbooks.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 16),
                              itemBuilder: (context, index) {
                                final book = _textbooks[index];
                                return _BookCard(
                                  book: book,
                                  subjectId: widget.subjectId,
                                  isLocked: index > 0 && _isLowerBookLocked,
                                  onTap: () async {
                                    await context.push(
                                      '/challenge/grade/${widget.gradeId}/subject/${widget.subjectId}/book/${book.id}/units',
                                    );
                                    if (mounted) _loadTextbooks();
                                  },
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final Textbook book;
  final String subjectId;
  final bool isLocked;
  final VoidCallback? onTap;
  const _BookCard({
    required this.book,
    required this.subjectId,
    this.isLocked = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = book.id == '7a'
        ? AppColors.primary
        : AppColors.secondary;
    final semesterColor = isLocked ? Colors.grey.shade400 : baseColor;

    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: Opacity(
        opacity: isLocked ? 0.6 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isLocked
                ? Colors.grey.shade100
                : Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: semesterColor.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: semesterColor.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 96,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      semesterColor.withOpacity(0.8),
                      semesterColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      book.semester,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 28,
                      height: 2,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isLocked
                            ? Colors.grey.shade500
                            : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.publisher,
                      style: TextStyle(
                        fontSize: 13,
                        color: isLocked
                            ? Colors.grey.shade400
                            : AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 14,
                          color: semesterColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${book.lessonCount} ${subjectId == 'math' ? '个小节' : '篇课文'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: semesterColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isLocked)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Column(
                    children: [
                      Icon(Icons.lock, color: Colors.grey.shade400, size: 22),
                      const SizedBox(height: 4),
                      Text(
                        '需完成上册',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.secondary,
                  size: 24,
                ),
          ],
        ),
      ),
      ),
    );
  }
}
