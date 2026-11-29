import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';

class AuthService {
  final Dio _dio = DioClient().dio;

  /// Callback opsional ketika server mengembalikan 401 (sesi tidak valid).
  static VoidCallback? onUnauthorized;

  /// Melakukan login ke backend Laravel
  Future<Map<String, dynamic>> login({
    required String login, // NIK (16 digit) atau Email
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {'login': login, 'password': password},
      );

      final data = response.data;
      if (data['success'] == true && data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();

        // 1. Simpan Token Sanctum
        await prefs.setString('auth_token', data['token']);

        // 2. Simpan Data Profil Pengguna
        if (data['data'] != null) {
          await prefs.setString('user_profile', jsonEncode(data['data']));
        }

        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil',
          'token': data['token'],
          'data': data['data'],
        };
      }

      return {'success': false, 'message': data['message'] ?? 'Login gagal'};
    } on DioException catch (e) {
      final responseData = e.response?.data;
      String errorMessage = 'Gagal terhubung ke server';

      if (responseData is Map && responseData['message'] != null) {
        errorMessage = responseData['message'];
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Batas waktu koneksi terlampaui (timeout)';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage =
            'Tidak dapat menghubungi server. Pastikan IP server sesuai dan server aktif.';
      }

      return {'success': false, 'message': errorMessage};
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan tidak terduga: $e',
      };
    }
  }

  /// Melakukan registrasi warga baru ke backend Laravel
  Future<Map<String, dynamic>> register({
    required String nik,
    required String namaLengkap,
    required String email,
    required String telepon,
    required String password,
    required String passwordConfirmation,
    required int idDesa,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.register,
        data: {
          'nik': nik,
          'nama_lengkap': namaLengkap,
          'email': email,
          'telepon': telepon,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'id_desa': idDesa,
        },
      );

      final data = response.data;
      if (data['success'] == true && data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();

        // Simpan token & profil pengguna
        await prefs.setString('auth_token', data['token']);
        if (data['data'] != null) {
          await prefs.setString('user_profile', jsonEncode(data['data']));
        }

        return {
          'success': true,
          'message': data['message'] ?? 'Registrasi berhasil',
          'token': data['token'],
          'data': data['data'],
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Registrasi gagal',
      };
    } on DioException catch (e) {
      final responseData = e.response?.data;
      String errorMessage = 'Gagal terhubung ke server';

      if (responseData is Map) {
        if (responseData['message'] != null) {
          errorMessage = responseData['message'];
        }
        // Ambil pesan error validasi spesifik Laravel jika ada
        if (responseData['errors'] is Map) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            errorMessage = firstError.first.toString();
          }
        }
      }

      return {'success': false, 'message': errorMessage};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  /// Hapus token & profil lokal di perangkat
  static Future<void> clearLocalSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_profile');
  }

  /// Logout dari server (di latar belakang) dan hapus sesi lokal segera
  Future<void> logout() async {
    final token = await getToken();
    await clearLocalSession();

    if (token != null && token.isNotEmpty) {
      _dio
          .post(
            '${ApiConstants.baseUrl}/logout',
            options: Options(headers: {'Authorization': 'Bearer $token'}),
          )
          .then((_) {}, onError: (_) {});
    }
  }

  /// Ambil token Sanctum yang tersimpan
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Ambil profil pengguna yang tersimpan
  static Future<Map<String, dynamic>?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString('user_profile');
    if (profileJson != null && profileJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(profileJson);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }
    return null;
  }

  /// Cek apakah pengguna sudah login
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Mengembalikan profil tersimpan jika token aktif masih tersedia
  static Future<Map<String, dynamic>?> getSavedSessionProfile() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return null;

    final profile = await getUserProfile();
    if (profile == null) {
      await clearLocalSession();
      return null;
    }
    return profile;
  }

  /// Mengecek apakah peran pengguna adalah tim lapangan PUPR/Mandor
  static bool isPuprRole(Map<String, dynamic>? userData) {
    final peran = userData?['peran'];
    final roleName =
        (peran is Map ? peran['nama'] : '')?.toString().toLowerCase() ?? '';
    return roleName == 'pupr' || roleName == 'mandor';
  }
}
