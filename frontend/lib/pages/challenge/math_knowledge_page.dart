import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/math/math_knowledge.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../models/challenge/lesson.dart';
import '../../models/challenge/math_content.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/math_formula_renderer.dart';

class MathKnowledgePage extends StatefulWidget {
  final String lessonId;
  const MathKnowledgePage({super.key, required this.lessonId});

  @override
  State<MathKnowledgePage> createState() => _MathKnowledgePageState();
}

class _MathKnowledgePageState extends State<MathKnowledgePage> {
  Lesson? _lesson;
  MathContent? _content;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Load lesson metadata from API
      final lesson = await LessonRepository.I.getLesson(widget.lessonId);
      MathContent? content;

      // Try parsing content from API response first
      if (lesson != null && lesson.content != null && lesson.content!.isNotEmpty) {
        try {
          final json = jsonDecode(lesson.content!) as Map<String, dynamic>;
          content = MathContent.fromJson(json);
        } catch (_) {}
      }

      // Fall back to local knowledge data if API content is empty
      if (content == null) {
        final localMeta = mathLessons[widget.lessonId];
        if (localMeta != null) {
          try {
            final json = jsonDecode(localMeta.contentJson) as Map<String, dynamic>;
            content = MathContent.fromJson(json);
          } catch (_) {}
        }
      }

      if (mounted) {
        setState(() {
          _lesson = lesson;
          _content = content;
          _isLoading = false;
        });
      }
    } catch (e) {
      // If API fails entirely, try local data
      MathContent? content;
      final localMeta = mathLessons[widget.lessonId];
      if (localMeta != null) {
        try {
          final json = jsonDecode(localMeta.contentJson) as Map<String, dynamic>;
          content = MathContent.fromJson(json);
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _lesson = null;
          _content = content;
          _isLoading = false;
          if (content == null) {
            _error = '加载失败，请重试';
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F1),
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFF3D5C40),
          elevation: 0,
        ),
        body: GradientBackground(
          child: const Center(
            child: CircularProgressIndicator(color: Color(0xFF3D5C40)),
          ),
        ),
      );
    }

    if (_error != null && _content == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F1),
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFF3D5C40),
          elevation: 0,
        ),
        body: GradientBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.error_outline, size: 40, color: Colors.red.shade300),
                ),
                const SizedBox(height: 16),
                Text(_error ?? '内容加载失败',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('重试'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3D5C40),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_content == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F1),
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFF3D5C40),
          elevation: 0,
        ),
        body: GradientBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D5C40).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.school_outlined, size: 40, color: Color(0xFF3D5C40)),
                ),
                const SizedBox(height: 16),
                const Text('暂无知识点', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A))),
                const SizedBox(height: 6),
                Text('知识点正在准备中', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
              ],
            ),
          ),
        ),
      );
    }

    final lesson = _lesson;
    final localMeta = mathLessons[widget.lessonId];
    final lessonTitle = lesson?.title ?? localMeta?.title ?? '';
    final lessonDesc = lesson?.description ?? localMeta?.description ?? '';
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F1),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          '知识点总结',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: 0.5),
        ),
        backgroundColor: Colors.white.withOpacity(0.85),
        foregroundColor: const Color(0xFF3D5C40),
        elevation: 0.5,
        centerTitle: true,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(lessonTitle, lessonDesc),
                const SizedBox(height: 20),
                ..._content!.sections
                    .where((s) => _isKnowledgeSection(s.type))
                    .map((s) => _buildSectionCard(s)),
                const SizedBox(height: 8),
                _buildQuizButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isKnowledgeSection(String type) {
    return type == 'learning_objectives' ||
        type == 'concept' ||
        type == 'formula_box' ||
        type == 'key_points';
  }

  Widget _buildHeader(String title, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3D5C40), Color(0xFF2E4A30)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3D5C40).withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.lightbulb_outline, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  '知识点总结',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.85)),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              description,
              style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.65), height: 1.5),
            ),
          ],
        ],
      ),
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
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 12),
                Text(
                  section.title,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSectionContent(section, color),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionContent(ContentSection section, Color color) {
    switch (section.type) {
      case 'learning_objectives':
        return _buildItemsList(section.items ?? [], color, numbered: true);
      case 'concept':
        return Text(
          section.content ?? '',
          style: const TextStyle(fontSize: 15, height: 1.85, color: Color(0xFF3A3A3A)),
        );
      case 'formula_box':
        return _buildFormulas(section.formulas ?? []);
      case 'key_points':
        return _buildItemsList(section.items ?? [], color, numbered: false, useCheck: true);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildItemsList(List<String> items, Color color, {bool numbered = false, bool useCheck = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.asMap().entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (useCheck)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: 22, height: 22,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.check, size: 14, color: color),
                )
              else
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (numbered)
                      Text(
                        '目标 ${entry.key + 1}',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                      ),
                    if (numbered) const SizedBox(height: 2),
                    Text(
                      entry.value,
                      style: const TextStyle(fontSize: 15, height: 1.65, color: Color(0xFF3A3A3A)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFormulas(List<FormulaItem> formulas) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: formulas.asMap().entries.map((entry) {
        final i = entry.key;
        final f = entry.value;
        return Container(
          margin: EdgeInsets.only(bottom: i < formulas.length - 1 ? 12 : 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF3D5C40).withOpacity(0.03),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF3D5C40).withOpacity(0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MathFormulaRenderer(latex: f.latex, fontSize: 17),
              const SizedBox(height: 8),
              Text(
                f.description,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuizButton() {
    return GestureDetector(
      onTap: () => context.push('/challenge/lesson/${widget.lessonId}/quiz'),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3D5C40), Color(0xFF2E4A30)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3D5C40).withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_note_rounded, color: Colors.white, size: 24),
            SizedBox(width: 10),
            Text(
              '开始答题',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _sectionColor(String type) {
    switch (type) {
      case 'learning_objectives':
        return const Color(0xFFE89A3D);
      case 'concept':
        return const Color(0xFF3D5C40);
      case 'formula_box':
        return const Color(0xFF1A73E8);
      case 'key_points':
        return const Color(0xFF3D5C40);
      default:
        return const Color(0xFF3D5C40);
    }
  }

  IconData _sectionIcon(String type) {
    switch (type) {
      case 'learning_objectives':
        return Icons.flag_rounded;
      case 'concept':
        return Icons.menu_book_rounded;
      case 'formula_box':
        return Icons.functions_rounded;
      case 'key_points':
        return Icons.check_circle_rounded;
      default:
        return Icons.article_rounded;
    }
  }
}
