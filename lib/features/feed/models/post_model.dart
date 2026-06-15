import '../../auth/models/user_model.dart';

class PostModel {
  final int id;
  final int userId;
  final String content;
  final String? imagePath;
  final DateTime createdAt;
  final UserModel user;
  final int likesCount;
  final int commentsCount;
  final List<LikeModel> likes;

  PostModel({
    required this.id,
    required this.userId,
    required this.content,
    this.imagePath,
    required this.createdAt,
    required this.user,
    required this.likesCount,
    required this.commentsCount,
    required this.likes,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    var likesList = json['likes'] as List? ?? [];
    List<LikeModel> likesObjs = likesList.map((i) => LikeModel.fromJson(i)).toList();

    return PostModel(
      id: json['id'],
      userId: json['user_id'],
      content: json['content'] ?? '',
      imagePath: json['image_path'],
      createdAt: DateTime.parse(json['created_at']),
      user: UserModel.fromJson(json['user']),
      likesCount: json['likes_count'] ?? likesObjs.length,
      commentsCount: json['comments_count'] ?? 0,
      likes: likesObjs,
    );
  }

  bool isLikedBy(int currentUserId) {
    return likes.any((like) => like.userId == currentUserId);
  }

  PostModel copyWith({
    int? id,
    int? userId,
    String? content,
    String? imagePath,
    DateTime? createdAt,
    UserModel? user,
    int? likesCount,
    int? commentsCount,
    List<LikeModel>? likes,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      likes: likes ?? this.likes,
    );
  }
}

class LikeModel {
  final int id;
  final int userId;
  final int postId;

  LikeModel({
    required this.id,
    required this.userId,
    required this.postId,
  });

  factory LikeModel.fromJson(Map<String, dynamic> json) {
    return LikeModel(
      id: json['id'],
      userId: json['user_id'],
      postId: json['post_id'],
    );
  }
}

class CommentModel {
  final int id;
  final int userId;
  final int postId;
  final String content;
  final DateTime createdAt;
  final UserModel user;

  CommentModel({
    required this.id,
    required this.userId,
    required this.postId,
    required this.content,
    required this.createdAt,
    required this.user,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'],
      userId: json['user_id'],
      postId: json['post_id'],
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      user: UserModel.fromJson(json['user']),
    );
  }
}
