import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'core/localization/locale_controller.dart';
import 'core/theme/app_theme.dart';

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

  @override
  void dispose() {
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _localeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'مكتبتنا - Book Rental',
          theme: AppTheme.lightTheme,
          locale: _localeController.locale,
          builder: (context, child) {
            return Directionality(
              textDirection: _localeController.isArabic
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: kIsWeb
              ? _TempPlaceholderScreen(
                  title: 'لوحة تحكم الويب (Flutter Web)',
                  onToggleLang: _localeController.toggleLanguage,
                )
              : _TempPlaceholderScreen(
                  title: 'تطبيق المستعير (Mobile)',
                  onToggleLang: _localeController.toggleLanguage,
                ),
        );
      },
    );
  }
}

class _TempPlaceholderScreen extends StatelessWidget {
  final String title;
  final VoidCallback onToggleLang;

  const _TempPlaceholderScreen({
    required this.title,
    required this.onToggleLang,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: onToggleLang,
            child: const Text(
              'AR / EN',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'الأساس جاهز — $title',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}