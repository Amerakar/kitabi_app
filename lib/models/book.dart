class ShelfBook {
  const ShelfBook({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    required this.copies,
    required this.price,
    required this.about,
  });

  final int id;
  final String title;
  final String category;
  final String author;
  final int copies;
  final double price;
  final String about;

  bool get outOfStock => copies <= 0;
  bool get lowStock => copies > 0 && copies <= 3;
  double get inventoryValue => copies * price;

  factory ShelfBook.fromJson(Map<String, dynamic> data) => ShelfBook(
        id: (data['id'] as num).toInt(),
        title: (data['title'] ?? '').toString(),
        category: (data['category'] ?? '').toString(),
        author: (data['author'] ?? '').toString(),
        copies: (data['quantity'] as num).toInt(),
        price: (data['price'] as num).toDouble(),
        about: (data['description'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'author': author,
        'quantity': copies,
        'price': price,
        'description': about,
      };

  ShelfBook copyWith({
    int? id,
    String? title,
    String? category,
    String? author,
    int? copies,
    double? price,
    String? about,
  }) =>
      ShelfBook(
        id: id ?? this.id,
        title: title ?? this.title,
        category: category ?? this.category,
        author: author ?? this.author,
        copies: copies ?? this.copies,
        price: price ?? this.price,
        about: about ?? this.about,
      );
}
