import '../../auth/models/user_model.dart';

class MarketplaceItemModel {
  final int id;
  final int userId;
  final int categoryId;
  final String title;
  final String description;
  final double price;
  final String? imagePath;
  final String status;
  final DateTime createdAt;
  final UserModel user;

  MarketplaceItemModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.price,
    this.imagePath,
    required this.status,
    required this.createdAt,
    required this.user,
  });

  bool get isAvailable => status == 'available';

  factory MarketplaceItemModel.fromJson(Map<String, dynamic> json) {
    return MarketplaceItemModel(
      id: json['id'],
      userId: json['user_id'],
      categoryId: json['category_id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      imagePath: json['image_path'],
      status: json['status'] ?? 'available',
      createdAt: DateTime.parse(json['created_at']),
      user: UserModel.fromJson(json['user']),
    );
  }
}

class MarketplaceCategoryModel {
  final int id;
  final String name;
  final String slug;

  MarketplaceCategoryModel({required this.id, required this.name, required this.slug});

  factory MarketplaceCategoryModel.fromJson(Map<String, dynamic> json) {
    return MarketplaceCategoryModel(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}
