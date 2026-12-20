import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/knowledge/knowledge_point.dart';
import '../../services/knowledge/knowledge_repository.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class KnowledgeSelectPage extends StatefulWidget {
  final String bookId;
  final String subjectId;
  final String practiceType;

  const KnowledgeSelectPage({
    super.key,
    required this.bookId,
    required this.subjectId,
    this.practiceType = 'recite',
  });

  @override
  State<KnowledgeSelectPage> createState() => _KnowledgeSelectPageState();
}

class _KnowledgeSelectPageState extends State<KnowledgeSelectPage> {
  List<KnowledgePoint> _points = [];
  Set<String> _unlockedIds = {};
  bool _isAdmin = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final points = await KnowledgeRepository.I.getPoints(widget.bookId);
      final isAdmin = await UnlockService.I.isAdmin();
      final unlocked = await UnlockService.I.getUnlockedKnowledgePointIds(points, widget.practiceType);
      if (mounted) {
        setState(() {
          _points = points;
          _isAdmin = isAdmin;
          _unlockedIds = unlocked;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载知识点失败: $e')),
        );
      }
    }
  }

  void _onPointTap(KnowledgePoint point) {
    if (!_isAdmin && !_unlockedIds.contains(point.pointId)) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('知识点未解锁'),
          content: const Text('请先完成前面的知识点'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('知道了'),
            ),
          ],
        ),
      );
      return;
    }
    if (widget.practiceType == 'recite') {
      context.push('/knowledge/recite/${point.pointId}');
    } else {
      context.push('/knowledge/dictation/${point.pointId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('选择知识点', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
                      child: Row(
                        children: [
                          Text(
                            '已解锁 ${_unlockedIds.length} / ${_points.length} 个知识点',
                            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        itemCount: _points.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final point = _points[index];
                          return _buildPointCard(point);
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildPointCard(KnowledgePoint point) {
    final isUnlocked = _isAdmin || _unlockedIds.contains(point.pointId);
    final contentPreview = point.content.replaceAll(RegExp(r'\s+'), ' ').trim().substring(0, point.content.length < 30 ? point.content.length : 30);
    return GestureDetector(
      onTap: () => _onPointTap(point),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.white.withOpacity(0.92) : Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.7)),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: isUnlocked ? AppColors.primary.withOpacity(0.12) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: isUnlocked
                  ? Text(
                      '${point.lessonOrder}-${point.pointOrder}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                    )
                  : Icon(Icons.lock_outline, color: Colors.grey.shade500, size: 16),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          point.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isUnlocked ? AppColors.textDark : Colors.grey.shade500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (point.subItems.length > 1) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${point.subItems.length}条',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contentPreview,
                    style: TextStyle(fontSize: 12, color: isUnlocked ? Colors.grey.shade500 : Colors.grey.shade400),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              isUnlocked ? Icons.chevron_right : Icons.lock_outline,
              color: Colors.grey.shade400,
              size: isUnlocked ? 20 : 16,
            ),
          ],
        ),
      ),
    );
  }
}
