import '../../auth/models/user_model.dart';

class ConversationModel {
  final int id;
  final UserModel otherUser;
  final String? lastMessage;
  final int? lastMessageSenderId;
  final bool lastMessageIsRead;
  final DateTime? lastMessageAt;

  ConversationModel({
    required this.id,
    required this.otherUser,
    this.lastMessage,
    this.lastMessageSenderId,
    required this.lastMessageIsRead,
    this.lastMessageAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'],
      otherUser: UserModel.fromJson(json['other_user']),
      lastMessage: json['last_message'],
      lastMessageSenderId: json['last_message_sender_id'],
      lastMessageIsRead: json['last_message_is_read'] ?? true,
      lastMessageAt: json['last_message_at'] != null ? DateTime.tryParse(json['last_message_at']) : null,
    );
  }
}

class MessageModel {
  final int id;
  final int conversationId;
  final int senderId;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final UserModel sender;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.message,
    required this.isRead,
    required this.createdAt,
    required this.sender,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      message: json['message'] ?? '',
      isRead: json['is_read'] == true || json['is_read'] == 1,
      createdAt: DateTime.parse(json['created_at']),
      sender: UserModel.fromJson(json['sender']),
    );
  }
}
