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

  // State Reaktif untuk Tugas Aktif (diisi dari API Laravel)
  static final ValueNotifier<List<PuprTaskModel>> tasksNotifier =
      ValueNotifier<List<PuprTaskModel>>([]);

  // Draf Lokal (Offline-first cache)
  static final Map<String, Map<String, dynamic>> _offlineDrafts = {};

  // KPI Counter (dinamis mengikuti statusTugas: Selesai hanya untuk ACC)
  static int get countDikerjakan =>
      tasksNotifier.value.where((t) => t.statusTugas == 'dikerjakan').length;
  static int get countDisposisi =>
      tasksNotifier.value.where((t) => t.statusTugas == 'disposisi').length;
  static int get countPekanIni =>
      tasksNotifier.value.where((t) => t.statusTugas == 'selesai').length;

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
  static Future<bool> saveDraft({
    required String taskId,
    required int persentase,
    required String tahap,
    required String catatan,
    required String metodePenanganan,
    required String volumeKerusakan,
    required List<MaterialRealisasi> materials,
    String? estimasiAnggaran,
    String? targetSelesai,
    String? fotoProgresPath,
  }) async {
    _offlineDrafts[taskId] = {
      'taskId': taskId,
      'persentase': persentase,
      'tahap': tahap,
      'catatan': catatan,
      'metodePenanganan': metodePenanganan,
      'volumeKerusakan': volumeKerusakan,
      'materials': materials.map((m) => m.toJson()).toList(),
      'estimasiAnggaran': estimasiAnggaran,
      'targetSelesai': targetSelesai,
      'fotoProgresPath': fotoProgresPath,
      'timestamp': DateTime.now().toIso8601String(),
    };
    return true;
  }

  static bool hasDraft(String taskId) => _offlineDrafts.containsKey(taskId);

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
    String? estimasiAnggaran,
    String? targetSelesai,
    String? fotoProgresPath,
    Uint8List? fotoProgresBytes,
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
      estimasiAnggaran: estimasiAnggaran,
      targetSelesai: targetSelesai,
      fotoProgresPath: fotoProgresPath,
      fotoProgresBytes: fotoProgresBytes,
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
    String? estimasiAnggaran,
    String? targetSelesai,
    String? fotoProgresPath,
    Uint8List? fotoProgresBytes,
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
        'tahap': tahap,
        'tahap_ke': tahapKe,
        'catatan': catatan,
        'metode_penanganan': metodePenanganan,
        'volume_kerusakan': volumeKerusakan,
        'material_asphalt': aspal,
        'material_emulsi': emulsi,
        'material_agregat': agregat,
        if (estimasiAnggaran != null && estimasiAnggaran.isNotEmpty)
          'estimasi_anggaran': estimasiAnggaran,
        if (targetSelesai != null && targetSelesai.isNotEmpty)
          'target_selesai': targetSelesai,
      };

      if (fotoProgresBytes != null && fotoProgresBytes.isNotEmpty) {
        final fileName =
            (fotoProgresPath != null && fotoProgresPath.isNotEmpty)
                ? fotoProgresPath.split('/').last.split('\\').last
                : 'foto_progres_${DateTime.now().millisecondsSinceEpoch}.jpg';
        mapData['foto_progres'] = MultipartFile.fromBytes(
          fotoProgresBytes,
          filename: fileName,
        );
      } else if (!kIsWeb &&
          fotoProgresPath != null &&
          fotoProgresPath.isNotEmpty &&
          !fotoProgresPath.startsWith('http')) {
        final file = File(fotoProgresPath);
        if (await file.exists()) {
          final fileName = file.path.split('/').last.split('\\').last;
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
        _offlineDrafts.remove(taskId);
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
