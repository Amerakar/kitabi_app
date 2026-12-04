class CategoryModel {
  final String id;
  final String name;
  final String iconKey;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconKey,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      iconKey: json['icon_key']?.toString() ?? 'book',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_key': iconKey,
    };
  }
}