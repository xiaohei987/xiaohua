import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/exam/exam_result.dart';
import '../../services/exam/exam_repository.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/gradient_background.dart';
import 'widgets/analytics_exam_timeline.dart';
import 'widgets/analytics_subject_comparison.dart';
import 'widgets/analytics_summary_cards.dart';
import 'widgets/analytics_trend_chart.dart';

/// 学情分析主页面
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  List<ExamResult> _history = [];
  bool _loading = true;
  String? _error;

  /// 当前筛选模式：recentWeek / recentMonth / recentQuarter /
  /// recentHalfYear / recentYear / all
  String _filterMode = 'recentMonth';

  /// 仅在「全部」模式下生效的自定义日期范围
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  static const Map<String, String> _filterLabels = {
    'recentWeek': '近一周',
    'recentMonth': '近一个月',
    'recentQuarter': '近三个月',
    'recentHalfYear': '近半年',
    'recentYear': '近一年',
    'all': '全部',
    'filter': '筛选',
  };

  static const Map<String, Color> _filterColors = {
    'recentWeek': AppColors.subjectEnglish,
    'recentMonth': AppColors.primary,
    'recentQuarter': AppColors.subjectHistory,
    'recentHalfYear': AppColors.subjectGeography,
    'recentYear': AppColors.subjectMath,
    'all': AppColors.secondary,
    'filter': AppColors.subjectPolitics,
  };

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final history = await ExamRepository.I.getHistory();
      if (mounted) {
        setState(() {
          _history = history;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  /// 根据当前模式计算日期范围
  ({DateTime? start, DateTime? end}) _computeDateRange() {
    final now = DateTime.now();
    switch (_filterMode) {
      case 'recentWeek':
        return (start: now.subtract(const Duration(days: 7)), end: now);
      case 'recentMonth':
        return (start: now.subtract(const Duration(days: 30)), end: now);
      case 'recentQuarter':
        return (start: now.subtract(const Duration(days: 90)), end: now);
      case 'recentHalfYear':
        return (start: now.subtract(const Duration(days: 180)), end: now);
      case 'recentYear':
        return (start: now.subtract(const Duration(days: 365)), end: now);
      case 'all':
        return (start: null, end: null);
      case 'filter':
        return (start: _customStartDate, end: _customEndDate);
      default:
        return (start: null, end: null);
    }
  }

  List<ExamResult> get _filteredHistory {
    if (_history.isEmpty) return [];
    final range = _computeDateRange();
    final start = range.start;
    final end = range.end;

    return _history.where((result) {
      final date = result.startedAt;
      if (start != null) {
        final startDay = DateTime(start.year, start.month, start.day);
        final resultDay = DateTime(date.year, date.month, date.day);
        if (resultDay.isBefore(startDay)) return false;
      }
      if (end != null) {
        final endDay = DateTime(end.year, end.month, end.day, 23, 59, 59);
        if (date.isAfter(endDay)) return false;
      }
      return true;
    }).toList();
  }

  bool get _isCustomRange {
    return _filterMode == 'filter';
  }

  String _formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_customStartDate ?? now.subtract(const Duration(days: 30)))
        : (_customEndDate ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: now,
      locale: const Locale('zh', 'CN'),
      builder: (context, child) {
        return Localizations.override(
          context: context,
          locale: const Locale('zh', 'CN'),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.primary,
                onPrimary: Colors.white,
                surface: AppColors.cardBg,
                onSurface: AppColors.textDark,
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _customStartDate = picked;
          if (_customEndDate != null && picked.isAfter(_customEndDate!)) {
            _customEndDate = picked;
          }
        } else {
          _customEndDate = picked;
          if (_customStartDate != null && picked.isBefore(_customStartDate!)) {
            _customStartDate = picked;
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredHistory;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '学情分析',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text('加载失败: $_error'))
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 12),
                              _buildSectionTitle('学期总览', '本学期考试数据一览'),
                              const SizedBox(height: 14),
                              _buildFilterBar(),
                              const SizedBox(height: 14),
                              if (_isCustomRange) ...[
                                _buildCustomDateSelector(),
                                const SizedBox(height: 14),
                              ],
                              AnalyticsSummaryCards(history: filtered),
                              const SizedBox(height: 32),
                              if (filtered.isNotEmpty) ...[
                                _buildSectionTitle(
                                    '成绩走势', '历次考试正确率变化趋势'),
                                const SizedBox(height: 14),
                                AnalyticsTrendChart(history: filtered),
                                const SizedBox(height: 32),
                                _buildSectionTitle('学科对比', '各学科平均正确率对比'),
                                const SizedBox(height: 14),
                                AnalyticsSubjectComparison(history: filtered),
                                const SizedBox(height: 32),
                              ] else ...[
                                _buildNoDataHint(),
                                const SizedBox(height: 32),
                              ],
                              _buildSectionTitle(
                                  '考试记录', '点击查看每次考试的错题详情'),
                              const SizedBox(height: 14),
                              AnalyticsExamTimeline(history: filtered),
                            ],
                          ),
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  /// 快捷筛选按钮栏（横向滚动）
  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _filterLabels.entries.map((entry) {
          final mode = entry.key;
          final label = entry.value;
          final isActive = _filterMode == mode;
          final color = _filterColors[mode] ?? AppColors.primary;

          return Padding(
            padding: EdgeInsets.only(
                right: mode == 'all' ? 0 : 8),
            child: GestureDetector(
              onTap: () => setState(() => _filterMode = mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive
                      ? color.withOpacity(0.12)
                      : Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isActive
                        ? color.withOpacity(0.35)
                        : Colors.white.withOpacity(0.5),
                    width: 1.5,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: color.withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                            spreadRadius: -2,
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        isActive ? FontWeight.w800 : FontWeight.w500,
                    color: isActive ? color : AppColors.textGrey,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 自定义日期选择器（仅在「全部」模式下显示）
  Widget _buildCustomDateSelector() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildDateChip(
              label: _customStartDate != null
                  ? _formatDate(_customStartDate!)
                  : '开始日期',
              isSet: _customStartDate != null,
              onTap: () => _pickDate(isStart: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Container(
              width: 12,
              height: 1.5,
              decoration: BoxDecoration(
                color: AppColors.textGrey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Expanded(
            child: _buildDateChip(
              label: _customEndDate != null
                  ? _formatDate(_customEndDate!)
                  : '结束日期',
              isSet: _customEndDate != null,
              onTap: () => _pickDate(isStart: false),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() {
              _customStartDate = null;
              _customEndDate = null;
            }),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.restart_alt_rounded,
                size: 16,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip({
    required String label,
    required bool isSet,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSet
              ? AppColors.primarySoftBg.withOpacity(0.5)
              : AppColors.greyLight.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSet
                ? AppColors.primary.withOpacity(0.35)
                : Colors.white.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 13,
              color: isSet ? AppColors.primary : AppColors.textGrey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSet ? AppColors.primary : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDataHint() {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insert_chart_outlined,
              size: 44,
              color: AppColors.textGrey.withOpacity(0.25),
            ),
            const SizedBox(height: 12),
            Text(
              '该时间段暂无考试记录',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textGrey.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textGrey.withOpacity(0.85),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
