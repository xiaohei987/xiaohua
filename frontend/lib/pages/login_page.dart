import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_colors.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/payment_monitor_service.dart';
import '../services/token_storage.dart';
import '../widgets/brand_logo.dart';
import '../widgets/gradient_background.dart';
import '../widgets/primary_button.dart';

class LoginPage extends StatefulWidget {
  /// 注册页注册成功后回填用户名（可选）
  final String? prefilledUsername;
  const LoginPage({super.key, this.prefilledUsername});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  bool _showPwd = false;
  bool _remember = true;
  bool _loading = false;

  late final AnimationController _animCtl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    if (widget.prefilledUsername != null) {
      _usernameCtl.text = widget.prefilledUsername!;
    }
    _animCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _animCtl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtl, curve: Curves.easeOutCubic));
    _animCtl.forward();
  }

  @override
  void dispose() {
    _animCtl.dispose();
    _usernameCtl.dispose();
    _passwordCtl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await AuthService.I.login(
        _usernameCtl.text.trim(),
        _passwordCtl.text,
      );
      await TokenStorage.I.save(
        token: result.token,
        user: result.user.toJson(),
        remember: _remember,
      );
      unawaited(_configurePaymentMonitor());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('登录成功'),
          duration: Duration(milliseconds: 600),
        ),
      );
      context.go('/home');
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

  Future<void> _configurePaymentMonitor() async {
    try {
      await PaymentMonitorService.I.ensureConfigured(requestPermission: true);
    } catch (e, stackTrace) {
      debugPrint('PaymentMonitor login configuration failed: $e\n$stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: FadeTransition(
                  opacity: _fade,
                  child: SlideTransition(
                    position: _slide,
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        const BrandLogo(),
                        const SizedBox(height: 32),
                        _buildCard(),
                        const SizedBox(height: 18),
                        _buildRegisterFooter(),
                        const SizedBox(height: 20),
                        Text(
                          '© 2026 小桦补习班',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 16),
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

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.65), width: 1.5),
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
            TextFormField(
              controller: _usernameCtl,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
              decoration: _decoration(
                hint: '请输入账号',
                icon: Icons.person_outline,
              ),
              validator: (v) {
                final s = (v ?? '').trim();
                if (s.isEmpty) return '请输入账号';
                if (s.length < 3 || s.length > 50) return '账号长度需 3 ~ 50 位';
                if (!RegExp(r'^\d+$').hasMatch(s)) return '账号只能包含数字';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordCtl,
              obscureText: !_showPwd,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _handleLogin(),
              decoration: _decoration(
                hint: '请输入密码',
                icon: Icons.lock_outline,
                suffix: IconButton(
                  onPressed: () => setState(() => _showPwd = !_showPwd),
                  icon: Icon(
                    _showPwd
                        ? Icons.visibility
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  color: Colors.grey,
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return '请输入密码';
                if (v.length < 8) return '密码长度需至少 8 位';
                return null;
              },
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: _remember,
                    onChanged: (v) => setState(() => _remember = v ?? false),
                    activeColor: AppColors.primary,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '记住我',
                  style: TextStyle(color: Colors.black87, fontSize: 13),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.push('/forgot'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    '忘记密码？',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: '登 录',
              loading: _loading,
              onPressed: _handleLogin,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '还没有账号？',
          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
        ),
        GestureDetector(
          onTap: () async {
            final newUsername = await context.push<String>('/register');
            if (newUsername != null && newUsername.isNotEmpty) {
              setState(() {
                _usernameCtl.text = newUsername;
                _passwordCtl.clear();
              });
            }
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              '立即注册',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.grey.shade500, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.inputFill,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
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
    );
  }
}
