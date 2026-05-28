import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../data/textbook/page_map_7a.dart';
import '../../data/textbook/page_map_7b.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../data/grade_7/textbook_7a.dart';
import '../../data/grade_7/textbook_7b.dart';
import '../../models/challenge/textbook.dart';
import '../../models/challenge/unit.dart';
import '../../widgets/gradient_background.dart';

class LessonReadPage extends StatefulWidget {
  final String lessonId;

  const LessonReadPage({super.key, required this.lessonId});

  @override
  State<LessonReadPage> createState() => _LessonReadPageState();
}

class _LessonReadPageState extends State<LessonReadPage> {
  bool _isLocked = false;
  bool _isLoading = true;
  List<int> _pages = [];
  late PageController _pageController;
  int _currentPage = 0;
  String _title = '';
  final TransformationController _zoomController = TransformationController();
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _zoomController.addListener(_onZoomChanged);
    _loadData();
  }

  void _onZoomChanged() {
    final zoomed = _zoomController.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _isZoomed) setState(() => _isZoomed = zoomed);
  }

  @override
  void dispose() {
    _zoomController.removeListener(_onZoomChanged);
    _zoomController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final lessonId = widget.lessonId;
    final bookId = lessonId.length >= 2 ? lessonId.substring(0, 2) : '';
    final textbook = bookId == '7b' ? textbook7B : textbook7A;
    final completedIds = await QuizStorage.I.getPassedLessonIds();

    final orderedIds = _buildOrderedLessonIds(textbook);
    var locked = false;
    for (int i = 1; i < orderedIds.length; i++) {
      if (orderedIds[i] == lessonId && !completedIds.contains(orderedIds[i - 1])) {
        locked = true;
        break;
      }
    }
    if (await UnlockService.I.isAdmin()) locked = false;

    final pageMap = bookId == '7b' ? pageMap7B : pageMap7A;
    final pages = pageMap[lessonId] ?? <int>[];

    if (mounted) {
      setState(() {
        _isLocked = locked;
        _pages = pages;
        _title = _lessonTitle(lessonId);
        _isLoading = false;
      });
    }
  }

  String _lessonTitle(String lessonId) {
    const titles = {
      '7a-u1-1': '春', '7a-u1-2': '济南的冬天', '7a-u1-3': '雨的四季',
      '7a-u1-4': '古代诗歌四首', '7a-u2-1': '秋天的怀念', '7a-u2-2': '散步',
      '7a-u2-3': '散文诗二首', '7a-u2-4': '《世说新语》二则',
      '7a-u3-1': '从百草园到三味书屋', '7a-u3-2': '往事依依',
      '7a-u3-3': '再塑生命的人', '7a-u3-4': '《论语》十二章',
      '7a-u4-1': '纪念白求恩', '7a-u4-2': '回忆我的母亲',
      '7a-u4-3': '梅岭三章', '7a-u4-4': '诫子书',
      '7a-u5-1': '猫', '7a-u5-2': '我的白鸽', '7a-u5-3': '大雁归来', '7a-u5-4': '狼',
      '7a-u6-1': '小圣施威降大圣', '7a-u6-2': '皇帝的新装',
      '7a-u6-3': '女娲造人', '7a-u6-4': '寓言四则',
      '7b-u1-1': '邓稼先', '7b-u1-2': '说和做——记闻一多先生言行片段',
      '7b-u1-3': '列夫·托尔斯泰', '7b-u1-4': '孙权劝学',
      '7b-u2-1': '黄河颂', '7b-u2-2': '老山界', '7b-u2-3': '谁是最可爱的人',
      '7b-u2-4': '土地的誓言', '7b-u2-5': '木兰诗',
      '7b-u3-1': '阿长与《山海经》', '7b-u3-2': '山地回忆',
      '7b-u3-3': '台阶', '7b-u3-4': '卖油翁',
      '7b-u4-1': '叶圣陶先生二三事', '7b-u4-2': '驿路梨花',
      '7b-u4-3': '最苦与最乐', '7b-u4-4': '短文两篇',
      '7b-u5-1': '紫藤萝瀑布', '7b-u5-2': '一颗小桃树',
      '7b-u5-3': '外国诗二首', '7b-u5-4': '古代诗歌五首',
      '7b-u6-1': '伟大的悲剧', '7b-u6-2': '太空一日',
      '7b-u6-3': '带上她的眼睛', '7b-u6-4': '活板',
    };
    return titles[lessonId] ?? '';
  }

  List<String> _buildOrderedLessonIds(Textbook book) {
    final ids = <String>[];
    final sortedUnits = List<Unit>.from(book.units)
      ..sort((a, b) => a.order.compareTo(b.order));
    for (final unit in sortedUnits) {
      for (final lesson in unit.lessons) {
        ids.add(lesson.id);
      }
    }
    return ids;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.readPageBg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.secondary,
          elevation: 0,
        ),
        body: const GradientBackground(
          child: Center(child: CircularProgressIndicator(color: AppColors.secondary)),
        ),
      );
    }

    if (_isLocked) return _buildLockedPage();
    if (_pages.isEmpty) return _buildEmptyPage();

    return Scaffold(
      backgroundColor: AppColors.readPageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.secondary,
        elevation: 0.5,
        title: Text(
          _title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: 0.5),
        ),
        centerTitle: true,
      ),
      body: _buildImageBody(),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildLockedPage() {
    return Scaffold(
      backgroundColor: AppColors.readPageBg,
      body: SafeArea(
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.lock, size: 48, color: AppColors.secondary.withOpacity(0.6)),
            ),
            const SizedBox(height: 24),
            const Text('课文未解锁', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF555555))),
            const SizedBox(height: 8),
            Text('请按顺序完成前方课文', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
            const SizedBox(height: 32),
            GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.secondaryLight]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('返回课文列表', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildEmptyPage() {
    return Scaffold(
      backgroundColor: AppColors.readPageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.image_not_supported, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('暂无课本图片', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A))),
          Text('图片正在准备中', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
        ]),
      ),
    );
  }

  Widget _buildImageBody() {
    return Column(
      children: [
        Container(
          color: AppColors.readPageBg,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            Container(width: 4, height: 16, decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 8),
            const Text('课本原文', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.secondary)),
            const Spacer(),
            if (_pages.length > 1)
              Text('${_currentPage + 1} / ${_pages.length}', style: const TextStyle(fontSize: 12, color: Color(0xFF8B8B8B))),
          ]),
        ),
        Expanded(
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (i) {
                  _zoomController.value = Matrix4.identity();
                  setState(() => _currentPage = i);
                },
                itemBuilder: (_, i) {
                  final pageNum = _pages[i];
                  final bookId = widget.lessonId.length >= 2 ? widget.lessonId.substring(0, 2) : '7a';
                  final assetPath = 'assets/textbook_pages/$bookId/${widget.lessonId}_p${pageNum.toString().padLeft(3, '0')}.jpg';
                  return InteractiveViewer(
                    transformationController: _zoomController,
                    minScale: 1.0, maxScale: 4.0, panEnabled: _isZoomed,
                    child: Center(
                      child: Image.asset(
                        assetPath,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.broken_image, size: 48, color: Colors.grey),
                              const SizedBox(height: 8),
                              Text('第 $pageNum 页', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (_pages.length > 1 && !_isZoomed)
                Positioned(left: 0, top: 0, bottom: 0, child: Center(child: _arrow(Icons.chevron_left, _currentPage > 0, () => _pageController.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut)))),
              if (_pages.length > 1 && !_isZoomed)
                Positioned(right: 0, top: 0, bottom: 0, child: Center(child: _arrow(Icons.chevron_right, _currentPage < _pages.length - 1, () => _pageController.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut)))),
            ],
          ),
        ),
        if (_pages.length > 1)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_pages.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 200), margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _currentPage ? 16 : 6, height: 6,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), color: i == _currentPage ? AppColors.secondary : Colors.grey.shade300),
            ))),
          ),
      ],
    );
  }

  Widget _arrow(IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(active ? 0.9 : 0.3),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4)],
        ),
        child: Icon(icon, size: 20, color: active ? AppColors.secondary : Colors.grey.shade300),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () => context.push('/challenge/lesson/${widget.lessonId}/quiz'),
          child: Container(
            width: double.infinity, height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.secondaryLight]),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.edit_note_rounded, color: Colors.white, size: 24),
              SizedBox(width: 10),
              Text('开始答题', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 2)),
            ]),
          ),
        ),
      ),
    );
  }
}
