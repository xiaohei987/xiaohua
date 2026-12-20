import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/knowledge/knowledge_point.dart';
import '../../services/knowledge/knowledge_repository.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class KnowledgeModePage extends StatefulWidget {
  final String bookId;
  final String subjectId;
  const KnowledgeModePage({super.key, required this.bookId, required this.subjectId});

  @override
  State<KnowledgeModePage> createState() => _KnowledgeModePageState();
}

class _KnowledgeModePageState extends State<KnowledgeModePage> {
  String? _practiceType; // 'recite' | 'dictation'
  String? _mode; // 'select' | 'random'
  List<KnowledgePoint> _points = [];
  Set<String> _unlockedIds = {};
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String get _type => _practiceType ?? 'recite';

  Future<void> _loadData() async {
    try {
      final points = await KnowledgeRepository.I.getPoints(widget.bookId);
      final isAdmin = await UnlockService.I.isAdmin();
      final unlocked = await UnlockService.I.getUnlockedKnowledgePointIds(points, _type);
      if (mounted) {
        setState(() {
          _points = points;
          _isAdmin = isAdmin;
          _unlockedIds = unlocked;
        });
      }
    } catch (e) {
      debugPrint('加载知识点失败: $e');
    }
  }

  Future<void> _onPracticeTypeChanged(String value) async {
    setState(() {
      _practiceType = value;
      _mode = null;
    });
    if (!_isAdmin && _points.isNotEmpty) {
      final unlocked = await UnlockService.I.getUnlockedKnowledgePointIds(_points, value);
      if (mounted) setState(() => _unlockedIds = unlocked);
    }
  }

  int get _unlockedCount => _isAdmin ? _points.length : _points.where((p) => _unlockedIds.contains(p.pointId)).length;

  void _start() async {
    if (_practiceType == null || _mode == null) return;

    if (_mode == 'select') {
      context.push('/knowledge/select', extra: {
        'bookId': widget.bookId,
        'subjectId': widget.subjectId,
        'practiceType': _practiceType,
      });
    } else {
      final pool = _isAdmin
          ? _points
          : _points.where((p) => _unlockedIds.contains(p.pointId)).toList();
      if (pool.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('当前资料没有已解锁的知识点')),
          );
        }
        return;
      }
      final point = pool[Random().nextInt(pool.length)];
      if (mounted) {
        if (_practiceType == 'recite') {
          context.push('/knowledge/recite/${point.pointId}', extra: {'mode': 'random'});
        } else {
          context.push('/knowledge/dictation/${point.pointId}', extra: {'mode': 'random'});
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('复习模式', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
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
                      child: Text('请选择练习类型', style: TextStyle(fontSize: 15, color: AppColors.textGrey)),
                    ),
                    const SizedBox(height: 16),
                    _buildPracticeTypeCards(),
                    if (_practiceType != null) ...[
                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Text(
                          '请选择方式',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.secondary),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildModeCards(),
                    ],
                    const SizedBox(height: 28),
                    Text(
                      '当前资料共 ${_points.length} 个知识点（已解锁 $_unlockedCount 个）',
                      style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                    if (_mode == 'random' && _unlockedCount < 10 && !_isAdmin) ...[
                      const SizedBox(height: 8),
                      Text(
                        '随机模式需要至少解锁 10 个知识点（当前 $_unlockedCount 个）',
                        style: const TextStyle(fontSize: 12, color: AppColors.warning),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: (_practiceType != null && _mode != null && (_mode != 'random' || _unlockedCount >= 10 || _isAdmin)) ? _start : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: Text(
                          _mode == 'random' ? '随机抽取' : '选择知识点',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1),
                        ),
                      ),
                    ),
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
          color: isSelected ? accentColor.withOpacity(0.08) : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : Colors.white.withOpacity(0.7),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: accentColor.withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 6))]
              : [BoxShadow(color: AppColors.secondary.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: isSelected ? accentColor.withOpacity(0.15) : AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 24, color: isSelected ? accentColor : AppColors.secondary),
            ),
            const SizedBox(height: 14),
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isSelected ? accentColor : AppColors.textDark)),
            const SizedBox(height: 6),
            Text(desc, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, height: 1.5, color: isSelected ? AppColors.warning : AppColors.textGrey)),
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
          title: _practiceType == 'recite' ? '选背知识点' : '选默知识点',
          desc: '从列表中选择',
          modeKey: 'select',
        )),
        const SizedBox(width: 14),
        Expanded(child: _buildModeCard(
          icon: Icons.shuffle,
          title: '随机知识点',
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
          color: isSelected ? AppColors.primary.withOpacity(0.08) : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white.withOpacity(0.7),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: isSelected ? AppColors.primary : AppColors.secondary),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: isSelected ? AppColors.primary : AppColors.textDark)),
            const SizedBox(height: 2),
            Text(desc, style: TextStyle(fontSize: 11, color: isSelected ? AppColors.warning : AppColors.textGrey)),
          ],
        ),
      ),
    );
  }
}
