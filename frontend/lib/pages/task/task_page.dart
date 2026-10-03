import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../models/task/ebbinghaus_task.dart';
import '../../models/task/task.dart';
import '../../services/api_client.dart';
import '../../services/coin_service.dart';
import '../../services/task/task_service.dart';
import '../../services/task/task_tracker.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/gradient_background.dart';
import 'widgets/ebbinghaus_task_card.dart';
import 'widgets/task_card.dart';
import 'widgets/weekly_task_card.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> with WidgetsBindingObserver {
  List<Task> _dailyTasks = [];
  List<Task> _weeklyTasks = [];
  List<EbbinghausTask> _ebbinghausTasks = [];
  bool _loading = true;

  // 打卡状态 — 多邻国
  bool _duolingoCheckedIn = false;
  String? _duolingoScreenshotUrl;
  int _duolingoRewardCoins = 3;
  bool _duolingoUploading = false;

  // 打卡状态 — 不背单词
  bool _beiwordsCheckedIn = false;
  String? _beiwordsScreenshotUrl;
  int _beiwordsRewardCoins = 3;
  bool _beiwordsUploading = false;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      // 先结算本分钟尚未上报的时长，再读取云端进度。
      await TaskTracker.I.flushStudyTime?.call();
      // 先发送积压事件
      await TaskTracker.I.flushPending();
      // 重发此前网络异常时积压的闯关/练习上报，避免后端漏记录导致通关/解锁判定异常
      await CoinService.I.flushBackfills();
      final data = await TaskService.I.getTodayTasks();
      if (!mounted) return;
      setState(() {
        _dailyTasks = (data['daily'] as List? ?? [])
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList();
        _weeklyTasks = (data['weekly'] as List? ?? [])
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList();
        _ebbinghausTasks = (data['ebbinghaus'] as List? ?? [])
            .map((e) => EbbinghausTask.fromJson(e as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
      _loadCheckin();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _loadCheckin() async {
    try {
      final response = await ApiClient.I.dio.get('/tasks/checkin/today');
      final data = response.data['data'] as Map<String, dynamic>;
      if (mounted) {
        final duo = data['duolingo'] as Map<String, dynamic>?;
        final bei = data['beiwords'] as Map<String, dynamic>?;
        setState(() {
          _duolingoCheckedIn = duo?['checkedIn'] as bool? ?? false;
          _duolingoScreenshotUrl = duo?['screenshotUrl'] as String?;
          _duolingoRewardCoins = (duo?['rewardCoins'] as num?)?.toInt() ?? 3;
          _beiwordsCheckedIn = bei?['checkedIn'] as bool? ?? false;
          _beiwordsScreenshotUrl = bei?['screenshotUrl'] as String?;
          _beiwordsRewardCoins = (bei?['rewardCoins'] as num?)?.toInt() ?? 3;
        });
      }
    } catch (_) {
      // 打卡状态加载失败不影响主页面
    }
  }

  Future<void> _doCheckin(String type) async {
    void Function(bool) setUploading;
    void Function(bool, String?, int) onDone;

    if (type == 'duolingo') {
      if (_duolingoCheckedIn || _duolingoUploading) return;
      setUploading = (v) => setState(() => _duolingoUploading = v);
      onDone = (checked, url, reward) {
        setState(() {
          _duolingoCheckedIn = checked;
          _duolingoScreenshotUrl = url;
          _duolingoRewardCoins = reward;
          _duolingoUploading = false;
        });
      };
    } else {
      if (_beiwordsCheckedIn || _beiwordsUploading) return;
      setUploading = (v) => setState(() => _beiwordsUploading = v);
      onDone = (checked, url, reward) {
        setState(() {
          _beiwordsCheckedIn = checked;
          _beiwordsScreenshotUrl = url;
          _beiwordsRewardCoins = reward;
          _beiwordsUploading = false;
        });
      };
    }

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (image == null) return;

      setUploading(true);

      final bytes = await image.readAsBytes();
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: image.name),
        'type': type,
      });

      final response = await ApiClient.I.dio.post(
        '/tasks/checkin/screenshot',
        data: formData,
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      final data = response.data['data'] as Map<String, dynamic>;

      if (mounted) {
        onDone(
          true,
          data['screenshotUrl'] as String?,
          (data['rewardCoins'] as num?)?.toInt() ?? 3,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('打卡成功！获得 ${data['rewardCoins']} 金币'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setUploading(false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('打卡失败: $e')),
        );
      }
    }
  }

  Future<void> _onTaskTap(Task task) async {
    if (task.isCompleted || !task.isAvailable) return;

    switch (task.taskType) {
      case 'lesson_learning':
        // 语文、英语直达视频课程；数学仍先选择年级。
        final lessonSubject = task.params?['subjectId'] as String?;
        await context.push(
          lessonSubject == 'chinese'
              ? '/challenge/chinese/videos'
              : lessonSubject == 'english'
                  ? '/challenge/english/videos'
              : lessonSubject == 'math'
                  ? '/challenge/subject/math/grade'
                  : '/challenge/course-subject',
        );
        break;
      case 'challenge':
        await context.push('/challenge/subject');
        break;
      case 'special_practice':
        if (task.params?['practiceType'] == 'math') {
          await context.push('/math-calc/grade');
        } else {
          await context.push('/poem/grade');
        }
        break;
      case 'mistake_replay':
      case 'poem_dictation':
      case 'poem_recite':
        if (task.taskType == 'mistake_replay') {
          await context.push('/wrong-questions');
        } else {
          await context.push('/poem/grade');
        }
        break;
      case 'math_calc':
        await context.push('/math-calc/grade');
        break;
      case 'wrong_question':
        await context.push('/wrong-questions');
        break;
      case 'duration':
      case 'accuracy':
      case 'correct_count':
      default:
        await context.push('/challenge/subject');
        break;
    }
    // 从任务执行页返回后刷新任务列表，避免已完成任务没有打勾
    _loadTasks();
  }

  Future<void> _onEbbinghausTap(EbbinghausTask task) async {
    if (task.completed) return;
    final routes = <String, String>{
      'history': '/challenge/history-recite',
      'geography': '/challenge/geography-recite',
      'biology': '/challenge/biology-recite',
      'politics': '/challenge/politics-recite',
    };
    final route = routes[task.subjectId];
    if (route == null) return;
    await context.push(route);
    if (mounted) _loadTasks();
  }

  Future<void> _onWeeklyTaskTap(Task task) async {
    if (task.isCompleted || !task.isAvailable || task.isLocked) return;
    final subjectId = task.subjectId;
    if (subjectId == null || subjectId.isEmpty) {
      await context.push('/exam');
    } else {
      await context.push('/exam/subject/$subjectId');
    }
    if (mounted) _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '任务中心',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadTasks,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildProgressHeader(),
                        const SizedBox(height: 16),
                        _buildSectionTitle('每日打卡', '完成外部学习记录，保持连续学习'),
                        const SizedBox(height: 12),
                        _buildTypeCheckinCard(
                          type: 'duolingo',
                          title: '每日多邻国打卡',
                          doneTitle: '多邻国已打卡',
                          subtitle: '上传多邻国学习截图',
                          icon: Icons.language,
                          isCheckedIn: _duolingoCheckedIn,
                          screenshotUrl: _duolingoScreenshotUrl,
                          rewardCoins: _duolingoRewardCoins,
                          isUploading: _duolingoUploading,
                          gradient: const [
                            Color(0xFF8B5CF6),
                            Color(0xFFA78BFA)
                          ],
                          doneGradient: const [
                            AppColors.success,
                            Color(0xFF34D399)
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildTypeCheckinCard(
                          type: 'beiwords',
                          title: '每日不背单词打卡',
                          doneTitle: '不背单词已打卡',
                          subtitle: '上传不背单词学习截图',
                          icon: Icons.menu_book_rounded,
                          isCheckedIn: _beiwordsCheckedIn,
                          screenshotUrl: _beiwordsScreenshotUrl,
                          rewardCoins: _beiwordsRewardCoins,
                          isUploading: _beiwordsUploading,
                          gradient: const [
                            Color(0xFF3B82F6),
                            Color(0xFF60A5FA)
                          ],
                          doneGradient: const [
                            AppColors.success,
                            Color(0xFF34D399)
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildDailySection(),
                        const SizedBox(height: 24),
                        _buildWeeklySection(),
                        const SizedBox(height: 24),
                        _buildEbbinghausSection(),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    final dailyAvailable = _dailyTasks.where((t) => t.isAvailable).length;
    final dailyCompleted =
        _dailyTasks.where((t) => t.isAvailable && t.isCompleted).length;
    final dailySlots = _dailyTasks.length;
    final dailyUnavailable = dailySlots - dailyAvailable;
    final dailyTotal = dailyAvailable;
    final dailyRatio = dailyTotal > 0 ? dailyCompleted / dailyTotal : 0.0;
    final weeklyTask = _weeklyTasks.isEmpty ? null : _weeklyTasks.first;
    final weeklyCompleted = weeklyTask?.isCompleted == true ? 1 : 0;
    final weeklyAvailable = weeklyTask?.isAvailable == true ? 1 : 0;
    final ebbinghausCompleted =
        _ebbinghausTasks.where((t) => t.completed).length;
    final ebbinghausTotal = _ebbinghausTasks.length;
    final ebbinghausRatio =
        ebbinghausTotal > 0 ? ebbinghausCompleted / ebbinghausTotal : 0.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '今日学习进度',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '每日任务 $dailyCompleted/$dailyTotal',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: dailyRatio,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              dailyUnavailable > 0 ? '$dailyUnavailable 个槽位今日免做' : '三个槽位都已安排',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.78), fontSize: 11),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                '每周试炼',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                weeklyAvailable == 0 ? '待解锁' : '$weeklyCompleted/1',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: weeklyCompleted.toDouble(),
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFFDE68A)),
              minHeight: 7,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                '艾宾浩斯四科必做',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '$ebbinghausCompleted/$ebbinghausTotal',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ebbinghausRatio,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFBBF7D0)),
              minHeight: 7,
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '历史 · 地理 · 生物 · 政治',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.78), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeCheckinCard({
    required String type,
    required String title,
    required String doneTitle,
    required String subtitle,
    required IconData icon,
    required bool isCheckedIn,
    required String? screenshotUrl,
    required int rewardCoins,
    required bool isUploading,
    required List<Color> gradient,
    required List<Color> doneGradient,
  }) {
    final isDone = isCheckedIn;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: isDone
            ? LinearGradient(
                colors: doneGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDone ? AppColors.success : gradient[0]).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(
              isDone ? Icons.check_circle_rounded : icon,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDone ? doneTitle : title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      size: 14,
                      color: Colors.amber.shade200,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '+$rewardCoins 金币',
                      style: TextStyle(
                        color: Colors.amber.shade200,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (!isDone) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (isDone && screenshotUrl != null)
            GestureDetector(
              onTap: () => _showCheckinPreview(screenshotUrl),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    // 后端返回的 screenshotUrl 已带 /api 前缀，而 apiBase 也以 /api
                    // 结尾，直接拼接会变成 /api/api/... 导致图片永远 404
                    image: NetworkImage(
                      _checkinImageUrl(screenshotUrl),
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            )
          else if (!isDone)
            GestureDetector(
              onTap: () => _doCheckin(type),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: isUploading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        '去打卡',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  /// 后端返回的打卡截图 URL 已带 /api 前缀，apiBase 本身也以 /api 结尾，
  /// 直接拼接会出现 /api/api/file/...，图片加载必然 404，这里去掉重复前缀。
  static String _checkinImageUrl(String screenshotUrl) {
    if (screenshotUrl.startsWith('/api/')) {
      return AppConfig.apiBase + screenshotUrl.substring(4);
    }
    return AppConfig.apiBase + screenshotUrl;
  }

  void _showCheckinPreview(String screenshotUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                _checkinImageUrl(screenshotUrl),
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  width: 200,
                  height: 200,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image, size: 48),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('关闭', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('每日任务', '今日学习 · 专项练习 · 复盘巩固'),
        const SizedBox(height: 14),
        if (_dailyTasks.isEmpty)
          _buildEmptyState('今日任务正在准备中，请下拉刷新')
        else
          ..._dailyTasks.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskCard(
                  task: task,
                  onTap: task.isAvailable && !task.isCompleted
                      ? () => _onTaskTap(task)
                      : null,
                ),
              )),
      ],
    );
  }

  Widget _buildEbbinghausSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('艾宾浩斯任务', '历史、地理、生物、政治均为必做科目'),
        const SizedBox(height: 14),
        if (_ebbinghausTasks.isEmpty)
          _buildEmptyState('艾宾浩斯任务暂时没有数据，请下拉刷新')
        else
          ..._ebbinghausTasks.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: EbbinghausTaskCard(
                  task: task,
                  onTap: () => _onEbbinghausTap(task),
                ),
              )),
      ],
    );
  }

  Widget _buildWeeklySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('每周试炼', '每周完成一次指定科目考试，独立获得奖励'),
        const SizedBox(height: 14),
        if (_weeklyTasks.isEmpty)
          _buildEmptyState('本周试炼正在准备中，请下拉刷新')
        else
          ..._weeklyTasks.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: WeeklyTaskCard(
                  task: task,
                  onTap: task.isAvailable && !task.isCompleted && !task.isLocked
                      ? () => _onWeeklyTaskTap(task)
                      : null,
                ),
              )),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textGrey.withOpacity(0.85),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.textGrey,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
