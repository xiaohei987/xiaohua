import '../../main.dart' show appRouter;

/// 关闭所有 /game 路由（小游戏中心与游戏页）。
///
/// GoRouter 的路由栈在 pop 后要等一帧才真正更新，必须等待移除完成
/// 再检查当前路径，否则会连 pop 底下无关页面或漏 pop。
/// 同时等待一小段时间让游戏页的 dispose（恢复竖屏）先生效。
Future<void> closeGameRoutes() async {
  var guard = 0;
  while (appRouter.routerDelegate.currentConfiguration.uri.path.startsWith('/game') &&
      guard++ < 6) {
    appRouter.pop();
    await Future.delayed(const Duration(milliseconds: 250));
  }
  await Future.delayed(const Duration(milliseconds: 100));
}
