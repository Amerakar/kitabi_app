import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/session/app_session_controller.dart';
import '../../../../models/user_model.dart';
import 'main_shell_screen.dart';
import 'verify_code_screen.dart';

class RegisterScreen extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;

  const RegisterScreen({
    super.key,
    required this.localeController,
    required this.sessionController,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  bool get _isArabic => widget.localeController.isArabic;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // نقطة ربط مستقبلية مع Backend لإرسال رمز التحقق إلى البريد الإلكتروني
    await Future.delayed(const Duration(milliseconds: 500));

    final pendingUser = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      role: 'borrower',
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    final verifiedUser = await Navigator.push<UserModel>(
      context,
      MaterialPageRoute(
        builder: (_) => VerifyCodeScreen(
          localeController: widget.localeController,
          pendingUser: pendingUser,
        ),
      ),
    );

    if (verifiedUser != null && mounted) {
      final token = 'session_token_${DateTime.now().millisecondsSinceEpoch}';
      widget.sessionController.setSession(
        user: verifiedUser,
        token: token,
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainShellScreen(
            localeController: widget.localeController,
            sessionController: widget.sessionController,
          ),
        ),
        (route) => false,
      );
    }
  }

  InputDecoration _buildDecoration({
    required String label,
    String? hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppColors.primary),
      suffixIcon: suffixIcon,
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
        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primaryDark),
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
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTint,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentLight,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 38,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _isArabic ? 'إنشاء حساب جديد' : 'Create Account',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isArabic
                          ? 'سجّلي بريدكِ الإلكتروني وسيتم إرسال رمز تحقق لتأكيد الحساب'
                          : 'Register with your email to receive a verification code',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _nameController,
                      decoration: _buildDecoration(
                        label: _isArabic ? 'الاسم الكامل' : 'Full Name',
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return _isArabic
                              ? 'يرجى إدخال الاسم الكامل'
                              : 'Please enter your full name';
                        }
                        if (value.trim().length < 2) {
                          return _isArabic ? 'الاسم قصير جداً' : 'Name is too short';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      decoration: _buildDecoration(
                        label: _isArabic ? 'البريد الإلكتروني' : 'Email',
                        hint: 'name@example.com',
                        prefixIcon: Icons.email_outlined,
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
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: _buildDecoration(
                        label: _isArabic ? 'كلمة المرور' : 'Password',
                        prefixIcon: Icons.lock_outline_rounded,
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
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      decoration: _buildDecoration(
                        label: _isArabic ? 'تأكيد كلمة المرور' : 'Confirm Password',
                        prefixIcon: Icons.lock_reset_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.primary,
                          ),
                          onPressed: () {
                            setState(
                              () => _obscureConfirmPassword = !_obscureConfirmPassword,
                            );
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return _isArabic
                              ? 'يرجى تأكيد كلمة المرور'
                              : 'Please confirm your password';
                        }
                        if (value != _passwordController.text) {
                          return _isArabic
                              ? 'كلمتا المرور غير متطابقتين'
                              : 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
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
                                _isArabic ? 'متابعة وتأكيد البريد' : 'Continue & Verify',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isArabic ? 'لديكِ حساب بالفعل؟' : 'Already have an account?',
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            _isArabic ? 'تسجيل الدخول' : 'Sign In',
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