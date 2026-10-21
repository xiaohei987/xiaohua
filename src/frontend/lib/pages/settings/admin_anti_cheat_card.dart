import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../services/api_client.dart';

class AdminAntiCheatCard extends StatefulWidget {
  const AdminAntiCheatCard({super.key});

  @override
  State<AdminAntiCheatCard> createState() => _AdminAntiCheatCardState();
}

class _AdminAntiCheatCardState extends State<AdminAntiCheatCard> {
  final _configFormKey = GlobalKey<FormState>();
  final Set<int> _selectedUserIds = {};
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _candidates = [];
  int _maxViolations = 3;
  bool _loading = true;
  bool _savingConfig = false;
  int? _savingUserId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final responses = await Future.wait([
        ApiClient.I.dio.get('/admin/anti-cheat/config'),
        ApiClient.I.dio.get('/admin/anti-cheat/proctors'),
        ApiClient.I.dio.get('/admin/users/wecom/available-notifiers'),
      ]);
      if (!mounted) return;
      final config =
          Map<String, dynamic>.from(responses[0].data['data'] as Map);
      final users = (responses[1].data['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .where((item) => item['role'] == 'student' || item['role'] == 'admin')
          .toList();
      final candidates = (responses[2].data['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      setState(() {
        _maxViolations = (config['maxViolations'] as num?)?.toInt() ?? 3;
        _users = users;
        _candidates = candidates;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('监考配置加载失败：${describeError(e)}', error: true);
    }
  }

  Future<void> _saveConfig() async {
    if (!(_configFormKey.currentState?.validate() ?? false)) return;
    setState(() => _savingConfig = true);
    try {
      await ApiClient.I.dio.put('/admin/anti-cheat/config', data: {
        'maxViolations': _maxViolations,
      });
      _message('违规上限已更新');
    } catch (e) {
      _message('保存失败：${describeError(e)}', error: true);
    } finally {
      if (mounted) setState(() => _savingConfig = false);
    }
  }

  Future<List<String>?> _pickProctors(List<String> initial) async {
    final selected = initial.toSet();
    final manualController = TextEditingController();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('选择防作弊监考人'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('已绑定企业微信的用户',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (_candidates.isEmpty)
                    const Text('暂无候选人，可在下方手工输入 UserID。',
                        style: TextStyle(color: AppColors.textGrey))
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _candidates.map((candidate) {
                        final id = candidate['wecomUserid']?.toString() ?? '';
                        final name = candidate['realName']?.toString() ?? id;
                        return FilterChip(
                          label: Text(name),
                          selected: selected.contains(id),
                          onSelected: (value) => setDialogState(() {
                            if (value) {
                              selected.add(id);
                            } else {
                              selected.remove(id);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: manualController,
                    decoration: const InputDecoration(
                      labelText: '其他企业微信 UserID',
                      helperText: '多个 UserID 使用逗号或竖线分隔',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_add_alt_1_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('取消')),
            FilledButton.icon(
              icon: const Icon(Icons.save_outlined),
              label: const Text('保存'),
              onPressed: () {
                selected.addAll(manualController.text
                    .split(RegExp(r'[,，|\s]+'))
                    .map((value) => value.trim())
                    .where((value) => value.isNotEmpty));
                if (selected.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('请至少选择一位监考人')),
                  );
                  return;
                }
                Navigator.pop(dialogContext, selected.toList());
              },
            ),
          ],
        ),
      ),
    );
    manualController.dispose();
    return result;
  }

  Future<void> _setProctors(
      Iterable<int> userIds, List<String> proctors) async {
    if (userIds.isEmpty) {
      _message('请先选择被监考账号', error: true);
      return;
    }
    setState(() => _savingUserId = userIds.length == 1 ? userIds.first : -1);
    try {
      for (final id in userIds) {
        await ApiClient.I.dio.put('/admin/anti-cheat/proctors/$id', data: {
          'wecomUserids': proctors,
        });
      }
      _selectedUserIds.clear();
      await _load();
      _message('监考人设置成功');
    } catch (e) {
      _message('设置失败：${describeError(e)}', error: true);
    } finally {
      if (mounted) setState(() => _savingUserId = null);
    }
  }

  Future<void> _clear(int userId) async {
    setState(() => _savingUserId = userId);
    try {
      await ApiClient.I.dio.delete('/admin/anti-cheat/proctors/$userId');
      await _load();
      _message('监考人已清除');
    } catch (e) {
      _message('清除失败：${describeError(e)}', error: true);
    } finally {
      if (mounted) setState(() => _savingUserId = null);
    }
  }

  Future<void> _test(int userId) async {
    setState(() => _savingUserId = userId);
    try {
      await ApiClient.I.dio.post('/admin/anti-cheat/proctors/$userId/test');
      _message('测试消息已发送');
    } catch (e) {
      _message('测试失败：${describeError(e)}', error: true);
    } finally {
      if (mounted) setState(() => _savingUserId = null);
    }
  }

  void _message(String value, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(value),
      backgroundColor: error ? AppColors.error : AppColors.success,
    ));
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFB45309);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 8))
        ],
      ),
      child: _loading
          ? const SizedBox(
              height: 120, child: Center(child: CircularProgressIndicator()))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Form(
                  key: _configFormKey,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('达到此次数后终止本次闯关',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                      SizedBox(
                        width: 92,
                        child: DropdownButtonFormField<int>(
                          value: _maxViolations,
                          decoration: const InputDecoration(
                              labelText: '次数',
                              border: OutlineInputBorder(),
                              isDense: true),
                          items: List.generate(
                              10,
                              (index) => DropdownMenuItem(
                                  value: index + 1,
                                  child: Text('${index + 1}'))),
                          onChanged: (value) =>
                              setState(() => _maxViolations = value ?? 3),
                          validator: (value) => value == null ? '请选择' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: '保存违规次数',
                        onPressed: _savingConfig ? null : _saveConfig,
                        icon: _savingConfig
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.save_outlined),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                        child: Text('被监考账号 · 已选择 ${_selectedUserIds.length} 人',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700))),
                    OutlinedButton.icon(
                      onPressed:
                          _selectedUserIds.isEmpty || _savingUserId != null
                              ? null
                              : () async {
                                  final values = await _pickProctors(const []);
                                  if (values != null) {
                                    _setProctors(_selectedUserIds, values);
                                  }
                                },
                      icon: const Icon(Icons.group_add_outlined),
                      label: const Text('批量设置'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_users.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                        child: Text('暂无可配置账号',
                            style: TextStyle(color: AppColors.textGrey))),
                  )
                else
                  ..._users.map((user) {
                    final userId = (user['userId'] as num).toInt();
                    final name =
                        user['realName']?.toString().trim().isNotEmpty == true
                            ? user['realName'].toString()
                            : user['username']?.toString() ?? '学生$userId';
                    final isAdmin = user['role'] == 'admin';
                    final proctors = (user['proctors'] as List? ?? const [])
                        .map((value) => value.toString())
                        .toList();
                    final busy = _savingUserId == userId || _savingUserId == -1;
                    return Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.035),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withOpacity(0.1)),
                      ),
                      child: CheckboxListTile(
                        value: _selectedUserIds.contains(userId),
                        onChanged: busy
                            ? null
                            : (selected) => setState(() {
                                  if (selected == true) {
                                    _selectedUserIds.add(userId);
                                  } else {
                                    _selectedUserIds.remove(userId);
                                  }
                                }),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                            ),
                            if (isAdmin) ...[
                              const SizedBox(width: 8),
                              Semantics(
                                label: '管理员测试账号',
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.11),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text('管理员 · 测试',
                                      style: TextStyle(
                                          color: color,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                            proctors.isEmpty ? '未设置监考人' : proctors.join('、'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        secondary: busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : PopupMenuButton<String>(
                                tooltip: '监考人操作',
                                onSelected: (action) async {
                                  if (action == 'edit') {
                                    final values =
                                        await _pickProctors(proctors);
                                    if (values != null) {
                                      _setProctors([userId], values);
                                    }
                                  } else if (action == 'test') {
                                    _test(userId);
                                  } else if (action == 'clear') {
                                    _clear(userId);
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                      value: 'edit',
                                      child: ListTile(
                                          leading: Icon(Icons.edit_outlined),
                                          title: Text('设置'))),
                                  const PopupMenuItem(
                                      value: 'test',
                                      child: ListTile(
                                          leading: Icon(Icons.send_outlined),
                                          title: Text('发送测试'))),
                                  if (proctors.isNotEmpty)
                                    const PopupMenuItem(
                                        value: 'clear',
                                        child: ListTile(
                                            leading: Icon(Icons.delete_outline),
                                            title: Text('清除'))),
                                ],
                              ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
