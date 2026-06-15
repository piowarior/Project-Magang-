import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../models/post_model.dart';

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository(ref.read(dioProvider));
});

class FeedRepository {
  final Dio _dio;

  FeedRepository(this._dio);

  Future<Map<String, dynamic>> fetchFeed(int page) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.posts,
        queryParameters: {'page': page},
      );

      final result = response.data['data'];
      final List list = result['data'];
      final posts = list.map((e) => PostModel.fromJson(e)).toList();

      return {
        'posts': posts,
        'current_page': result['current_page'],
        'last_page': result['last_page'],
      };
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat feed sosial.');
    }
  }

  Future<PostModel> createPost(String content, File? image) async {
    try {
      final Map<String, dynamic> data = {
        'content': content,
      };

      if (image != null) {
        final fileName = image.path.split('/').last;
        data['image'] = await MultipartFile.fromFile(
          image.path,
          filename: fileName,
        );
      }

      final formData = FormData.fromMap(data);

      final response = await _dio.post(
        ApiEndpoints.posts,
        data: formData,
      );

      return PostModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal membuat postingan.');
    }
  }

  Future<void> deletePost(int postId) async {
    try {
      await _dio.delete('${ApiEndpoints.posts}/$postId');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal menghapus postingan.');
    }
  }

  Future<Map<String, dynamic>> toggleLike(int postId) async {
    try {
      final response = await _dio.post(ApiEndpoints.likePost(postId));
      return response.data['data'];
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal menyukai postingan.');
    }
  }

  Future<List<CommentModel>> fetchComments(int postId) async {
    try {
      final response = await _dio.get(ApiEndpoints.comments(postId));
      final List list = response.data['data'];
      return list.map((e) => CommentModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mengambil komentar.');
    }
  }

  Future<CommentModel> addComment(int postId, String content) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.comments(postId),
        data: {'content': content},
      );
      return CommentModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal menambahkan komentar.');
    }
  }
}
