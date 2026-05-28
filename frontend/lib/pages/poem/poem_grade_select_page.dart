import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class PoemGradeSelectPage extends StatefulWidget {
  const PoemGradeSelectPage({super.key});

  @override
  State<PoemGradeSelectPage> createState() => _PoemGradeSelectPageState();
}

class _PoemGradeSelectPageState extends State<PoemGradeSelectPage> {
  int _unlocked7a = 0;
  int _unlocked7b = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final a = await UnlockService.I.getUnlockedPoemIds('上册', 'dictation');
    final b = await UnlockService.I.getUnlockedPoemIds('下册', 'dictation');
    if (mounted) {
      setState(() {
        _unlocked7a = a.length;
        _unlocked7b = b.length;
        _loading = false;
      });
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
                        '请选择年级',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildGradeCard(
                      context,
                      grade: '七年级',
                      subtitle: _loading
                          ? '加载中…'
                          : '上册 $_unlocked7a/12 首 · 下册 $_unlocked7b/13 首',
                      isAvailable: true,
                      onTap: () => context.push('/poem/home/7'),
                    ),
                    const SizedBox(height: 14),
                    _buildGradeCard(
                      context,
                      grade: '八年级',
                      subtitle: '敬请期待',
                      isAvailable: false,
                    ),
                    const SizedBox(height: 14),
                    _buildGradeCard(
                      context,
                      grade: '九年级',
                      subtitle: '敬请期待',
                      isAvailable: false,
                    ),
                    const SizedBox(height: 14),
                    _buildGradeCard(
                      context,
                      grade: '全部年级',
                      subtitle: '敬请期待',
                      isAvailable: false,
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

  Widget _buildGradeCard(
    BuildContext context, {
    required String grade,
    required String subtitle,
    required bool isAvailable,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isAvailable ? Colors.white.withOpacity(0.92) : Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.7)),
          boxShadow: isAvailable
              ? [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isAvailable
                      ? [AppColors.secondary, AppColors.secondaryLight]
                      : [Colors.grey.shade400, Colors.grey.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                grade.length > 1 ? grade.substring(0, 2) : grade,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        grade,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isAvailable ? AppColors.textDark : Colors.grey.shade500,
                        ),
                      ),
                      if (!isAvailable) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '敬请期待',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: isAvailable ? AppColors.textGrey : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            if (isAvailable)
              Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 24)
            else
              Icon(Icons.lock_outline, color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }
}
