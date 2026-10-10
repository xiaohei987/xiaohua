import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_colors.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/gradient_background.dart';
import '../widgets/primary_button.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _realName = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  bool _loading = false;
  bool _showPwd1 = false;
  bool _showPwd2 = false;

  @override
  void dispose() {
    _username.dispose();
    _realName.dispose();
    _phone.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.I.resetPassword(
        username: _username.text.trim(),
        realName: _realName.text.trim(),
        phone: _phone.text.trim(),
        newPassword: _password.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('密码重置成功，请使用新密码登录'),
          duration: Duration(milliseconds: 1500),
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(describeError(e)),
          backgroundColor: Colors.red.shade400,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.secondary,
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // lock_reset 图标
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withOpacity(0.12),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.lock_reset,
                        size: 44,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '找回密码',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '请输入账号、名字和注册时的手机号以验证身份',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 22),
                    // 表单卡片
                    Container(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.65),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowOuter,
                            blurRadius: 28,
                            offset: Offset(0, 14),
                          ),
                          BoxShadow(
                            color: AppColors.innerHighlight,
                            blurRadius: 2,
                            offset: Offset(0, -1),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _field(
                              controller: _username,
                              hint: '请输入账号',
                              icon: Icons.person_outline,
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                final s = (v ?? '').trim();
                                if (s.isEmpty) return '请输入账号';
                                if (s.length < 3 || s.length > 50) {
                                  return '账号长度需 3 ~ 50 位';
                                }
                                if (!RegExp(r'^\d+$').hasMatch(s)) {
                                  return '账号只能包含数字';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _realName,
                              hint: '请输入名字',
                              icon: Icons.badge_outlined,
                              validator: (v) {
                                final s = (v ?? '').trim();
                                if (s.isEmpty) return '请输入名字';
                                if (s.length > 50) return '名字长度不能超过 50 位';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _phone,
                              hint: '请输入注册时的手机号',
                              icon: Icons.phone_android_outlined,
                              keyboardType: TextInputType.phone,
                              validator: (v) {
                                final s = (v ?? '').trim();
                                if (s.isEmpty) return '请输入手机号';
                                if (!RegExp(r'^1\d{10}$').hasMatch(s)) {
                                  return '手机号格式不正确';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _password,
                              hint: '新密码（≥ 8 位，需包含字母和数字）',
                              icon: Icons.lock_outline,
                              obscure: !_showPwd1,
                              suffix: IconButton(
                                onPressed: () =>
                                    setState(() => _showPwd1 = !_showPwd1),
                                icon: Icon(
                                  _showPwd1
                                      ? Icons.visibility
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                color: Colors.grey,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return '请输入新密码';
                                if (v.length < 8) return '密码至少 8 位';
                                if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)')
                                    .hasMatch(v)) {
                                  return '密码需包含字母和数字';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _password2,
                              hint: '再次输入新密码',
                              icon: Icons.lock_outline,
                              obscure: !_showPwd2,
                              suffix: IconButton(
                                onPressed: () =>
                                    setState(() => _showPwd2 = !_showPwd2),
                                icon: Icon(
                                  _showPwd2
                                      ? Icons.visibility
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                color: Colors.grey,
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return '请再次输入密码';
                                if (v != _password.text) return '两次密码不一致';
                                return null;
                              },
                            ),
                            const SizedBox(height: 26),
                            PrimaryButton(
                              label: '重置密码',
                              loading: _loading,
                              onPressed: _handleSubmit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () => context.pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.secondary,
                      ),
                      child: const Text('返回登录'),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      autocorrect: false,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.grey.shade500, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.red.shade300, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.red.shade400, width: 1.6),
        ),
      ),
      validator: validator,
    );
  }
}
