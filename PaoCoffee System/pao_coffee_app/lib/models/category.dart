import 'product.dart';

class CategoryModel {
  final int categoryID;
  final String name;
  final String? icon;
  final List<Product> items;

  CategoryModel({
    required this.categoryID,
    required this.name,
    this.icon,
    this.items = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryID: json['categoryID'],
      name: json['name'],
      items: (json['products'] as List<dynamic>?)
              ?.map((e) => Product.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryID': categoryID,
      'name': name,
      'icon': icon,
    };
  }
}
