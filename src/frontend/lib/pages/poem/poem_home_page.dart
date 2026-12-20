import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/poems/poem_data.dart';
import '../../config/app_colors.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class PoemHomePage extends StatefulWidget {
  final String gradeId;

  const PoemHomePage({super.key, required this.gradeId});

  @override
  State<PoemHomePage> createState() => _PoemHomePageState();
}

class _PoemHomePageState extends State<PoemHomePage> {
  String? _practiceType; // 'recite' | 'dictation'
  String? _mode; // 'select' | 'random'
  String _semester = 'all'; // '上册' | '下册' | 'all'

  Set<String> _unlockedIds = {};
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadUnlockState();
  }

  String get _type => _practiceType ?? 'dictation';

  Future<void> _loadUnlockState() async {
    final isAdmin = await UnlockService.I.isAdmin();
    final unlocked = await UnlockService.I.getUnlockedPoemIds(_semester, _type);
    if (mounted) {
      setState(() {
        _isAdmin = isAdmin;
        _unlockedIds = unlocked;
      });
    }
  }

  Future<void> _onSemesterChanged(String value) async {
    setState(() => _semester = value);
    if (!_isAdmin) {
      final unlocked = await UnlockService.I.getUnlockedPoemIds(value, _type);
      if (mounted) setState(() => _unlockedIds = unlocked);
    }
  }

  Future<void> _onPracticeTypeChanged(String value) async {
    setState(() {
      _practiceType = value;
      _mode = null;
    });
    if (!_isAdmin) {
      final unlocked = await UnlockService.I.getUnlockedPoemIds(_semester, value);
      if (mounted) setState(() => _unlockedIds = unlocked);
    }
  }

  void _start() {
    if (_practiceType == null || _mode == null) return;

    if (_mode == 'select') {
      context.push('/poem/select', extra: {
        'gradeId': widget.gradeId,
        'semester': _semester,
        'practiceType': _practiceType,
      });
    } else {
      final allPoems = PoemData.I.getPoems(
        semester: _semester == 'all' ? null : _semester,
      );
      final pool = _isAdmin
          ? allPoems
          : allPoems.where((p) => _unlockedIds.contains(p.id)).toList();
      if (pool.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('当前范围没有已解锁的古诗')),
        );
        return;
      }
      final poem = pool[Random().nextInt(pool.length)];
      if (_practiceType == 'recite') {
        context.push('/poem/recite/${poem.id}', extra: {'mode': 'random'});
      } else {
        context.push('/poem/dictation/${poem.id}', extra: {'mode': 'random'});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '古诗巩固',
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
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text(
                        '七年级 · 请选择练习类型',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPracticeTypeCards(),
                    if (_practiceType != null) ...[
                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Text(
                          '请选择方式',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildModeCards(),
                    ],
                    const SizedBox(height: 24),
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text(
                        '筛选范围',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSemesterFilter(),
                    const SizedBox(height: 28),
                    _buildStartButton(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPracticeTypeCards() {
    return Row(
      children: [
        Expanded(child: _buildTypeCard(
          icon: Icons.mic,
          title: '背诵',
          desc: '语音背诵\n逐字对比评分',
          typeKey: 'recite',
          accentColor: AppColors.primary,
        )),
        const SizedBox(width: 14),
        Expanded(child: _buildTypeCard(
          icon: Icons.edit_note,
          title: '默写',
          desc: '逐句默写\n精准对比评分',
          typeKey: 'dictation',
          accentColor: AppColors.subjectEnglish,
        )),
      ],
    );
  }

  Widget _buildTypeCard({
    required IconData icon,
    required String title,
    required String desc,
    required String typeKey,
    required Color accentColor,
  }) {
    final isSelected = _practiceType == typeKey;
    return GestureDetector(
      onTap: () => _onPracticeTypeChanged(typeKey),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withOpacity(0.08)
              : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? accentColor
                : Colors.white.withOpacity(0.7),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withOpacity(0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? accentColor.withOpacity(0.15)
                    : AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 24,
                color: isSelected ? accentColor : AppColors.secondary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isSelected ? accentColor : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: isSelected ? AppColors.warning : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCards() {
    return Row(
      children: [
        Expanded(child: _buildModeCard(
          icon: Icons.list_alt,
          title: _practiceType == 'recite' ? '选背古诗' : '选默古诗',
          desc: '从列表中选择',
          modeKey: 'select',
        )),
        const SizedBox(width: 14),
        Expanded(child: _buildModeCard(
          icon: Icons.shuffle,
          title: '随机古诗',
          desc: '系统随机抽取',
          modeKey: 'random',
        )),
      ],
    );
  }

  Widget _buildModeCard({
    required IconData icon,
    required String title,
    required String desc,
    required String modeKey,
  }) {
    final isSelected = _mode == modeKey;
    return GestureDetector(
      onTap: () => setState(() => _mode = modeKey),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.08)
              : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : Colors.white.withOpacity(0.7),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primary : AppColors.secondary,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primary : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? AppColors.warning : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSemesterFilter() {
    return Row(
      children: [
        _buildSemesterChip('上册'),
        const SizedBox(width: 10),
        _buildSemesterChip('下册'),
        const SizedBox(width: 10),
        _buildSemesterChip('all'),
      ],
    );
  }

  Widget _buildSemesterChip(String value) {
    final label = value == 'all' ? '全部七年级' : value;
    final isSelected = _semester == value;

    return GestureDetector(
      onTap: () => _onSemesterChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondary
              : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? AppColors.secondary
                : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textGrey,
          ),
        ),
      ),
    );
  }

  Widget _buildStartButton() {
    final enabled = _practiceType != null && _mode != null;
    final allPoems = PoemData.I
        .getPoems(semester: _semester == 'all' ? null : _semester);
    final unlockedCount = _isAdmin
        ? allPoems.length
        : allPoems.where((p) => _unlockedIds.contains(p.id)).length;

    final canRandom = unlockedCount >= 10;
    final buttonEnabled = enabled &&
        (_mode != 'random' || canRandom);

    return Column(
      children: [
        Text(
          '当前范围共 ${allPoems.length} 首（已解锁 $unlockedCount 首）',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textGrey,
          ),
        ),
        if (_mode == 'random' && !canRandom && !_isAdmin) ...[
          const SizedBox(height: 8),
          Text(
            '随机模式需要至少解锁 10 首古诗（当前 $unlockedCount 首）',
            style: const TextStyle(fontSize: 12, color: AppColors.warning),
          ),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: buttonEnabled ? _start : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              disabledForegroundColor: Colors.grey.shade500,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              _mode == 'random' ? '随机抽取' : '选择古诗',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
