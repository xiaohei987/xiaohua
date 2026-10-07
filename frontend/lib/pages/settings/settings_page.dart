import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../models/loan.dart';
import '../../models/user.dart';
import '../../models/withdraw_request.dart';
import '../../services/api_client.dart';
import '../../services/app_update_service.dart';
import '../../services/coin_service.dart';
import '../../services/keyboard_settings.dart';
import '../../services/loan_service.dart';
import '../../services/unlock_service.dart';
import '../../services/token_storage.dart';
import '../../services/withdraw_service.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/app_update_dialog.dart';
import '../../widgets/coin_display.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/user_avatar.dart';
import 'admin_anti_cheat_card.dart';

/// 设置页面 — 普通用户：设置头像 / 用户名 / 退出账号
/// 管理员额外显示：金币奖励配置
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with TickerProviderStateMixin {
  User? _user;
  bool _isAdmin = false;
  bool _viewAsNormal = false;
  bool _loading = true;
  bool _saving = false;
  bool _updatingAvatar = false;
  bool _updatingRealName = false;
  bool _checkingUpdate = false;
  String _currentVersion = '';
  bool _settingUserCoins = false;
  bool _loadingUsers = false;
  String? _selectedUsername;
  List<Map<String, dynamic>> _users = [];

  // 任务测试工具
  bool _refreshingTasks = false;
  bool _loadingTaskUsers = false;
  List<Map<String, dynamic>> _taskUsers = [];
  int? _selectedTaskUserId;

  // 输入法设置
  InputMode _defaultInputMode = InputMode.pinyin;
  Sensitivity _sensitivity = Sensitivity.medium;
  bool _vibration = false;
  bool _wordInput = false;
  bool _useCustomKeyboard = false;

  // 学生端 — 我的通知人
  bool _loadingMyNotifier = false;
  int _myNotifierCount = 0;
  List<String> _myNotifierList = [];

  // 企业微信通知人配置
  bool _loadingNotifierConfig = false;
  List<Map<String, dynamic>> _notifierUsers = [];
  bool _sendingTestMessage = false;
  int? _testMessageUserId;
  bool _loadingTestUsers = false;
  List<Map<String, dynamic>> _testUsers = [];
  // 行内编辑
  int? _editingStudentId;
  List<String> _editNotifierChips = [];
  int? _savingStudentId;
  // 批量设置
  List<String> _batchNotifierChips = [];
  final Set<int> _batchSelectedIds = {};
  bool _showBatchSection = false;

  // 可用通知人列表（含管理员/老师）
  bool _loadingAvailableNotifiers = false;
  List<Map<String, dynamic>> _availableNotifiers = [];

  // 企业微信全局配置
  bool _loadingWeComSettings = false;
  bool _savingWeComSettings = false;
  final _weComCorpIdCtrl = TextEditingController();
  final _weComAgentIdCtrl = TextEditingController();
  final _weComSecretCtrl = TextEditingController();

  // 提现配置（兑换比例 / 超时）
  bool _loadingWithdrawSettings = false;
  bool _savingWithdrawSettings = false;
  final _withdrawRateCtrl = TextEditingController();
  final _withdrawTimeoutCtrl = TextEditingController();

  // 提现与借款确认（管理员补单）
  bool _loadingAdminWithdraws = false;
  bool _loadingAdminLoans = false;
  List<WithdrawRequest> _adminWithdraws = [];
  List<Loan> _adminLoans = [];
  int? _markingWithdrawId;
  int? _markingLoanId;

  // AI 文本/图片模型配置
  bool _loadingAiSettings = false;
  bool _savingAiSettings = false;
  final _aiEndpointCtrl = TextEditingController();
  final _aiModelCtrl = TextEditingController();
  final _aiApiKeyCtrl = TextEditingController();
  final _aiImageEndpointCtrl = TextEditingController();
  final _aiImageModelCtrl = TextEditingController();
  final _aiImageApiKeyCtrl = TextEditingController();

  late AnimationController _animCtl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final _setCoinsCtrl = TextEditingController();
  // 四科背诵复习阶梯：一个逗号分隔的输入框，加载时由 rounds+interval_N 拼出，保存时拆回整型键
  final _reciteIntervalsCtrl = TextEditingController(text: '3,8,20');
  // 轮数上限与后端 ReciteSchedule.MAX_ROUNDS 一致，调整上限需两端同步
  static const _maxReciteRounds = 12;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, TextEditingController> _bankControllers = {};
  final Map<String, TextEditingController> _storeControllers = {};
  final Map<String, String> _storeLabels = {
    'store_double_coins_price': '双倍金币卡价格（金币）',
    'store_double_coins_duration_minutes': '双倍金币卡有效时长（分钟）',
    'store_hint_pack_price': '提示道具包价格（金币）',
    'store_hint_pack_quantity': '提示道具包每次购买数量（张）',
  };
  bool _savingStore = false;
  // 配置项默认值（数据库无记录时的兜底，未列出的默认 '60'）
  static const Map<String, String> _settingDefaults = {
    'task_daily_reward': '2',
    'task_ebbinghaus_reward': '2',
    'math_calc_grade_7_default_open': '1',
    'math_calc_grade_8_default_open': '0',
    'math_calc_grade_9_default_open': '0',
  };
  final Map<String, String> _labels = {
    'task_ebbinghaus_reward': '艾宾浩斯任务完成奖励',
    'challenge_first_reward': '闯关首次完成奖励',
    'practice_reward': '练习达标每次奖励',
    'practice_daily_limit': '练习每日金币上限',
    'task_daily_reward': '每日任务完成奖励',
    'checkin_screenshot_reward': '每日截图打卡奖励金币',
    'exam_reward': '考试试炼达标奖励',
    'exam_accuracy_threshold': '考试达标正确率阈值(%)',
    'math_calc_accuracy_threshold': '数学计算达标正确率阈值(%)',
    'math_calc_grade_7_default_open': '数学计算七年级默认开放(1=开,0=按闯关解锁)',
    'math_calc_grade_8_default_open': '数学计算八年级默认开放(1=开,0=按闯关解锁)',
    'math_calc_grade_9_default_open': '数学计算九年级默认开放(1=开,0=按闯关解锁)',
    'challenge_accuracy_threshold': '闯关达标正确率阈值(%)',
    'practice_accuracy_threshold': '练习达标正确率阈值(%)',
    'wrong_training_reward': '错题训练达标奖励金币',
    'wrong_training_accuracy_threshold': '错题训练达标正确率阈值(%)',
    'recite_select_reward': '知识点背诵-选择背诵奖励',
    'recite_random_reward': '知识点背诵-随机背诵奖励',
    'recite_accuracy_threshold': '知识点背诵达标正确率阈值(%)',
    'poem_recite_accuracy_threshold': '古诗背诵达标正确率阈值(%)',
    'poem_dictation_accuracy_threshold': '古诗默写达标正确率阈值(%)',
    'sentence_display_seconds': '句子显示时长(秒)',
    'knowledge_recite_daily_new': '四科背诵每日新学量(条)（历史/地理/政治/生物共用）',
    'knowledge_recite_fill_threshold': '四科背诵填空达标正确率阈值(%)(四科共用)',
    'knowledge_recite_recite_threshold': '四科背诵背诵达标正确率阈值(%)(四科共用)',
    'knowledge_recite_dictation_threshold': '四科背诵默写达标正确率阈值(%)(四科共用)',
  };
  final Map<String, String> _bankLabels = {
    'bank_current_weekly_rate': '活期存款周利率',
    'bank_fixed_weekly_rate': '定期存款周利率',
  };
  bool _savingBank = false;
  final Map<String, TextEditingController> _loanControllers = {};
  final Map<String, String> _loanLabels = {
    'loan_weekly_rate': '贷款周利率（0.02=2%）',
    'loan_terms': '贷款期限选项（天，逗号分隔）',
    'loan_initial_credit_limit': '初始信用额度（元）',
    'loan_credit_increase_rate': '按时还清提额比例（0.2=20%，小数进一取整）',
    'loan_overdue_credit_penalty': '逾期降额（元）',
    'loan_penalty_daily_rate': '逾期日罚息率（0.005=0.5%/天）',
    'loan_disburse_timeout_hours': '放款超时（小时）',
    'loan_max_credit_limit': '信用额度上限（元）',
    'loan_withdraw_ban_enabled': '逾期还清后提现惩罚期（1=开 0=关）',
  };
  bool _savingLoan = false;

  final List<_AvatarOption> _avatarOptions = [
    const _AvatarOption(color: Color(0xFF6366F1), icon: Icons.person),
    const _AvatarOption(color: Color(0xFFEC4899), icon: Icons.face),
    const _AvatarOption(
        color: Color(0xFF10B981), icon: Icons.sentiment_satisfied),
    const _AvatarOption(color: Color(0xFFF59E0B), icon: Icons.emoji_emotions),
    const _AvatarOption(color: Color(0xFF3B82F6), icon: Icons.smart_toy),
    const _AvatarOption(color: Color(0xFF8B5CF6), icon: Icons.star),
  ];

  List<_ConfigGroup> get _configGroups => const [
        _ConfigGroup(
          title: '闯关与练习',
          icon: Icons.school_rounded,
          color: AppColors.primary,
          keys: [
            'challenge_first_reward',
            'practice_reward',
            'practice_daily_limit',
            'math_calc_accuracy_threshold',
            'math_calc_grade_7_default_open',
            'math_calc_grade_8_default_open',
            'math_calc_grade_9_default_open',
            'challenge_accuracy_threshold'
          ],
        ),
        _ConfigGroup(
          title: '任务奖励',
          icon: Icons.task_alt_rounded,
          color: AppColors.subjectEnglish,
          keys: [
            'task_daily_reward',
            'task_ebbinghaus_reward',
            'checkin_screenshot_reward',
          ],
        ),
        _ConfigGroup(
          title: '考试试炼',
          icon: Icons.assignment_turned_in_rounded,
          color: AppColors.subjectHistory,
          keys: ['exam_reward', 'exam_accuracy_threshold'],
        ),
        _ConfigGroup(
          title: '错题训练',
          icon: Icons.psychology_alt_rounded,
          color: Color(0xFFE65100),
          keys: ['wrong_training_reward', 'wrong_training_accuracy_threshold'],
        ),
        _ConfigGroup(
          title: '背诵与默写',
          icon: Icons.auto_stories_rounded,
          color: AppColors.typeRecitation,
          keys: [
            'practice_accuracy_threshold',
            'recite_select_reward',
            'recite_random_reward',
            'recite_accuracy_threshold',
            'poem_recite_accuracy_threshold',
            'poem_dictation_accuracy_threshold',
            'sentence_display_seconds',
            'knowledge_recite_daily_new',
            'knowledge_recite_fill_threshold',
            'knowledge_recite_recite_threshold',
            'knowledge_recite_dictation_threshold',
          ],
        ),
      ];

  @override
  void initState() {
    super.initState();
    _animCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtl, curve: Curves.easeOutCubic));
    _loadUser();
  }

  @override
  void dispose() {
    _animCtl.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final c in _bankControllers.values) {
      c.dispose();
    }
    for (final c in _storeControllers.values) {
      c.dispose();
    }
    for (final c in _loanControllers.values) {
      c.dispose();
    }
    _setCoinsCtrl.dispose();
    _reciteIntervalsCtrl.dispose();
    _weComCorpIdCtrl.dispose();
    _weComAgentIdCtrl.dispose();
    _weComSecretCtrl.dispose();
    _withdrawRateCtrl.dispose();
    _withdrawTimeoutCtrl.dispose();
    _aiEndpointCtrl.dispose();
    _aiModelCtrl.dispose();
    _aiApiKeyCtrl.dispose();
    _aiImageEndpointCtrl.dispose();
    _aiImageModelCtrl.dispose();
    _aiImageApiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final m = await TokenStorage.I.readUser();
    final viewAsNormal = await UnlockService.I.isViewAsNormal();
    final pkgInfo = await PackageInfo.fromPlatform();
    // 加载输入法设置
    final ks = KeyboardSettings.I;
    if (m != null && mounted) {
      final user = User.fromJson(m);
      setState(() {
        _user = user;
        _isAdmin = user.role == 'admin';
        _viewAsNormal = viewAsNormal;
        _loading = false;
        _currentVersion = 'v${pkgInfo.version}(${pkgInfo.buildNumber})';
        _defaultInputMode = ks.defaultMode;
        _sensitivity = ks.sensitivity;
        _vibration = ks.vibration;
        _wordInput = ks.wordInput;
        _useCustomKeyboard = ks.useCustomKeyboard;
      });
      if (_isAdmin) {
        _loadSettings();
        _loadBankSettings();
        _loadStoreSettings();
        _loadUsers();
        _loadTaskUsers();
        _loadNotifierConfig();
        _loadAvailableNotifiers();
        _loadTestUsers();
        _loadWeComSettings();
        _loadWithdrawSettings();
        _loadLoanSettings();
        _loadAiSettings();
        _loadAdminWithdrawals();
        _loadAdminLoans();
      } else {
        _loadMyNotifier();
      }
      _refreshCoins();
      _animCtl.forward();
    } else {
      setState(() {
        _loading = false;
        _currentVersion = 'v${pkgInfo.version}(${pkgInfo.buildNumber})';
        _defaultInputMode = ks.defaultMode;
        _sensitivity = ks.sensitivity;
        _vibration = ks.vibration;
        _wordInput = ks.wordInput;
        _useCustomKeyboard = ks.useCustomKeyboard;
      });
      _animCtl.forward();
    }
  }

  /// 头部金币显示登录时的快照，管理员改过金币后会对不上，
  /// 这里用实时余额接口刷新（失败则保留本地快照）
  Future<void> _refreshCoins() async {
    final u = _user;
    if (u == null) return;
    try {
      final balance = await CoinService.I.getBalance();
      if (mounted && _user?.id == u.id && _user!.coins != balance) {
        setState(() {
          _user = User(
            id: u.id,
            username: u.username,
            phone: u.phone,
            realName: u.realName,
            role: u.role,
            avatar: u.avatar,
            grade: u.grade,
            status: u.status,
            coins: balance,
          );
        });
      }
    } catch (_) {
      // 网络失败时静默保留本地快照
    }
  }

  /// 替换 map 中的控制器时先释放旧实例，避免重新加载配置时泄漏
  void _replaceController(Map<String, TextEditingController> map, String key,
      TextEditingController fresh) {
    map[key]?.dispose();
    map[key] = fresh;
  }

  Future<void> _loadSettings() async {
    // 先给所有配置项填入默认值，防止新 key 在数据库无记录时控制器为 null
    for (final key in _labels.keys) {
      if (!_controllers.containsKey(key)) {
        _controllers[key] =
            TextEditingController(text: _settingDefaults[key] ?? '60');
      }
    }
    try {
      final response = await ApiClient.I.dio.get('/admin/coin-settings');
      final data = response.data['data'] as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          for (final entry in data.entries) {
            _replaceController(
              _controllers,
              entry.key,
              TextEditingController(
                text: (entry.value as num).toInt().toString(),
              ),
            );
          }
          _syncReciteIntervalsCtrl(data);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载配置失败: $e')),
        );
      }
    }
  }

  Future<void> _loadBankSettings() async {
    try {
      final response = await ApiClient.I.dio.get('/admin/bank-settings');
      final data = response.data['data'] as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          for (final entry in data.entries) {
            _replaceController(
              _bankControllers,
              entry.key,
              TextEditingController(text: entry.value.toString()),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载银行配置失败: $e')),
        );
      }
    }
  }

  Future<void> _saveBankSettings() async {
    setState(() => _savingBank = true);
    try {
      final settings = <String, String>{};
      for (final entry in _bankControllers.entries) {
        final text = entry.value.text.trim();
        if (text.isEmpty) {
          throw FormatException('${_bankLabels[entry.key]} 不能为空');
        }
        final value = double.tryParse(text);
        if (value == null || value < 0) {
          throw FormatException('${_bankLabels[entry.key]} 必须为非负数');
        }
        settings[entry.key] = text;
      }

      await ApiClient.I.dio.post('/admin/bank-settings', data: settings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('银行利率保存成功'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingBank = false);
    }
  }

  Future<void> _loadLoanSettings() async {
    const defaults = <String, String>{
      'loan_weekly_rate': '0.02',
      'loan_terms': '7,14,30',
      'loan_initial_credit_limit': '100',
      'loan_credit_increase_rate': '0.2',
      'loan_overdue_credit_penalty': '30',
      'loan_penalty_daily_rate': '0.005',
      'loan_disburse_timeout_hours': '24',
      'loan_max_credit_limit': '500',
      'loan_withdraw_ban_enabled': '1',
    };
    for (final entry in defaults.entries) {
      if (!_loanControllers.containsKey(entry.key)) {
        _loanControllers[entry.key] = TextEditingController(text: entry.value);
      }
    }
    try {
      final response = await ApiClient.I.dio.get('/admin/loan-settings');
      final data = response.data['data'] as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          for (final entry in data.entries) {
            _replaceController(
              _loanControllers,
              entry.key,
              TextEditingController(text: entry.value.toString()),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载贷款配置失败: $e')),
        );
      }
    }
  }

  Future<void> _saveLoanSettings() async {
    setState(() => _savingLoan = true);
    try {
      final settings = <String, String>{};
      for (final entry in _loanControllers.entries) {
        final text = entry.value.text.trim();
        if (text.isEmpty) {
          throw FormatException('${_loanLabels[entry.key]} 不能为空');
        }
        // loan_terms 为逗号分隔整数列表、loan_withdraw_ban_enabled 为 0/1，单独放行
        if (entry.key != 'loan_terms' &&
            entry.key != 'loan_withdraw_ban_enabled') {
          final value = double.tryParse(text);
          if (value == null || value < 0) {
            throw FormatException('${_loanLabels[entry.key]} 必须为非负数');
          }
        }
        settings[entry.key] = text;
      }
      await ApiClient.I.dio.post('/admin/loan-settings', data: settings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('贷款配置保存成功'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingLoan = false);
    }
  }

  Future<void> _loadStoreSettings() async {
    try {
      final response = await ApiClient.I.dio.get('/admin/store-settings');
      final data = response.data['data'] as Map<String, dynamic>;
      if (mounted) {
        setState(() {
          for (final entry in data.entries) {
            _replaceController(
              _storeControllers,
              entry.key,
              TextEditingController(text: entry.value.toString()),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载商店配置失败: $e')),
        );
      }
    }
  }

  Future<void> _saveStoreSettings() async {
    setState(() => _savingStore = true);
    try {
      final settings = <String, String>{};
      for (final entry in _storeControllers.entries) {
        final text = entry.value.text.trim();
        if (text.isEmpty) {
          throw FormatException('${_storeLabels[entry.key]} 不能为空');
        }
        final value = int.tryParse(text);
        if (value == null || value < 0) {
          throw FormatException('${_storeLabels[entry.key]} 必须为非负整数');
        }
        settings[entry.key] = text;
      }

      await ApiClient.I.dio.post('/admin/store-settings', data: settings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('商店配置保存成功'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStore = false);
    }
  }

  Future<void> _loadUsers() async {
    setState(() => _loadingUsers = true);
    try {
      final response = await ApiClient.I.dio.get('/admin/coin-settings/users');
      final list = response.data['data'] as List<dynamic>;
      if (mounted) {
        setState(() {
          _users = list.cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载用户列表失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingUsers = false);
    }
  }

  // ── 管理员任务测试工具 ──────────────────────────

  Future<void> _loadTaskUsers() async {
    setState(() => _loadingTaskUsers = true);
    try {
      final response = await ApiClient.I.dio.get('/admin/coin-settings/users');
      final list = (response.data['data'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          [];
      if (!mounted) return;
      setState(() {
        _taskUsers = list.where((u) => u['role'] != 'teacher').toList();
        _loadingTaskUsers = false;
        if (_taskUsers.isNotEmpty && _selectedTaskUserId == null) {
          _selectedTaskUserId = _taskUsers[0]['id'] as int;
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadingTaskUsers = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('加载用户列表失败: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _refreshUserTasks() async {
    if (_selectedTaskUserId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('请先选择用户'), backgroundColor: AppColors.error),
        );
      }
      return;
    }
    setState(() => _refreshingTasks = true);
    try {
      await ApiClient.I.dio.post('/admin/tasks/refresh/$_selectedTaskUserId');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ 任务已刷新，重新生成成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('刷新失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _refreshingTasks = false);
    }
  }

  // ── 企业微信通知人配置 ────────────────────────────

  Future<void> _loadNotifierConfig() async {
    setState(() => _loadingNotifierConfig = true);
    try {
      final response = await ApiClient.I.dio.get('/admin/users/wecom/notifier');
      final list = (response.data['data'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          [];
      if (!mounted) return;
      setState(() {
        // 显示所有用户（含学生/管理员/老师），按通知人数降序排列（有通知人的排在前面）
        _notifierUsers = list.toList()
          ..sort((a, b) {
            final aCount = _notifierCount(a['wecomNotifier'] as String?);
            final bCount = _notifierCount(b['wecomNotifier'] as String?);
            return bCount.compareTo(aCount);
          });
        _loadingNotifierConfig = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadingNotifierConfig = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('加载通知人配置失败: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  /// 加载测试用户列表
  Future<void> _loadTestUsers() async {
    setState(() => _loadingTestUsers = true);
    try {
      final response = await ApiClient.I.dio.get('/admin/coin-settings/users');
      final list = (response.data['data'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          [];
      if (!mounted) return;
      setState(() {
        _testUsers = list;
        _loadingTestUsers = false;
        if (_testUsers.isNotEmpty && _testMessageUserId == null) {
          _testMessageUserId = _testUsers[0]['id'] as int;
        }
      });
    } catch (e) {
      if (mounted) setState(() => _loadingTestUsers = false);
    }
  }

  /// 发送测试消息到企业微信
  Future<void> _sendTestMessage() async {
    setState(() => _sendingTestMessage = true);
    try {
      if (_testMessageUserId != null) {
        await ApiClient.I.dio
            .get('/admin/users/wecom/test/$_testMessageUserId');
      } else {
        await ApiClient.I.dio.post('/admin/users/wecom/test');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ 测试消息已发送，请查看企业微信'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('发送失败: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _sendingTestMessage = false);
    }
  }

  // ── 企业微信全局配置 ────────────────────────────

  /// 加载企业微信全局配置
  Future<void> _loadWeComSettings() async {
    setState(() => _loadingWeComSettings = true);
    try {
      final response = await ApiClient.I.dio.get('/admin/wecom/settings');
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null && mounted) {
        _weComCorpIdCtrl.text = data['corp_id'] ?? '';
        _weComAgentIdCtrl.text = data['agent_id'] ?? '';
        _weComSecretCtrl.text = data['secret'] ?? '';
      }
    } catch (e) {
      // 静默失败，非关键功能
    } finally {
      if (mounted) setState(() => _loadingWeComSettings = false);
    }
  }

  /// 保存企业微信全局配置
  Future<void> _saveWeComSettings() async {
    setState(() => _savingWeComSettings = true);
    try {
      await ApiClient.I.dio.put('/admin/wecom/settings', data: {
        'corp_id': _weComCorpIdCtrl.text.trim(),
        'agent_id': _weComAgentIdCtrl.text.trim(),
        'secret': _weComSecretCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ 企业微信配置保存成功'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _savingWeComSettings = false);
    }
  }

  // ── AI 文本/图片模型配置 ─────────────────────────

  Future<void> _loadAiSettings() async {
    if (mounted) setState(() => _loadingAiSettings = true);
    try {
      final response = await ApiClient.I.dio.get('/admin/ai-settings');
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null && mounted) {
        _aiEndpointCtrl.text = (data['endpoint'] ?? '').toString();
        _aiModelCtrl.text = (data['model'] ?? '').toString();
        _aiApiKeyCtrl.text = (data['apiKey'] ?? '').toString();
        _aiImageEndpointCtrl.text = (data['imageEndpoint'] ?? '').toString();
        _aiImageModelCtrl.text = (data['imageModel'] ?? '').toString();
        _aiImageApiKeyCtrl.text = (data['imageApiKey'] ?? '').toString();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载 AI 配置失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingAiSettings = false);
    }
  }

  Future<void> _saveAiSettings() async {
    final endpoint = _aiEndpointCtrl.text.trim();
    final model = _aiModelCtrl.text.trim();
    final imageEndpoint = _aiImageEndpointCtrl.text.trim();
    final imageModel = _aiImageModelCtrl.text.trim();
    if (endpoint.isEmpty ||
        model.isEmpty ||
        imageEndpoint.isEmpty ||
        imageModel.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI 接口地址和模型名称不能为空')),
      );
      return;
    }
    setState(() => _savingAiSettings = true);
    try {
      await ApiClient.I.dio.put('/admin/ai-settings', data: {
        'endpoint': endpoint,
        'model': model,
        'apiKey': _aiApiKeyCtrl.text.trim(),
        'imageEndpoint': imageEndpoint,
        'imageModel': imageModel,
        'imageApiKey': _aiImageApiKeyCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ AI 配置保存成功，密钥已加密保存'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadAiSettings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存 AI 配置失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingAiSettings = false);
    }
  }

  // ── 提现配置 ──────────────────────────────────────
  /// 加载提现配置（兑换比例 / 超时）
  Future<void> _loadWithdrawSettings() async {
    setState(() => _loadingWithdrawSettings = true);
    try {
      final response = await ApiClient.I.dio.get('/admin/withdraw/settings');
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null && mounted) {
        _withdrawRateCtrl.text =
            (data['withdraw_coin_rate'] ?? '10').toString();
        _withdrawTimeoutCtrl.text =
            (data['withdraw_timeout_hours'] ?? '12').toString();
      }
    } catch (e) {
      // 静默失败，非关键
    } finally {
      if (mounted) setState(() => _loadingWithdrawSettings = false);
    }
  }

  /// 保存提现配置
  Future<void> _saveWithdrawSettings() async {
    final rate = num.tryParse(_withdrawRateCtrl.text.trim());
    final timeout = num.tryParse(_withdrawTimeoutCtrl.text.trim());
    if (rate == null || rate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('兑换比例必须为正数'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (timeout == null || timeout <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('超时时间必须为正数'), backgroundColor: AppColors.error),
      );
      return;
    }
    setState(() => _savingWithdrawSettings = true);
    try {
      await ApiClient.I.dio.put('/admin/withdraw/settings', data: {
        'withdraw_coin_rate': _withdrawRateCtrl.text.trim(),
        'withdraw_timeout_hours': _withdrawTimeoutCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('✅ 提现配置保存成功'), backgroundColor: AppColors.success),
        );
        _loadWithdrawSettings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _savingWithdrawSettings = false);
    }
  }

  /// 提现配置卡片
  Widget _buildWithdrawConfigCard() {
    const color = Color(0xFFE67E22);
    return _ClayCard(
      shadowColor: color.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.account_balance_wallet_rounded,
                    size: 20, color: color),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '金币兑换比例与提现超时时间',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loadingWithdrawSettings)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5)),
              ),
            )
          else ...[
            _buildWeComTextField('金币兑换比例（多少金币=1元）', _withdrawRateCtrl, color,
                isNumber: true, hint: '默认 10'),
            const SizedBox(height: 10),
            _buildWeComTextField('提现超时（小时）', _withdrawTimeoutCtrl, color,
                isNumber: true, hint: '默认 12'),
          ],
        ],
      ),
    );
  }

  // ── 提现与借款确认（管理员补单） ─────────────────────

  /// 加载待确认的提现申请
  Future<void> _loadAdminWithdrawals() async {
    setState(() => _loadingAdminWithdraws = true);
    try {
      final data = await WithdrawService.I
          .adminListRequests(status: 'pending', size: 50);
      if (mounted) {
        setState(() {
          _adminWithdraws = data['list'] as List<WithdrawRequest>;
          _loadingAdminWithdraws = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingAdminWithdraws = false);
    }
  }

  /// 加载待放款的借款申请
  Future<void> _loadAdminLoans() async {
    setState(() => _loadingAdminLoans = true);
    try {
      final data =
          await LoanService.I.adminListLoans(status: 'pending', size: 50);
      if (mounted) {
        setState(() {
          _adminLoans = data['list'] as List<Loan>;
          _loadingAdminLoans = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingAdminLoans = false);
    }
  }

  /// 确认提现已到账
  Future<void> _confirmWithdrawPaid(WithdrawRequest req) async {
    final pay = req.payableAmount.toStringAsFixed(2);
    final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFFFDFBF7),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('确认提现到账',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            content:
                Text('请确认已向 ${req.displayName} 完成 ¥$pay 付款。确认后该提现将被标记为已到账。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('取消',
                    style: TextStyle(color: AppColors.textGrey)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white),
                child: const Text('确认到账'),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok || req.id == null) return;
    setState(() => _markingWithdrawId = req.id);
    try {
      await WithdrawService.I.adminMarkPaid(req.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('✅ 已确认 ${req.displayName} 的提现到账'),
              backgroundColor: AppColors.success),
        );
      }
      _loadAdminWithdrawals();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('确认失败: ${describeError(e)}'),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _markingWithdrawId = null);
    }
  }

  /// 确认借款放款（放款后立即计息并生成分期）
  Future<void> _confirmLoanDisbursed(Loan loan) async {
    final amount = loan.principal.toStringAsFixed(2);
    final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFFFDFBF7),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('确认借款放款',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            content: Text(
                '请确认已向 ${loan.displayName} 放款 ¥$amount。确认后将立即开始计息并生成分期还款计划。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('取消',
                    style: TextStyle(color: AppColors.textGrey)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white),
                child: const Text('确认放款'),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok || loan.id == null) return;
    setState(() => _markingLoanId = loan.id);
    try {
      await LoanService.I.adminMarkDisbursed(loan.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('✅ 已确认 ${loan.displayName} 的借款放款'),
              backgroundColor: AppColors.success),
        );
      }
      _loadAdminLoans();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('确认失败: ${describeError(e)}'),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _markingLoanId = null);
    }
  }

  String _fmtAdminTime(DateTime? t) {
    if (t == null) return '--';
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
  }

  /// 后端图片路径 /api/file/download/xxx → 完整 URL（去重 baseUrl 的 /api）
  String _imgUrl(String path) {
    final p = path.startsWith('/api/') ? path.substring(4) : path;
    return '${AppConfig.apiBase}$p';
  }

  /// 点击放大查看收款码
  void _showQrcodePreview(String name, String? url) {
    if (url == null || url.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(_imgUrl(url),
                    width: 240, height: 240, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('关闭',
                    style: TextStyle(color: AppColors.textGrey)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 待确认列表行头部（标题 + 笔数 + 刷新）
  Widget _buildApprovalCardHeader(
      Color color, IconData icon, String title, int count,
      {required bool loading, required VoidCallback onRefresh}) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            count > 0 ? '$title（$count 笔）' : title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark),
          ),
        ),
        if (loading)
          const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2))
        else
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                size: 20, color: AppColors.textGrey),
            onPressed: onRefresh,
          ),
      ],
    );
  }

  /// 空态提示
  Widget _buildApprovalEmpty(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Text(text,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
      ),
    );
  }

  /// 收款码缩略图（点击放大）
  Widget _buildQrcodeThumb(String name, String? url, Color color) {
    final has = url != null && url.isNotEmpty;
    return GestureDetector(
      onTap: has ? () => _showQrcodePreview(name, url) : null,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.greyLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.greyBorder),
        ),
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        child: has
            ? Image.network(_imgUrl(url),
                fit: BoxFit.cover,
                width: 44,
                height: 44,
                errorBuilder: (_, __, ___) => Icon(Icons.qr_code_2_rounded,
                    size: 22, color: color.withOpacity(0.6)))
            : Icon(Icons.qr_code_2_rounded,
                size: 22, color: color.withOpacity(0.6)),
      ),
    );
  }

  /// 提现申请确认卡片
  Widget _buildWithdrawApprovalCard() {
    const color = Color(0xFFE67E22);
    return _ClayCard(
      shadowColor: color.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildApprovalCardHeader(
              color, Icons.payments_rounded, '待确认提现申请', _adminWithdraws.length,
              loading: _loadingAdminWithdraws,
              onRefresh: _loadAdminWithdrawals),
          if (_loadingAdminWithdraws && _adminWithdraws.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                  child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5))),
            )
          else if (_adminWithdraws.isEmpty)
            _buildApprovalEmpty('暂无待确认的提现申请')
          else
            ..._adminWithdraws.map((req) => Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.greyBorder),
                  ),
                  child: Row(
                    children: [
                      _buildQrcodeThumb(req.displayName, req.qrcodeUrl, color),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(req.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark)),
                            const SizedBox(height: 2),
                            Text(
                              '${req.coinAmount} 金币 → ¥${req.payableAmount.toStringAsFixed(2)} · ${req.channelLabel}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textGrey),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '申请 ${_fmtAdminTime(req.createdAt)} · 超时 ${_fmtAdminTime(req.expireAt)}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SmallActionButton(
                        icon: Icons.check_circle_outline,
                        label: '确认到账',
                        color: AppColors.success,
                        isLoading: _markingWithdrawId == req.id,
                        onTap: () => _confirmWithdrawPaid(req),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  /// 借款申请确认卡片
  Widget _buildLoanApprovalCard() {
    const color = Color(0xFF3D5C40);
    return _ClayCard(
      shadowColor: color.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildApprovalCardHeader(color, Icons.account_balance_rounded,
              '待放款借款申请', _adminLoans.length,
              loading: _loadingAdminLoans, onRefresh: _loadAdminLoans),
          if (_loadingAdminLoans && _adminLoans.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                  child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5))),
            )
          else if (_adminLoans.isEmpty)
            _buildApprovalEmpty('暂无待放款的借款申请')
          else
            ..._adminLoans.map((loan) => Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.greyBorder),
                  ),
                  child: Row(
                    children: [
                      _buildQrcodeThumb(
                          loan.displayName, loan.qrcodeUrl, color),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(loan.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark)),
                            const SizedBox(height: 2),
                            Text(
                              '¥${loan.principal.toStringAsFixed(2)} · ${loan.termDays}天 · 周利率${(loan.weeklyRate * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textGrey),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '申请 ${_fmtAdminTime(loan.appliedAt)} · 超时 ${_fmtAdminTime(loan.disburseExpireAt)}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SmallActionButton(
                        icon: Icons.check_circle_outline,
                        label: '确认放款',
                        color: AppColors.success,
                        isLoading: _markingLoanId == loan.id,
                        onTap: () => _confirmLoanDisbursed(loan),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  /// 加载所有有 wecom_userid 的用户（含管理员/老师）
  Future<void> _loadAvailableNotifiers() async {
    setState(() => _loadingAvailableNotifiers = true);
    try {
      final response =
          await ApiClient.I.dio.get('/admin/users/wecom/available-notifiers');
      final list = (response.data['data'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          [];
      if (mounted) {
        setState(() {
          _availableNotifiers = list;
          _loadingAvailableNotifiers = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingAvailableNotifiers = false);
      }
    }
  }

  /// 计算通知人数量（按 | 拆分）
  int _notifierCount(String? notifier) {
    if (notifier == null || notifier.trim().isEmpty) return 0;
    return notifier.split('|').length;
  }

  /// 获取通知人列表（拆分 | 分隔的字符串）
  List<String> _notifierList(String? notifier) {
    if (notifier == null || notifier.trim().isEmpty) return [];
    return notifier.split('|').where((n) => n.trim().isNotEmpty).toList();
  }

  /// 角色标签 badge
  Widget _buildRoleBadge(String role) {
    final isAdmin = role == 'admin';
    final isTeacher = role == 'teacher';
    final label = isAdmin ? '管理员' : (isTeacher ? '老师' : '学生');
    final color = isAdmin
        ? AppColors.error
        : (isTeacher ? AppColors.subjectEnglish : AppColors.primary);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style:
            TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  // 学生端 — 我的通知人
  Future<void> _loadMyNotifier() async {
    setState(() => _loadingMyNotifier = true);
    try {
      final response = await ApiClient.I.dio.get('/user/wecom/notifier');
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null && mounted) {
        setState(() {
          _myNotifierCount = (data['notifierCount'] as num?)?.toInt() ?? 0;
          _myNotifierList = (data['notifierList'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];
        });
      }
    } catch (e) {
      // 非关键 UI，静默失败
    } finally {
      if (mounted) setState(() => _loadingMyNotifier = false);
    }
  }

  // ── 行内编辑 ──────────────────────────────────────

  /// 保存单个学生的通知人
  Future<void> _saveSingleNotifier(int userId, String notifier) async {
    if (notifier.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('请输入企业微信 UserID'), backgroundColor: AppColors.error),
      );
      return;
    }
    setState(() => _savingStudentId = userId);
    try {
      await ApiClient.I.dio.put(
        '/admin/users/wecom/$userId/notifier',
        data: {'wecomNotifier': notifier.trim()},
      );
      await _loadNotifierConfig();
      if (!mounted) return;
      setState(() => _editingStudentId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('✅ 通知人设置成功'), backgroundColor: AppColors.success),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStudentId = null);
    }
  }

  /// 清除单个学生的通知人
  Future<void> _clearSingleNotifier(int userId) async {
    setState(() => _savingStudentId = userId);
    try {
      await ApiClient.I.dio.delete('/admin/users/wecom/$userId/notifier');
      await _loadNotifierConfig();
      if (!mounted) return;
      setState(() => _editingStudentId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('✅ 已清除通知人'), backgroundColor: AppColors.success),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('清除失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStudentId = null);
    }
  }

  // ── 批量设置 ──────────────────────────────────────

  /// 批量设置通知人
  Future<void> _batchSetNotifier() async {
    final notifier = _batchNotifierChips.join('|').trim();
    if (notifier.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('请输入企业微信 UserID'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_batchSelectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('请至少选择一个用户'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _savingStudentId = -1); // -1 表示批量保存中
    final count = _batchSelectedIds.length;
    try {
      for (final userId in _batchSelectedIds) {
        await ApiClient.I.dio.put(
          '/admin/users/wecom/$userId/notifier',
          data: {'wecomNotifier': notifier},
        );
      }
      await _loadNotifierConfig();
      if (!mounted) return;
      _batchNotifierChips = [];
      _batchSelectedIds.clear();
      setState(() => _showBatchSection = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ 已为 $count 名学生设置通知人'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('批量设置失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStudentId = null);
    }
  }

  /// 批量清除通知人
  Future<void> _batchClearNotifier() async {
    if (_batchSelectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('请至少选择一个用户'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _savingStudentId = -2); // -2 表示批量清除中
    int successCount = 0;
    final failedNames = <String>[];
    try {
      for (final userId in _batchSelectedIds) {
        try {
          await ApiClient.I.dio.delete('/admin/users/wecom/$userId/notifier');
          successCount++;
        } catch (e) {
          // 单个失败不中断，但收集失败的用户名用于提示
          final u = _notifierUsers.firstWhere(
            (x) => x['userId'] == userId,
            orElse: () => <String, dynamic>{
              'userId': userId,
              'realName': null,
              'username': null
            },
          );
          failedNames.add((u['realName'] as String?)?.isNotEmpty == true
              ? u['realName'] as String
              : (u['username'] as String?) ?? '用户$userId');
        }
      }
      await _loadNotifierConfig();
      if (!mounted) return;
      _batchNotifierChips = [];
      _batchSelectedIds.clear();
      setState(() => _showBatchSection = false);
      if (mounted) {
        final msg = failedNames.isEmpty
            ? '✅ 已清除 $successCount 名用户的通知人'
            : '已清除 $successCount 名，失败 ${failedNames.length} 名：${failedNames.join('、')}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor:
                failedNames.isEmpty ? AppColors.success : AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('批量清除失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStudentId = null);
    }
  }

  /// 由 rounds + interval_1..N 整型键拼出阶梯输入框文本。
  /// 与后端解析口径一致：缺失/非法的轮间隔按默认补（第 1~3 轮 3/8/20，之后 30），
  /// 轮数缺失或越界时保持默认 3,8,20（后端同样整体回退默认阶梯）。
  void _syncReciteIntervalsCtrl(Map<String, dynamic> data) {
    final rounds = data['knowledge_recite_rounds'];
    if (rounds is! num) return;
    final n = rounds.toInt();
    if (n < 1 || n > _maxReciteRounds) return;
    const defaults = [3, 8, 20];
    final parts = List.generate(n, (i) {
      final v = data['knowledge_recite_interval_${i + 1}'];
      final def = i < defaults.length ? defaults[i] : 30;
      final day = v is num && v.toInt() >= 1 ? v.toInt() : def;
      return day.toString();
    });
    _reciteIntervalsCtrl.text = parts.join(',');
  }

  Future<void> _saveSettings() async {
    setState(() => _saving = true);
    try {
      final settings = <String, int>{};
      for (final entry in _controllers.entries) {
        final value = int.tryParse(entry.value.text.trim()) ?? 0;
        if (value < 0) {
          throw FormatException('${_labels[entry.key]} 不能为负数');
        }
        settings[entry.key] = value;
      }
      _expandReciteIntervals(settings);

      await ApiClient.I.dio.post('/admin/coin-settings', data: settings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('配置保存成功'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 把阶梯输入框（如 3,8,20）拆成 rounds + interval_N 整型键；非法输入抛 FormatException。
  void _expandReciteIntervals(Map<String, int> settings) {
    final parts = _reciteIntervalsCtrl.text
        .split(RegExp(r'[，,\s]+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty || parts.length > _maxReciteRounds) {
      throw const FormatException(
          '四科背诵复习阶梯需为 1~$_maxReciteRounds 个逗号分隔的天数，如 3,8,20');
    }
    final days = parts.map((s) => int.tryParse(s)).toList();
    if (days.any((d) => d == null || d < 1)) {
      throw const FormatException('四科背诵复习阶梯的天数必须都是不小于 1 的整数');
    }
    settings['knowledge_recite_rounds'] = days.length;
    for (var i = 0; i < days.length; i++) {
      settings['knowledge_recite_interval_${i + 1}'] = days[i]!;
    }
  }

  Future<void> _setUserCoins(String action) async {
    final username = _selectedUsername;
    final coinsText = _setCoinsCtrl.text.trim();
    if (username == null || username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择目标账号')),
      );
      return;
    }
    final coins = int.tryParse(coinsText);
    if (coins == null || coins < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('金币数量必须为非负整数')),
      );
      return;
    }

    setState(() => _settingUserCoins = true);
    try {
      final response = await ApiClient.I.dio.post(
        '/admin/coin-settings/user-coins',
        data: {'username': username, 'coins': coins, 'action': action},
      );
      if (mounted) {
        final newBalance = ((response.data['data'] as num?) ?? 0).toInt();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${action == 'add' ? '给予金币成功' : '修改金币成功'}，当前余额：$newBalance',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        setState(() => _selectedUsername = null);
        _setCoinsCtrl.clear();
        _loadUsers();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('操作失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _settingUserCoins = false);
    }
  }

  Future<void> _updateAvatar(String avatar) async {
    setState(() => _updatingAvatar = true);
    try {
      final response =
          await ApiClient.I.dio.put('/auth/avatar', data: {'avatar': avatar});
      final user = User.fromJson(response.data['data'] as Map<String, dynamic>);
      await TokenStorage.I.writeUser(user.toJson());
      if (mounted) {
        setState(() => _user = user);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('头像更换成功'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('更换失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingAvatar = false);
    }
  }

  void _showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFFFDFBF7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '选择头像',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: _avatarOptions.map((opt) {
                final isSelected = _user?.avatar == opt.color.value.toString();
                return _AvatarPickerItem(
                  option: opt,
                  isSelected: isSelected,
                  onTap: () {
                    Navigator.pop(ctx);
                    _updateAvatar(opt.color.value.toString());
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.grey.shade200, thickness: 1),
            const SizedBox(height: 16),
            _ClayButton(
              onTap: () {
                Navigator.pop(ctx);
                _pickCustomAvatar();
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_rounded,
                      color: AppColors.primary, size: 22),
                  SizedBox(width: 10),
                  Text(
                    '从相册选择',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCustomAvatar() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (image == null) return;

      setState(() => _updatingAvatar = true);

      final bytes = await image.readAsBytes();
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: image.name),
      });

      final response = await ApiClient.I.dio.post(
        '/file/upload',
        data: formData,
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      final url = response.data['data'] as String;

      await _updateAvatar(url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('上传失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingAvatar = false);
    }
  }

  Future<void> _checkForUpdate() async {
    if (AppUpdateService.I.dialogShowing) return;
    setState(() => _checkingUpdate = true);
    try {
      final updateInfo = await AppUpdateService.I.checkUpdate();
      if (!mounted) return;
      if (AppUpdateService.I.dialogShowing) return;

      if (updateInfo != null) {
        AppUpdateService.I.dialogShowing = true;
        await showAppUpdateDialog(
          context,
          versionName: updateInfo.versionName,
          changelog: updateInfo.changelog,
          forceUpdate: updateInfo.forceUpdate,
          onDownload: (onProgress) => AppUpdateService.I.downloadApk(
            updateInfo.downloadUrl,
            onProgress: onProgress,
          ),
          onInstall: (filePath) => AppUpdateService.I.installApk(filePath),
        );
        AppUpdateService.I.dialogShowing = false;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已是最新版本'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('检查更新失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  Future<void> _logout() async {
    await TokenStorage.I.clear();
    if (mounted) context.go('/login');
  }

  void _showRealNameDialog() {
    final controller = TextEditingController(text: _user?.realName ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFDFBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '修改名字',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: InputDecoration(
            hintText: '输入你的名字',
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('取消', style: TextStyle(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              Navigator.pop(ctx);
              _updateRealName(name);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text('确定'),
          ),
        ],
      ),
      // 对话框无论以何种方式关闭都要释放控制器
    ).whenComplete(controller.dispose);
  }

  Future<void> _updateRealName(String realName) async {
    if (realName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('名字不能为空')),
      );
      return;
    }
    if (realName == _user?.realName) return;

    setState(() => _updatingRealName = true);
    try {
      final response = await ApiClient.I.dio
          .put('/auth/profile', data: {'realName': realName});
      final user = User.fromJson(response.data['data'] as Map<String, dynamic>);
      await TokenStorage.I.writeUser(user.toJson());
      if (mounted) {
        setState(() => _user = user);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('名字修改成功'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('修改失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingRealName = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('设置',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 5),
      body: GradientBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildUserCard(),
                              const SizedBox(height: 24),
                              _buildSectionTitle('个人设置', '管理你的账号信息'),
                              const SizedBox(height: 12),
                              _SettingsTile(
                                icon: Icons.account_circle_outlined,
                                iconColor: AppColors.primary,
                                title: '头像',
                                subtitle: '点击更换头像',
                                trailing: _updatingAvatar
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : UserAvatar(
                                        user: _user, size: 40, circular: true),
                                onTap: _showAvatarPicker,
                              ),
                              const SizedBox(height: 12),
                              _SettingsTile(
                                icon: Icons.badge_outlined,
                                iconColor: AppColors.primary,
                                title: '名字',
                                subtitle: _user?.realName ?? '点击设置名字',
                                trailing: _updatingRealName
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : Icon(Icons.chevron_right_rounded,
                                        size: 20, color: Colors.grey.shade400),
                                onTap: _showRealNameDialog,
                              ),
                              const SizedBox(height: 12),
                              _SettingsTile(
                                icon: Icons.system_update_outlined,
                                iconColor: AppColors.primary,
                                title: '检查更新',
                                subtitle: '当前版本 $_currentVersion',
                                trailing: _checkingUpdate
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : Icon(Icons.chevron_right_rounded,
                                        size: 20, color: Colors.grey.shade400),
                                onTap: _checkForUpdate,
                              ),
                              const SizedBox(height: 24),
                              _buildSectionTitle('输入法设置', '自定义键盘偏好'),
                              const SizedBox(height: 12),
                              _buildKeyboardSettingsCard(),
                              const SizedBox(height: 24),
                              if (_isAdmin) ...[
                                _buildSectionTitle('调试', '以普通用户视角查看各功能'),
                                const SizedBox(height: 12),
                                _buildViewAsNormalCard(),
                                const SizedBox(height: 24),
                              ],
                              if (!_isAdmin || _viewAsNormal) ...[
                                _buildSectionTitle('企业微信', '查看我的通知人信息'),
                                const SizedBox(height: 12),
                                _buildMyNotifierCard(),
                                const SizedBox(height: 24),
                              ],
                              if (_isAdmin && !_viewAsNormal) ...[
                                _buildSectionTitle('系统管理', '分组管理各模块参数'),
                                const SizedBox(height: 12),
                                _buildAdminConfigGroups(),
                                const SizedBox(height: 16),
                                _AdminPrimaryButton(
                                  label: '保存全部配置',
                                  loading: _saving,
                                  onPressed: _saveSettings,
                                ),
                                const SizedBox(height: 20),
                                _buildBankConfigCard(),
                                const SizedBox(height: 12),
                                _AdminPrimaryButton(
                                  label: '保存银行利率',
                                  loading: _savingBank,
                                  onPressed: _saveBankSettings,
                                ),
                                const SizedBox(height: 20),
                                _buildStoreConfigCard(),
                                const SizedBox(height: 12),
                                _AdminPrimaryButton(
                                  label: '保存商店配置',
                                  loading: _savingStore,
                                  onPressed: _saveStoreSettings,
                                ),
                                const SizedBox(height: 20),
                                _buildSectionTitle('提现配置', '金币兑换比例与超时时间'),
                                const SizedBox(height: 12),
                                _buildWithdrawConfigCard(),
                                const SizedBox(height: 12),
                                _AdminPrimaryButton(
                                  label: '保存提现配置',
                                  loading: _savingWithdrawSettings,
                                  onPressed: _saveWithdrawSettings,
                                ),
                                const SizedBox(height: 20),
                                _buildSectionTitle('贷款配置', '借款利率、期限、信用额度与逾期惩罚'),
                                const SizedBox(height: 12),
                                _buildLoanConfigCard(),
                                const SizedBox(height: 12),
                                _AdminPrimaryButton(
                                  label: '保存贷款配置',
                                  loading: _savingLoan,
                                  onPressed: _saveLoanSettings,
                                ),
                                const SizedBox(height: 24),
                                _buildSectionTitle(
                                    '提现与借款确认', '手动确认用户申请的提现到账与借款放款'),
                                const SizedBox(height: 12),
                                _buildWithdrawApprovalCard(),
                                const SizedBox(height: 12),
                                _buildLoanApprovalCard(),
                                const SizedBox(height: 20),
                                _buildSectionTitle('AI 模型配置',
                                    '配置 DeepSeek 文本模型和 gpt-image-2 图片模型'),
                                const SizedBox(height: 12),
                                _buildAiConfigCard(),
                                const SizedBox(height: 24),
                                _buildSectionTitle('用户金币管理', '给予或修改用户金币'),
                                const SizedBox(height: 12),
                                _buildUserCoinsField(),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _AdminPrimaryButton(
                                        label: '给予金币',
                                        loading: _settingUserCoins,
                                        backgroundColor: AppColors.success,
                                        onPressed: () => _setUserCoins('add'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _AdminPrimaryButton(
                                        label: '修改金币',
                                        loading: _settingUserCoins,
                                        backgroundColor: AppColors.secondary,
                                        onPressed: () => _setUserCoins('set'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                _buildSectionTitle('任务测试工具', '刷新或更换任务，方便测试通知'),
                                const SizedBox(height: 12),
                                _buildTaskTestCard(),
                                const SizedBox(height: 24),
                                _buildSectionTitle(
                                    '企业微信应用配置', '配置企业微信自建应用的凭证和全局接收人'),
                                const SizedBox(height: 12),
                                _buildWeComConfigCard(),
                                const SizedBox(height: 24),
                                _buildSectionTitle(
                                    '企业微信通知', '为学生指定通知人，接收任务完成报告'),
                                const SizedBox(height: 12),
                                _buildNotifierConfigCard(),
                                const SizedBox(height: 24),
                                _buildSectionTitle(
                                    '防作弊监考', '设置违规上限，并为学生或管理员测试账号指定监考人'),
                                const SizedBox(height: 12),
                                const AdminAntiCheatCard(),
                                const SizedBox(height: 24),
                              ],
                              _buildSectionTitle('账号', '退出当前登录'),
                              const SizedBox(height: 12),
                              _SettingsTile(
                                icon: Icons.logout_rounded,
                                iconColor: AppColors.error,
                                title: '退出登录',
                                subtitle: '',
                                trailing: Icon(Icons.chevron_right_rounded,
                                    size: 20, color: Colors.grey.shade400),
                                onTap: _logout,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  // ── Hero Banner 用户卡片 ─────────────────────────────
  Widget _buildUserCard() {
    final user = _user;
    final name = user?.displayName ?? '同学';
    final role = user?.role ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.secondary, AppColors.secondaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.13), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppColors.secondaryDark.withOpacity(0.10),
            blurRadius: 3,
            offset: const Offset(0, 16),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 1,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 装饰圆形
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          // 内容
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.35), width: 2),
                ),
                child: UserAvatar(user: _user, size: 56, circular: true),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.10)),
                      ),
                      child: Text(
                        _roleLabel(role),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (user != null)
                CoinDisplay(
                  coins: user.coins,
                  color: Colors.amber.shade300,
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _roleLabel(String role) {
    return switch (role) {
      'admin' => '管理员',
      'teacher' => '老师',
      'student' => '学生',
      _ => role,
    };
  }

  // ── Section Title（支持副标题） ─────────────────────────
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
                letterSpacing: 0.6,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textGrey.withOpacity(0.85),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ── 输入法设置卡片 ──────────────────────────────────────
  Widget _buildKeyboardSettingsCard() {
    const kbColor = Color(0xFF6366F1);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: kbColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 1.5,
            offset: Offset(0, -1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: kbColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.keyboard_alt_outlined,
                    size: 18, color: kbColor),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '输入法偏好',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '自定义键盘设置',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 系统/自定义键盘
          _buildKeyboardSettingRow(
            label: '使用自定义键盘',
            child: Switch(
              value: _useCustomKeyboard,
              activeColor: kbColor,
              onChanged: (v) {
                setState(() => _useCustomKeyboard = v);
                KeyboardSettings.I.useCustomKeyboard = v;
              },
            ),
          ),
          const SizedBox(height: 12),
          // 默认输入模式
          _buildKeyboardSettingRow(
            label: '默认输入模式',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: InputMode.defaultOptions.map((mode) {
                final selected = _defaultInputMode == mode;
                return GestureDetector(
                  onTap: () {
                    setState(() => _defaultInputMode = mode);
                    KeyboardSettings.I.defaultMode = mode;
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    margin: const EdgeInsets.only(left: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? kbColor.withOpacity(0.12)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: selected
                          ? Border.all(
                              color: kbColor.withOpacity(0.4), width: 1.5)
                          : null,
                    ),
                    child: Text(
                      mode.settingsLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? kbColor : AppColors.textGrey,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // 手写识别灵敏度
          _buildKeyboardSettingRow(
            label: '手写灵敏度',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: Sensitivity.values.map((s) {
                final selected = _sensitivity == s;
                return GestureDetector(
                  onTap: () {
                    setState(() => _sensitivity = s);
                    KeyboardSettings.I.sensitivity = s;
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    margin: const EdgeInsets.only(left: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? kbColor.withOpacity(0.12)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: selected
                          ? Border.all(
                              color: kbColor.withOpacity(0.4), width: 1.5)
                          : null,
                    ),
                    child: Text(
                      s.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? kbColor : AppColors.textGrey,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // 按键振动反馈
          _buildKeyboardSettingRow(
            label: '按键振动反馈',
            child: Switch(
              value: _vibration,
              activeColor: kbColor,
              onChanged: (v) {
                setState(() => _vibration = v);
                KeyboardSettings.I.vibration = v;
              },
            ),
          ),
          const SizedBox(height: 12),
          // 允许词组输入
          _buildKeyboardSettingRow(
            label: '允许词组输入',
            child: Switch(
              value: _wordInput,
              activeColor: kbColor,
              onChanged: (v) {
                setState(() => _wordInput = v);
                KeyboardSettings.I.wordInput = v;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboardSettingRow(
      {required String label, required Widget child}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
        ),
        child,
      ],
    );
  }

  // ── 管理员配置分组折叠面板 ─────────────────────────────
  Widget _buildAdminConfigGroups() {
    return Column(
      children: _configGroups.map((group) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border:
                  Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: group.color.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
                const BoxShadow(
                  color: AppColors.innerHighlight,
                  blurRadius: 1.5,
                  offset: Offset(0, -1),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ExpansionTile(
                initiallyExpanded: false,
                tilePadding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                backgroundColor: Colors.transparent,
                collapsedBackgroundColor: Colors.transparent,
                shape: const Border(),
                collapsedShape: const Border(),
                iconColor: group.color,
                collapsedIconColor: AppColors.textGrey,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: group.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(group.icon, size: 18, color: group.color),
                ),
                title: Text(
                  group.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                subtitle: Text(
                  '${group.keys.length} 项配置',
                  style:
                      const TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
                children: [
                  ...group.keys.map((key) => _buildConfigRow(key, group.color)),
                  // 用稳定 key 锚定而非分组标题文案，改名不会静默丢行
                  if (group.keys.contains('knowledge_recite_daily_new'))
                    _buildReciteIntervalsRow(group.color),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildConfigRow(String key, Color accentColor) {
    final controller = _controllers[key];
    final label = _labels[key]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: controller != null
                ? TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 6),
                      filled: true,
                      fillColor: accentColor.withOpacity(0.06),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      isDense: true,
                    ),
                  )
                : const SizedBox(
                    height: 34,
                    child: Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// 复习阶梯输入行：一个逗号分隔的天数输入框（如 3,8,20），比普通整型键宽
  Widget _buildReciteIntervalsRow(Color accentColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              '四科背诵复习阶梯(天,逗号分隔,1~$_maxReciteRounds轮)(四科共用)',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 130,
            child: TextField(
              controller: _reciteIntervalsCtrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                filled: true,
                fillColor: accentColor.withOpacity(0.06),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 银行利率配置卡片 ─────────────────────────────────
  Widget _buildBankConfigCard() {
    const bankColor = Color(0xFF2E8B57);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: bankColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 1.5,
            offset: Offset(0, -1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bankColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.account_balance_rounded,
                    size: 18, color: bankColor),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '银行利率',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '2 项配置',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._bankLabels.entries.map((entry) {
            final controller = _bankControllers[entry.key];
            final hint = entry.key == 'bank_current_weekly_rate'
                ? '默认 0.001'
                : '默认 0.01';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          hint,
                          style: TextStyle(
                              fontSize: 10, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 90,
                    child: controller != null
                        ? TextField(
                            controller: controller,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: bankColor,
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 6),
                              filled: true,
                              fillColor: bankColor.withOpacity(0.06),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              isDense: true,
                            ),
                          )
                        : const SizedBox(
                            height: 34,
                            child: Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 贷款配置卡片 ─────────────────────────────────────
  Widget _buildLoanConfigCard() {
    const loanColor = Color(0xFF7B5EA7);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: loanColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 1.5,
            offset: Offset(0, -1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: loanColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.credit_score_rounded,
                    size: 18, color: loanColor),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '贷款配置',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '9 项配置',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            '初始信用额度仅对尚未借款、未产生提额/降额记录的用户生效；其余配置对新借款实时生效。',
            style: TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 12),
          ..._loanLabels.entries.map((entry) {
            final controller = _loanControllers[entry.key];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 110,
                    child: controller != null
                        ? TextField(
                            controller: controller,
                            keyboardType: entry.key == 'loan_terms'
                                ? TextInputType.text
                                : const TextInputType.numberWithOptions(
                                    decimal: true),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: loanColor,
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 6),
                              filled: true,
                              fillColor: loanColor.withOpacity(0.06),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              isDense: true,
                            ),
                          )
                        : const SizedBox(
                            height: 34,
                            child: Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 商店配置卡片 ──────────────────────────────────────
  Widget _buildStoreConfigCard() {
    const storeColor = Color(0xFFF57C00);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: storeColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 1.5,
            offset: Offset(0, -1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: storeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.storefront_rounded,
                    size: 18, color: storeColor),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '商店配置',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '4 项配置',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._storeLabels.entries.map((entry) {
            final controller = _storeControllers[entry.key];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 80,
                    child: controller != null
                        ? TextField(
                            controller: controller,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: storeColor,
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 6),
                              filled: true,
                              fillColor: storeColor.withOpacity(0.06),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              isDense: true,
                            ),
                          )
                        : const SizedBox(
                            height: 34,
                            child: Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 任务测试工具 ──────────────────────────────────────
  Widget _buildTaskTestCard() {
    return _ClayCard(
      shadowColor: AppColors.primary.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.science_rounded,
                    size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '点击按钮刷新选中用户今天的全部任务\n（任务将重新随机生成，打卡记录和通知记录一并重置）',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 用户选择器
          Row(
            children: [
              const Text('选择用户：',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              Expanded(
                child: _loadingTaskUsers
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : DropdownButtonFormField<int>(
                        value: _selectedTaskUserId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10))),
                        ),
                        items: _taskUsers
                            .map((u) => DropdownMenuItem(
                                  value: u['id'] as int,
                                  child: Text(
                                    '${u['realName'] ?? u['username']} (${u['role']})',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedTaskUserId = v),
                        onTap: () {
                          if (_taskUsers.isEmpty) _loadTaskUsers();
                        },
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _AdminPrimaryButton(
            label: '刷新该用户的任务',
            loading: _refreshingTasks,
            backgroundColor: AppColors.primary,
            onPressed: _refreshUserTasks,
          ),
        ],
      ),
    );
  }

  // ── AI 模型配置卡片 ─────────────────────────────
  Widget _buildAiConfigCard() {
    const aiColor = Color(0xFF7C3AED);
    return _ClayCard(
      shadowColor: aiColor.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: aiColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.auto_awesome_rounded,
                    size: 20, color: aiColor),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '密钥只提交到后端并加密保存，页面不会显示完整密钥。留着掩码即可保留原密钥。',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loadingAiSettings)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5)),
              ),
            )
          else ...[
            _buildWeComTextField('文本接口地址', _aiEndpointCtrl, aiColor),
            const SizedBox(height: 10),
            _buildWeComTextField('文本模型', _aiModelCtrl, aiColor),
            const SizedBox(height: 10),
            _buildWeComTextField('文本 API Key', _aiApiKeyCtrl, aiColor,
                isSecret: true),
            const SizedBox(height: 14),
            _buildWeComTextField('图片接口地址', _aiImageEndpointCtrl, aiColor),
            const SizedBox(height: 10),
            _buildWeComTextField('图片模型', _aiImageModelCtrl, aiColor),
            const SizedBox(height: 10),
            _buildWeComTextField('图片 API Key', _aiImageApiKeyCtrl, aiColor,
                isSecret: true),
            const SizedBox(height: 16),
            _AdminPrimaryButton(
              label: '保存 AI 配置',
              loading: _savingAiSettings,
              backgroundColor: aiColor,
              onPressed: _saveAiSettings,
            ),
          ],
        ],
      ),
    );
  }

  // ── 企业微信通知人配置 ─────────────────────────────
  // ── 企业微信应用配置卡片 ─────────────────────────
  Widget _buildWeComConfigCard() {
    const wecomColor = Color(0xFF2D8CF0);
    return _ClayCard(
      shadowColor: wecomColor.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: wecomColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.settings_applications_rounded,
                    size: 20, color: wecomColor),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '配置企业微信自建应用的 corpId、agentId、secret',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loadingWeComSettings)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5)),
              ),
            )
          else ...[
            _buildWeComTextField('Corp ID', _weComCorpIdCtrl, wecomColor),
            const SizedBox(height: 10),
            _buildWeComTextField('Agent ID', _weComAgentIdCtrl, wecomColor,
                isNumber: true),
            const SizedBox(height: 10),
            _buildWeComTextField('Secret', _weComSecretCtrl, wecomColor,
                isSecret: true),
            const SizedBox(height: 10),
            const SizedBox(height: 16),
            _AdminPrimaryButton(
              label: '保存企业微信配置',
              loading: _savingWeComSettings,
              backgroundColor: wecomColor,
              onPressed: _saveWeComSettings,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWeComTextField(
      String label, TextEditingController controller, Color color,
      {bool isNumber = false, bool isSecret = false, String? hint}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      obscureText: isSecret,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(fontSize: 12, color: color.withOpacity(0.7)),
        filled: true,
        fillColor: AppColors.secondarySoftBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        isDense: true,
      ),
    );
  }

  Widget _buildNotifierConfigCard() {
    const wecomColor = Color(0xFF2D8CF0);
    return _ClayCard(
      shadowColor: wecomColor.withOpacity(0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题行
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: wecomColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.contacts_rounded,
                    size: 20, color: wecomColor),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '为企业微信用户指定通知人\n通知完成报告将发送给对应的通知人',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 统计信息
          if (!_loadingNotifierConfig && _notifierUsers.isNotEmpty) ...[
            _buildNotifierStatsRow(wecomColor),
            const SizedBox(height: 12),
          ],
          // 测试消息发送按钮
          _buildTestMessageButton(wecomColor),
          const SizedBox(height: 12),
          // 批量设置切换按钮
          if (!_loadingNotifierConfig && _notifierUsers.isNotEmpty) ...[
            _buildBatchToggle(wecomColor),
            const SizedBox(height: 8),
          ],
          // 批量设置区域
          if (_showBatchSection) ...[
            _buildBatchSection(wecomColor),
            const SizedBox(height: 12),
          ],
          // 加载中
          if (_loadingNotifierConfig)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            )
          else if (_notifierUsers.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child:
                    Text('暂无用户数据', style: TextStyle(color: AppColors.textGrey)),
              ),
            )
          else
            // 通知人概览列表
            ...List.generate(_notifierUsers.length, (index) {
              final user = _notifierUsers[index];
              final userId = user['userId'] as int;
              final name = (user['realName'] as String?) ??
                  (user['username'] as String?) ??
                  '未知';
              final role = user['role'] as String? ?? '';
              final notifier = user['wecomNotifier'] as String?;
              final count = _notifierCount(notifier);
              final list = _notifierList(notifier);
              final hasNotifier = count > 0;

              return _buildNotifierRow(userId, name, role, notifier, count,
                  list, hasNotifier, wecomColor, index);
            }),
        ],
      ),
    );
  }

  /// 批量设置切换按钮
  Widget _buildBatchToggle(Color wecomColor) {
    return GestureDetector(
      onTap: () => setState(() {
        _showBatchSection = !_showBatchSection;
        if (!_showBatchSection) {
          _batchSelectedIds.clear();
          _editingStudentId = null;
        }
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: wecomColor.withOpacity(_showBatchSection ? 0.12 : 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: wecomColor.withOpacity(_showBatchSection ? 0.3 : 0.08),
              width: 1),
        ),
        child: Row(
          children: [
            Icon(
              _showBatchSection
                  ? Icons.expand_less
                  : Icons.dashboard_customize_rounded,
              size: 16,
              color: wecomColor,
            ),
            const SizedBox(width: 6),
            Text(
              _showBatchSection ? '收起批量设置' : '批量设置通知人',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: wecomColor),
            ),
            const Spacer(),
            Text(
              _batchSelectedIds.isNotEmpty
                  ? '已选 ${_batchSelectedIds.length} 人'
                  : '',
              style:
                  TextStyle(fontSize: 11, color: wecomColor.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }

  /// 批量设置区域
  Widget _buildBatchSection(Color wecomColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: wecomColor.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: wecomColor.withOpacity(0.12), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '统一设置通知人给所选用户',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark),
          ),
          const SizedBox(height: 10),
          _NotifierChipInput(
            // 不用列表长度做 key（删一个再加一个时长度相同会导致 widget 状态被错误复用）；
            // 通过 didUpdateWidget 同步 initialChips 即可
            initialChips: _batchNotifierChips,
            onChanged: (chips) => setState(() => _batchNotifierChips = chips),
            chipColor: wecomColor,
            hintText: '输入企业微信 UserID，回车添加',
          ),
          const SizedBox(height: 8),
          // 可用通知人列表（含管理员/老师）
          _buildAvailableNotifierList(wecomColor),
          const SizedBox(height: 10),
          // 用户勾选列表（滚动）
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 140),
            child: SingleChildScrollView(
              child: Column(
                children: _notifierUsers.map((u) {
                  final uid = u['userId'] as int;
                  final uName = (u['realName'] as String?) ??
                      (u['username'] as String?) ??
                      '未知';
                  final uRole = u['role'] as String? ?? '';
                  final selected = _batchSelectedIds.contains(uid);
                  return CheckboxListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    contentPadding: EdgeInsets.zero,
                    title: Row(
                      children: [
                        Flexible(
                            child: Text(uName,
                                style: const TextStyle(fontSize: 13))),
                        if (uRole.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          _buildRoleBadge(uRole),
                        ],
                      ],
                    ),
                    value: selected,
                    activeColor: wecomColor,
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _batchSelectedIds.add(uid);
                        } else {
                          _batchSelectedIds.remove(uid);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _AdminPrimaryButton(
            label: '批量设置（${_batchSelectedIds.length} 人）',
            loading: _savingStudentId == -1,
            backgroundColor: wecomColor,
            onPressed: _batchSetNotifier,
          ),
          const SizedBox(height: 8),
          _AdminPrimaryButton(
            label: '批量清除（${_batchSelectedIds.length} 人）',
            loading: _savingStudentId == -2,
            backgroundColor: AppColors.error,
            onPressed: _batchClearNotifier,
          ),
        ],
      ),
    );
  }

  /// 统计信息行：已设置人数 / 总人数
  Widget _buildNotifierStatsRow(Color wecomColor) {
    final total = _notifierUsers.length;
    final setCount = _notifierUsers.where((s) {
      final n = s['wecomNotifier'] as String?;
      return n != null && n.trim().isNotEmpty;
    }).length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: wecomColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline,
              size: 14, color: wecomColor.withOpacity(0.7)),
          const SizedBox(width: 6),
          Text(
            '已设置 $setCount / $total 名用户',
            style: TextStyle(
                fontSize: 12,
                color: wecomColor.withOpacity(0.8),
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// 发送测试消息按钮（含用户选择器）
  Widget _buildTestMessageButton(Color wecomColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: wecomColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: wecomColor.withOpacity(0.15), width: 1),
      ),
      child: Column(
        children: [
          // 用户选择器
          Row(
            children: [
              Icon(Icons.person_search_outlined, size: 16, color: wecomColor),
              const SizedBox(width: 6),
              const Text('选择测试用户：',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const Spacer(),
              SizedBox(
                width: 160,
                child: _loadingTestUsers
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : DropdownButtonFormField<int>(
                        value: _testMessageUserId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8))),
                          isDense: true,
                        ),
                        items: _testUsers
                            .map((u) => DropdownMenuItem(
                                  value: u['id'] as int,
                                  child: Text(
                                    '${u['realName'] ?? u['username']}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _testMessageUserId = v),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 发送按钮
          GestureDetector(
            onTap: _sendingTestMessage ? null : _sendTestMessage,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: wecomColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _sendingTestMessage
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: wecomColor),
                        )
                      : Icon(Icons.send_rounded, size: 16, color: wecomColor),
                  const SizedBox(width: 8),
                  Text(
                    _sendingTestMessage ? '发送中...' : '📨 发送测试消息',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: wecomColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 可用通知人列表（点击复制到输入框）
  Widget _buildAvailableNotifierList(Color wecomColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: wecomColor.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: wecomColor.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.people_outline, size: 14, color: wecomColor),
              const SizedBox(width: 6),
              Text(
                '可用通知人（点击即添加）',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: wecomColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loadingAvailableNotifiers)
            const Center(
                child: Padding(
              padding: EdgeInsets.all(8),
              child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ))
          else if (_availableNotifiers.isEmpty)
            const Text('暂无用户绑定企业微信',
                style: TextStyle(fontSize: 11, color: AppColors.textGrey))
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _availableNotifiers.map((u) {
                final name = (u['realName'] as String?) ?? '未知';
                final role = u['role'] as String? ?? '';
                final wecomUserid = u['wecomUserid'] as String? ?? '';
                final roleLabel =
                    role == 'admin' ? '管理员' : (role == 'teacher' ? '老师' : '学生');
                return GestureDetector(
                  onTap: () {
                    if (_batchNotifierChips.contains(wecomUserid)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$name 已在列表中'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                      return;
                    }
                    setState(() => _batchNotifierChips.add(wecomUserid));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('已添加: $name'),
                        backgroundColor: AppColors.success,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: wecomColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$name($roleLabel)',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: wecomColor),
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  /// 单个用户通知人行（含行内编辑 + 批量勾选）
  Widget _buildNotifierRow(
      int userId,
      String name,
      String role,
      String? notifier,
      int count,
      List<String> notifierList,
      bool hasNotifier,
      Color wecomColor,
      int index) {
    final isEditing = _editingStudentId == userId;
    final isSaving = _savingStudentId == userId;
    final isBatchMode = _showBatchSection;
    final isSelected = _batchSelectedIds.contains(userId);

    return Container(
      margin: EdgeInsets.only(top: index > 0 ? 8 : 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isBatchMode && isSelected
            ? wecomColor.withOpacity(0.08)
            : wecomColor.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isBatchMode && isSelected
              ? wecomColor.withOpacity(0.3)
              : wecomColor.withOpacity(0.08),
          width: isBatchMode && isSelected ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 第一行：勾选框 + 学生名 + 通知人数 badge + 操作按钮
          Row(
            children: [
              // 批量模式显示勾选框
              if (isBatchMode) ...[
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: isSelected,
                    activeColor: wecomColor,
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _batchSelectedIds.add(userId);
                        } else {
                          _batchSelectedIds.remove(userId);
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: wecomColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  name.isNotEmpty ? name[0] : '?',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: wecomColor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (role.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      _buildRoleBadge(role),
                    ],
                  ],
                ),
              ),
              if (!isBatchMode) ...[
                if (hasNotifier)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: wecomColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '🔔 $count 位',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: wecomColor),
                    ),
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.textGrey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '未设置',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textGrey),
                    ),
                  ),
                const SizedBox(width: 6),
                // 设置按钮
                _SmallActionButton(
                  icon: Icons.edit_rounded,
                  label: '设置',
                  color: wecomColor,
                  isLoading: isSaving && isEditing,
                  onTap: () {
                    if (isEditing) {
                      setState(() => _editingStudentId = null);
                    } else {
                      _editNotifierChips = _notifierList(notifier);
                      setState(() => _editingStudentId = userId);
                    }
                  },
                ),
                const SizedBox(width: 4),
                // 清除按钮（仅已有通知人时显示）
                if (hasNotifier)
                  _SmallActionButton(
                    icon: Icons.clear_rounded,
                    label: '清除',
                    color: AppColors.textGrey,
                    isLoading: isSaving && !isEditing,
                    onTap: () => _clearSingleNotifier(userId),
                  ),
              ],
            ],
          ),
          // 通知人详情列表
          if (!isBatchMode && hasNotifier && notifierList.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...notifierList.map((n) => Padding(
                  padding: const EdgeInsets.only(left: 38, bottom: 3),
                  child: Row(
                    children: [
                      Icon(Icons.subdirectory_arrow_right_rounded,
                          size: 14, color: wecomColor.withOpacity(0.4)),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: wecomColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          n.trim(),
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: wecomColor),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
          // 行内编辑 chip 输入
          if (isEditing) ...[
            const SizedBox(height: 10),
            _NotifierChipInput(
              key: ValueKey('edit-$userId'),
              initialChips: _editNotifierChips,
              onChanged: (chips) => _editNotifierChips = chips,
              chipColor: wecomColor,
              hintText: '输入 UserID，回车添加',
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _SmallActionButton(
                  icon: Icons.check_rounded,
                  label: '保存',
                  color: AppColors.success,
                  isLoading: isSaving,
                  onTap: () =>
                      _saveSingleNotifier(userId, _editNotifierChips.join('|')),
                ),
                const SizedBox(width: 4),
                _SmallActionButton(
                  icon: Icons.close_rounded,
                  label: '取消',
                  color: AppColors.textGrey,
                  isLoading: false,
                  onTap: () => setState(() => _editingStudentId = null),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── 学生端 — 我的通知人 ──────────────────────────────
  Widget _buildViewAsNormalCard() {
    const debugColor = Color(0xFF722ED1);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: debugColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 1.5,
            offset: Offset(0, -1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: debugColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.visibility_rounded,
                size: 20, color: debugColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '以普通用户视角查看',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark),
                ),
                const SizedBox(height: 4),
                Text(
                  _viewAsNormal ? '已开启：闯关、解锁等按普通用户表现' : '关闭中：按管理员权限展示',
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ],
            ),
          ),
          Switch(
            value: _viewAsNormal,
            activeColor: debugColor,
            onChanged: (v) async {
              await UnlockService.I.setViewAsNormal(v);
              if (mounted) {
                setState(() => _viewAsNormal = v);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMyNotifierCard() {
    const wecomColor = Color(0xFF2D8CF0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: wecomColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: AppColors.innerHighlight,
            blurRadius: 1.5,
            offset: Offset(0, -1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: wecomColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.contacts_rounded,
                    size: 20, color: wecomColor),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  '我的通知人',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loadingMyNotifier)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            )
          else if (_myNotifierCount == 0)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.info_outline,
                      size: 32, color: Colors.grey.shade300),
                  const SizedBox(height: 8),
                  const Text(
                    '暂未设置通知人',
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                ],
              ),
            )
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: wecomColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '共 $_myNotifierCount 位通知人',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: wecomColor),
              ),
            ),
            const SizedBox(height: 12),
            ..._myNotifierList.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.subdirectory_arrow_right_rounded,
                          size: 14, color: wecomColor.withOpacity(0.4)),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: wecomColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          n.trim(),
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: wecomColor),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }

  // ── 用户金币管理 ──────────────────────────────────────
  Widget _buildUserCoinsField() {
    return _ClayCard(
      shadowColor: AppColors.secondary.withOpacity(0.12),
      child: Column(
        children: [
          _loadingUsers
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('加载用户列表...'),
                    ],
                  ),
                )
              : DropdownButtonFormField<String>(
                  value: _selectedUsername,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: '目标账号',
                    hintText: '选择要操作的用户',
                    prefixIcon: const Icon(Icons.person_outline),
                    filled: true,
                    fillColor: AppColors.secondarySoftBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                  ),
                  items: _users.map((u) {
                    final username = u['username'] as String;
                    final realName = u['realName'] as String?;
                    final coins = (u['coins'] as num?)?.toInt() ?? 0;
                    final display = realName != null && realName.isNotEmpty
                        ? '$username ($realName) · $coins金币'
                        : '$username · $coins金币';
                    return DropdownMenuItem<String>(
                      value: username,
                      child: Text(
                        display,
                        style: const TextStyle(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedUsername = val),
                ),
          const SizedBox(height: 12),
          TextField(
            controller: _setCoinsCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '金币数量',
              hintText: '输入金币数量（给予=增加，修改=设为）',
              prefixIcon: const Icon(Icons.monetization_on_outlined),
              filled: true,
              fillColor: AppColors.secondarySoftBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// ── ClayCard 组件（局部复刻）─────────────────────────────
class _ClayCard extends StatefulWidget {
  final Widget child;
  final Color shadowColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const _ClayCard({
    required this.child,
    this.shadowColor = AppColors.shadowOuter,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });

  @override
  State<_ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<_ClayCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isPressable = widget.onTap != null;

    return GestureDetector(
      onTapDown: isPressable ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: isPressable ? () => setState(() => _pressed = false) : null,
      onTapUp: isPressable
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.97 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withOpacity(0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.shadowColor,
                blurRadius: _pressed ? 6 : 20,
                offset: Offset(0, _pressed ? 3 : 10),
              ),
              const BoxShadow(
                color: AppColors.innerHighlight,
                blurRadius: 2,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

// ── 设置项 Tile（ClayCard 包装）──────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _ClayCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

// ── 管理员按钮（PrimaryButton 风格）──────────────────────
class _AdminPrimaryButton extends StatefulWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final Color backgroundColor;

  const _AdminPrimaryButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.backgroundColor = AppColors.secondary,
  });

  @override
  State<_AdminPrimaryButton> createState() => _AdminPrimaryButtonState();
}

class _AdminPrimaryButtonState extends State<_AdminPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.loading || widget.onPressed == null;

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onPressed!();
            },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.97 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: disabled
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.backgroundColor.withOpacity(0.9),
                      widget.backgroundColor,
                    ],
                  ),
            color: disabled ? widget.backgroundColor.withOpacity(0.45) : null,
            boxShadow: disabled
                ? []
                : [
                    BoxShadow(
                      color: widget.backgroundColor.withOpacity(0.35),
                      blurRadius: _pressed ? 6 : 16,
                      offset: Offset(0, _pressed ? 2 : 6),
                    ),
                    if (!_pressed)
                      BoxShadow(
                        color: widget.backgroundColor.withOpacity(0.15),
                        blurRadius: 3,
                        offset: const Offset(0, 12),
                      ),
                    const BoxShadow(
                      color: AppColors.innerHighlight,
                      blurRadius: 1.5,
                      offset: Offset(0, -1),
                    ),
                  ],
          ),
          child: Center(
            child: widget.loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// ── 头像选择器单项（ClayCard 圆形）────────────────────────
class _AvatarPickerItem extends StatefulWidget {
  final _AvatarOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _AvatarPickerItem({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_AvatarPickerItem> createState() => _AvatarPickerItemState();
}

class _AvatarPickerItemState extends State<_AvatarPickerItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: widget.isSelected ? 1.1 : (_pressed ? 0.92 : 1.0),
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: widget.option.color,
            shape: BoxShape.circle,
            border: widget.isSelected
                ? Border.all(color: AppColors.primary, width: 3)
                : Border.all(color: Colors.white.withOpacity(0.6), width: 2),
            boxShadow: [
              BoxShadow(
                color: widget.option.color.withOpacity(0.3),
                blurRadius: _pressed ? 6 : 12,
                offset: Offset(0, _pressed ? 3 : 4),
              ),
              const BoxShadow(
                color: AppColors.innerHighlight,
                blurRadius: 2,
                offset: Offset(0, -1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(widget.option.icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

// ── 通用 Clay 按钮（底部 Sheet 用）────────────────────────
class _ClayButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _ClayButton({required this.child, required this.onTap});

  @override
  State<_ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<_ClayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: _pressed ? 6 : 16,
                offset: Offset(0, _pressed ? 3 : 8),
              ),
              const BoxShadow(
                color: AppColors.innerHighlight,
                blurRadius: 1.5,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _AvatarOption {
  final Color color;
  final IconData icon;
  const _AvatarOption({required this.color, required this.icon});
}

class _ConfigGroup {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> keys;
  const _ConfigGroup({
    required this.title,
    required this.icon,
    required this.color,
    required this.keys,
  });
}

/// 小型操作按钮（用于通知人行的设置/清除/保存/取消）
class _SmallActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;

  const _SmallActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.isLoading = false,
    required this.onTap,
  });

  @override
  State<_SmallActionButton> createState() => _SmallActionButtonState();
}

class _SmallActionButtonState extends State<_SmallActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isLoading ? null : widget.onTap,
      onTapDown:
          widget.isLoading ? null : (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: widget.isLoading
          ? null
          : (_) {
              setState(() => _pressed = false);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: widget.color.withOpacity(_pressed ? 0.2 : 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: widget.isLoading
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, size: 14, color: widget.color),
                  const SizedBox(width: 2),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: widget.color,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// 可删除的标签 Chip
class _RemovableChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onRemove;

  const _RemovableChip({
    required this.label,
    required this.color,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
          const SizedBox(width: 2),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, size: 14, color: color.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}

/// 标签式多选输入组件（用于企业微信通知人 UserID）
class _NotifierChipInput extends StatefulWidget {
  final List<String> initialChips;
  final ValueChanged<List<String>> onChanged;
  final Color chipColor;
  final String hintText;

  const _NotifierChipInput({
    super.key,
    required this.initialChips,
    required this.onChanged,
    required this.chipColor,
    this.hintText = '输入 UserID',
  });

  @override
  State<_NotifierChipInput> createState() => _NotifierChipInputState();
}

class _NotifierChipInputState extends State<_NotifierChipInput> {
  late List<String> _chips;
  late TextEditingController _textCtrl;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _chips = List<String>.from(widget.initialChips);
    _textCtrl = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant _NotifierChipInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 外部推送新的 initialChips 时同步（如点击可用通知人追加）
    if (!_listEquals(oldWidget.initialChips, widget.initialChips)) {
      _chips = List<String>.from(widget.initialChips);
      _textCtrl.clear();
    }
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _addChip(String value) {
    if (value.isEmpty) return;
    if (_chips.contains(value)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('UserID "$value" 已存在'),
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }
    setState(() => _chips.add(value));
    widget.onChanged(List<String>.from(_chips));
  }

  void _removeChip(int index) {
    setState(() => _chips.removeAt(index));
    widget.onChanged(List<String>.from(_chips));
  }

  void _submitField() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    // 支持粘贴含分隔符的多个值
    if (text.contains('|') || text.contains(',') || text.contains('，')) {
      final parts = text.split(RegExp(r'[|，,]'));
      for (final part in parts) {
        _addChip(part.trim());
      }
    } else {
      _addChip(text);
    }
    _textCtrl.clear();
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 已添加的标签
        if (_chips.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(_chips.length, (i) {
                return _RemovableChip(
                  label: _chips[i],
                  color: widget.chipColor,
                  onRemove: () => _removeChip(i),
                );
              }),
            ),
          ),
        // 输入行
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textCtrl,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  prefixIcon: Icon(Icons.person_outline,
                      size: 18, color: widget.chipColor),
                  filled: true,
                  fillColor: AppColors.secondarySoftBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  isDense: true,
                ),
                style: const TextStyle(fontSize: 13),
                onSubmitted: (_) => _submitField(),
                textInputAction: TextInputAction.done,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _submitField,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: widget.chipColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    Icon(Icons.add_rounded, size: 18, color: widget.chipColor),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
