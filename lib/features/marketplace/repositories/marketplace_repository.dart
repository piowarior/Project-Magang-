import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../models/marketplace_model.dart';

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  return MarketplaceRepository(ref.read(dioProvider));
});

class MarketplaceRepository {
  final Dio _dio;
  MarketplaceRepository(this._dio);

  Future<List<MarketplaceCategoryModel>> fetchCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.marketplaceCategories);
      final List list = response.data['data'];
      return list.map((e) => MarketplaceCategoryModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat kategori.');
    }
  }

  Future<Map<String, dynamic>> fetchItems(int page, {int? categoryId}) async {
    try {
      final params = <String, dynamic>{'page': page};
      if (categoryId != null) params['category_id'] = categoryId;
      final response = await _dio.get(ApiEndpoints.marketplace, queryParameters: params);
      final result = response.data['data'];
      final List list = result['data'];
      return {
        'items': list.map((e) => MarketplaceItemModel.fromJson(e)).toList(),
        'current_page': result['current_page'],
        'last_page': result['last_page'],
      };
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat barang.');
    }
  }

  Future<MarketplaceItemModel> createItem({
    required int categoryId,
    required String title,
    required String description,
    required double price,
    File? image,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'category_id': categoryId,
        'title': title,
        'description': description,
        'price': price,
      };
      if (image != null) {
        data['image'] = await MultipartFile.fromFile(image.path, filename: image.path.split('/').last);
      }
      final response = await _dio.post(ApiEndpoints.marketplace, data: FormData.fromMap(data));
      return MarketplaceItemModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal membuat iklan.');
    }
  }

  Future<void> deleteItem(int id) async {
    try {
      await _dio.delete(ApiEndpoints.marketplaceDetail(id));
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal menghapus barang.');
    }
  }
}
