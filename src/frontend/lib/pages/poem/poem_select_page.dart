import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/poems/poem_data.dart';
import '../../models/poem.dart';
import '../../config/app_colors.dart';
import '../../services/poem/poem_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class PoemSelectPage extends StatefulWidget {
  final String gradeId;
  final String semester;
  final String practiceType;

  const PoemSelectPage({
    super.key,
    required this.gradeId,
    required this.semester,
    this.practiceType = 'dictation',
  });

  @override
  State<PoemSelectPage> createState() => _PoemSelectPageState();
}

class _PoemSelectPageState extends State<PoemSelectPage> {
  Set<String> _unlockedIds = {};
  Set<String> _passedIds = {};
  bool _isAdmin = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUnlockState();
  }

  Future<void> _loadUnlockState() async {
    final isAdmin = await UnlockService.I.isAdmin();
    final unlocked = await UnlockService.I.getUnlockedPoemIds(widget.semester, widget.practiceType);
    final passed = await PoemStorage.I.getPassedPoemIds(widget.practiceType);
    if (mounted) {
      setState(() {
        _isAdmin = isAdmin;
        _unlockedIds = unlocked;
        _passedIds = passed;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final poems = PoemData.I.getPoems(
      semester: widget.semester == 'all' ? null : widget.semester,
    );

    final title = widget.practiceType == 'recite' ? '选背古诗' : '选默古诗';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5),
        ),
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
                            '七年级 · ${widget.semester == 'all' ? '全部' : widget.semester}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '已解锁 ${_unlockedIds.where((id) => poems.any((p) => p.id == id)).length} / ${poems.length} 首',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        itemCount: poems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final poem = poems[index];
                          return _buildPoemCard(context, poem);
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildPoemCard(BuildContext context, Poem poem) {
    final isUnlocked = _isAdmin || _unlockedIds.contains(poem.id);
    final isPassed = _passedIds.contains(poem.id);

    return GestureDetector(
      onTap: () async {
        if (!isUnlocked) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('古诗未解锁'),
              content: const Text('请先完成前面的古诗'),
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
          await context.push('/poem/recite/${poem.id}');
        } else {
          await context.push('/poem/dictation/${poem.id}');
        }
        // 从练习页返回后刷新解锁/完成状态，避免已完成的古诗没有打勾
        _loadUnlockState();
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.white.withOpacity(0.92) : Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.7)),
          boxShadow: isUnlocked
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
                gradient: isUnlocked
                    ? const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [Colors.grey.shade400, Colors.grey.shade400],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                isUnlocked ? Icons.auto_stories : Icons.lock_outline,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          poem.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isUnlocked ? AppColors.textDark : Colors.grey.shade500,
                          ),
                        ),
                      ),
                      if (widget.semester == 'all')
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            poem.semester,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${poem.dynasty} · ${poem.author}',
                    style: TextStyle(
                      fontSize: 13,
                      color: isUnlocked ? AppColors.textGrey : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${poem.lineCount} 句',
                    style: TextStyle(
                      fontSize: 12,
                      color: isUnlocked ? const Color(0xFFB0B0B0) : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isPassed
                  ? Icons.check_circle
                  : (isUnlocked ? Icons.chevron_right : Icons.lock_outline),
              color: isPassed ? AppColors.success : Colors.grey.shade400,
              size: isUnlocked || isPassed ? 22 : 18,
            ),
          ],
        ),
      ),
    );
  }
}
