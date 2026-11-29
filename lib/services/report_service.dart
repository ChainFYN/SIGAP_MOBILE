import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/report_model.dart';
import 'draft_database_service.dart';

class ReportService {
  final Dio _dio = DioClient().dio;
  static final DraftDatabaseService _draftDb = DraftDatabaseService();

  // Notifier untuk reaktivitas UI lokal (Riwayat / List)
  static final ValueNotifier<List<ReportModel>> reportsNotifier =
      ValueNotifier<List<ReportModel>>([]);

  static List<ReportModel> get reports => reportsNotifier.value;
  static int get totalSubmitted => reportsNotifier.value.length;

  static int get totalWaiting => reportsNotifier.value.where((r) {
    final status = (r.status ?? '').toLowerCase();
    // Hanya yang statusnya menunggu validasi / verifikasi (bukan ditolak)
    return !status.contains('tolak') &&
        (status.contains('validasi') ||
            status.contains('menunggu') ||
            status.contains('verifikasi'));
  }).length;

  static int get totalProcessed => reportsNotifier.value.where((r) {
    final status = (r.status ?? '').toLowerCase();
    return !status.contains('tolak') &&
        !status.contains('selesai') &&
        (status.contains('proses') ||
            status.contains('tindak') ||
            status.contains('diterima') ||
            status.contains('pupr'));
  }).length;

  static int get totalFinished => reportsNotifier.value.where((r) {
    final status = (r.status ?? '').toLowerCase();
    return status.contains('selesai') ||
        status.contains('bast') ||
        status.contains('tuntas');
  }).length;

  static void addReport(ReportModel report) {
    reportsNotifier.value = [report, ...reportsNotifier.value];
  }

  /// Mengambil daftar Kecamatan
  Future<List<Map<String, dynamic>>> getKecamatan() async {
    try {
      final response = await _dio.get(ApiConstants.kecamatan);
      if (response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      debugPrint('Error getKecamatan: $e');
      return [];
    }
  }

  /// Mengambil daftar Desa berdasarkan ID Kecamatan
  Future<List<Map<String, dynamic>>> getDesa(int idKecamatan) async {
    try {
      final response = await _dio.get(
        ApiConstants.desa,
        queryParameters: {'id_kecamatan': idKecamatan},
      );
      if (response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      debugPrint('Error getDesa: $e');
      return [];
    }
  }

  /// Mengambil daftar Ruas Jalan berdasarkan ID Desa
  Future<List<Map<String, dynamic>>> getJalan(int idDesa) async {
    try {
      final response = await _dio.get(
        ApiConstants.jalan,
        queryParameters: {'id_desa': idDesa},
      );
      if (response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      debugPrint('Error getJalan: $e');
      return [];
    }
  }

  /// Mengambil daftar Kategori Kerusakan Jalan
  Future<List<Map<String, dynamic>>> getKategori() async {
    try {
      final response = await _dio.get(ApiConstants.kategori);
      if (response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      debugPrint('Error getKategori: $e');
      return [];
    }
  }

  /// Mengambil daftar laporan asli dari Laravel (GET /api/laporan)
  Future<List<ReportModel>> fetchReports() async {
    try {
      final response = await _dio.get(ApiConstants.laporan);

      if (response.data['success'] == true) {
        final List rawList = response.data['data'] ?? [];
        final List<ReportModel> listLaporan = rawList
            .map((item) => ReportModel.fromJson(item))
            .toList();

        // Update notifier agar seluruh UI yang mendengarkan otomatis ter-refresh
        reportsNotifier.value = listLaporan;
        return listLaporan;
      }
      return reportsNotifier.value;
    } catch (e) {
      debugPrint('Error fetchReports: $e');
      return reportsNotifier.value;
    }
  }

  /// Mengambil detail laporan terbaru berdasarkan ID (GET /api/laporan/{id})
  Future<ReportModel?> fetchReportDetail(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.laporan}/$id');
      if (response.data['success'] == true && response.data['data'] is Map) {
        return ReportModel.fromJson(
          Map<String, dynamic>.from(response.data['data'] as Map),
        );
      }
      return null;
    } catch (e) {
      debugPrint('Error fetchReportDetail: $e');
      return null;
    }
  }

  /// Mengirimkan Laporan Baru dengan format Multipart/Form-Data ke Laravel
  Future<Map<String, dynamic>> createReport({
    required int idJalan,
    required int idKategori,
    required String tingkatBahaya, // 'Rendah', 'Sedang', atau 'Bahaya Tinggi'
    required String deskripsi,
    required File imageFile, // Berkas foto fisik dari image_picker
    double? latitude,
    double? longitude,
    void Function(int sent, int total)? onProgress,
  }) async {
    try {
      final fileName = imageFile.path.split('/').last;

      // 1. Kemas form teks dan file ke dalam FormData Dio
      final formData = FormData.fromMap({
        'id_jalan': idJalan,
        'id_kategori': idKategori,
        'tingkat_bahaya': tingkatBahaya,
        'deskripsi': deskripsi,
        'latitude': latitude,
        'longitude': longitude,
        'foto': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      // 2. Kirim POST request (Token Bearer otomatis dipasang oleh DioClient Interceptor)
      final response = await _dio.post(
        ApiConstants.laporan,
        data: formData,
        onSendProgress: onProgress,
      );

      final resData = response.data;
      if (resData['success'] == true) {
        await deleteWargaDraft();
        return {
          'success': true,
          'message': resData['message'] ?? 'Laporan berhasil dikirim!',
          'data': resData['data'],
        };
      }

      return {
        'success': false,
        'message': resData['message'] ?? 'Gagal membuat laporan.',
      };
    } on DioException catch (e) {
      final resData = e.response?.data;
      String errorMessage = 'Gagal mengirim laporan ke server.';

      if (resData is Map) {
        if (resData['message'] != null) {
          errorMessage = resData['message'];
        }
        // Jika ada validasi gagal dari Laravel (errors 422)
        if (resData['errors'] != null && resData['errors'] is Map) {
          final errorsMap = resData['errors'] as Map<String, dynamic>;
          final firstError = errorsMap.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            errorMessage = firstError.first.toString();
          }
        }
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Batas waktu koneksi habis (Timeout).';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Tidak dapat menghubungi server Laravel.';
      }

      return {'success': false, 'message': errorMessage};
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan tidak terduga: $e',
      };
    }
  }

  // === DRAF LOKAL WARGA (SQLite / Fallback Web) ===

  static Future<bool> saveWargaDraft({
    int? idKecamatan,
    int? idDesa,
    int? idJalan,
    int? idKategori,
    required String tingkatBahaya,
    required String koordinat,
    required String patokan,
    required String deskripsi,
    String? fotoPath,
    String? fotoTag,
    String? fotoTime,
  }) async {
    try {
      await _draftDb.saveWargaDraft({
        'id_kecamatan': idKecamatan,
        'id_desa': idDesa,
        'id_jalan': idJalan,
        'id_kategori': idKategori,
        'tingkat_bahaya': tingkatBahaya,
        'koordinat': koordinat,
        'patokan': patokan,
        'deskripsi': deskripsi,
        'foto_path': fotoPath,
        'foto_tag': fotoTag,
        'foto_time': fotoTime,
        'updated_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('Error saveWargaDraft: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getWargaDraft() async {
    try {
      return await _draftDb.getWargaDraft();
    } catch (e) {
      debugPrint('Error getWargaDraft: $e');
      return null;
    }
  }

  static Future<void> deleteWargaDraft() async {
    try {
      await _draftDb.deleteWargaDraft();
    } catch (e) {
      debugPrint('Error deleteWargaDraft: $e');
    }
  }
}
