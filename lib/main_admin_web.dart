import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/library.dart';
import 'app_colors.dart'; // أو theme/app_colors.dart حسب المسار الموجود لديكم
import 'home_page.dart';  // النسخة التي تحتوي MainTabs وتستوردها حالياً

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ShelfState(),
      child: const ShelfApp(),
    ),
  );
}

class ShelfApp extends StatelessWidget {
  const ShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondaryContainer: AppColors.softLavender,
      onSecondaryContainer: AppColors.deepPurple,
    );

    return MaterialApp(
      title: 'Library Admin Web',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AppColors.background,
      ),
      builder: (context, child) {
        final direction = context.select<ShelfState, TextDirection>(
          (s) => s.direction,
        );
        return Directionality(
          textDirection: direction,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainTabs(),
    );
  }
}