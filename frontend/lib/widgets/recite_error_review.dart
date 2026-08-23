import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../utils/text_matcher.dart';

/// 错误核对项的类型，用于区分漏写、多写和部分匹配。
enum ReciteErrorKind { wrong, partial, missing, extra }

class ReciteErrorItem {
  final String label;
  final ReciteErrorKind kind;
  final String? correctText;
  final String? userText;
  final int? matchedChars;
  final int? totalChars;

  const ReciteErrorItem({
    required this.label,
    required this.kind,
    this.correctText,
    this.userText,
    this.matchedChars,
    this.totalChars,
  });

  factory ReciteErrorItem.fromLine(int index, LineMatchResult result) {
    final kind = result.isMissing
        ? ReciteErrorKind.missing
        : result.isExtra
            ? ReciteErrorKind.extra
            : result.charAccuracy > 0
                ? ReciteErrorKind.partial
                : ReciteErrorKind.wrong;
    return ReciteErrorItem(
      label: result.isExtra ? '多余内容' : '第 $index 句',
      kind: kind,
      correctText: result.correctLine.isEmpty ? null : result.correctLine,
      userText: result.userLine,
      matchedChars: result.charMatchCount,
      totalChars: result.charTotalCount,
    );
  }

  factory ReciteErrorItem.fromBlank({
    required int index,
    required String correctText,
    required String userText,
  }) {
    return ReciteErrorItem(
      label: '第 $index 空',
      kind: ReciteErrorKind.wrong,
      correctText: correctText,
      userText: userText.trim().isEmpty ? '（未填写）' : userText,
    );
  }
}

class ReciteErrorReviewCard extends StatelessWidget {
  final String title;
  final List<ReciteErrorItem> items;

  const ReciteErrorReviewCard({
    super.key,
    required this.title,
    required this.items,
  });

  factory ReciteErrorReviewCard.fromTextMatch({
    Key? key,
    required String title,
    required TextMatchResult result,
  }) {
    final items = result.lineResults
        .asMap()
        .entries
        .where((entry) => !entry.value.isCorrect)
        .map((entry) => ReciteErrorItem.fromLine(entry.key + 1, entry.value))
        .toList(growable: false);
    return ReciteErrorReviewCard(key: key, title: title, items: items);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fact_check_outlined,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                items.isEmpty ? '全部正确' : '${items.length} 项错误',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: items.isEmpty ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty) _buildAllCorrect() else ...items.map(_buildItem),
        ],
      ),
    );
  }

  Widget _buildAllCorrect() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, size: 18, color: AppColors.success),
          SizedBox(width: 8),
          Text('本部分全部正确',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary)),
        ],
      ),
    );
  }

  Widget _buildItem(ReciteErrorItem item) {
    final appearance = switch (item.kind) {
      ReciteErrorKind.missing => (
          const Color(0xFFF5F0E0),
          Icons.remove_circle_outline,
          AppColors.warning,
        ),
      ReciteErrorKind.extra => (
          const Color(0xFFFEF3E0),
          Icons.add_circle_outline,
          AppColors.warning,
        ),
      ReciteErrorKind.partial => (
          const Color(0xFFF5F0E0),
          Icons.warning_amber_rounded,
          AppColors.warning,
        ),
      ReciteErrorKind.wrong => (
          AppColors.errorLight,
          Icons.cancel,
          AppColors.error,
        ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: appearance.$1,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(appearance.$2, size: 18, color: appearance.$3),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: appearance.$3)),
                const SizedBox(height: 5),
                if (item.kind == ReciteErrorKind.missing) ...[
                  Text('正确：${item.correctText ?? ''}',
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  const Text('你答：未填写',
                      style: TextStyle(
                          fontSize: 13, height: 1.5, color: AppColors.error)),
                ] else if (item.kind == ReciteErrorKind.extra) ...[
                  Text('你答：${item.userText ?? ''}',
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.error,
                          decoration: TextDecoration.lineThrough)),
                ] else ...[
                  Text('正确：${item.correctText ?? ''}',
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text('你答：${item.userText ?? '（未识别）'}',
                      style: const TextStyle(
                          fontSize: 13, height: 1.5, color: AppColors.error)),
                  if (item.matchedChars != null && item.totalChars != null)
                    Text(
                      '${item.matchedChars}/${item.totalChars} 字匹配',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
