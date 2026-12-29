import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/session/app_session_controller.dart';
import '../../../../models/book_model.dart';
import 'book_details_screen.dart';
import 'login_screen.dart';

class MainShellScreen extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;

  const MainShellScreen({
    super.key,
    required this.localeController,
    required this.sessionController,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  bool get _isArabic => widget.localeController.isArabic;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.sessionController,
      builder: (context, _) {
        final pages = [
          _BrowseTab(
            localeController: widget.localeController,
            sessionController: widget.sessionController,
          ),
          _FavoritesTab(
            localeController: widget.localeController,
            sessionController: widget.sessionController,
          ),
          _ProfileTab(
            localeController: widget.localeController,
            sessionController: widget.sessionController,
          ),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: pages[_currentIndex],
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
                icon: const Icon(Icons.person_outline_rounded),
                activeIcon: const Icon(Icons.person_rounded),
                label: _isArabic ? 'حسابي' : 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BrowseTab extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;

  const _BrowseTab({
    required this.localeController,
    required this.sessionController,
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

  @override
  Widget build(BuildContext context) {
    final allBooks = widget.sessionController.books;
    final filtered = _filterBooks(allBooks);
    final categories = _categoryKeys(allBooks);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.background,
        title: Text(
          _isArabic ? 'مكتبة الكتب' : 'Book Library',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: widget.localeController.toggleLanguage,
            icon: const Icon(Icons.language, color: AppColors.background, size: 18),
            label: Text(
              _isArabic ? 'EN' : 'AR',
              style: const TextStyle(
                color: AppColors.background,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.cardSurface,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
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
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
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
                      borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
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
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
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
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primaryDark
                                    : AppColors.borderLight,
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
                      labelStyle: TextStyle(
                        color: _onlyAvailable
                            ? AppColors.availableGreen
                            : AppColors.textMuted,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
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
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final book = filtered[index];
                      return _WattpadBookCard(
                        book: book,
                        isArabic: _isArabic,
                        onTap: () {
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
                        },
                        onToggleFavorite: () =>
                            widget.sessionController.toggleFavorite(book.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;

  const _FavoritesTab({
    required this.localeController,
    required this.sessionController,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = localeController.isArabic;
    final favorites = sessionController.favoriteBooks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.background,
        title: Text(
          isArabic ? 'قائمة المفضلة' : 'Favorites',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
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
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final book = favorites[index];
                return _WattpadBookCard(
                  book: book,
                  isArabic: isArabic,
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
                  onToggleFavorite: () => sessionController.toggleFavorite(book.id),
                );
              },
            ),
    );
  }
}

class _ProfileTab extends StatefulWidget {
  final LocaleController localeController;
  final AppSessionController sessionController;

  const _ProfileTab({
    required this.localeController,
    required this.sessionController,
  });

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  bool get _isArabic => widget.localeController.isArabic;

  @override
  void initState() {
    super.initState();
    final user = widget.sessionController.currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    widget.sessionController.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primaryDark,
        content: Text(
          _isArabic
              ? 'تم تحديث بيانات الملف الشخصي'
              : 'Profile updated successfully',
        ),
      ),
    );
  }

  void _logout() {
    widget.sessionController.clearSession();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          localeController: widget.localeController,
          sessionController: widget.sessionController,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.sessionController.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.background,
        title: Text(
          _isArabic ? 'الملف الشخصي' : 'Profile',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.surfaceTint,
                      child: const Icon(
                        Icons.person_rounded,
                        size: 30,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? '',
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? '',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: _isArabic ? 'الاسم الكامل' : 'Full Name',
                  prefixIcon: const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: AppColors.cardSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return _isArabic ? 'الاسم مطلوب' : 'Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: _isArabic ? 'البريد الإلكتروني' : 'Email',
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: AppColors.cardSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty ||
                      !value.contains('@') ||
                      !value.contains('.')) {
                    return _isArabic
                        ? 'أدخلي بريداً إلكترونياً صحيحاً'
                        : 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _isArabic ? 'حفظ التعديلات' : 'Save Changes',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: widget.localeController.toggleLanguage,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.language),
                label: Text(
                  _isArabic ? 'Switch to English (LTR)' : 'التبديل إلى العربية (RTL)',
                ),
              ),
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: _logout,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.favoriteRose,
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(
                  _isArabic ? 'تسجيل الخروج' : 'Sign Out',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WattpadBookCard extends StatelessWidget {
  final BookModel book;
  final bool isArabic;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _WattpadBookCard({
    required this.book,
    required this.isArabic,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 60,
              height: 82,
              decoration: BoxDecoration(
                color: AppColors.surfaceTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentLight),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.primaryDark,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          book.title(isArabic),
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        onPressed: onToggleFavorite,
                        icon: Icon(
                          book.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: book.isFavorite
                              ? AppColors.favoriteRose
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${book.author(isArabic)} • ${book.category(isArabic)}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.description(isArabic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: book.isAvailable
                              ? AppColors.badgeSoftGreen
                              : AppColors.surfaceTint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          book.isAvailable
                              ? (isArabic
                                  ? 'متوفر (${book.availableQuantity})'
                                  : 'Available (${book.availableQuantity})')
                              : (isArabic ? 'غير متوفر' : 'Unavailable'),
                          style: TextStyle(
                            color: book.isAvailable
                                ? AppColors.availableGreen
                                : AppColors.textMuted,
                            fontWeight: FontWeight.bold,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      Text(
                        '\$${book.rentalPricePerDay.toStringAsFixed(1)}/${isArabic ? 'يوم' : 'day'}',
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}