import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(dioProvider));
});

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = response.data['data'];
      return {
        'user': UserModel.fromJson(data['user']),
        'token': data['token'],
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Gagal masuk. Periksa jaringan Anda.';
      throw Exception(message);
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String nim,
    required String jurusan,
    required int angkatan,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'nim': nim,
          'jurusan': jurusan,
          'angkatan': angkatan,
          'password': password,
          'password_confirmation': password,
        },
      );

      final data = response.data['data'];
      return {
        'user': UserModel.fromJson(data['user']),
        'token': data['token'],
      };
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? 'Registrasi gagal.';
      final errors = e.response?.data['errors'];
      if (errors != null && errors is Map) {
        // Concatenate validation errors
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          throw Exception(firstError.first);
        }
      }
      throw Exception(message);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal keluar.');
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.profile);
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal mengambil data profil.');
    }
  }

  Future<UserModel> updateProfile({
    String? name,
    String? jurusan,
    int? angkatan,
    String? password,
    File? avatar,
  }) async {
    try {
      final Map<String, dynamic> data = {};
      if (name != null) data['name'] = name;
      if (jurusan != null) data['jurusan'] = jurusan;
      if (angkatan != null) data['angkatan'] = angkatan;
      if (password != null && password.isNotEmpty) {
        data['password'] = password;
        data['password_confirmation'] = password;
      }

      if (avatar != null) {
        final fileName = avatar.path.split('/').last;
        data['avatar'] = await MultipartFile.fromFile(
          avatar.path,
          filename: fileName,
        );
      }

      final formData = FormData.fromMap(data);

      final response = await _dio.post(
        ApiEndpoints.updateProfile,
        data: formData,
      );

      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memperbarui profil.');
    }
  }
}
