import 'package:flutter/material.dart';

/// ملف ألوان موحد يجمع هويتكِ (النهدي/البنفسجي) والأسماء المشتركة مع فرع الفريق.
class AppColors {
  AppColors._();

  // الألوان الخمسة الأساسية للهوية
  static const Color primaryDark = Color(0xFF4B2856); // بنفسجي داكن (AppBar، أزرار رئيسية، عناوين بارزة)
  static const Color primary = Color(0xFF795486);     // بنفسجي متوسط (أيقونات التصنيفات، شارات، تركيز الحقول)
  static const Color accentLight = Color(0xFFB99BC4); // ليلكي متوسط (حدود الحقول، فواصل، أزرار ثانوية)
  static const Color surfaceTint = Color(0xFFE9DFEC); // ليلكي فاتح (خلفية أقسام البطاقات والوصف)
  static const Color background = Color(0xFFFFFFFF);  // أبيض نقي (خلفية الشاشة العامة، حقول الإدخال، نص الأزرار الداكنة)

  // ألوان مساعدة
  static const Color textDark = Color(0xFF1E1624);       // نص أساسي عالي التباين
  static const Color textMuted = Color(0xFF6E6275);      // نص ثانوي / وصف / placeholder
  static const Color cardSurface = Color(0xFFF6F2F8);    // خلفية خفيفة جداً للبطاقات الفرعية
  static const Color borderLight = Color(0xFFD5C4DC);    // إطار خفيف للحقول والشارات
  static const Color availableGreen = Color(0xFF2E7D32); // حالة "متوفر" في بطاقات الكتب وتفاصيلها
  static const Color badgeSoftGreen = Color(0xFFE8F5E9); // خلفية ناعمة لحالة "متوفر"
  static const Color favoriteRose = Color(0xFFD84A6A);   // قلب المفضلة عند التفعيل

  // أسماء توافقية مع فرع الفريق (لتفادي أخطاء الاستيراد أثناء الدمج)
  static const Color softLavender = accentLight;
  static const Color deepPurple = primaryDark;
  static const Color success = availableGreen;
  static const Color warning = Color(0xFFEF6C00);
  static const Color danger = favoriteRose;
}