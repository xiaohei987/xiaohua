import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/widgets/video_pause_overlay.dart';

/// 回归测试：暂停遮罩是纯装饰层，不得拦截点击。
/// 复现播放页层叠结构（Texture 模拟 VideoPlayer，命中行为一致），
/// 暂停遮罩出现时点击画面任意位置（含中央播放按钮）都应触到底层手势。
/// 历史 bug：Container(color:) 渲染为 ColoredBox 且对命中测试 opaque，
/// 遮罩吞掉整片点击导致暂停后无法恢复播放。
void main() {
  testWidgets('暂停遮罩不拦截点击：中央按钮与角落点击均触到底层手势', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 202, // 常见 16:9 竖屏视频区域
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => taps++,
                      child: const Texture(textureId: 0),
                    ),
                  ),
                  const VideoPauseOverlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // 中央大播放按钮：用户暂停后最自然的恢复操作
    final iconCenter = tester.getCenter(find.byType(Icon).first);
    await tester.tapAt(iconCenter);
    await tester.pump();
    expect(taps, 1, reason: '中央播放按钮区域的点击应穿透遮罩');

    // 画面角落：点击任意空白处同样应恢复
    final videoTopLeft = tester.getTopLeft(find.byType(Stack).first);
    await tester.tapAt(videoTopLeft + const Offset(30, 30));
    await tester.pump();
    expect(taps, 2, reason: '角落点击应穿透遮罩');
  });
}
