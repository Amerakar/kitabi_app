import 'package:flutter_test/flutter_test.dart';
import 'package:kitabi_app/core/localization/locale_controller.dart';
import 'package:kitabi_app/core/session/app_session_controller.dart';
import 'package:kitabi_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('BookRentalApp renders LoginScreen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final localeController = LocaleController();
    final sessionController = AppSessionController();

    await tester.pumpWidget(
      BookRentalApp(
        localeController: localeController,
        sessionController: sessionController,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}