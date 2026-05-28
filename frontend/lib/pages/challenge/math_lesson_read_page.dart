import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/lesson_repository.dart';
import '../../models/challenge/lesson.dart';
import '../../models/challenge/math_content.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/math_section_renderer.dart';

class MathLessonReadPage extends StatefulWidget {
  final String lessonId;
  const MathLessonReadPage({super.key, required this.lessonId});

  @override
  State<MathLessonReadPage> createState() => _MathLessonReadPageState();
}

class _MathLessonReadPageState extends State<MathLessonReadPage> {
  Lesson? _lesson;
  MathContent? _content;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final lesson = await LessonRepository.I.getLesson(widget.lessonId);
      MathContent? content;
      if (lesson != null && lesson.content != null && lesson.content!.isNotEmpty) {
        try {
          final json = jsonDecode(lesson.content!) as Map<String, dynamic>;
          content = MathContent.fromJson(json);
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _lesson = lesson;
          _content = content;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = '加载失败，请重试';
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

    if (_error != null || _lesson == null) {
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
                  onPressed: _loadLesson,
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

    final lesson = _lesson!;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F1),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          lesson.title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: 0.5),
        ),
        backgroundColor: Colors.white.withOpacity(0.85),
        foregroundColor: const Color(0xFF3D5C40),
        elevation: 0.5,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _content == null
              ? _buildEmptyContent()
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(top: 8, bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader(lesson),
                            const SizedBox(height: 4),
                            ..._content!.sections
                                .map((s) => MathSectionRenderer(section: s)),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                    _buildBottomBar(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeader(Lesson lesson) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3D5C40), Color(0xFF5A8A5E)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3D5C40).withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calculate, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  '数学 · 七年级',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.95),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            lesson.title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
              letterSpacing: 0.5,
              height: 1.2,
            ),
          ),
          if (lesson.description != null && lesson.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF3D5C40).withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF3D5C40).withOpacity(0.1),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 18, color: Color(0xFF3D5C40)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      lesson.description!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF3D5C40),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyContent() {
    return Center(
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
          const Text(
            '暂无教学内容',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF4A4A4A)),
          ),
          const SizedBox(height: 6),
          Text(
            '内容正在准备中，敬请期待',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              context.push('/challenge/lesson/${_lesson!.id}/math-knowledge');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3D5C40),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lightbulb_outline, size: 22),
                SizedBox(width: 10),
                Text(
                  '查看知识点总结',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
