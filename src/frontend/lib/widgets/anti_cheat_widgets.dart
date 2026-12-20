import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../services/anti_cheat_service.dart';

class AntiCheatStatusBadge extends StatelessWidget {
  final AntiCheatController controller;
  const AntiCheatStatusBadge({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (!controller.active && !controller.terminated) {
          return const SizedBox.shrink();
        }
        final color =
            controller.terminated ? AppColors.error : const Color(0xFFB45309);
        return Semantics(
          label: controller.terminated
              ? '监考已终止'
              : '监考中，已违规 ${controller.violationCount} 次，共 ${controller.maxViolations} 次',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_outlined, size: 15, color: color),
                const SizedBox(width: 4),
                Text(
                  controller.terminated
                      ? '已终止'
                      : '监考中 · ${controller.violationCount}/${controller.maxViolations}',
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700, color: color),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AntiCheatMultiWindowBlocker extends StatelessWidget {
  final AntiCheatController controller;
  const AntiCheatMultiWindowBlocker({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (!controller.inMultiWindow || controller.terminated) {
          return const SizedBox.shrink();
        }
        return Positioned.fill(
          child: ColoredBox(
            color: Colors.white.withOpacity(0.97),
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.splitscreen_rounded,
                          size: 52, color: AppColors.error),
                      const SizedBox(height: 16),
                      const Text('请退出分屏模式',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark)),
                      const SizedBox(height: 8),
                      Text(
                        '分屏已记录为一次违规。恢复全屏后可继续答题，当前 ${controller.violationCount}/${controller.maxViolations} 次。',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: AppColors.textGrey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
