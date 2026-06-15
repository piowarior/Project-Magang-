import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../models/announcement_model.dart';

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  return AnnouncementRepository(ref.read(dioProvider));
});

class AnnouncementRepository {
  final Dio _dio;
  AnnouncementRepository(this._dio);

  Future<List<AnnouncementModel>> fetchAnnouncements() async {
    try {
      final response = await _dio.get(ApiEndpoints.announcements);
      final List list = response.data['data'];
      return list.map((e) => AnnouncementModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat pengumuman.');
    }
  }
}
