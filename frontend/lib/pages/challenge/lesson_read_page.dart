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

class LessonReadPage extends StatefulWidget {
  final String lessonId;

  const LessonReadPage({super.key, required this.lessonId});

  @override
  State<LessonReadPage> createState() => _LessonReadPageState();
}

class _LessonReadPageState extends State<LessonReadPage> {
  bool _isLocked = false;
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
    if (zoomed != _isZoomed) {
      setState(() => _isZoomed = zoomed);
    }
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

    // Get page mapping
    final pageMap = bookId == '7b' ? pageMap7B : pageMap7A;
    final pages = pageMap[lessonId] ?? <int>[];

    if (mounted) {
      setState(() {
        _isLocked = locked;
        _pages = pages;
        _title = _lessonTitle(lessonId);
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
    if (_isLocked) {
      return Scaffold(
        backgroundColor: AppColors.readPageBg,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.lock, size: 48, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 24),
                const Text('课文未解锁',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 8),
                Text('请按顺序完成前方课文',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                const SizedBox(height: 32),
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.secondaryLight]),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('返回课文列表',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_pages.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.readPageBg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.secondary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_not_supported, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text('暂无课本图片', style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
              const SizedBox(height: 8),
              Text('请等待数据更新', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.readPageBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.85),
        foregroundColor: AppColors.secondary,
        elevation: 0.5,
        title: Text(
          _title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, letterSpacing: 1.5),
        ),
        centerTitle: true,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${_currentPage + 1} / ${_pages.length}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textGrey),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (idx) {
                    _zoomController.value = Matrix4.identity();
                    setState(() => _currentPage = idx);
                  },
                  itemBuilder: (context, index) {
                    final pageNum = _pages[index];
                    final bookId = widget.lessonId.length >= 2 ? widget.lessonId.substring(0, 2) : '7a';
                    final assetPath = 'assets/textbook_pages/$bookId/${widget.lessonId}_p${pageNum.toString().padLeft(3, '0')}.jpg';
                    return InteractiveViewer(
                      transformationController: _zoomController,
                      minScale: 1.0,
                      maxScale: 4.0,
                      panEnabled: _isZoomed,
                      child: Center(
                        child: Image.asset(
                          assetPath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => _buildMissingPage(pageNum),
                        ),
                      ),
                    );
                  },
                ),
                // Left / right navigation arrows (hidden when zoomed)
                if (_pages.length > 1 && !_isZoomed) ...[
                  Positioned(
                    left: 4,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap: _currentPage > 0
                            ? () => _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                            : null,
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(_currentPage > 0 ? 0.85 : 0.3),
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
                          ),
                          child: Icon(Icons.chevron_left, size: 22,
                            color: _currentPage > 0 ? AppColors.secondary : Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap: _currentPage < _pages.length - 1
                            ? () => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut)
                            : null,
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(_currentPage < _pages.length - 1 ? 0.85 : 0.3),
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
                          ),
                          child: Icon(Icons.chevron_right, size: 22,
                            color: _currentPage < _pages.length - 1 ? AppColors.secondary : Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Page indicator dots
          if (_pages.length > 1)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.white.withOpacity(0.85),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _currentPage ? 8 : 6,
                  height: i == _currentPage ? 8 : 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _currentPage
                        ? AppColors.secondary
                        : Colors.grey.shade300,
                  ),
                )),
              ),
            ),
          // Bottom button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: GestureDetector(
                  onTap: () => context.push('/challenge/lesson/${widget.lessonId}/quiz'),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.secondaryLight]),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_note_rounded, color: Colors.white, size: 22),
                        SizedBox(width: 8),
                        Text('开始答题',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 2)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissingPage(int pageNum) {
    return Container(
      color: AppColors.readPageBg,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('第 $pageNum 页',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade500)),
            const SizedBox(height: 4),
            Text('图片暂不可用',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
          ],
        ),
      ),
    );
  }
}
