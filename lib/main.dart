import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/localization/locale_controller.dart';
import 'core/session/app_session_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/auth_and_browse/presentation/screens/login_screen.dart';
import 'features/auth_and_browse/presentation/screens/main_shell_screen.dart';

void main() {
  runApp(const BookRentalApp());
}

class BookRentalApp extends StatefulWidget {
  const BookRentalApp({super.key});

  @override
  State<BookRentalApp> createState() => _BookRentalAppState();
}

class _BookRentalAppState extends State<BookRentalApp> {
  final LocaleController _localeController = LocaleController();
  final AppSessionController _sessionController = AppSessionController();

  @override
  void dispose() {
    _localeController.dispose();
    _sessionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_localeController, _sessionController]),
      builder: (context, _) {
        final Widget startScreen = _sessionController.isLoggedIn
            ? MainShellScreen(
                localeController: _localeController,
                sessionController: _sessionController,
              )
            : LoginScreen(
                localeController: _localeController,
                sessionController: _sessionController,
              );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'مكتبتنا - Book Rental',
          theme: AppTheme.lightTheme,
          locale: _localeController.locale,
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
              textDirection: _localeController.isArabic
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