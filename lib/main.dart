import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/localization/locale_controller.dart';
import 'core/session/app_session_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/auth_and_browse/presentation/screens/login_screen.dart';
import 'features/auth_and_browse/presentation/screens/main_shell_screen.dart';
import 'models/user_model.dart';

const String _kSavedUserIdKey = 'kitabi_session_user_id';
const String _kSavedUserNameKey = 'kitabi_session_user_name';
const String _kSavedUserEmailKey = 'kitabi_session_user_email';
const String _kSavedUserRoleKey = 'kitabi_session_user_role';
const String _kSavedUserTokenKey = 'kitabi_session_token';

Future<void> _restoreSavedSession(AppSessionController sessionController) async {
  final prefs = await SharedPreferences.getInstance();
  final email = prefs.getString(_kSavedUserEmailKey)?.trim() ?? '';
  final token = prefs.getString(_kSavedUserTokenKey)?.trim() ?? '';
  if (email.isEmpty || token.isEmpty) return;

  final id = prefs.getString(_kSavedUserIdKey) ?? 'restored_user';
  final name = prefs.getString(_kSavedUserNameKey) ?? email.split('@').first;
  final savedRole = prefs.getString(_kSavedUserRoleKey) ?? 'borrower';
  final isOwner =
      email.toLowerCase() == kLibraryOwnerEmail.trim().toLowerCase();

  final user = UserModel(
    id: id,
    name: isOwner ? 'Library Owner' : name,
    email: email,
    role: isOwner ? 'admin' : savedRole,
    token: token,
  );

  sessionController.setSession(user: user, token: token);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localeController = LocaleController();
  final sessionController = AppSessionController();

  await _restoreSavedSession(sessionController);

  runApp(
    BookRentalApp(
      localeController: localeController,
      sessionController: sessionController,
    ),
  );
}

class BookRentalApp extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;

  const BookRentalApp({
    super.key,
    required this.localeController,
    required this.sessionController,
  });

  @override
  State<BookRentalApp> createState() => _BookRentalAppState();
}

class _BookRentalAppState extends State<BookRentalApp> {
  @override
  void dispose() {
    widget.localeController.dispose();
    widget.sessionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.localeController,
        widget.sessionController,
      ]),
      builder: (context, _) {
        final Widget startScreen = widget.sessionController.isLoggedIn
            ? MainShellScreen(
                localeController: widget.localeController,
                sessionController: widget.sessionController,
              )
            : LoginScreen(
                localeController: widget.localeController,
                sessionController: widget.sessionController,
              );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'مكتبتنا - Book Rental',
          theme: AppTheme.lightTheme,
          locale: widget.localeController.locale,
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            return Directionality(
              textDirection: widget.localeController.isArabic
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: startScreen,
        );
      },
    );
  }
}