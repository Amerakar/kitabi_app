import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/library.dart';
import 'book_view.dart';
import 'books_page.dart';
import 'orders_page.dart';
import 'report_page.dart';

class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelfState>();
    const views = [
      InventoryView(),
      OrdersView(),
      SummaryView(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(state.tr('إدارة المكتبة', 'Library Manager')),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: state.toggleLang,
            icon: const Icon(Icons.language, size: 18),
            label: Text(state.isArabic ? 'EN' : 'عربي'),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: views),
      bottomNavigationBar: NavigationBar(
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
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => const EditBookView()),
              ),
              icon: const Icon(Icons.add),
              label: Text(state.tr('إضافة كتاب', 'Add Book')),
            )
          : null,
    );
  }
}
