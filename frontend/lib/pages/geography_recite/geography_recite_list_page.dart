import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/geography_recite/geography_recite_point.dart';
import '../../services/geography_recite_service.dart';
import '../../services/unlock_service.dart';

class GeographyReciteListPage extends StatefulWidget {
  const GeographyReciteListPage({super.key});
  @override
  State<GeographyReciteListPage> createState() => _GeographyReciteListPageState();
}

class _GeographyReciteListPageState extends State<GeographyReciteListPage> {
  final List<GeographyRecitePoint> _points = [];
  final Map<int, String> _statusMap = {}; // pointId -> status
  int _total = 0;
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  bool _isAdmin = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
    _loadAdmin();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAdmin() async {
    final admin = await UnlockService.I.isAdmin();
    if (mounted) setState(() => _isAdmin = admin);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await GeographyReciteService.I.getPoints(page: 1, size: 50);
      _apply(data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('加载失败: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final data = await GeographyReciteService.I.getPoints(page: _page + 1, size: 50);
      _apply(data);
    } catch (_) {
      // 静默失败，下次滚动重试
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _apply(Map<String, dynamic> data) {
    final list = (data['list'] as List? ?? []);
    if (list.isEmpty) {
      _hasMore = false;
    } else {
      for (final item in list) {
        final map = item as Map<String, dynamic>;
        final point = GeographyRecitePoint.fromJson(map['point'] as Map<String, dynamic>);
        _points.add(point);
        _statusMap[point.id] = (map['status'] as String?) ?? 'new';
      }
      _page++;
    }
    _total = (data['total'] as num?)?.toInt() ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<GeographyRecitePoint>>{};
    for (final p in _points) {
      grouped.putIfAbsent(p.chapter, () => []).add(p);
    }
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('全部知识点', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: Container(
        color: AppColors.readPageBg,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Text('共 $_total 条',
                        style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
                    const Spacer(),
                    _buildLegend('未学', AppColors.textGrey),
                    const SizedBox(width: 10),
                    _buildLegend('学习中', AppColors.primary),
                    const SizedBox(width: 10),
                    _buildLegend('已毕业', Colors.green),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    for (final entry in grouped.entries) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 8, left: 4),
                        child: Text(entry.key,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.secondary)),
                      ),
                      ...entry.value.map((p) => _buildPointTile(p)),
                    ],
                    if (_loading) const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    ),
                    if (!_hasMore && _points.isNotEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(
                            child: Text('已加载全部', style: TextStyle(fontSize: 12, color: AppColors.textGrey))),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
      ],
    );
  }

  Widget _buildPointTile(GeographyRecitePoint p) {
    final status = _statusMap[p.id] ?? 'new';
    final Color badgeColor = switch (status) {
      'graduated' => Colors.green,
      'learning' => AppColors.primary,
      _ => AppColors.textGrey,
    };
    final String badgeText = switch (status) {
      'graduated' => '已毕业',
      'learning' => '学习中',
      _ => '未学',
    };
    final card = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text('${p.seq}',
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textGrey)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                if (p.isTable)
                  const Text('📊 表格题', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                if (_isAdmin)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('👁 点此进入流程页',
                        style: TextStyle(fontSize: 11, color: AppColors.primary)),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(badgeText,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: badgeColor)),
          ),
        ],
      ),
    );
    if (!_isAdmin) return card;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/challenge/geography-recite/task/${p.id}'),
      child: card,
    );
  }
}
