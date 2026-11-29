import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/pupr_task_model.dart';
import 'location_nav_service.dart';

class PuprService {
  static final PuprService _instance = PuprService._internal();
  factory PuprService() => _instance;
  PuprService._internal();

  final Dio _dio = DioClient().dio;

  // Profil Tim Lapangan
  static const String namaTim = 'Tim Lapangan 1';
  static const String wilayah = 'Wilayah Pemeliharaan Jember';
  static const String roleLabel = 'REGU OPERASIONAL LAPANGAN';

  // State Reaktif untuk Tugas Aktif
  static final ValueNotifier<List<PuprTaskModel>> tasksNotifier =
      ValueNotifier<List<PuprTaskModel>>([]);

  // Draf Lokal (Offline-first cache)
  static final Map<String, Map<String, dynamic>> _offlineDrafts = {};

  // KPI Counter
  static int get countDikerjakan =>
      tasksNotifier.value.where((t) => t.progresPersen < 100).length;
  static int get countDisposisi => 0;
  static int get countPekanIni => tasksNotifier.value.length;

  static PuprTaskModel? getPrimaryTask() {
    if (tasksNotifier.value.isEmpty) return null;
    return tasksNotifier.value.first;
  }

  /// Mengambil daftar tugas dari Laravel (GET /api/pupr/tasks)
  Future<List<PuprTaskModel>> fetchTasks() async {
    try {
      final response = await _dio.get(ApiConstants.puprTasks);
      if (response.data['success'] == true) {
        final List raw = response.data['data'] ?? [];
        final list = raw.map((item) => PuprTaskModel.fromJson(item)).toList();
        tasksNotifier.value = list;
        return list;
      }
      return tasksNotifier.value;
    } catch (e) {
      debugPrint('Error fetchTasks: $e');
      return tasksNotifier.value;
    }
  }

  /// Menghitung jarak GPS saat ini ke titik tugas
  static double getDistanceToTask(PuprTaskModel task) {
    return LocationNavService.calculateDistanceMeters(
      lat1: LocationNavService.currentLat,
      lon1: LocationNavService.currentLng,
      lat2: task.targetLat,
      lon2: task.targetLng,
    );
  }

  /// Simpan draf offline lokal
  static Future<void> saveDraft({
    required String taskId,
    required int persentase,
    required String tahap,
    required String catatan,
    required String metodePenanganan,
    required String volumeKerusakan,
    required List<MaterialRealisasi> materials,
    String? fotoProgresPath,
  }) async {
    _offlineDrafts[taskId] = {
      'persentase': persentase,
      'tahap': tahap,
      'catatan': catatan,
      'metode': metodePenanganan,
      'volume': volumeKerusakan,
      'materials': materials,
      'foto': fotoProgresPath,
    };
  }

  /// Update progres lapangan & sinkronisasi ke server Laravel
  static Future<bool> submitProgres({
    required String taskId,
    required int persentase,
    required String tahap,
    required int tahapKe,
    required String catatan,
    required String metodePenanganan,
    required String volumeKerusakan,
    required List<MaterialRealisasi> materials,
    String? fotoProgresPath,
  }) async {
    return await _instance._sendProgresToServer(
      taskId: taskId,
      persentase: persentase,
      tahap: tahap,
      tahapKe: tahapKe,
      catatan: catatan,
      metodePenanganan: metodePenanganan,
      volumeKerusakan: volumeKerusakan,
      materials: materials,
      fotoProgresPath: fotoProgresPath,
    );
  }

  Future<bool> _sendProgresToServer({
    required String taskId,
    required int persentase,
    required String tahap,
    required int tahapKe,
    required String catatan,
    required String metodePenanganan,
    required String volumeKerusakan,
    required List<MaterialRealisasi> materials,
    String? fotoProgresPath,
  }) async {
    try {
      double aspal = 0;
      double emulsi = 0;
      double agregat = 0;

      for (var m in materials) {
        if (m.nama.toLowerCase().contains('aspal')) aspal = m.realisasi;
        if (m.nama.toLowerCase().contains('emulsi')) emulsi = m.realisasi;
        if (m.nama.toLowerCase().contains('agregat')) agregat = m.realisasi;
      }

      final mapData = <String, dynamic>{
        'persentase_capaian': persentase,
        'catatan': catatan,
        'metode_penanganan': metodePenanganan,
        'volume_kerusakan': volumeKerusakan,
        'material_asphalt': aspal,
        'material_emulsi': emulsi,
        'material_agregat': agregat,
      };

      if (fotoProgresPath != null &&
          fotoProgresPath.isNotEmpty &&
          !fotoProgresPath.startsWith('http')) {
        final file = File(fotoProgresPath);
        if (await file.exists()) {
          final fileName = file.path.split('/').last;
          mapData['foto_progres'] = await MultipartFile.fromFile(
            file.path,
            filename: fileName,
          );
        }
      }

      final formData = FormData.fromMap(mapData);
      final response = await _dio.post(
        ApiConstants.puprProgress(taskId),
        data: formData,
      );

      if (response.data['success'] == true) {
        await fetchTasks();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error submitProgres: $e');
      return false;
    }
  }
}
