import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_easy/core/widgets/app_snackbar.dart';
import 'package:shop_easy/features/auth/providers/auth_provider.dart';
import 'package:shop_easy/features/auth/screens/forgot_password_screen.dart';
import 'package:shop_easy/features/auth/screens/register_screen.dart';
import 'package:shop_easy/features/main/screens/main_layout_screen.dart';
import 'package:shop_easy/features/cart/providers/cart_notifier.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberLogin = false;
  bool _initializedRememberLogin = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedRememberLogin) {
      final auth = context.read<AuthProvider>();
      _rememberLogin = auth.isRememberLoginEnabled;
      if (auth.savedUsername.isNotEmpty) {
        _emailController.text = auth.savedUsername;
      }
      _initializedRememberLogin = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final username = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      AppSnackBar.error(
        context,
        'Vui lòng nhập tên đăng nhập và mật khẩu.',
      );
      return;
    }

    final ok = await context.read<AuthProvider>().login(
      username,
      password,
      rememberLogin: _rememberLogin,
    );
    if (ok && mounted) {
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        await context.read<CartNotifier>().loadCart(user.id);
      }
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const MainLayoutScreen(initialIndex: 0, isLoggedIn: true),
        ),
        (route) => false,
      );
    }
  }

  void _showGoogleLoginInDevelopment() {
    AppSnackBar.info(
      context,
      'Tính năng đăng nhập Google đang phát triển',
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: 450,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primaryContainer,
                        border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.35),
                            width: 2),
                      ),
                      child: Icon(Icons.lock_person_rounded,
                          size: 45, color: scheme.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Shop Easy',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chào mừng bạn quay trở lại, vui lòng đăng nhập để tiếp tục',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      labelText: 'Tên đăng nhập',
                      hintText: 'Nhập tên đăng nhập (vd: emilys)',
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: scheme.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu',
                      hintText: 'Nhập mật khẩu của bạn',
                      prefixIcon: Icon(
                        Icons.lock_outline,
                        color: scheme.primary,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );

                          if (!context.mounted) return;

                          if (result != null) {
                            setState(() {
                              _emailController.text = result['email'] ?? '';
                              _passwordController.text =
                                  result['password'] ?? '';
                            });

                            AppSnackBar.success(
                              context,
                              'Đăng ký tài khoản thành công! Vui lòng đăng nhập.',
                            );
                          }
                        },
                        child: Text(
                          'Đăng ký tài khoản',
                          style: TextStyle(color: scheme.primary),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Quên mật khẩu?',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (auth.error != null) ...[
                    Text(
                      auth.error!,
                      style: TextStyle(color: scheme.error, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('Ghi nhớ đăng nhập'),
                    value: _rememberLogin,
                    onChanged: auth.isLoading
                        ? null
                        : (value) {
                            setState(() {
                              _rememberLogin = value ?? false;
                            });
                          },
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: auth.isLoading ? null : _handleLogin,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: auth.isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: scheme.onPrimary,
                            ),
                          )
                        : const Text(
                            'Đăng nhập',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _showGoogleLoginInDevelopment,
                    icon: Icon(
                      Icons.g_mobiledata_rounded,
                      size: 28,
                      color: scheme.primary,
                    ),
                    label: Text(
                      'Đăng nhập bằng Google',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: scheme.outline),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
