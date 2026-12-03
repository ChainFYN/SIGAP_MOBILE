import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import 'notification_service.dart';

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
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data;
      if (data['success'] == true && data['token'] != null) {
        final rawUser = data['data'];
        final userMap = rawUser is Map
            ? Map<String, dynamic>.from(rawUser)
            : null;
        if (!isMobileAllowed(userMap)) {
          return {
            'success': false,
            'message':
                'Akun Admin PUPR / Kecamatan hanya untuk portal Web. Gunakan akun Mandor atau Warga.',
          };
        }

        final prefs = await SharedPreferences.getInstance();

        // 1. Simpan Token Sanctum
        await prefs.setString('auth_token', data['token']);

        // 2. Simpan Data Profil Pengguna
        if (userMap != null) {
          await prefs.setString('user_profile', jsonEncode(userMap));
        }

        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil',
          'token': data['token'],
          'data': userMap,
        };
      }

      return {'success': false, 'message': data['message'] ?? 'Login gagal'};
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan tidak terduga: $e',
      };
    }
  }

  /// Mengirim kode OTP 6 digit ke email untuk proses lupa kata sandi
  Future<Map<String, dynamic>> sendForgotPasswordOtp({
    required String email,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.sendForgotPasswordOtp,
        data: {'email': email},
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data;
      final isSuccess = data is Map
          ? (data['success'] == true || response.statusCode == 200)
          : true;
      final message = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'Kode OTP telah berhasil dikirim ke email Anda.';

      return {
        'success': isSuccess,
        'message': message,
        'data': data is Map ? data['data'] : null,
      };
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan tidak terduga: $e',
      };
    }
  }

  /// Memverifikasi OTP dan mereset kata sandi baru
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.resetForgotPassword,
        data: {
          'email': email,
          'otp': otp,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data;
      final isSuccess = data is Map
          ? (data['success'] == true || response.statusCode == 200)
          : true;
      final message = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'Kata sandi berhasil diperbarui. Silakan masuk menggunakan kata sandi baru Anda.';

      return {
        'success': isSuccess,
        'message': message,
        'data': data is Map ? data['data'] : null,
      };
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan tidak terduga: $e',
      };
    }
  }

  /// Helper untuk menangani berbagai jenis error Dio (validasi 422, limit 429, 500, timeout)
  Map<String, dynamic> _handleDioError(DioException e) {
    String errorMessage = 'Gagal terhubung ke server';
    Map<String, dynamic>? validationErrors;

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      errorMessage =
          'Batas waktu koneksi terlampaui (timeout). Periksa koneksi internet Anda.';
      return {'success': false, 'message': errorMessage};
    }

    if (e.type == DioExceptionType.connectionError) {
      errorMessage =
          'Tidak dapat menghubungi server. Pastikan IP/URL server sesuai dan server aktif.';
      return {'success': false, 'message': errorMessage};
    }

    final statusCode = e.response?.statusCode;
    final responseData = e.response?.data;

    if (statusCode == 429) {
      errorMessage = (responseData is Map && responseData['message'] != null)
          ? responseData['message'].toString()
          : 'Terlalu banyak permintaan (Rate limit). Harap tunggu beberapa saat sebelum mencoba lagi.';
      return {'success': false, 'message': errorMessage};
    }

    if (statusCode == 500) {
      errorMessage = (responseData is Map && responseData['message'] != null)
          ? responseData['message'].toString()
          : 'Terjadi kesalahan internal pada server (500). Silakan coba lagi nanti.';
      return {'success': false, 'message': errorMessage};
    }

    if (responseData is Map) {
      if (responseData['errors'] is Map) {
        validationErrors = Map<String, dynamic>.from(
          responseData['errors'] as Map,
        );
        final firstError = validationErrors.values.firstOrNull;
        if (firstError is List && firstError.isNotEmpty) {
          errorMessage = firstError.first.toString();
        } else if (firstError is String) {
          errorMessage = firstError;
        }
      } else if (responseData['message'] != null) {
        errorMessage = responseData['message'].toString();
      }
    }

    return {
      'success': false,
      'message': errorMessage,
      'errors': validationErrors,
    };
  }

  /// Melakukan registrasi warga baru ke backend Laravel
  Future<Map<String, dynamic>> register({
    required String nik,
    required String namaLengkap,
    required String email,
    required String telepon,
    required String password,
    required String passwordConfirmation,
    // required int idDesa,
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
          // 'id_desa': idDesa,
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
    NotificationService.clear();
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

  /// Mengembalikan profil tersimpan jika token aktif dan perannya diizinkan di mobile
  static Future<Map<String, dynamic>?> getSavedSessionProfile() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return null;

    final profile = await getUserProfile();
    if (profile == null || !isMobileAllowed(profile)) {
      await clearLocalSession();
      return null;
    }
    return profile;
  }

  /// Segarkan profil dari /api/me agar perubahan Tim Lapangan terbaru terbaca
  Future<Map<String, dynamic>?> refreshSessionProfile() async {
    try {
      final response = await _dio.get('${ApiConstants.baseUrl}/me');
      final data = response.data;
      if (data is Map && data['success'] == true && data['data'] is Map) {
        final profile = Map<String, dynamic>.from(data['data'] as Map);
        if (!isMobileAllowed(profile)) {
          await clearLocalSession();
          onUnauthorized?.call();
          return null;
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_profile', jsonEncode(profile));
        return profile;
      }
    } catch (_) {}
    return getUserProfile();
  }

  static (int?, String) _extractPeran(Map<String, dynamic>? userData) {
    final peran = userData?['peran'];
    if (peran is! Map) return (null, '');
    final roleId = (peran['id'] as num?)?.toInt();
    final roleName = (peran['nama'] ?? '').toString().toLowerCase().trim();
    return (roleId, roleName);
  }

  /// Mengecek apakah peran pengguna adalah Mandor / Tim Lapangan (mobile)
  static bool isMandorRole(Map<String, dynamic>? userData) {
    final (roleId, roleName) = _extractPeran(userData);
    return roleId == 5 || roleName == 'mandor' || roleName == 'tim lapangan';
  }

  /// Mengecek apakah peran pengguna adalah Warga
  static bool isWargaRole(Map<String, dynamic>? userData) {
    final (roleId, roleName) = _extractPeran(userData);
    return roleId == 1 || roleName == 'warga';
  }

  /// Hanya Warga dan Mandor yang boleh masuk ke aplikasi mobile
  static bool isMobileAllowed(Map<String, dynamic>? userData) =>
      isMandorRole(userData) || isWargaRole(userData);
}
