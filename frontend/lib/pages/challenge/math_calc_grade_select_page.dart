import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../services/challenge/math_calc_repository.dart';
import '../../services/token_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class MathCalcGradeSelectPage extends StatefulWidget {
  const MathCalcGradeSelectPage({super.key});

  @override
  State<MathCalcGradeSelectPage> createState() =>
      _MathCalcGradeSelectPageState();
}

class _MathCalcGradeSelectPageState extends State<MathCalcGradeSelectPage> {
  static const List<Map<String, String>> _grades = [
    {'id': '7', 'name': '七年级'},
    {'id': '8', 'name': '八年级'},
    {'id': '9', 'name': '九年级'},
  ];

  final Map<String, bool> _unlockedMap = {};
  bool _loading = true;
  String? _error;
  String? _selectedGrade;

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
    // 云端配置默认开放的年级（默认七年级）直接解锁；
    // 其余年级与考试模块一致：完成学习闯关中该年级全部数学关卡后解锁（管理员自动全解锁）
    final defaultOpen = await MathCalcRepository.I.fetchGradeDefaultOpen();
    final results = await Future.wait(
      _grades.map((g) async =>
          defaultOpen[g['id']] == true ||
          await UnlockService.I.isUnlocked('math', g['id']!, '上册')),
    );
    if (mounted) {
      setState(() {
        for (int i = 0; i < _grades.length; i++) {
          _unlockedMap[_grades[i]['id']!] = results[i];
        }
        if (_selectedGrade != null && _unlockedMap[_selectedGrade] != true) {
          _selectedGrade = null;
        }
        _loading = false;
      });
    }
  }

  bool get _hasSelection =>
      _selectedGrade != null && _unlockedMap[_selectedGrade] == true;

  bool get _allLocked =>
      !_loading && _error == null && !_grades.any((g) => _unlockedMap[g['id']] == true);

  String _gradeName(String gradeId) =>
      _grades.firstWhere((g) => g['id'] == gradeId)['name']!;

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
                        '请选择年级',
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
                    else ...[
                      ..._grades.map(_buildGradeCard),
                      if (_allLocked) ...[
                        const SizedBox(height: 12),
                        _buildAllLockedHint(),
                      ],
                    ],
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

  Widget _buildAllLockedHint() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0E9).withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.secondary.withOpacity(0.15)),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_outline, color: AppColors.warning, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '完成学习闯关中对应年级的全部数学关卡后，即可解锁该年级的计算练习',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeCard(Map<String, String> g) {
    final gradeId = g['id']!;
    final displayName = g['name']!;
    final isAvailable = _unlockedMap[gradeId] == true;
    final isSelected = _selectedGrade == gradeId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: isAvailable
            ? () {
                setState(() {
                  _selectedGrade = isSelected ? null : gradeId;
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
                  gradeId,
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
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: (isAvailable
                                    ? AppColors.subjectEnglish
                                    : AppColors.primary)
                                .withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isAvailable ? 'AI 出题' : '未解锁',
                            style: TextStyle(
                              fontSize: 10,
                              color: isAvailable
                                  ? AppColors.subjectEnglish
                                  : AppColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAvailable
                          ? 'AI 智能出题，每次 10 道新题'
                          : '完成学习闯关数学$displayName全部关卡后解锁',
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
              Expanded(
                child: Text(
                  '已选择：${_gradeName(_selectedGrade!)} · AI 每次生成 10 道新题',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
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
        context.push('/math-calc/practice/$_selectedGrade');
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
              'AI 生成10道计算题',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
