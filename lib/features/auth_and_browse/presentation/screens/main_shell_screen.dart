import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/session/app_session_controller.dart';
import '../../../../data/library.dart';
import '../../../../home_page.dart';
import '../../../../models/book_model.dart';
import '../../../../orders/notification_model.dart';
import '../../../../orders/screens/admin_orders_screen.dart';
import '../../../../orders/screens/my_orders_screen.dart';
import '../../../../orders/screens/notifications_screen.dart';
import 'book_details_screen.dart';
import 'profile_screen.dart';

/// متحكم محفظة خفيف (يبدأ بـ 20 عملة).
/// يُفضّل نقله لاحقاً إلى `lib/core/wallet/wallet_controller.dart` وتمريره من `main.dart`.
class WalletController extends ChangeNotifier {
  int _coins;
  final List<String> _history = [];

  WalletController({int initialCoins = 20}) : _coins = initialCoins;

  int get coins => _coins;
  List<String> get history => List.unmodifiable(_history);

  bool canAfford(int cost) => cost >= 0 && _coins >= cost;

  bool trySpendCoins(int cost, {String? reason}) {
    if (cost < 0 || _coins < cost) return false;
    _coins -= cost;
    _history.insert(0, '-$cost ${reason ?? 'Borrow'}');
    notifyListeners();
    return true;
  }

  void refundCoins(int amount, {String? reason}) {
    if (amount <= 0) return;
    _coins += amount;
    _history.insert(0, '+$amount ${reason ?? 'Refund'}');
    notifyListeners();
  }
}

class MainShellScreen extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;
  final WalletController? walletController;

  const MainShellScreen({
    super.key,
    required this.localeController,
    required this.sessionController,
    this.walletController,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  late final WalletController _walletController;
  late final bool _ownsWallet;

  bool get _isArabic => widget.localeController.isArabic;

  bool get _isAdminUser {
    final user = widget.sessionController.currentUser;
    if (user == null) return false;
    final role = user.role.trim().toLowerCase();
    return user.isAdmin || role == 'owner' || role == 'librarian';
  }

  @override
  void initState() {
    super.initState();
    _ownsWallet = widget.walletController == null;
    _walletController =
        widget.walletController ?? WalletController(initialCoins: 20);
  }

  @override
  void dispose() {
    if (_ownsWallet) {
      _walletController.dispose();
    }
    super.dispose();
  }

  void _openProfileScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          localeController: widget.localeController,
          sessionController: widget.sessionController,
          walletController: _walletController,
        ),
      ),
    );
  }

  void _openAdminHubSheet(BuildContext context) {
    if (!_isAdminUser) return;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.of(sheetCtx).padding.bottom;
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isArabic ? 'أدوات صاحب المكتبة' : 'Library Owner Tools',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.dashboard_customize_rounded,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    _isArabic
                        ? 'فتح لوحة تحكم الويب (MainTabs)'
                        : 'Open Web Admin Dashboard (MainTabs)',
                  ),
                  subtitle: Text(
                    kIsWeb
                        ? (_isArabic ? 'جاهزة للويب' : 'Running on Web')
                        : (_isArabic
                            ? 'مصممة للويب — يُفضّل فتحها على المتصفح'
                            : 'Web-oriented shell — best on browser'),
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ChangeNotifierProvider<ShelfState>(
                          create: (_) => ShelfState(),
                          child: const MainTabs(),
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.assignment_turned_in_outlined,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    _isArabic
                        ? 'إدارة طلبات الاستعارة (AdminOrdersScreen)'
                        : 'Manage Borrow Orders',
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const AdminOrdersScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    _isArabic
                        ? 'إشعارات أمين المكتبة (Librarian)'
                        : 'Librarian Notifications',
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificationsScreen(
                          role: NotificationTargetRole.librarian,
                          allowRoleSwitch: false,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showWalletSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.of(sheetCtx).padding.bottom;
        return AnimatedBuilder(
          animation: _walletController,
          builder: (context, _) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _isArabic ? 'محفظة العملات' : 'Coin Wallet',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceTint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_walletController.coins} ${_isArabic ? 'عملة' : 'coins'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_walletController.history.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          _isArabic
                              ? 'لا توجد عمليات خصم بعد. رصيدك الابتدائي 20 عملة.'
                              : 'No transactions yet. Starting balance is 20 coins.',
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 180),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: _walletController.history.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, i) => ListTile(
                            dense: true,
                            leading: const Icon(
                              Icons.history_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            title: Text(_walletController.history[i]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.sessionController,
        _walletController,
      ]),
      builder: (context, _) {
        final isAdmin = _isAdminUser;
        final pages = [
          _BrowseTab(
            localeController: widget.localeController,
            sessionController: widget.sessionController,
            walletController: _walletController,
            isAdmin: isAdmin,
            onOpenAdminHub: () => _openAdminHubSheet(context),
            onOpenWallet: () => _showWalletSheet(context),
            onOpenProfile: () => _openProfileScreen(context),
          ),
          _FavoritesTab(
            localeController: widget.localeController,
            sessionController: widget.sessionController,
            walletController: _walletController,
            isAdmin: isAdmin,
            onOpenAdminHub: () => _openAdminHubSheet(context),
            onOpenWallet: () => _showWalletSheet(context),
            onOpenProfile: () => _openProfileScreen(context),
          ),
          const MyOrdersScreen(),
          const NotificationsScreen(
            role: NotificationTargetRole.borrower,
          ),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            selectedItemColor: AppColors.primaryDark,
            unselectedItemColor: AppColors.textMuted,
            backgroundColor: AppColors.cardSurface,
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.explore_outlined),
                activeIcon: const Icon(Icons.explore_rounded),
                label: _isArabic ? 'تصفح' : 'Browse',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.favorite_border_rounded),
                activeIcon: const Icon(Icons.favorite_rounded),
                label: _isArabic ? 'المفضلة' : 'Favorites',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.receipt_long_outlined),
                activeIcon: const Icon(Icons.receipt_long_rounded),
                label: _isArabic ? 'الطلبات' : 'Orders',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.notifications_none_rounded),
                activeIcon: const Icon(Icons.notifications_rounded),
                label: _isArabic ? 'الإشعارات' : 'Alerts',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isArabic;
  final int coins;
  final bool isAdmin;
  final VoidCallback? onOpenAdminHub;
  final VoidCallback onToggleLanguage;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenProfile;

  const _TopShellAppBar({
    required this.title,
    required this.isArabic,
    required this.coins,
    required this.isAdmin,
    this.onOpenAdminHub,
    required this.onToggleLanguage,
    required this.onOpenWallet,
    required this.onOpenProfile,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: AppColors.background,
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 14,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      actions: [
        if (isAdmin && onOpenAdminHub != null)
          IconButton(
            tooltip: isArabic ? 'لوحة تحكم الويب' : 'Web Admin Panel',
            onPressed: onOpenAdminHub,
            icon: const Icon(Icons.admin_panel_settings_rounded, size: 24),
          ),
        InkWell(
          onTap: onOpenWallet,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.background.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  size: 18,
                  color: Colors.amber,
                ),
                const SizedBox(width: 4),
                Text(
                  '$coins',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: onToggleLanguage,
          child: Text(
            isArabic ? 'EN' : 'AR',
            style: const TextStyle(
              color: AppColors.background,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: IconButton(
            tooltip: isArabic ? 'حسابي' : 'Profile',
            onPressed: onOpenProfile,
            icon: const Icon(Icons.account_circle_outlined, size: 26),
          ),
        ),
      ],
    );
  }
}

class _BrowseTab extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;
  final WalletController walletController;
  final bool isAdmin;
  final VoidCallback onOpenAdminHub;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenProfile;

  const _BrowseTab({
    required this.localeController,
    required this.sessionController,
    required this.walletController,
    required this.isAdmin,
    required this.onOpenAdminHub,
    required this.onOpenWallet,
    required this.onOpenProfile,
  });

  @override
  State<_BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<_BrowseTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategoryKey = 'all';
  String _searchQuery = '';
  bool _onlyAvailable = false;

  bool get _isArabic => widget.localeController.isArabic;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _categoryKeys(List<BookModel> books) {
    final keys = <String>['all'];
    for (final book in books) {
      if (!keys.contains(book.categoryEn)) {
        keys.add(book.categoryEn);
      }
    }
    return keys;
  }

  String _categoryLabel(List<BookModel> books, String key) {
    if (key == 'all') {
      return _isArabic ? 'الكل' : 'All';
    }
    for (final b in books) {
      if (b.categoryEn == key) {
        return _isArabic ? b.categoryAr : b.categoryEn;
      }
    }
    return key;
  }

  List<BookModel> _filterBooks(List<BookModel> books) {
    return books.where((book) {
      final matchesCategory =
          _selectedCategoryKey == 'all' || book.categoryEn == _selectedCategoryKey;
      final matchesAvailability = !_onlyAvailable || book.isAvailable;

      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return matchesCategory && matchesAvailability;

      final matchesSearch = book.titleAr.toLowerCase().contains(q) ||
          book.titleEn.toLowerCase().contains(q) ||
          book.authorAr.toLowerCase().contains(q) ||
          book.authorEn.toLowerCase().contains(q) ||
          book.categoryAr.toLowerCase().contains(q) ||
          book.categoryEn.toLowerCase().contains(q);

      return matchesCategory && matchesAvailability && matchesSearch;
    }).toList();
  }

  Map<String, List<BookModel>> _groupByCategory(List<BookModel> books) {
    final map = <String, List<BookModel>>{};
    for (final book in books) {
      final key = _isArabic ? book.categoryAr : book.categoryEn;
      map.putIfAbsent(key, () => []).add(book);
    }
    return map;
  }

  void _openBookDetails(BookModel book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(
          bookId: book.id,
          localeController: widget.localeController,
          sessionController: widget.sessionController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allBooks = widget.sessionController.books;
    final filtered = _filterBooks(allBooks);
    final categories = _categoryKeys(allBooks);
    final grouped = _groupByCategory(filtered);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _TopShellAppBar(
        title: _isArabic ? 'مكتبة الكتب' : 'Book Library',
        isArabic: _isArabic,
        coins: widget.walletController.coins,
        isAdmin: widget.isAdmin,
        onOpenAdminHub: widget.onOpenAdminHub,
        onToggleLanguage: widget.localeController.toggleLanguage,
        onOpenWallet: widget.onOpenWallet,
        onOpenProfile: widget.onOpenProfile,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.cardSurface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: _isArabic
                        ? 'ابحثي بالاسم، المؤلف، أو التصنيف...'
                        : 'Search by title, author, or category...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear_rounded, color: AppColors.textMuted),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final key = categories[index];
                            final selected = key == _selectedCategoryKey;
                            return ChoiceChip(
                              label: Text(_categoryLabel(allBooks, key)),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategoryKey = key),
                              selectedColor: AppColors.primaryDark,
                              backgroundColor: AppColors.background,
                              labelStyle: TextStyle(
                                color: selected
                                    ? AppColors.background
                                    : AppColors.textDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(_isArabic ? 'المتوفرة' : 'Available'),
                      selected: _onlyAvailable,
                      onSelected: (v) => setState(() => _onlyAvailable = v),
                      selectedColor: AppColors.badgeSoftGreen,
                      checkmarkColor: AppColors.availableGreen,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      _isArabic
                          ? 'لا توجد كتب مطابقة لبحثكِ حالياً'
                          : 'No matching books found',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    children: [
                      _CategoryShelfSection(
                        title: _isArabic ? 'مقترحات من أجلك' : 'Picked for You',
                        books: filtered,
                        isArabic: _isArabic,
                        onTapBook: _openBookDetails,
                        onToggleFavorite: (id) =>
                            widget.sessionController.toggleFavorite(id),
                      ),
                      const SizedBox(height: 18),
                      ...grouped.entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: _CategoryShelfSection(
                            title: entry.key,
                            books: entry.value,
                            isArabic: _isArabic,
                            onTapBook: _openBookDetails,
                            onToggleFavorite: (id) =>
                                widget.sessionController.toggleFavorite(id),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CategoryShelfSection extends StatelessWidget {
  final String title;
  final List<BookModel> books;
  final bool isArabic;
  final ValueChanged<BookModel> onTapBook;
  final ValueChanged<String> onToggleFavorite;

  const _CategoryShelfSection({
    required this.title,
    required this.books,
    required this.isArabic,
    required this.onTapBook,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              Text(
                '${books.length}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 235,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final book = books[index];
              final coinCost = book.rentalPricePerDay.ceil();
              return SizedBox(
                width: 138,
                child: InkWell(
                  onTap: () => onTapBook(book),
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            _BookCoverBox(
                              book: book,
                              isArabic: isArabic,
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: InkWell(
                                onTap: () => onToggleFavorite(book.id),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardSurface.withValues(alpha: 0.92),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    book.isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 16,
                                    color: book.isFavorite
                                        ? AppColors.favoriteRose
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryDark.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$coinCost ${isArabic ? 'عملة' : 'c'}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        book.title(isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        book.author(isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BookCoverBox extends StatelessWidget {
  final BookModel book;
  final bool isArabic;

  const _BookCoverBox({
    required this.book,
    required this.isArabic,
  });

  List<Color> _plumPalette() {
    final key = book.categoryEn.toLowerCase();
    if (key.contains('fantasy') || key.contains('fiction')) {
      return const [Color(0xFF4A1C40), Color(0xFF8E3B7A)];
    }
    if (key.contains('tech') || key.contains('science')) {
      return const [Color(0xFF2E1437), Color(0xFF6A2C70)];
    }
    if (key.contains('romance') || key.contains('drama')) {
      return const [Color(0xFF5C1E4B), Color(0xFFA83D77)];
    }
    return const [AppColors.primaryDark, AppColors.primary];
  }

  @override
  Widget build(BuildContext context) {
    final colors = _plumPalette();
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          border: Border.all(color: AppColors.borderLight),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.auto_stories_rounded,
              color: Colors.white70,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              book.title(isArabic),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;
  final WalletController walletController;
  final bool isAdmin;
  final VoidCallback onOpenAdminHub;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenProfile;

  const _FavoritesTab({
    required this.localeController,
    required this.sessionController,
    required this.walletController,
    required this.isAdmin,
    required this.onOpenAdminHub,
    required this.onOpenWallet,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = localeController.isArabic;
    final favorites = sessionController.favoriteBooks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _TopShellAppBar(
        title: isArabic ? 'قائمة المفضلة' : 'Favorites',
        isArabic: isArabic,
        coins: walletController.coins,
        isAdmin: isAdmin,
        onOpenAdminHub: onOpenAdminHub,
        onToggleLanguage: localeController.toggleLanguage,
        onOpenWallet: onOpenWallet,
        onOpenProfile: onOpenProfile,
      ),
      body: favorites.isEmpty
          ? Center(
              child: Text(
                isArabic
                    ? 'لم تضيفي أي كتاب إلى المفضلة بعد'
                    : 'No favorite books yet',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 15),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final book = favorites[index];
                return ListTile(
                  tileColor: AppColors.cardSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.borderLight),
                  ),
                  leading: const Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    book.title(isArabic),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(book.author(isArabic)),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.favoriteRose,
                    ),
                    onPressed: () => sessionController.toggleFavorite(book.id),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailsScreen(
                          bookId: book.id,
                          localeController: localeController,
                          sessionController: sessionController,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}