import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/knowledge/knowledge_book.dart';
import '../../services/knowledge/knowledge_repository.dart';
import '../../widgets/gradient_background.dart';

class KnowledgeGradePage extends StatefulWidget {
  final String subjectId;
  const KnowledgeGradePage({super.key, required this.subjectId});

  @override
  State<KnowledgeGradePage> createState() => _KnowledgeGradePageState();
}

class _KnowledgeGradePageState extends State<KnowledgeGradePage> {
  List<KnowledgeBook> _books = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    try {
      final books7 = await KnowledgeRepository.I.getBooks(widget.subjectId, '7');
      final books8 = await KnowledgeRepository.I.getBooks(widget.subjectId, '8');
      final allBooks = [...books7, ...books8];
      if (mounted) {
        setState(() {
          _books = allBooks;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载资料失败: $e')),
        );
      }
    }
  }

  void _onBookTap(KnowledgeBook book) {
    context.push('/knowledge/mode', extra: {
      'bookId': book.bookId,
      'subjectId': widget.subjectId,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('选择资料', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 12),
                          ..._books.map((b) => _buildBookCard(b)),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildBookCard(KnowledgeBook book) {
    return GestureDetector(
      onTap: () => _onBookTap(book),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.secondary.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.secondary, AppColors.secondaryLight],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  const SizedBox(height: 4),
                  Text(
                    '${book.gradeId}年级 ${book.semester}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 22),
          ],
        ),
      ),
    );
  }
}
