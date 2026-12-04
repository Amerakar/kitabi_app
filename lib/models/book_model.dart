class BookModel {
  final String id;
  final String title;
  final String author;
  final String categoryName;
  final String coverUrl;
  final String description;
  final double rentalPrice;
  final int availableCopies;
  final bool isFavorite;
  final bool isPopular;
  final bool isNewArrival;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryName,
    required this.coverUrl,
    required this.description,
    required this.rentalPrice,
    required this.availableCopies,
    this.isFavorite = false,
    this.isPopular = false,
    this.isNewArrival = false,
  });

  bool get isAvailable => availableCopies > 0;

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? categoryName,
    String? coverUrl,
    String? description,
    double? rentalPrice,
    int? availableCopies,
    bool? isFavorite,
    bool? isPopular,
    bool? isNewArrival,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      categoryName: categoryName ?? this.categoryName,
      coverUrl: coverUrl ?? this.coverUrl,
      description: description ?? this.description,
      rentalPrice: rentalPrice ?? this.rentalPrice,
      availableCopies: availableCopies ?? this.availableCopies,
      isFavorite: isFavorite ?? this.isFavorite,
      isPopular: isPopular ?? this.isPopular,
      isNewArrival: isNewArrival ?? this.isNewArrival,
    );
  }

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? '',
      coverUrl: json['cover_url']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      rentalPrice: (json['rental_price'] as num?)?.toDouble() ?? 0.0,
      availableCopies: (json['available_copies'] as num?)?.toInt() ?? 0,
      isFavorite: json['is_favorite'] as bool? ?? false,
      isPopular: json['is_popular'] as bool? ?? false,
      isNewArrival: json['is_new_arrival'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category_name': categoryName,
      'cover_url': coverUrl,
      'description': description,
      'rental_price': rentalPrice,
      'available_copies': availableCopies,
      'is_favorite': isFavorite,
      'is_popular': isPopular,
      'is_new_arrival': isNewArrival,
    };
  }
}