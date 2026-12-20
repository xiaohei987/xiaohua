import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/exam/exam_paper.dart';
import '../../models/exam/exam_subject.dart';
import '../../services/exam/exam_repository.dart';
import '../../widgets/gradient_background.dart';

/// 试卷列表页
class ExamPaperListPage extends StatefulWidget {
  final String subjectId;
  final String? gradeId;
  final String? semester;

  const ExamPaperListPage({
    super.key,
    required this.subjectId,
    this.gradeId,
    this.semester,
  });

  @override
  State<ExamPaperListPage> createState() => _ExamPaperListPageState();
}

class _ExamPaperListPageState extends State<ExamPaperListPage> {
  late ExamSubject _subject;
  List<ExamPaper> _allPapers = [];
  List<ExamPaper> _filteredPapers = [];
  bool _loading = true;
  String? _error;

  // 筛选状态
  int? _selectedPaperType; // null=全部, 1=固定试卷, 2=AI题库, 3=网络真题
  String? _selectedRegion;
  String? _selectedYear;

  final List<String> _regions = ['北京', '上海', '广东', '江苏', '浙江', '山东', '人教版', '部编版', '全国'];
  final List<String> _years = ['2025', '2024', '2023', '2022', '2021', '2020'];

  @override
  void initState() {
    super.initState();
    _subject = ExamSubject.defaults.firstWhere(
      (s) => s.id == widget.subjectId,
      orElse: () => ExamSubject.defaults.first,
    );
    _loadPapers();
  }

  Future<void> _loadPapers() async {
    try {
      final papers = await ExamRepository.I.getPapers(
        widget.subjectId,
        gradeId: widget.gradeId,
        semester: widget.semester,
      );
      if (!mounted) return;
      setState(() {
        _allPapers = papers;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    _filteredPapers = _allPapers.where((paper) {
      // 来源筛选
      if (_selectedPaperType != null && paper.paperType != _selectedPaperType) {
        return false;
      }
      // 地区筛选（模糊匹配标题）
      if (_selectedRegion != null && !paper.title.contains(_selectedRegion!)) {
        return false;
      }
      // 年份筛选（模糊匹配标题）
      if (_selectedYear != null && !paper.title.contains(_selectedYear!)) {
        return false;
      }
      return true;
    }).toList();
  }

  void _onFilterChanged() {
    setState(() {
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '选择试卷',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: _subject.color,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? _buildErrorView()
                  : Column(
                      children: [
                        _buildFilterBar(),
                        Expanded(
                          child: _filteredPapers.isEmpty
                              ? _buildEmptyView()
                              : _buildPaperList(),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.7), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowOuter,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 来源筛选
          Row(
            children: [
              const Text(
                '来源:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip(
                      label: '全部',
                      selected: _selectedPaperType == null,
                      onTap: () {
                        setState(() {
                          _selectedPaperType = null;
                          _onFilterChanged();
                        });
                      },
                    ),
                    _buildFilterChip(
                      label: '固定试卷',
                      selected: _selectedPaperType == 1,
                      onTap: () {
                        setState(() {
                          _selectedPaperType = 1;
                          _onFilterChanged();
                        });
                      },
                    ),
                    _buildFilterChip(
                      label: 'AI题库',
                      selected: _selectedPaperType == 2,
                      onTap: () {
                        setState(() {
                          _selectedPaperType = 2;
                          _onFilterChanged();
                        });
                      },
                    ),
                    _buildFilterChip(
                      label: '网络真题',
                      selected: _selectedPaperType == 3,
                      onTap: () {
                        setState(() {
                          _selectedPaperType = 3;
                          _onFilterChanged();
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 地区筛选
          Row(
            children: [
              const Text(
                '地区:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip(
                      label: '全部',
                      selected: _selectedRegion == null,
                      onTap: () {
                        setState(() {
                          _selectedRegion = null;
                          _onFilterChanged();
                        });
                      },
                    ),
                    ..._regions.map((region) => _buildFilterChip(
                      label: region,
                      selected: _selectedRegion == region,
                      onTap: () {
                        setState(() {
                          _selectedRegion = region;
                          _onFilterChanged();
                        });
                      },
                    )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 年份筛选
          Row(
            children: [
              const Text(
                '年份:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip(
                      label: '全部',
                      selected: _selectedYear == null,
                      onTap: () {
                        setState(() {
                          _selectedYear = null;
                          _onFilterChanged();
                        });
                      },
                    ),
                    ..._years.map((year) => _buildFilterChip(
                      label: year,
                      selected: _selectedYear == year,
                      onTap: () {
                        setState(() {
                          _selectedYear = year;
                          _onFilterChanged();
                        });
                      },
                    )),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? _subject.color.withOpacity(0.15) : AppColors.greyLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _subject.color.withOpacity(0.4) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? _subject.color : AppColors.textGrey,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text('加载失败: $_error', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() => _loading = true);
                _loadPapers();
              },
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open_outlined, size: 48, color: AppColors.textGrey.withOpacity(0.5)),
            const SizedBox(height: 16),
            const Text(
              '该筛选条件下暂无试卷',
              style: TextStyle(fontSize: 15, color: AppColors.textGrey),
            ),
            const SizedBox(height: 8),
            const Text(
              '请尝试切换筛选条件',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaperList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      itemCount: _filteredPapers.length,
      itemBuilder: (context, index) {
        final paper = _filteredPapers[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PaperCard(
            paper: paper,
            accentColor: _subject.color,
            onTap: () => context.push('/exam/practice/${paper.paperId}'),
          ),
        );
      },
    );
  }
}

class _PaperCard extends StatefulWidget {
  final ExamPaper paper;
  final Color accentColor;
  final VoidCallback onTap;

  const _PaperCard({
    required this.paper,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_PaperCard> createState() => _PaperCardState();
}

class _PaperCardState extends State<_PaperCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.paper;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.98 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.accentColor.withOpacity(0.12),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor.withOpacity(_pressed ? 0.06 : 0.10),
                blurRadius: _pressed ? 12 : 20,
                offset: Offset(0, _pressed ? 4 : 8),
              ),
              const BoxShadow(
                color: AppColors.innerHighlight,
                blurRadius: 1,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      p.paperTypeLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: widget.accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.greyLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      p.difficultyLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                  if (p.parsedYear != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF667eea).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        p.parsedYear!,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF667eea),
                        ),
                      ),
                    ),
                  ],
                  if (p.parsedRegion != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF764ba2).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        p.parsedRegion!,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF764ba2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                p.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatItem(Icons.help_outline_rounded, '${p.totalQuestions}题'),
                  const SizedBox(width: 16),
                  _buildStatItem(Icons.score_rounded, '${p.totalScore}分'),
                  if (p.timeLimit > 0) ...[
                    const SizedBox(width: 16),
                    _buildStatItem(Icons.timer_outlined, '${p.timeLimit}分钟'),
                  ],
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [widget.accentColor, widget.accentColor.withOpacity(0.7)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '开始',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textGrey),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
        ),
      ],
    );
  }
}
