import 'package:flutter/material.dart';

import '../../config/app_config.dart';

/// 参考资料原图浏览页。
///
/// 图片由后端静态目录提供，保留原始资料中的完整表格、地图和红色标注，
/// 结构化闯关内容出现疑问时可以直接回看对应页面。
class ReferenceGalleryPage extends StatefulWidget {
  final String title;
  final String imageDirectory;
  final int pageCount;
  final Color accentColor;

  const ReferenceGalleryPage({
    super.key,
    required this.title,
    required this.imageDirectory,
    required this.pageCount,
    required this.accentColor,
  });

  @override
  State<ReferenceGalleryPage> createState() => _ReferenceGalleryPageState();
}

class _ReferenceGalleryPageState extends State<ReferenceGalleryPage> {
  late final PageController _pageController;
  int _currentPage = 0;
  bool _zoomed = false;

  String get _imageBaseUrl {
    const base = AppConfig.apiBase;
    final root =
        base.endsWith('/api') ? base.substring(0, base.length - 4) : base;
    return '$root/${widget.imageDirectory}';
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.pageCount) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  Future<void> _showPagePicker() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('选择页码',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: widget.pageCount,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (_, index) => InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(context).pop(index),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index == _currentPage
                            ? widget.accentColor
                            : widget.accentColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: index == _currentPage
                              ? Colors.white
                              : widget.accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null) _goTo(selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      appBar: AppBar(
        title: Text(widget.title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        foregroundColor: widget.accentColor,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: '选择页码',
            onPressed: _showPagePicker,
            icon: const Icon(Icons.grid_view_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.82),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.menu_book_rounded,
                      size: 18, color: widget.accentColor),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '原图资料 · 红色标注为重点答案，可双指缩放查看',
                      style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
                    ),
                  ),
                  Text(
                    '${_currentPage + 1} / ${widget.pageCount}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: widget.accentColor),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.pageCount,
                    onPageChanged: (index) => setState(() {
                      _currentPage = index;
                      _zoomed = false;
                    }),
                    itemBuilder: (_, index) => InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      panEnabled: _zoomed,
                      onInteractionStart: (_) => setState(() => _zoomed = true),
                      child: Center(
                        child: Image.network(
                          '$_imageBaseUrl/page_${(index + 1).toString().padLeft(3, '0')}.png',
                          fit: BoxFit.contain,
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return Center(
                                child: CircularProgressIndicator(
                                    color: widget.accentColor));
                          },
                          errorBuilder: (_, __, ___) => Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.broken_image_outlined,
                                  size: 52, color: Colors.grey),
                              const SizedBox(height: 8),
                              Text('第 ${index + 1} 页加载失败',
                                  style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!_zoomed) ...[
                    Positioned(
                      left: 8,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _navButton(Icons.chevron_left, _currentPage > 0,
                            () => _goTo(_currentPage - 1)),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _navButton(
                            Icons.chevron_right,
                            _currentPage < widget.pageCount - 1,
                            () => _goTo(_currentPage + 1)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _bottomButton(Icons.chevron_left, '上一页', _currentPage > 0,
                      () => _goTo(_currentPage - 1)),
                  const SizedBox(width: 14),
                  OutlinedButton.icon(
                    onPressed: _showPagePicker,
                    icon: const Icon(Icons.grid_view_rounded, size: 17),
                    label: Text('第 ${_currentPage + 1} 页'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: widget.accentColor),
                  ),
                  const SizedBox(width: 14),
                  _bottomButton(
                      Icons.chevron_right,
                      '下一页',
                      _currentPage < widget.pageCount - 1,
                      () => _goTo(_currentPage + 1)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navButton(IconData icon, bool enabled, VoidCallback onPressed) {
    return Material(
      color: Colors.black.withOpacity(0.18),
      borderRadius: BorderRadius.circular(24),
      child: IconButton(
        onPressed: enabled ? onPressed : null,
        color: Colors.white,
        disabledColor: Colors.white.withOpacity(0.28),
        icon: Icon(icon, size: 30),
      ),
    );
  }

  Widget _bottomButton(
      IconData icon, String label, bool enabled, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(foregroundColor: widget.accentColor),
    );
  }
}
