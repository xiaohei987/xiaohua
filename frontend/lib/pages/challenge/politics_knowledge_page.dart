import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/politics/politics_knowledge.dart';
import '../../data/politics/page_map_politics.dart';
import '../../models/challenge/math_content.dart';
import '../../services/challenge/quiz_storage.dart';
import '../../services/unlock_service.dart';

class PoliticsKnowledgePage extends StatefulWidget {
  final String lessonId;
  const PoliticsKnowledgePage({super.key, required this.lessonId});

  @override
  State<PoliticsKnowledgePage> createState() => _PoliticsKnowledgePageState();
}

class _PoliticsKnowledgePageState extends State<PoliticsKnowledgePage> {
  PoliticsLessonMeta? _meta;
  MathContent? _content;
  bool _isLocked = false;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final lessonId = widget.lessonId;
    final bookId = lessonId.length >= 11 ? lessonId.substring(0, 11) : '';

    // 从本地数据加载知识点
    final meta = politicsLessons[lessonId];
    MathContent? content;
    if (meta != null) {
      try {
        final json = jsonDecode(meta.contentJson) as Map<String, dynamic>;
        content = MathContent.fromJson(json);
      } catch (_) {}
    }

    // 检查锁定
    final completedIds = await QuizStorage.I.getPassedLessonIds();
    final orderedIds = (bookId == '7b-politics' ? pageMapPolitics7B : pageMapPolitics7A).keys.toList();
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
        _content = content;
        _isLocked = locked;
        _isReady = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F1),
        appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: const Color(0xFFB65C3A), elevation: 0),
        body: const Center(child: CircularProgressIndicator(color: Color(0xFFB65C3A))),
      );
    }
    if (_isLocked) return _buildLockedPage();
    if (_content == null) return _buildEmptyPage();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFB65C3A),
        elevation: 0.5,
        title: Text(_meta?.title ?? '知识点总结',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: 0.5),
        ),
        centerTitle: true,
      ),
      body: _buildKnowledgeBody(),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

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
        Icon(Icons.lightbulb_outline, size: 64, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        const Text('暂无知识点', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A))),
        Text('知识点正在准备中', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
      ])),
    );
  }

  Widget _buildKnowledgeBody() {
    final content = _content!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildKnowledgeHeader(),
        const SizedBox(height: 20),
        ...content.sections.map((s) => _buildSectionCard(s)),
      ]),
    );
  }

  Widget _buildKnowledgeHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB65C3A), Color(0xFF6B3410)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color(0xFFB65C3A).withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.lightbulb_outline, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          const Expanded(child: Text('知识点总结', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1))),
        ]),
        if (_meta != null) ...[
          const SizedBox(height: 12),
          Text(_meta!.title, style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.85))),
          const SizedBox(height: 6),
          Text(_meta!.description, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.65), height: 1.5)),
        ],
      ]),
    );
  }

  Widget _buildSectionCard(ContentSection section) {
    final color = _sectionColor(section.type);
    final icon = _sectionIcon(section.type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border(left: BorderSide(color: color, width: 4)),
          boxShadow: [BoxShadow(color: color.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Text(section.title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color)),
          ]),
          const SizedBox(height: 16),
          if (section.content != null && section.content!.isNotEmpty)
            Text(section.content!, style: const TextStyle(fontSize: 15, height: 1.85, color: Color(0xFF3A3A3A))),
          if (section.items != null && section.items!.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...section.items!.asMap().entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 22, height: 22,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  alignment: Alignment.center,
                  child: Text('${entry.key + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(entry.value, style: const TextStyle(fontSize: 15, height: 1.65, color: Color(0xFF3A3A3A)))),
              ]),
            )),
          ],
        ]),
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
              gradient: const LinearGradient(colors: [Color(0xFFB65C3A), Color(0xFF8B4513)]),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: const Color(0xFFB65C3A).withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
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

  Color _sectionColor(String type) {
    switch (type) {
      case 'learning_objectives': return const Color(0xFFE89A3D);
      case 'concept': return const Color(0xFFB65C3A);
      case 'key_points': return const Color(0xFF8B4513);
      case 'summary': return const Color(0xFF3D5C40);
      default: return const Color(0xFFB65C3A);
    }
  }

  IconData _sectionIcon(String type) {
    switch (type) {
      case 'learning_objectives': return Icons.flag_rounded;
      case 'concept': return Icons.menu_book_rounded;
      case 'key_points': return Icons.star_rounded;
      case 'summary': return Icons.checklist_rounded;
      default: return Icons.article_rounded;
    }
  }
}
