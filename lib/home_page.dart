import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import '../theme/app_colors.dart';
import 'book_view.dart';
import 'books_page.dart';
import 'orders_page.dart';
import 'report_page.dart';

/// Web-only admin dashboard shell. Mount only behind the admin role gate,
/// never inside the borrower MainShellScreen.
class MainTabs extends StatefulWidget {
  const MainTabs({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 2).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();

    final titles = <String>[
      state.tr('إدارة الكتب والمخزون', 'Books & Inventory'),
      state.tr('متابعة الطلبيات', 'Orders Management'),
      state.tr('التقارير التحليلية', 'Analytics & Reports'),
    ];

    const views = <Widget>[
      InventoryView(),
      OrdersView(),
      SummaryView(),
    ];

    return Directionality(
      textDirection: state.direction,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktopWeb = constraints.maxWidth >= 700;
          final isWideWeb = constraints.maxWidth >= 1060;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              title: Row(
                children: [
                  const Icon(Icons.admin_panel_settings_outlined, size: 22),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      '${state.tr('لوحة تحكم المكتبة', 'Library Admin Panel')} — ${titles[_tab]}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: state.toggleLang,
                    icon: const Icon(Icons.language, size: 18),
                    label: Text(state.isArabic ? 'EN' : 'عربي'),
                  ),
                ),
              ],
            ),
            body: Row(
              children: [
                if (isDesktopWeb) ...[
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.cardSurface,
                      border: BorderDirectional(
                        end: BorderSide(color: AppColors.borderLight),
                      ),
                    ),
                    child: NavigationRail(
                      backgroundColor: AppColors.cardSurface,
                      extended: isWideWeb,
                      selectedIndex: _tab,
                      onDestinationSelected: (i) => setState(() => _tab = i),
                      indicatorColor: AppColors.softLavender,
                      selectedIconTheme: const IconThemeData(
                        color: AppColors.deepPurple,
                      ),
                      selectedLabelTextStyle: const TextStyle(
                        color: AppColors.deepPurple,
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedIconTheme: const IconThemeData(
                        color: AppColors.textMuted,
                      ),
                      unselectedLabelTextStyle: const TextStyle(
                        color: AppColors.textMuted,
                      ),
                      destinations: [
                        NavigationRailDestination(
                          icon: const Icon(Icons.menu_book_outlined),
                          selectedIcon: const Icon(Icons.menu_book),
                          label: Text(state.tr('الكتب', 'Books')),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.receipt_long_outlined),
                          selectedIcon: const Icon(Icons.receipt_long),
                          label: Text(state.tr('الطلبيات', 'Orders')),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.bar_chart_outlined),
                          selectedIcon: const Icon(Icons.bar_chart),
                          label: Text(state.tr('التقارير', 'Reports')),
                        ),
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: IndexedStack(index: _tab, children: views),
                ),
              ],
            ),
            bottomNavigationBar: isDesktopWeb
                ? null
                : NavigationBar(
                    backgroundColor: AppColors.cardSurface,
                    indicatorColor: AppColors.softLavender,
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => setState(() => _tab = i),
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.menu_book_outlined),
                        selectedIcon: const Icon(Icons.menu_book),
                        label: state.tr('الكتب', 'Books'),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.receipt_long_outlined),
                        selectedIcon: const Icon(Icons.receipt_long),
                        label: state.tr('الطلبيات', 'Orders'),
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.bar_chart_outlined),
                        selectedIcon: const Icon(Icons.bar_chart),
                        label: state.tr('التقارير', 'Reports'),
                      ),
                    ],
                  ),
            floatingActionButton: _tab == 0
                ? FloatingActionButton.extended(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const EditBookView(),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(state.tr('إضافة كتاب', 'Add Book')),
                  )
                : null,
          );
        },
      ),
    );
  }
}
