import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../models/forum_model.dart';

final forumRepositoryProvider = Provider<ForumRepository>((ref) {
  return ForumRepository(ref.read(dioProvider));
});

class ForumRepository {
  final Dio _dio;

  ForumRepository(this._dio);

  Future<List<ForumCategoryModel>> fetchCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.categories);
      final List list = response.data['data'];
      return list.map((e) => ForumCategoryModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat kategori forum.');
    }
  }

  Future<Map<String, dynamic>> fetchTopics(int page, int? categoryId) async {
    try {
      final queryParams = {'page': page};
      if (categoryId != null) {
        queryParams['category_id'] = categoryId;
      }

      final response = await _dio.get(
        ApiEndpoints.forum,
        queryParameters: queryParams,
      );

      final result = response.data['data'];
      final List list = result['data'];
      final topics = list.map((e) => ForumTopicModel.fromJson(e)).toList();

      return {
        'topics': topics,
        'current_page': result['current_page'],
        'last_page': result['last_page'],
      };
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat daftar diskusi.');
    }
  }

  Future<ForumTopicModel> fetchTopicDetails(int topicId) async {
    try {
      final response = await _dio.get(ApiEndpoints.forumDetail(topicId));
      return ForumTopicModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat detail diskusi.');
    }
  }

  Future<ForumTopicModel> createTopic({
    required int categoryId,
    required String title,
    required String content,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.forum,
        data: {
          'category_id': categoryId,
          'title': title,
          'content': content,
        },
      );
      return ForumTopicModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal membuat topik diskusi.');
    }
  }

  Future<ForumReplyModel> createReply({
    required int topicId,
    required String content,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.forumReplies(topicId),
        data: {
          'content': content,
        },
      );
      return ForumReplyModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mengirim balasan.');
    }
  }
}
