import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../data/politics/politics_knowledge.dart';
import '../../data/politics/page_map_politics.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';
import '../../widgets/gradient_background.dart';

class PoliticsLessonReadPage extends StatefulWidget {
  final String lessonId;
  const PoliticsLessonReadPage({super.key, required this.lessonId});

  @override
  State<PoliticsLessonReadPage> createState() => _PoliticsLessonReadPageState();
}

class _PoliticsLessonReadPageState extends State<PoliticsLessonReadPage> {
  PoliticsLessonMeta? _meta;
  List<int> _pages = [];
  bool _isLocked = false;
  bool _isLoading = true;
  late PageController _pageController;
  int _currentPage = 0;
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
    final pages = pageMapPolitics7A[lessonId] ?? pageMapPolitics7B[lessonId] ?? <int>[];
    final meta = politicsLessons[lessonId];

    final completedIds = await QuizStorage.I.getPassedLessonIds();
    final is7B = lessonId.startsWith('7b-');
    final orderedIds = (is7B ? pageMapPolitics7B : pageMapPolitics7A).keys.toList();
    bool locked = false;
    for (int i = 1; i < orderedIds.length; i++) {
      if (orderedIds[i] == lessonId && !completedIds.contains(orderedIds[i - 1])) {
        locked = true;
        break;
      }
    }
    if (await UnlockService.I.isAdmin()) locked = false;
    if (mounted) {
      setState(() {
        _meta = meta;
        _pages = pages;
        _isLocked = locked;
        _isLoading = false;
      });
    }
  }

  List<String> _orderedIds(String bookId) {
    return (bookId == '7b-politics' ? pageMapPolitics7B : pageMapPolitics7A).keys.toList();
  }

  String get _imageBaseUrl {
    const base = AppConfig.apiBase;
    if (base.endsWith('/api')) return '${base.substring(0, base.length - 4)}/politics_pages';
    return '$base/politics_pages';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F1),
        appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: const Color(0xFFB65C3A), elevation: 0),
        body: const GradientBackground(child: Center(child: CircularProgressIndicator(color: Color(0xFFB65C3A)))),
      );
    }
    if (_isLocked) return _buildLockedPage();
    if (_pages.isEmpty) return _buildEmptyPage();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFB65C3A),
        elevation: 0.5,
        title: Text(_meta?.title ?? '课文阅读',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: 0.5),
        ),
        centerTitle: true,
      ),
      body: _buildImageBody(),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  // ==================== LOCKED / EMPTY ====================
  Widget _buildLockedPage() {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F1),
      body: SafeArea(
        child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 96, height: 96, decoration: BoxDecoration(color: const Color(0xFFB65C3A).withOpacity(0.1), borderRadius: BorderRadius.circular(24)), alignment: Alignment.center, child: Icon(Icons.lock, size: 48, color: const Color(0xFFB65C3A).withOpacity(0.6))),
          const SizedBox(height: 24),
          const Text('课文未解锁', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF555555))),
          const SizedBox(height: 8),
          Text('请按顺序完成前方课文', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFB65C3A), Color(0xFF8B4513)]), borderRadius: BorderRadius.circular(12)), child: const Text('返回课文列表', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600))),
          ),
        ])),
      ),
    );
  }

  Widget _buildEmptyPage() {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F1),
      appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: const Color(0xFFB65C3A), elevation: 0),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.image_not_supported, size: 64, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        const Text('暂无课本图片', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A))),
        Text('图片正在准备中', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
      ])),
    );
  }

  // ==================== IMAGE BODY ====================
  Widget _buildImageBody() {
    return Column(
      children: [
        Container(
          color: const Color(0xFFF5F0E8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(children: [
            Container(width: 4, height: 16, decoration: BoxDecoration(color: const Color(0xFFB65C3A), borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 8),
            const Text('课本原文', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFFB65C3A))),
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
                onPageChanged: (i) { _zoomController.value = Matrix4.identity(); setState(() => _currentPage = i); },
                itemBuilder: (_, i) => InteractiveViewer(
                  transformationController: _zoomController,
                  minScale: 1.0, maxScale: 4.0, panEnabled: _isZoomed,
                  child: Center(
                    child: Image.network(
                      '$_imageBaseUrl/${widget.lessonId}_p${_pages[i].toString().padLeft(3, '0')}.jpg',
                      fit: BoxFit.contain,
                      loadingBuilder: (_, child, progress) => progress == null ? child : const Center(child: CircularProgressIndicator(color: Color(0xFFB65C3A), strokeWidth: 2)),
                      errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey)),
                    ),
                  ),
                ),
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
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), color: i == _currentPage ? const Color(0xFFB65C3A) : Colors.grey.shade300),
            ))),
          ),
      ],
    );
  }

  Widget _arrow(IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: active ? onTap : null,
      child: Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.white.withOpacity(active ? 0.9 : 0.3), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4)]), child: Icon(icon, size: 20, color: active ? const Color(0xFFB65C3A) : Colors.grey.shade300)),
    );
  }

  // ==================== BOTTOM BUTTON ====================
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
          onTap: () => context.push('/challenge/lesson/${widget.lessonId}/politics-knowledge'),
          child: Container(
            width: double.infinity, height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFB65C3A), Color(0xFF8B4513)]),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: const Color(0xFFB65C3A).withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.lightbulb_outline, color: Colors.white, size: 24),
              SizedBox(width: 10),
              Text('查看知识点', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 2)),
            ]),
          ),
        ),
      ),
    );
  }
}
