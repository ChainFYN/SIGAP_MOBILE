import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../models/pupr_task_model.dart';
import 'draft_database_service.dart';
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

  // Cache ID draf tersimpan (sumber utama di SQLite / fallback Web)
  static final DraftDatabaseService _draftDb = DraftDatabaseService();
  static final Set<String> _draftTaskIds = {};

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
  // Future<List<PuprTaskModel>> fetchTasks() async {
  //   await loadDraftIds();
  //   try {
  //     final response = await _dio.get(ApiConstants.puprTasks);
  //     if (response.data['success'] == true) {
  //       final List raw = response.data['data'] ?? [];
  //       final list = raw.map((item) => PuprTaskModel.fromJson(item)).toList();
  //       tasksNotifier.value = list;
  //       return list;
  //     }
  //     return tasksNotifier.value;
  //   } catch (e) {
  //     debugPrint('Error fetchTasks: $e');
  //     return tasksNotifier.value;
  //   }
  // }

  Future<List<PuprTaskModel>> fetchTasks() async {
    await loadDraftIds();
    try {
      final response = await _dio.get(ApiConstants.puprTasks);
      if (response.data['success'] == true) {
        final List raw = response.data['data'] ?? [];
        final baseHost = ApiConstants.baseUrl.replaceFirst(
          RegExp(r'/api/?$'),
          '',
        );

        final list = raw.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          final rawFoto =
              (map['foto_awal_url'] ?? map['foto_url'] ?? map['foto'] ?? '')
                  .toString()
                  .trim();

          if (rawFoto.isNotEmpty &&
              !rawFoto.startsWith('http://') &&
              !rawFoto.startsWith('https://')) {
            final cleanPath = rawFoto.replaceFirst(RegExp(r'^/+'), '');
            final storagePath = cleanPath.startsWith('storage/')
                ? cleanPath
                : 'storage/$cleanPath';
            map['foto_awal_url'] = '$baseHost/$storagePath';
          }

          return PuprTaskModel.fromJson(map);
        }).toList();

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

  static Future<void> loadDraftIds() async {
    try {
      final ids = await _draftDb.getPuprDraftIds();
      _draftTaskIds
        ..clear()
        ..addAll(ids);
    } catch (e) {
      debugPrint('Error loadDraftIds: $e');
    }
  }

  /// Simpan draf offline lokal ke SQLite (atau fallback Web)
  static Future<bool> saveDraft({
    required String taskId,
    required int persentase,
    required String tahap,
    int? tahapKe,
    required String catatan,
    required String metodePenanganan,
    required String volumeKerusakan,
    required List<MaterialRealisasi> materials,
    String? estimasiAnggaran,
    String? targetSelesai,
    String? fotoProgresPath,
  }) async {
    try {
      final resolvedTahapKe =
          tahapKe ??
          (persentase >= 100
              ? 4
              : persentase >= 75
              ? 3
              : persentase >= 50
              ? 2
              : persentase > 0
              ? 1
              : 0);

      await _draftDb.savePuprDraft({
        'task_id': taskId,
        'persentase': persentase,
        'tahap': tahap,
        'tahap_ke': resolvedTahapKe,
        'catatan': catatan,
        'metode_penanganan': metodePenanganan,
        'volume_kerusakan': volumeKerusakan,
        'materials_json': jsonEncode(materials.map((m) => m.toJson()).toList()),
        'estimasi_anggaran': estimasiAnggaran,
        'target_selesai': targetSelesai,
        'foto_progres_path': fotoProgresPath,
        'updated_at': DateTime.now().toIso8601String(),
      });
      _draftTaskIds.add(taskId);
      return true;
    } catch (e) {
      debugPrint('Error saveDraft: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getDraft(String taskId) async {
    try {
      final row = await _draftDb.getPuprDraft(taskId);
      if (row == null) {
        _draftTaskIds.remove(taskId);
        return null;
      }
      _draftTaskIds.add(taskId);

      List<Map<String, dynamic>> parsedMaterials = [];
      final rawMaterials = row['materials_json']?.toString();
      if (rawMaterials != null && rawMaterials.isNotEmpty) {
        final decoded = jsonDecode(rawMaterials);
        if (decoded is List) {
          parsedMaterials = decoded
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        }
      }

      return {
        'taskId': row['task_id']?.toString() ?? taskId,
        'persentase': (row['persentase'] as num?)?.toInt() ?? 0,
        'tahap': row['tahap']?.toString() ?? '',
        'tahapKe': (row['tahap_ke'] as num?)?.toInt() ?? 0,
        'catatan': row['catatan']?.toString() ?? '',
        'metodePenanganan': row['metode_penanganan']?.toString() ?? '',
        'volumeKerusakan': row['volume_kerusakan']?.toString() ?? '',
        'materials': parsedMaterials,
        'estimasiAnggaran': row['estimasi_anggaran']?.toString(),
        'targetSelesai': row['target_selesai']?.toString(),
        'fotoProgresPath': row['foto_progres_path']?.toString(),
        'updatedAt': row['updated_at']?.toString(),
      };
    } catch (e) {
      debugPrint('Error getDraft: $e');
      return null;
    }
  }

  static Future<void> deleteDraft(String taskId) async {
    _draftTaskIds.remove(taskId);
    try {
      await _draftDb.deletePuprDraft(taskId);
    } catch (e) {
      debugPrint('Error deleteDraft: $e');
    }
  }

  static bool hasDraft(String taskId) => _draftTaskIds.contains(taskId);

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
        final fileName = (fotoProgresPath != null && fotoProgresPath.isNotEmpty)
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
        await deleteDraft(taskId);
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
