import 'package:flutter/material.dart';
import '../../models/book_model.dart';
import '../../models/user_model.dart';

class AppSessionController extends ChangeNotifier {
  UserModel? _currentUser;
  String? _token;
  List<BookModel> _books = List<BookModel>.from(sampleBooks);

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoggedIn => _currentUser != null && (_token?.isNotEmpty ?? false);
  List<BookModel> get books => List<BookModel>.unmodifiable(_books);
  List<BookModel> get favoriteBooks =>
      _books.where((book) => book.isFavorite).toList();

  void setSession({
    required UserModel user,
    required String token,
  }) {
    _currentUser = user.copyWith(token: token);
    _token = token;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
  }) {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      name: name.trim(),
      email: email.trim(),
      token: _token ?? _currentUser!.token,
    );
    notifyListeners();
  }

  void clearSession() {
    _currentUser = null;
    _token = null;
    notifyListeners();
  }

  void toggleFavorite(String bookId) {
    _books = _books.map((book) {
      if (book.id != bookId) return book;
      return book.copyWith(isFavorite: !book.isFavorite);
    }).toList();
    notifyListeners();
  }

  BookModel? findBookById(String bookId) {
    for (final book in _books) {
      if (book.id == bookId) return book;
    }
    return null;
  }
}