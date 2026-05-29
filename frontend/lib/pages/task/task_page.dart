import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../models/task/task.dart';
import '../../services/api_client.dart';
import '../../services/chat_service.dart';
import '../../services/task/task_service.dart';
import '../../services/task/task_tracker.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/gradient_background.dart';
import 'widgets/task_card.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> with WidgetsBindingObserver {
  List<Task> _dailyTasks = [];
  List<Task> _weeklyTasks = [];
  bool _loading = true;
  String? _error;

  // 打卡状态
  bool _checkinCheckedIn = false;
  String? _checkinScreenshotUrl;
  int _checkinRewardCoins = 3;
  bool _checkinUploading = false;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      // 先发送积压事件
      await TaskTracker.I.flushPending();
      final data = await TaskService.I.getTodayTasks();
      setState(() {
        _dailyTasks = (data['daily'] as List)
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList();
        _weeklyTasks = (data['weekly'] as List)
            .map((e) => Task.fromJson(e as Map<String, dynamic>))
            .toList();
        _loading = false;
        _error = null;
      });
      _loadCheckin();
    } catch (e) {
      setState(() {
        _loading = false;
        _error = '加载失败: $e';
      });
    }
  }

  Future<void> _loadCheckin() async {
    try {
      final response = await ApiClient.I.dio.get('/tasks/checkin/today');
      final data = response.data['data'] as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          _checkinCheckedIn = data['checkedIn'] as bool? ?? false;
          _checkinScreenshotUrl = data['screenshotUrl'] as String?;
          _checkinRewardCoins = (data['rewardCoins'] as num?)?.toInt() ?? 3;
        });
      }
    } catch (_) {
      // 打卡状态加载失败不影响主页面
    }
  }

  Future<void> _doScreenshotCheckin() async {
    if (_checkinCheckedIn || _checkinUploading) return;

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (image == null) return;

      setState(() => _checkinUploading = true);

      final bytes = await image.readAsBytes();
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: image.name),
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
        setState(() {
          _checkinCheckedIn = true;
          _checkinScreenshotUrl = data['screenshotUrl'] as String?;
          _checkinRewardCoins = (data['rewardCoins'] as num?)?.toInt() ?? _checkinRewardCoins;
          _checkinUploading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('打卡成功！获得 ${data['rewardCoins']} 金币'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _checkinUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('打卡失败: $e')),
        );
      }
    }
  }

  void _onTaskTap(Task task) {
    if (task.isCompleted) return;

    switch (task.taskType) {
      case 'challenge':
      case 'random_module':
        context.push('/challenge/grade');
        break;
      case 'poem_dictation':
      case 'poem_recite':
      case 'poem_random_recite':
      case 'poem_random_dictation':
        context.push('/poem/grade');
        break;
      case 'math_calc':
        context.push('/math-calc/grade');
        break;
      case 'knowledge_recite':
      case 'knowledge_dictation':
      case 'knowledge_random_recite':
      case 'knowledge_random_dictation':
        context.push('/knowledge/subjects');
        break;
      case 'ai_chat':
        _startAiChat();
        break;
      case 'weekly_exam':
        context.push('/exam');
        break;
      case 'wrong_question':
        context.push('/wrong-questions');
        break;
      case 'duration':
      case 'accuracy':
      case 'correct_count':
      default:
        // 这类任务需要在任意学习模块中完成，默认跳转到学习闯关
        context.push('/challenge/grade');
        break;
    }
  }

  Future<void> _startAiChat() async {
    try {
      final conv = await ChatService.I.createConversation();
      if (mounted) context.push('/chat/${conv.conversationId}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('创建对话失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          '每日任务',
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
                        _buildCheckinCard(),
                        const SizedBox(height: 24),
                        _buildDailySection(),
                        const SizedBox(height: 24),
                        if (_weeklyTasks.isNotEmpty) _buildWeeklySection(),
                        if (_weeklyTasks.isNotEmpty) const SizedBox(height: 24),
                        _buildLimitedSection(),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    final completed = _dailyTasks.where((t) => t.isCompleted).length;
    final total = _dailyTasks.length;
    final ratio = total > 0 ? completed / total : 0.0;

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
                '今日进度',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '$completed/$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckinCard() {
    final isDone = _checkinCheckedIn;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: isDone
            ? const LinearGradient(
                colors: [AppColors.success, Color(0xFF34D399)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDone ? AppColors.success : const Color(0xFF8B5CF6))
                .withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // 左侧图标
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(
              isDone ? Icons.check_circle_rounded : Icons.camera_alt_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          // 中间内容
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDone ? '今日已打卡' : '每日截图打卡',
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
                      '+$_checkinRewardCoins 金币',
                      style: TextStyle(
                        color: Colors.amber.shade200,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (!isDone) ...[
                      const SizedBox(width: 8),
                      Text(
                        '上传截图即可完成',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // 右侧按钮
          if (isDone && _checkinScreenshotUrl != null)
            GestureDetector(
              onTap: () => _showCheckinPreview(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(
                      AppConfig.apiBase + _checkinScreenshotUrl!,
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            )
          else if (!isDone)
            GestureDetector(
              onTap: _doScreenshotCheckin,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: _checkinUploading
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

  void _showCheckinPreview() {
    if (_checkinScreenshotUrl == null) return;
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
                AppConfig.apiBase + _checkinScreenshotUrl!,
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
        _buildSectionTitle('每日任务', '每天3个，完成领取奖励'),
        const SizedBox(height: 14),
        if (_dailyTasks.isEmpty)
          _buildEmptyState('暂无每日任务')
        else
          ..._dailyTasks.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskCard(
                  task: task,
                  onTap: () => _onTaskTap(task),
                ),
              )),
      ],
    );
  }

  Widget _buildWeeklySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('每周试炼', '每周一刷新'),
        const SizedBox(height: 14),
        if (_weeklyTasks.isEmpty)
          _buildEmptyState('请先解锁考试试炼后开启每周任务')
        else
          ..._weeklyTasks.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TaskCard(
                  task: task,
                  onTap: () => _onTaskTap(task),
                ),
              )),
      ],
    );
  }

  Widget _buildLimitedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('限时任务', '特殊活动'),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.greyLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.lock_clock,
                  color: AppColors.greyDisabled,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '限时挑战',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '即将开放，敬请期待~',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
          Icon(
            Icons.info_outline,
            color: AppColors.textGrey,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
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
