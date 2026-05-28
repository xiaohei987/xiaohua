import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_colors.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/gradient_background.dart';
import '../widgets/primary_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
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

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.I.register(
        username: _username.text.trim(),
        password: _password.text,
        phone: _phone.text.trim(),
        realName: _realName.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('注册成功，请登录')),
      );
      // 把刚注册的用户名带回登录页
      context.pop(_username.text.trim());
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
                    const BrandLogo(logoSize: 72, showSlogan: false),
                    const SizedBox(height: 14),
                    const Text(
                      '创建新账号',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.65),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowOuter,
                            blurRadius: 28,
                            offset: const Offset(0, 14),
                          ),
                          BoxShadow(
                            color: AppColors.innerHighlight,
                            blurRadius: 2,
                            offset: const Offset(0, -1),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _field(
                              controller: _username,
                              hint: '账号（3 - 50 位数字）',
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
                              hint: '名字（必填）',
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
                              hint: '手机号',
                              icon: Icons.phone_outlined,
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
                              hint: '密码（≥ 8 位，需包含字母和数字）',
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
                                if (v == null || v.isEmpty) return '请输入密码';
                                if (v.length < 8) return '密码至少 8 位';
                                if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)').hasMatch(v)) {
                                  return '密码需包含字母和数字';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _password2,
                              hint: '再次输入密码',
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
                              label: '注 册',
                              loading: _loading,
                              onPressed: _handleRegister,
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
                      child: const Text('已有账号？返回登录'),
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
