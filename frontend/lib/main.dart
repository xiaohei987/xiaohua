import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'pages/chat/chat_detail_page.dart';
import 'pages/exam/exam_home_page.dart';
import 'pages/exam/exam_paper_list_page.dart';
import 'pages/exam/exam_practice_page.dart';
import 'pages/exam/exam_result_page.dart';
import 'pages/exam/exam_subject_page.dart';
import 'pages/analytics/analytics_page.dart';
import 'pages/exam/math_chapter_select_page.dart';
import 'pages/challenge/book_select_page.dart';
import 'pages/challenge/grade_select_page.dart';
import 'pages/challenge/history_knowledge_page.dart';
import 'pages/challenge/history_lesson_read_page.dart';
import 'pages/challenge/biology_lesson_read_page.dart';
import 'pages/challenge/geography_lesson_read_page.dart';
import 'pages/challenge/politics_lesson_read_page.dart';
import 'pages/challenge/lesson_list_page.dart';
import 'pages/challenge/lesson_read_page.dart';
import 'pages/challenge/math_calc_grade_select_page.dart';
import 'pages/challenge/math_calc_practice_page.dart';
import 'pages/challenge/chinese_video_list_page.dart';
import 'pages/challenge/chinese_video_play_page.dart';
import 'pages/challenge/english_video_list_page.dart';
import 'pages/challenge/english_video_play_page.dart';
import 'pages/challenge/math_video_list_page.dart';
import 'pages/challenge/math_video_play_page.dart';
import 'models/challenge/quiz_preset.dart';
import 'pages/challenge/quiz_page.dart';
import 'pages/challenge/subject_select_page.dart';
import 'pages/chinese_review/chinese_review_page.dart';
import 'pages/forgot_password_page.dart';
import 'pages/game/dino_run_game_page.dart';
import 'pages/game/game_center_page.dart';
import 'pages/home_placeholder_page.dart';
import 'pages/history_recite/history_recite_home_page.dart';
import 'pages/history_recite/history_recite_list_page.dart';
import 'pages/politics_recite/politics_recite_home_page.dart';
import 'pages/politics_recite/politics_recite_list_page.dart';
import 'pages/politics_recite/politics_recite_task_page.dart';
import 'pages/biology_recite/biology_recite_home_page.dart';
import 'pages/biology_recite/biology_recite_list_page.dart';
import 'pages/biology_recite/biology_recite_task_page.dart';
import 'pages/geography_recite/geography_recite_home_page.dart';
import 'pages/geography_recite/geography_recite_list_page.dart';
import 'pages/geography_recite/geography_recite_task_page.dart';
import 'pages/recite/recite_task_page.dart';
import 'pages/recite_reference_gallery_page.dart';
import 'pages/login_page.dart';
import 'pages/poem/poem_dictation_page.dart';
import 'pages/poem/poem_grade_select_page.dart';
import 'pages/poem/poem_home_page.dart';
import 'pages/poem/poem_recite_page.dart';
import 'pages/poem/poem_select_page.dart';
import 'pages/knowledge/knowledge_dictation_page.dart';
import 'pages/knowledge/knowledge_grade_page.dart';
import 'pages/knowledge/knowledge_mode_page.dart';
import 'pages/knowledge/knowledge_recite_page.dart';
import 'pages/knowledge/knowledge_select_page.dart';
import 'pages/knowledge/knowledge_subject_page.dart';
import 'pages/practice/targeted_practice_page.dart';
import 'pages/register_page.dart';
import 'pages/settings/settings_page.dart';
import 'pages/bank/bank_page.dart';
import 'pages/bank/loan_page.dart';
import 'pages/bank/withdraw_page.dart';
import 'pages/store/store_page.dart';
import 'pages/task/task_page.dart';
import 'pages/wrong_questions/wrong_question_home_page.dart';
import 'pages/wrong_questions/wrong_question_list_page.dart';
import 'pages/wrong_questions/wrong_question_training_page.dart';
import 'config/app_colors.dart';
import 'services/api_client.dart';
import 'services/app_update_service.dart';
import 'services/task/task_tracker.dart';
import 'services/task/study_time_clock.dart';
import 'services/keyboard_settings.dart';
import 'services/payment_monitor_service.dart';
import 'services/token_storage.dart';
import 'widgets/app_update_dialog.dart';

final _navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TokenStorage 决定首个路由，所以保留启动前初始化；但初始化失败时不能
  // 让 Flutter 一直停留在原生启动页，至少应允许用户进入登录页重试。
  try {
    await TokenStorage.I.bootstrap();
  } catch (e, stackTrace) {
    debugPrint('TokenStorage bootstrap failed: $e\n$stackTrace');
  }

  // 键盘设置不是首屏渲染的前置条件。放到后台初始化，避免 SharedPreferences
  // 或插件异常时阻塞整个应用启动。
  unawaited(_initKeyboardSettings());

  ApiClient.I.setOnUnauthorized(() {
    TokenStorage.I.clear();
    final currentPath = appRouter.routerDelegate.currentConfiguration.uri.path;
    if (currentPath != '/login' &&
        currentPath != '/register' &&
        currentPath != '/forgot') {
      appRouter.go('/login');
    }
  });
  runApp(const XiaohuaApp());
}

Future<void> _initKeyboardSettings() async {
  try {
    await KeyboardSettings.I.init();
  } catch (e, stackTrace) {
    debugPrint('KeyboardSettings init failed: $e\n$stackTrace');
  }
}

class XiaohuaApp extends StatefulWidget {
  const XiaohuaApp({super.key});

  @override
  State<XiaohuaApp> createState() => _XiaohuaAppState();
}

class _XiaohuaAppState extends State<XiaohuaApp> with WidgetsBindingObserver {
  final _studyClock = StudyTimeClock();
  String? _studyToken;
  bool _foreground = true;
  Timer? _reportTimer;
  Timer? _updateCheckTimer;
  bool _updateCheckInProgress = false;
  bool _paymentMonitorInitInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    appRouter.routerDelegate.addListener(_syncStudyAccount);
    TaskTracker.I.flushStudyTime = _reportStudyTime;
    _startStudyTimeTracking();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUpdate();
      _ensurePaymentMonitor();
    });
    // 每 6 小时定时检查更新
    _updateCheckTimer = Timer.periodic(
      const Duration(hours: 6),
      (_) => _checkUpdate(),
    );
  }

  @override
  void dispose() {
    _stopStudyTimeTracking();
    TaskTracker.I.flushStudyTime = null;
    appRouter.routerDelegate.removeListener(_syncStudyAccount);
    _updateCheckTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _foreground = false;
      _pauseStudyTimeTracking();
    } else if (state == AppLifecycleState.resumed) {
      _foreground = true;
      _startStudyTimeTracking();
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensurePaymentMonitor());
      // APP 从后台恢复时检查更新
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdate());
    }
  }

  Future<void> _ensurePaymentMonitor() async {
    final token = TokenStorage.I.token;
    if (_paymentMonitorInitInProgress || token == null || token.isEmpty) return;
    _paymentMonitorInitInProgress = true;
    try {
      await PaymentMonitorService.I.ensureConfigured(requestPermission: true);
    } catch (e, stackTrace) {
      debugPrint('PaymentMonitor startup configuration failed: $e\n$stackTrace');
    } finally {
      _paymentMonitorInitInProgress = false;
    }
  }

  void _startStudyTimeTracking() {
    _syncStudyAccount();
    if (_studyToken != null) _studyClock.start();
    _reportTimer?.cancel();
    _reportTimer =
        Timer.periodic(const Duration(seconds: 60), (_) => _reportStudyTime());
  }

  void _pauseStudyTimeTracking() {
    _studyClock.pause();
    _reportStudyTime();
    _reportTimer?.cancel();
    _reportTimer = null;
  }

  void _stopStudyTimeTracking() {
    _pauseStudyTimeTracking();
  }

  void _syncStudyAccount() {
    final token = TokenStorage.I.token;
    if (token == _studyToken) return;
    _studyClock.reset();
    _studyToken = token;
    if (token != null && token.isNotEmpty && _foreground) _studyClock.start();
  }

  Future<void> _reportStudyTime() async {
    _syncStudyAccount();
    if (_studyToken == null || _studyToken!.isEmpty) return;
    await TaskTracker.I.onStudyTime(_studyClock.takeSeconds());
  }

  Future<void> _checkUpdate() async {
    // Debug 启动由 Flutter/VS Code 管理 APK，不应再访问线上更新服务。
    // 否则本地后端未启动或网络不可用时，每次调试都会额外等待更新请求。
    if (kDebugMode) return;
    if (_updateCheckInProgress || AppUpdateService.I.dialogShowing) return;
    _updateCheckInProgress = true;
    try {
      final updateInfo = await AppUpdateService.I.checkUpdate();
      if (updateInfo == null || !mounted) return;
      if (AppUpdateService.I.dialogShowing) return;

      final navContext = _navigatorKey.currentContext;
      if (navContext == null || !navContext.mounted) return;

      AppUpdateService.I.dialogShowing = true;
      try {
        await showAppUpdateDialog(
          navContext,
          versionName: updateInfo.versionName,
          changelog: updateInfo.changelog,
          forceUpdate: updateInfo.forceUpdate,
          onDownload: (onProgress) => AppUpdateService.I.downloadApk(
            updateInfo.downloadUrl,
            onProgress: onProgress,
          ),
          onInstall: (filePath) => AppUpdateService.I.installApk(filePath),
        );
      } finally {
        AppUpdateService.I.dialogShowing = false;
      }
    } finally {
      _updateCheckInProgress = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '小桦补习班',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      locale: const Locale('zh', 'CN'),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
        fontFamily: 'PingFang SC',
        // 部分设备没有 PingFang，兜底到系统字体，避免中文和数学符号显示成口口口
        fontFamilyFallback: const <String>[
          'Microsoft YaHei',
          'Heiti SC',
          'sans-serif',
        ],
        scaffoldBackgroundColor: AppColors.scaffoldBg,
      ),
      routerConfig: appRouter,
    );
  }
}

final appRouter = GoRouter(
  navigatorKey: _navigatorKey,
  initialLocation:
      TokenStorage.I.token != null && TokenStorage.I.token!.isNotEmpty
          ? '/home'
          : '/login',
  routes: [
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => _buildPage(
        LoginPage(
          prefilledUsername:
              state.extra is String ? state.extra as String : null,
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/register',
      pageBuilder: (context, state) => _buildPage(const RegisterPage(), state),
    ),
    GoRoute(
      path: '/forgot',
      pageBuilder: (context, state) =>
          _buildPage(const ForgotPasswordPage(), state),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) =>
          _buildPage(const HomePlaceholderPage(), state),
    ),
    GoRoute(
      path: '/challenge/grade',
      pageBuilder: (context, state) =>
          _buildPage(const GradeSelectPage(), state),
    ),
    GoRoute(
      path: '/challenge/subject',
      pageBuilder: (context, state) =>
          _buildPage(const SubjectSelectPage(), state),
    ),
    GoRoute(
      path: '/challenge/course-subject',
      pageBuilder: (context, state) =>
          _buildPage(const SubjectSelectPage(courseOnly: true), state),
    ),
    GoRoute(
      path: '/challenge/subject/:subjectId/grade',
      pageBuilder: (context, state) => _buildPage(
        GradeSelectPage(subjectId: state.pathParameters['subjectId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/grade/:gradeId/subject',
      pageBuilder: (context, state) => _buildPage(
        SubjectSelectPage(gradeId: state.pathParameters['gradeId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/grade/:gradeId/subject/:subjectId/book',
      pageBuilder: (context, state) => _buildPage(
        BookSelectPage(
          gradeId: state.pathParameters['gradeId']!,
          subjectId: state.pathParameters['subjectId']!,
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/grade/:gradeId/subject/:subjectId/book/:bookId/units',
      pageBuilder: (context, state) => _buildPage(
        LessonListPage(
          gradeId: state.pathParameters['gradeId']!,
          subjectId: state.pathParameters['subjectId']!,
          bookId: state.pathParameters['bookId']!,
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/lesson/:lessonId/read',
      pageBuilder: (context, state) => _buildPage(
        LessonReadPage(lessonId: state.pathParameters['lessonId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/lesson/:lessonId/history-read',
      pageBuilder: (context, state) => _buildPage(
        HistoryLessonReadPage(lessonId: state.pathParameters['lessonId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/lesson/:lessonId/biology-read',
      pageBuilder: (context, state) => _buildPage(
        BiologyLessonReadPage(lessonId: state.pathParameters['lessonId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/lesson/:lessonId/geography-read',
      pageBuilder: (context, state) => _buildPage(
        GeographyLessonReadPage(lessonId: state.pathParameters['lessonId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/lesson/:lessonId/politics-read',
      pageBuilder: (context, state) => _buildPage(
        PoliticsLessonReadPage(lessonId: state.pathParameters['lessonId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/lesson/:lessonId/history-knowledge',
      pageBuilder: (context, state) => _buildPage(
        HistoryKnowledgePage(lessonId: state.pathParameters['lessonId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/math/videos/:gradeId',
      pageBuilder: (context, state) => _buildPage(
        MathVideoListPage(gradeId: state.pathParameters['gradeId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/math/video/:videoId/play',
      pageBuilder: (context, state) => _buildPage(
        MathVideoPlayPage(
          videoId: state.pathParameters['videoId']!,
          gradeId: state.uri.queryParameters['grade'] ?? '7',
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/chinese/videos',
      pageBuilder: (context, state) => _buildPage(
        const ChineseVideoListPage(),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/chinese/video/:videoId/play',
      pageBuilder: (context, state) => _buildPage(
        ChineseVideoPlayPage(
          videoId: state.pathParameters['videoId']!,
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/english/videos',
      pageBuilder: (context, state) => _buildPage(
        const EnglishVideoListPage(),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/english/video/:videoId/play',
      pageBuilder: (context, state) => _buildPage(
        EnglishVideoPlayPage(videoId: state.pathParameters['videoId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/lesson/:lessonId/quiz',
      pageBuilder: (context, state) {
        // extra 兼容两种传法：QuizPreset（闯关答题）或 Map{'preset', 'isReview'}（专项复习）
        QuizPreset? preset;
        var isReview = false;
        final extra = state.extra;
        if (extra is QuizPreset) {
          preset = extra;
        } else if (extra is Map) {
          preset = extra['preset'] as QuizPreset?;
          isReview = extra['isReview'] as bool? ?? false;
        }
        return _buildPage(
          QuizPage(
            lessonId: state.pathParameters['lessonId']!,
            preset: preset,
            isReview: isReview,
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/practice',
      pageBuilder: (context, state) =>
          _buildPage(const TargetedPracticePage(), state),
    ),
    GoRoute(
      path: '/chinese-review',
      pageBuilder: (context, state) =>
          _buildPage(const ChineseReviewPage(), state),
    ),
    GoRoute(
      path: '/knowledge/subjects',
      pageBuilder: (context, state) =>
          _buildPage(const KnowledgeSubjectPage(), state),
    ),
    GoRoute(
      path: '/knowledge/grade',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          KnowledgeGradePage(subjectId: extra['subjectId'] as String? ?? ''),
          state,
        );
      },
    ),
    GoRoute(
      path: '/knowledge/mode',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          KnowledgeModePage(
            bookId: extra['bookId'] as String? ?? '',
            subjectId: extra['subjectId'] as String? ?? '',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/challenge/history-recite/reference',
      pageBuilder: (context, state) => _buildPage(
        const ReferenceGalleryPage(
          title: '历史复习资料',
          imageDirectory: 'history_reference_pages',
          pageCount: 16,
          accentColor: Color(0xFFB65C3A),
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/history-recite',
      pageBuilder: (context, state) =>
          _buildPage(const HistoryReciteHomePage(), state),
    ),
    GoRoute(
      path: '/challenge/history-recite/task/:pointId',
      pageBuilder: (context, state) => _buildPage(
        ReciteTaskPage(
            subjectId: 'history',
            pointId: int.parse(state.pathParameters['pointId']!)),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/history-recite/list',
      pageBuilder: (context, state) =>
          _buildPage(const HistoryReciteListPage(), state),
    ),
    GoRoute(
      path: '/challenge/politics-recite/reference',
      pageBuilder: (context, state) => _buildPage(
        const ReferenceGalleryPage(
          title: '政治复习资料',
          imageDirectory: 'politics_reference_pages',
          pageCount: 30,
          accentColor: Color(0xFF9C27B0),
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/politics-recite',
      pageBuilder: (context, state) =>
          _buildPage(const PoliticsReciteHomePage(), state),
    ),
    GoRoute(
      path: '/challenge/politics-recite/task/:pointId',
      pageBuilder: (context, state) => _buildPage(
        PoliticsReciteTaskPage(
            pointId: int.parse(state.pathParameters['pointId']!)),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/politics-recite/list',
      pageBuilder: (context, state) =>
          _buildPage(const PoliticsReciteListPage(), state),
    ),
    GoRoute(
      path: '/challenge/biology-recite/reference',
      pageBuilder: (context, state) => _buildPage(
        const ReferenceGalleryPage(
          title: '生物复习资料',
          imageDirectory: 'biology_reference_pages',
          pageCount: 25,
          accentColor: Color(0xFF2E7D32),
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/biology-recite',
      pageBuilder: (context, state) =>
          _buildPage(const BiologyReciteHomePage(), state),
    ),
    GoRoute(
      path: '/challenge/biology-recite/task/:pointId',
      pageBuilder: (context, state) => _buildPage(
        BiologyReciteTaskPage(
            pointId: int.parse(state.pathParameters['pointId']!)),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/biology-recite/list',
      pageBuilder: (context, state) =>
          _buildPage(const BiologyReciteListPage(), state),
    ),
    GoRoute(
      path: '/challenge/geography-recite/reference',
      pageBuilder: (context, state) => _buildPage(
        const ReferenceGalleryPage(
          title: '地理复习资料',
          imageDirectory: 'geography_reference_pages',
          pageCount: 71,
          accentColor: Color(0xFF2196F3),
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/geography-recite',
      pageBuilder: (context, state) =>
          _buildPage(const GeographyReciteHomePage(), state),
    ),
    GoRoute(
      path: '/challenge/geography-recite/task/:pointId',
      pageBuilder: (context, state) => _buildPage(
        GeographyReciteTaskPage(
            pointId: int.parse(state.pathParameters['pointId']!)),
        state,
      ),
    ),
    GoRoute(
      path: '/challenge/geography-recite/list',
      pageBuilder: (context, state) =>
          _buildPage(const GeographyReciteListPage(), state),
    ),
    GoRoute(
      path: '/knowledge/select',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          KnowledgeSelectPage(
            bookId: extra['bookId'] as String? ?? '',
            subjectId: extra['subjectId'] as String? ?? '',
            practiceType: extra['practiceType'] as String? ?? 'recite',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/knowledge/recite/:pointId',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          KnowledgeRecitePage(
            pointId: state.pathParameters['pointId']!,
            mode: extra['mode'] as String? ?? 'select',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/knowledge/dictation/:pointId',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          KnowledgeDictationPage(
            pointId: state.pathParameters['pointId']!,
            mode: extra['mode'] as String? ?? 'select',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/poem/grade',
      pageBuilder: (context, state) =>
          _buildPage(const PoemGradeSelectPage(), state),
    ),
    GoRoute(
      path: '/poem/home/:gradeId',
      pageBuilder: (context, state) => _buildPage(
        PoemHomePage(gradeId: state.pathParameters['gradeId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/poem/select',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          PoemSelectPage(
            gradeId: extra['gradeId'] as String? ?? '',
            semester: extra['semester'] as String? ?? '',
            practiceType: extra['practiceType'] as String? ?? 'dictation',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/poem/dictation/:poemId',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          PoemDictationPage(
            poemId: state.pathParameters['poemId']!,
            mode: extra['mode'] as String? ?? 'select',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/poem/recite/:poemId',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          PoemRecitePage(
            poemId: state.pathParameters['poemId']!,
            mode: extra['mode'] as String? ?? 'select',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/math-calc/grade',
      pageBuilder: (context, state) =>
          _buildPage(const MathCalcGradeSelectPage(), state),
    ),
    GoRoute(
      path: '/math-calc/practice/:grade',
      pageBuilder: (context, state) => _buildPage(
        MathCalcPracticePage(
          grade: state.pathParameters['grade']!,
        ),
        state,
      ),
    ),
    GoRoute(
      path: '/chat/:conversationId',
      pageBuilder: (context, state) => _buildPage(
        ChatDetailPage(conversationId: state.pathParameters['conversationId']!),
        state,
      ),
    ),
    // ===== 考试试炼 =====
    GoRoute(
      path: '/tasks',
      pageBuilder: (context, state) => _buildPage(const TaskPage(), state),
    ),
    GoRoute(
      path: '/analytics',
      pageBuilder: (context, state) => _buildPage(const AnalyticsPage(), state),
    ),
    GoRoute(
      path: '/exam',
      pageBuilder: (context, state) => _buildPage(const ExamHomePage(), state),
    ),
    GoRoute(
      path: '/exam/subject/:subjectId',
      pageBuilder: (context, state) => _buildPage(
        ExamSubjectPage(subjectId: state.pathParameters['subjectId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/exam/math-chapters',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          MathChapterSelectPage(
            gradeId: extra['gradeId'] as String? ?? '7',
            semester: extra['semester'] as String? ?? '上册',
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/exam/papers',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _buildPage(
          ExamPaperListPage(
            subjectId: extra['subjectId'] as String? ?? '',
            gradeId: extra['gradeId'] as String?,
            semester: extra['semester'] as String?,
          ),
          state,
        );
      },
    ),
    GoRoute(
      path: '/exam/practice/:paperId',
      pageBuilder: (context, state) => _buildPage(
        ExamPracticePage(paperId: state.pathParameters['paperId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/exam/result/:resultId',
      pageBuilder: (context, state) => _buildPage(
        ExamResultPage(resultId: state.pathParameters['resultId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/store',
      pageBuilder: (context, state) => _buildPage(const StorePage(), state),
    ),
    GoRoute(
      path: '/bank',
      pageBuilder: (context, state) => _buildPage(const BankPage(), state),
    ),
    GoRoute(
      path: '/loan',
      pageBuilder: (context, state) => _buildPage(const LoanPage(), state),
    ),
    GoRoute(
      path: '/withdraw',
      pageBuilder: (context, state) => _buildPage(const WithdrawPage(), state),
    ),
    GoRoute(
      path: '/wrong-questions',
      pageBuilder: (context, state) =>
          _buildPage(const WrongQuestionHomePage(), state),
    ),
    GoRoute(
      path: '/wrong-questions/list/:subjectId',
      pageBuilder: (context, state) => _buildPage(
        WrongQuestionListPage(subjectId: state.pathParameters['subjectId']!),
        state,
      ),
    ),
    GoRoute(
      path: '/wrong-questions/training/:sessionId',
      pageBuilder: (context, state) => _buildPage(
        WrongQuestionTrainingPage(
            sessionId: state.pathParameters['sessionId']!,
            subjectId: state.uri.queryParameters['subject']),
        state,
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => _buildPage(const SettingsPage(), state),
    ),
    GoRoute(
      path: '/game',
      pageBuilder: (context, state) =>
          _buildPage(const GameCenterPage(), state),
    ),
    GoRoute(
      path: '/game/dino-run',
      pageBuilder: (context, state) =>
          _buildPage(const DinoRunGamePage(), state),
    ),
  ],
);

Page _buildPage(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: Duration.zero,
  );
}
