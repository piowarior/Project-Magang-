import '../../auth/models/user_model.dart';

class ForumCategoryModel {
  final int id;
  final String name;
  final String slug;
  final String type;
  final String? description;

  ForumCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    this.description,
  });

  factory ForumCategoryModel.fromJson(Map<String, dynamic> json) {
    return ForumCategoryModel(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      type: json['type'] ?? '',
      description: json['description'],
    );
  }
}

class ForumTopicModel {
  final int id;
  final int userId;
  final int categoryId;
  final String title;
  final String content;
  final DateTime createdAt;
  final UserModel user;
  final ForumCategoryModel? category;
  final int repliesCount;
  final List<ForumReplyModel> replies;

  ForumTopicModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.user,
    this.category,
    required this.repliesCount,
    this.replies = const [],
  });

  factory ForumTopicModel.fromJson(Map<String, dynamic> json) {
    var repliesList = json['replies'] as List? ?? [];
    List<ForumReplyModel> repliesObjs = repliesList.map((i) => ForumReplyModel.fromJson(i)).toList();

    return ForumTopicModel(
      id: json['id'],
      userId: json['user_id'],
      categoryId: json['category_id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      user: UserModel.fromJson(json['user']),
      category: json['category'] != null ? ForumCategoryModel.fromJson(json['category']) : null,
      repliesCount: json['replies_count'] ?? repliesObjs.length,
      replies: repliesObjs,
    );
  }

  ForumTopicModel copyWith({
    int? id,
    int? userId,
    int? categoryId,
    String? title,
    String? content,
    DateTime? createdAt,
    UserModel? user,
    ForumCategoryModel? category,
    int? repliesCount,
    List<ForumReplyModel>? replies,
  }) {
    return ForumTopicModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
      category: category ?? this.category,
      repliesCount: repliesCount ?? this.repliesCount,
      replies: replies ?? this.replies,
    );
  }
}

class ForumReplyModel {
  final int id;
  final int userId;
  final int topicId;
  final String content;
  final DateTime createdAt;
  final UserModel user;

  ForumReplyModel({
    required this.id,
    required this.userId,
    required this.topicId,
    required this.content,
    required this.createdAt,
    required this.user,
  });

  factory ForumReplyModel.fromJson(Map<String, dynamic> json) {
    return ForumReplyModel(
      id: json['id'],
      userId: json['user_id'],
      topicId: json['topic_id'],
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      user: UserModel.fromJson(json['user']),
    );
  }
}
