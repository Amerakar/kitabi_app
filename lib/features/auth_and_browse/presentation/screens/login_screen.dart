import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/session/app_session_controller.dart';
import '../../../../models/user_model.dart';
import 'main_shell_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;

  const LoginScreen({
    super.key,
    required this.localeController,
    required this.sessionController,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  bool get _isArabic => widget.localeController.isArabic;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isOwnerRole(String? role) {
    final normalized = (role ?? '').trim().toLowerCase();
    return normalized == 'owner' || normalized == 'admin';
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // نقطة ربط مستقبلية مع Backend (POST /auth/login) لاستلام التوكن والدور (owner / borrower)
    await Future.delayed(const Duration(milliseconds: 600));

    final email = _emailController.text.trim();
    final derivedName = email.split('@').first;

    // اختبار محلي مؤقت فقط؛ عند ربط الـ API يُستبدل بـ response.user.role
    final isDemoOwner = email.toLowerCase() == 'admin@kitabi.com';

    final loggedInUser = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: derivedName.isEmpty ? 'User' : derivedName,
      email: email,
      role: isDemoOwner ? 'owner' : 'borrower',
      token: 'session_token_demo',
    );

    widget.sessionController.setSession(
      user: loggedInUser,
      token: loggedInUser.token ?? 'session_token_demo',
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (_isOwnerRole(loggedInUser.role)) {
      Navigator.pushReplacementNamed(context, '/admin');
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainShellScreen(
          localeController: widget.localeController,
          sessionController: widget.sessionController,
        ),
      ),
    );
  }

  Future<void> _openRegister() async {
    final registeredUser = await Navigator.push<UserModel>(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(
          localeController: widget.localeController,
          sessionController: widget.sessionController,
        ),
      ),
    );

    if (registeredUser != null && mounted) {
      _emailController.text = registeredUser.email;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextButton.icon(
              onPressed: widget.localeController.toggleLanguage,
              icon: const Icon(Icons.language, color: AppColors.primaryDark),
              label: Text(
                _isArabic ? 'English' : 'العربية',
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTint,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentLight,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        size: 42,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isArabic ? 'تسجيل الدخول' : 'Sign In',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isArabic
                          ? 'سجّل الدخول إلى حسابك'
                          : 'Sign in to browse books and manage your favorites',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: _isArabic ? 'البريد الإلكتروني' : 'Email',
                        hintText: 'name@example.com',
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: AppColors.primary,
                        ),
                        filled: true,
                        fillColor: AppColors.cardSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.borderLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.8,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return _isArabic
                              ? 'يرجى إدخال البريد الإلكتروني'
                              : 'Please enter your email';
                        }
                        if (!value.contains('@') || !value.contains('.')) {
                          return _isArabic
                              ? 'صيغة البريد الإلكتروني غير صحيحة'
                              : 'Invalid email format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: _isArabic ? 'كلمة المرور' : 'Password',
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.primary,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.primary,
                          ),
                          onPressed: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                        ),
                        filled: true,
                        fillColor: AppColors.cardSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.borderLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.8,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return _isArabic
                              ? 'يرجى إدخال كلمة المرور'
                              : 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return _isArabic
                              ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل'
                              : 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isArabic ? 'دخول' : 'Login',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isArabic ? 'ليس لديك حساب؟' : "Don't have an account?",
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                        TextButton(
                          onPressed: _openRegister,
                          child: Text(
                            _isArabic ? 'إنشاء حساب جديد' : 'Create Account',
                            style: const TextStyle(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}