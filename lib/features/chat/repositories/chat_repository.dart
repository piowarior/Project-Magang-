import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../models/chat_model.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.read(dioProvider));
});

class ChatRepository {
  final Dio _dio;
  ChatRepository(this._dio);

  Future<List<ConversationModel>> fetchConversations() async {
    try {
      final response = await _dio.get(ApiEndpoints.conversations);
      final List list = response.data['data'];
      return list.map((e) => ConversationModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat percakapan.');
    }
  }

  Future<List<MessageModel>> fetchMessages(int conversationId) async {
    try {
      final response = await _dio.get(ApiEndpoints.messages(conversationId));
      final List list = response.data['data'];
      return list.map((e) => MessageModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat pesan.');
    }
  }

  Future<MessageModel> sendMessage({required int recipientId, required String text}) async {
    try {
      final response = await _dio.post(ApiEndpoints.sendMessage, data: {
        'recipient_id': recipientId,
        'message': text,
      });
      return MessageModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mengirim pesan.');
    }
  }
}
