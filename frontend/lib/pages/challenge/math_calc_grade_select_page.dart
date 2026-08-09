import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/api_client.dart';
import '../../services/challenge/math_calc_repository.dart';
import '../../services/token_storage.dart';
import '../../config/app_colors.dart';
import '../../widgets/gradient_background.dart';

class MathCalcGradeSelectPage extends StatefulWidget {
  const MathCalcGradeSelectPage({super.key});

  @override
  State<MathCalcGradeSelectPage> createState() =>
      _MathCalcGradeSelectPageState();
}

class _MathCalcGradeSelectPageState extends State<MathCalcGradeSelectPage> {
  List<Map<String, dynamic>> _gradeSemesters = [];
  bool _loading = true;
  String? _error;
  String? _selectedGradeSemester;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    // 等待 TokenStorage 加载 token：有时 SharedPreferences 需要一定时间初始化
    await TokenStorage.I.bootstrap();
    for (int i = 0; i < 30; i++) {
      if (TokenStorage.I.token != null && TokenStorage.I.token!.isNotEmpty) break;
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (TokenStorage.I.token == null || TokenStorage.I.token!.isEmpty) {
      if (mounted) setState(() { _loading = false; _error = '请先登录再使用数学计算功能'; });
      return;
    }
    try {
      final data = await MathCalcRepository.I.getGradeSemesters();
      if (mounted) {
        setState(() {
          _gradeSemesters = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = describeError(e);
          _loading = false;
        });
      }
    }
  }

  bool get _hasSelection =>
      _selectedGradeSemester != null &&
      _gradeSemesters.any((g) =>
          g['gradeSemester'] == _selectedGradeSemester &&
          g['isAvailable'] == true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '数学计算',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text(
                        '请选择年级学期',
                        style: TextStyle(fontSize: 15, color: AppColors.textGrey),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                          ),
                        ),
                      )
                    else if (_error != null)
                      _buildErrorState()
                    else
                      ..._gradeSemesters.map(_buildGradeCard),
                    const SizedBox(height: 24),
                    if (_hasSelection) _buildModeButtons(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off, size: 48, color: AppColors.warning),
          const SizedBox(height: 12),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textGrey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('重试'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeCard(Map<String, dynamic> g) {
    final gradeSemester = g['gradeSemester'] as String;
    final displayName = g['displayName'] as String;
    final isAvailable = g['isAvailable'] as bool;
    final comingSoonText = g['comingSoonText'] as String?;
    final problemCount = g['problemCount'] as int? ?? 0;
    final isSelected = _selectedGradeSemester == gradeSemester;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: isAvailable
            ? () {
                setState(() {
                  _selectedGradeSemester =
                      isSelected ? null : gradeSemester;
                });
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isAvailable
                ? (isSelected
                    ? const Color(0xFFE8F0E9)
                    : Colors.white.withOpacity(0.92))
                : Colors.white.withOpacity(0.55),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? AppColors.secondary
                  : Colors.white.withOpacity(0.7),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isAvailable && !isSelected
                ? [
                    BoxShadow(
                      color: AppColors.secondary.withOpacity(0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isAvailable
                        ? (isSelected
                            ? const [AppColors.secondary, AppColors.secondaryLight]
                            : const [AppColors.subjectEnglish, Color(0xFF7AA9F9)])
                        : [Colors.grey.shade400, Colors.grey.shade400],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  gradeSemester.substring(0, 2).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isAvailable
                                ? AppColors.textDark
                                : Colors.grey.shade500,
                          ),
                        ),
                        if (isAvailable && problemCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.subjectEnglish.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$problemCount 题',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.subjectEnglish,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        if (!isAvailable) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              comingSoonText ?? '暂未开放',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.warning,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAvailable
                          ? (problemCount > 0
                              ? '点击选择，开始计算练习'
                              : '暂无题目数据')
                          : '敬请期待',
                      style: TextStyle(
                        fontSize: 12,
                        color: isAvailable
                            ? AppColors.textGrey
                            : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
              if (isAvailable)
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected
                      ? AppColors.secondary
                      : Colors.grey.shade400,
                  size: 22,
                )
              else
                Icon(Icons.lock_outline, color: Colors.grey.shade400, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButtons() {
    final selectedGrade =
        _gradeSemesters.firstWhere(
            (g) => g['gradeSemester'] == _selectedGradeSemester,
            orElse: () => <String, dynamic>{});
    final displayName = selectedGrade['displayName'] as String;
    final problemCount = selectedGrade['problemCount'] as int? ?? 0;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0E9).withOpacity(0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.secondary.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.secondary, size: 18),
              const SizedBox(width: 8),
              Text(
                '已选择：$displayName ($problemCount 道题)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            Text(
              '选择练习模式',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textGrey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: _buildStartButton(),
        ),
      ],
    );
  }

  Widget _buildStartButton() {
    return GestureDetector(
      onTap: () {
        context.push('/math-calc/practice/$_selectedGradeSemester');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.secondary, AppColors.secondaryLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withOpacity(0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Column(
          children: [
            Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
            SizedBox(height: 8),
            Text(
              '开始练习',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '随机抽取10题进行计算',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
