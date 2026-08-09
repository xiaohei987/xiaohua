import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/geography_recite/geography_recite_today.dart';
import '../../services/geography_recite_service.dart';

class GeographyReciteHomePage extends StatefulWidget {
  const GeographyReciteHomePage({super.key});
  @override
  State<GeographyReciteHomePage> createState() =>
      _GeographyReciteHomePageState();
}

class _GeographyReciteHomePageState extends State<GeographyReciteHomePage> {
  GeographyReciteToday? _today;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final today = await GeographyReciteService.I.getToday();
      if (mounted) setState(() => _today = today);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('地理背诵',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_rounded),
            tooltip: '查看原资料',
            onPressed: () =>
                context.push('/challenge/geography-recite/reference'),
          ),
          IconButton(
            icon: const Icon(Icons.format_list_numbered),
            tooltip: '全部知识点',
            onPressed: () => context.push('/challenge/geography-recite/list'),
          ),
        ],
      ),
      body: Container(
        color: AppColors.readPageBg,
        child: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary))
              : _error != null
                  ? _buildError()
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        children: [
                          _buildStatsCard(),
                          const SizedBox(height: 20),
                          _buildSectionTitle('今日新学', _today!.newPoints.length),
                          if (_today!.newPoints.isEmpty)
                            _buildEmptyHint('今天没有新学知识点')
                          else
                            ..._today!.newPoints.map(
                                (item) => _buildTaskCard(item, isNew: true)),
                          const SizedBox(height: 20),
                          _buildSectionTitle(
                              '今日复习', _today!.reviewPoints.length),
                          if (_today!.reviewPoints.isEmpty)
                            _buildEmptyHint('今天没有到期复习')
                          else
                            ..._today!.reviewPoints.map(
                                (item) => _buildTaskCard(item, isNew: false)),
                          if (_today!.newPoints.isEmpty &&
                              _today!.reviewPoints.isEmpty)
                            _buildAllDoneCard(),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('加载失败，请检查网络后重试',
              style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: const Text('重试')),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    final stats = _today!.stats;
    final done = stats.learnedToday + stats.reviewedToday;
    final totalTasks =
        done + _today!.newPoints.length + _today!.reviewPoints.length;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.primary, Color(0xFF8B4513)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '今日完成 $done / $totalTasks',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '累计毕业 ${stats.graduated}/${stats.total}',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.85), fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: totalTasks == 0 ? 1 : done / totalTasks,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '学习中 ${stats.learning} · 今日新学完成 ${stats.learnedToday} · 今日复习完成 ${stats.reviewedToday}',
            style:
                TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        '$title（$count）',
        style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.secondary),
      ),
    );
  }

  Widget _buildEmptyHint(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text,
          style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
    );
  }

  Widget _buildAllDoneCard() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(Icons.celebration, size: 48, color: AppColors.primary),
          SizedBox(height: 12),
          Text('今日任务已完成 🎉',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text('明天再来复习吧',
              style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
        ],
      ),
    );
  }

  Widget _buildTaskCard(GeographyReciteTaskItem item, {required bool isNew}) {
    final point = item.point;
    final stage = item.record?.stage ?? 0;
    return GestureDetector(
      onTap: () => context.push('/challenge/geography-recite/task/${point.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.7)),
          boxShadow: [
            BoxShadow(
                color: AppColors.secondary.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 8))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (isNew ? AppColors.primary : AppColors.subjectEnglish)
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                isNew ? '新' : '$stage',
                style: TextStyle(
                  fontSize: isNew ? 15 : 16,
                  fontWeight: FontWeight.w800,
                  color: isNew ? AppColors.primary : AppColors.subjectEnglish,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('第 ${point.seq} 条 · ${point.chapter}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textGrey)),
                  const SizedBox(height: 4),
                  Text(point.fullTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  if (!isNew && item.record != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '第 ${item.record!.stage} 轮复习',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.warning),
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
