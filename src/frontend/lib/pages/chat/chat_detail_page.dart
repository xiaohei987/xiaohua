import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../models/chat_conversation.dart';
import '../../models/chat_message.dart';
import '../../services/chat_service.dart';
import '../../services/task/task_tracker.dart';
import '../../services/api_client.dart';
import '../../widgets/gradient_background.dart';

/// AI 老师对话详情页 — DeepSeek / Kimi 风格
///
/// - 纯白背景，居中欢迎语
/// - 底部大圆角输入框，带功能开关（深度思考、联网）
/// - 左侧 Drawer 展示历史会话（按时间分组）
class ChatDetailPage extends StatefulWidget {
  final String conversationId;
  const ChatDetailPage({super.key, required this.conversationId});

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage>
    with WidgetsBindingObserver {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  List<ChatMessage> _messages = [];
  List<ChatConversation> _conversations = [];
  ChatConversation? _currentConversation; // 当前会话
  bool _loadingMessages = true;
  bool _loadingConversations = true;
  bool _sending = false;
  bool _hasText = false;

  // 功能开关（仅前端展示，后端暂不支持）
  bool _deepThinking = false;
  bool _webSearch = false;

  // Drawer 多选删除
  bool _editingConversations = false;
  final Set<String> _selectedIds = {};

  // 置顶会话（前端内存，刷新后重置）
  final Set<String> _pinnedIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _textController.addListener(_onTextChanged);
    _loadMessages();
    _loadConversations();
  }

  void _onTextChanged() {
    final hasText = _textController.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// 监听键盘高度变化（手机端键盘弹起/收起时自动滚动到底部）
  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  Future<void> _loadMessages() async {
    setState(() => _loadingMessages = true);
    try {
      final list = await ChatService.I.getMessages(widget.conversationId);
      if (mounted) {
        setState(() {
          _messages = list;
          _loadingMessages = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingMessages = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载消息失败: $e')),
        );
      }
    }
  }

  Future<void> _loadConversations() async {
    setState(() => _loadingConversations = true);
    try {
      final list = await ChatService.I.getConversations();
      if (mounted) {
        setState(() {
          _conversations = list;
          // 找到当前会话
          _currentConversation = list.firstWhere(
            (c) => c.conversationId == widget.conversationId,
            orElse: () => list.first,
          );
          _loadingConversations = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingConversations = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _sending) return;

    // 上报任务进度（用户发送消息即算提问）
    TaskTracker.I.onAiChat();

    _textController.clear();
    setState(() => _sending = true);

    final tempUserMsg = ChatMessage(
      id: -DateTime.now().millisecondsSinceEpoch,
      messageId: 'temp',
      conversationId: widget.conversationId,
      role: 'user',
      content: text,
      createdAt: DateTime.now().toIso8601String(),
    );
    setState(() => _messages.add(tempUserMsg));
    _scrollToBottom();

    try {
      final reply =
          await ChatService.I.sendMessage(widget.conversationId, text);
      if (mounted) {
        setState(() {
          _sending = false;
          _messages.add(reply);
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(describeError(
                  e is Exception ? e : Exception(e.toString())))),
        );
      }
    }
  }

  Future<void> _createConversation() async {
    // 弹出语言选择对话框
    final language = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('选择对话语言'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.language, color: AppColors.primary),
              title: const Text('中文'),
              subtitle: const Text('AI 老师将用中文回答'),
              onTap: () => Navigator.of(ctx).pop('zh'),
            ),
            ListTile(
              leading: const Icon(Icons.translate, color: AppColors.secondary),
              title: const Text('English'),
              subtitle: const Text('AI teacher will respond in English'),
              onTap: () => Navigator.of(ctx).pop('en'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
        ],
      ),
    );

    if (language == null) return;

    try {
      final conv = await ChatService.I.createConversation(language: language);
      if (mounted) {
        context.pushReplacement('/chat/${conv.conversationId}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('创建失败: $e')),
        );
      }
    }
  }

  Future<void> _deleteConversation(ChatConversation conv) async {
    // 至少保留一个会话
    if (_conversations.length <= 1) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('无法删除'),
          content: const Text('至少保留一个会话'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('确定'),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('确认删除'),
        content: Text('确定要删除对话「${conv.title}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ChatService.I.deleteConversation(conv.conversationId);
      await _loadConversations();
      if (conv.conversationId == widget.conversationId && mounted) {
        await _navigateToLatestOrCreate();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: $e')),
        );
      }
    }
  }

  /// 删除当前会话后，跳转到剩余最新会话；没有则自动创建
  Future<void> _navigateToLatestOrCreate() async {
    if (_conversations.isNotEmpty) {
      final latest = _conversations.first;
      context.pushReplacement('/chat/${latest.conversationId}');
    } else {
      try {
        final conv = await ChatService.I.createConversation();
        if (mounted) {
          context.pushReplacement('/chat/${conv.conversationId}');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('创建新会话失败: $e')),
          );
        }
      }
    }
  }

  // ── Drawer 多选删除 ──

  void _toggleEditMode() {
    setState(() {
      _editingConversations = !_editingConversations;
      if (!_editingConversations) _selectedIds.clear();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll() {
    setState(() {
      _selectedIds.addAll(_conversations.map((c) => c.conversationId));
    });
  }

  void _deselectAll() {
    setState(() => _selectedIds.clear());
  }

  bool get _isAllSelected =>
      _conversations.isNotEmpty &&
      _selectedIds.length == _conversations.length;

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    // 至少保留一个会话
    if (_selectedIds.length >= _conversations.length) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('无法删除'),
          content: const Text('至少保留一个会话'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('确定'),
            ),
          ],
        ),
      );
      return;
    }
    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('确认删除'),
        content: Text('确定要删除选中的 $count 个对话吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final deletedCurrent = _selectedIds.contains(widget.conversationId);
    try {
      for (final id in _selectedIds) {
        await ChatService.I.deleteConversation(id);
      }
      _selectedIds.clear();
      _editingConversations = false;
      await _loadConversations();
      if (deletedCurrent && mounted) {
        await _navigateToLatestOrCreate();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: $e')),
        );
      }
    }
  }

  // ── 会话操作菜单（重命名 / 置顶 / 分享 / 删除）──

  void _showConversationActions(ChatConversation conv) {
    final isPinned = _pinnedIds.contains(conv.conversationId);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题栏
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  conv.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const Divider(height: 1),
              _ActionSheetItem(
                icon: Icons.edit_outlined,
                label: '重命名',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _showRenameDialog(conv);
                },
              ),
              _ActionSheetItem(
                icon: isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                label: isPinned ? '取消置顶' : '置顶',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _togglePin(conv.conversationId);
                },
              ),
              _ActionSheetItem(
                icon: Icons.share_outlined,
                label: '分享',
                onTap: () {
                  Navigator.of(ctx).pop();
                  _shareConversation(conv);
                },
              ),
              _ActionSheetItem(
                icon: Icons.delete_outline,
                label: '删除',
                color: AppColors.error,
                onTap: () {
                  Navigator.of(ctx).pop();
                  _deleteConversation(conv);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showRenameDialog(ChatConversation conv) {
    final controller = TextEditingController(text: conv.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('重命名对话'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '输入新名称',
            border: UnderlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              final newTitle = controller.text.trim();
              if (newTitle.isNotEmpty) {
                setState(() {
                  final idx = _conversations
                      .indexWhere((c) => c.conversationId == conv.conversationId);
                  if (idx != -1) {
                    _conversations[idx] = ChatConversation(
                      id: conv.id,
                      conversationId: conv.conversationId,
                      userId: conv.userId,
                      title: newTitle,
                      createdAt: conv.createdAt,
                      updatedAt: conv.updatedAt,
                      language: conv.language,
                    );
                  }
                });
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
      // 对话框无论以何种方式关闭都要释放控制器，否则每次重命名泄漏一个
    ).whenComplete(controller.dispose);
  }

  void _togglePin(String conversationId) {
    setState(() {
      if (_pinnedIds.contains(conversationId)) {
        _pinnedIds.remove(conversationId);
      } else {
        _pinnedIds.add(conversationId);
      }
    });
  }

  void _shareConversation(ChatConversation conv) {
    final text = '来看看我和 AI 老师的对话：${conv.title}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制到剪贴板')),
    );
  }

  // ── 时间格式化 & 分组 ──

  String _formatDrawerTime(String raw) {
    try {
      final datePart = raw.substring(0, 10);
      final now = DateTime.now();
      final today =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      if (datePart == today) return raw.substring(11, 16);
      return datePart.substring(5); // MM-DD
    } catch (_) {
      return raw;
    }
  }

  Map<String, List<ChatConversation>> _groupConversations() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 7));
    final monthAgo = today.subtract(const Duration(days: 30));

    final todayList = <ChatConversation>[];
    final weekList = <ChatConversation>[];
    final monthList = <ChatConversation>[];
    final olderList = <ChatConversation>[];

    for (final conv in _conversations) {
      try {
        final dt = DateTime.parse(conv.updatedAt);
        final date = DateTime(dt.year, dt.month, dt.day);
        if (date.isAtSameMomentAs(today)) {
          todayList.add(conv);
        } else if (date.isAfter(weekAgo)) {
          weekList.add(conv);
        } else if (date.isAfter(monthAgo)) {
          monthList.add(conv);
        } else {
          olderList.add(conv);
        }
      } catch (_) {
        olderList.add(conv);
      }
    }

    return {
      if (todayList.isNotEmpty) '今天': todayList,
      if (weekList.isNotEmpty) '7 天内': weekList,
      if (monthList.isNotEmpty) '30 天内': monthList,
      if (olderList.isNotEmpty) '更早': olderList,
    };
  }

  // ── Build ──

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
          tooltip: '返回',
        ),
        title: const Text(
          'AI 老师',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: AppColors.textDark,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _createConversation,
            tooltip: '新建对话',
          ),
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_open),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: '历史会话',
            ),
          ),
        ],
      ),
      body: GradientBackground(
        child: Column(
          children: [
            // 消息区域：处理顶部安全区（状态栏），底部留给输入框自己处理
            Expanded(
              child: SafeArea(
                bottom: false,
                child: _loadingMessages
                    ? const Center(child: CircularProgressIndicator())
                    : _messages.isEmpty
                        ? _buildWelcome()
                        : _buildMessageList(),
              ),
            ),
            // 输入框区域：处理底部安全区（Home Indicator），避免双重 padding
            SafeArea(
              top: false,
              child: _buildInputArea(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Drawer（历史会话侧边栏）──

  Widget _buildDrawer() {
    final groups = _groupConversations();
    return Drawer(
      backgroundColor: AppColors.cardBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 顶部操作栏
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  if (!_editingConversations) ...[
                    Expanded(
                      child: _DrawerButton(
                        icon: Icons.chat_bubble_outline,
                        label: '开启新对话',
                        onTap: () {
                          Navigator.of(context).pop();
                          _createConversation();
                        },
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: _toggleEditMode,
                      child: const Text(
                        '编辑',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ] else ...[
                    TextButton(
                      onPressed: _toggleEditMode,
                      child: const Text(
                        '完成',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _isAllSelected ? _deselectAll : _selectAll,
                      child: Text(
                        _isAllSelected ? '取消全选' : '全选',
                        style: const TextStyle(
                          color: Color(0xFF7C3AED),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // 会话列表
            Expanded(
              child: _loadingConversations
                  ? const Center(child: CircularProgressIndicator())
                  : _conversations.isEmpty
                      ? const Center(
                          child: Text(
                            '暂无历史对话',
                            style: TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: [
                            for (final entry in groups.entries)
                              _buildDrawerSection(entry.key, entry.value),
                          ],
                        ),
            ),
            // 编辑模式底部删除栏
            if (_editingConversations) _buildDrawerDeleteBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerDeleteBar() {
    final count = _selectedIds.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        border: const Border(
          top: BorderSide(color: AppColors.divider),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Text(
              '已选择 $count 项',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: count > 0 ? _deleteSelected : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: count > 0 ? AppColors.error : AppColors.greyDisabled,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '删除',
                  style: TextStyle(
                    color: count > 0 ? Colors.white : Colors.white.withOpacity(0.6),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerSection(String title, List<ChatConversation> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        ...items.map(_buildDrawerItem),
      ],
    );
  }

  Widget _buildDrawerItem(ChatConversation conv) {
    final isCurrent = conv.conversationId == widget.conversationId;
    final isSelected = _selectedIds.contains(conv.conversationId);
    final isPinned = _pinnedIds.contains(conv.conversationId);

    if (_editingConversations) {
      return _buildEditingDrawerItem(conv, isSelected);
    }

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        if (!isCurrent) {
          context.pushReplacement('/chat/${conv.conversationId}');
        }
      },
      onLongPress: () => _showConversationActions(conv),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isCurrent
              ? const Color(0xFF7C3AED).withOpacity(0.06)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            // 图标
            Icon(
              isPinned ? Icons.push_pin : Icons.chat_bubble_outline,
              size: 16,
              color: isCurrent
                  ? const Color(0xFF7C3AED)
                  : AppColors.textGrey,
            ),
            const SizedBox(width: 10),
            // 标题 + 时间
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conv.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: isCurrent
                          ? const Color(0xFF7C3AED)
                          : AppColors.textDark,
                      fontWeight: isCurrent
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDrawerTime(conv.updatedAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            // 更多按钮
            IconButton(
              icon: const Icon(Icons.more_horiz,
                  size: 18, color: AppColors.textGrey),
              onPressed: () => _showConversationActions(conv),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditingDrawerItem(ChatConversation conv, bool isSelected) {
    return GestureDetector(
      onTap: () => _toggleSelection(conv.conversationId),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF7C3AED).withOpacity(0.06)
              : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            // 复选框
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xFF7C3AED)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF7C3AED)
                      : AppColors.greyBorder,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            // 标题
            Expanded(
              child: Text(
                conv.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 欢迎区域（空状态时）──

  Widget _buildWelcome() {
    final isEnglish = _currentConversation?.language == 'en';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.08),
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.smart_toy_outlined,
                size: 36,
                color: Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isEnglish ? 'AI Teacher' : 'AI 老师',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isEnglish
                  ? 'Hello! I\'m your personal learning assistant'
                  : '你好！我是你的专属学习助手',
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textGrey,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              isEnglish
                  ? 'Chinese, Math, English - ask me anything'
                  : '语文、数学、英语，有问必答',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textGrey,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // 语言切换提示
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.amber.shade700),
                  const SizedBox(width: 8),
                  Text(
                    isEnglish
                        ? 'Current language: English'
                        : '当前语言：中文',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 消息列表 ──

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: _messages.length + (_sending ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _messages.length && _sending) {
          return _buildSendingIndicator();
        }
        return _buildMessageBubble(_messages[i]);
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    if (msg.isUser) return _buildUserBubble(msg);
    return _buildAiBubble(msg);
  }

  Widget _buildUserBubble(ChatMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.76,
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF9F7AEA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Text(
                msg.content,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiBubble(ChatMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.smart_toy,
              size: 18,
              color: Color(0xFF7C3AED),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.82),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  topLeft: Radius.circular(4),
                ),
              ),
              child: Text(
                msg.content,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.smart_toy,
              size: 18,
              color: Color(0xFF7C3AED),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.82),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
                topLeft: Radius.circular(4),
              ),
            ),
            child: const _TypingDots(),
          ),
        ],
      ),
    );
  }

  // ── 底部输入区 ──

  Widget _buildInputArea() {
    return Container(
      // margin bottom 较小，由外层 SafeArea 提供系统手势栏间距，避免双重留白
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5E5E5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _textController,
            focusNode: _focusNode,
            maxLines: 6,
            minLines: 1,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: '给 AI 老师发送消息...',
              hintStyle: TextStyle(color: AppColors.textGrey, fontSize: 15),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _InputToolButton(
                icon: Icons.add,
                onTap: () {
                  // 预留：上传文件/图片
                },
              ),
              const SizedBox(width: 6),
              _InputToggleChip(
                icon: Icons.psychology_outlined,
                label: '深度思考',
                active: _deepThinking,
                onTap: () => setState(() => _deepThinking = !_deepThinking),
              ),
              const SizedBox(width: 6),
              _InputToggleChip(
                icon: Icons.language,
                label: '联网',
                active: _webSearch,
                onTap: () => setState(() => _webSearch = !_webSearch),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _hasText ? _sendMessage : null,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _hasText
                          ? const Color(0xFF7C3AED)
                          : const Color(0xFFE5E5E5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.arrow_upward,
                      color: _hasText ? Colors.white : AppColors.textGrey,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 内部组件
// ═══════════════════════════════════════════════════════════════

class _ActionSheetItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionSheetItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textDark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: effectiveColor),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: effectiveColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E5E5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.textDark),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputToolButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _InputToolButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F8),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: AppColors.textGrey),
      ),
    );
  }
}

class _InputToggleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _InputToggleChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF7C3AED).withOpacity(0.08)
              : const Color(0xFFF7F7F8),
          borderRadius: BorderRadius.circular(8),
          border: active
              ? Border.all(
                  color: const Color(0xFF7C3AED).withOpacity(0.25),
                  width: 1,
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? const Color(0xFF7C3AED) : AppColors.textGrey,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: active ? const Color(0xFF7C3AED) : AppColors.textGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i * 0.2;
            final value = ((_controller.value - delay) % 1.0).clamp(0.0, 1.0);
            final opacity = 0.3 + 0.5 * value;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.textGrey.withOpacity(opacity),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
