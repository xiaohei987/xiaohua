import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';

/// 候选词栏。
///
/// 在键盘顶部显示候选字词列表，横向滚动，一次最多显示约 6 个候选词。
/// 支持左右滑动查看更多候选。
class CandidateBar extends StatelessWidget {
  /// 候选词列表。
  final List<String> candidates;

  /// 当前拼音输入显示文本。
  final String pinyinDisplay;

  /// 选中候选词的回调。
  final ValueChanged<String> onSelected;

  /// 删除拼音末字符的回调。
  final VoidCallback? onDeletePinyin;

  const CandidateBar({
    super.key,
    required this.candidates,
    required this.pinyinDisplay,
    required this.onSelected,
    this.onDeletePinyin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // 拼音显示区
          if (pinyinDisplay.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxWidth: 100),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              child: Text(
                pinyinDisplay,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (pinyinDisplay.isNotEmpty)
            Container(
              width: 1,
              height: 20,
              color: Colors.grey.shade300,
            ),
          // 候选词列表
          Expanded(
            child: candidates.isEmpty
                ? Center(
                    child: Text(
                      '拼音输入',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    itemCount: candidates.length,
                    itemBuilder: (context, index) {
                      final text = candidates[index];
                      return _CandidateItem(
                        text: text,
                        onTap: () => onSelected(text),
                      );
                    },
                  ),
          ),
          // 删除拼音按钮
          if (pinyinDisplay.isNotEmpty && onDeletePinyin != null)
            GestureDetector(
              onTap: onDeletePinyin,
              child: Container(
                width: 40,
                alignment: Alignment.center,
                color: Colors.grey.shade50,
                child: Icon(
                  Icons.backspace_outlined,
                  size: 20,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 单个候选词项。
class _CandidateItem extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _CandidateItem({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
