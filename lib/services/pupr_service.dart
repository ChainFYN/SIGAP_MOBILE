import 'package:flutter/foundation.dart';
import '../models/pupr_task_model.dart';
import 'location_nav_service.dart';

class PuprService {
  // Profil Tim Lapangan
  static const String namaTim = 'Tim Lapangan 1';
  static const String wilayah = 'Wilayah Pemeliharaan Jember';
  static const String roleLabel = 'REGU OPERASIONAL LAPANGAN';

  // State Reaktif untuk Tugas Aktif
  static final ValueNotifier<List<PuprTaskModel>> tasksNotifier =
      ValueNotifier<List<PuprTaskModel>>([
    PuprTaskModel(
      id: 'TGS-2026-0412',
      judul: 'Detail Penanganan Lapangan: Jl. Tidar',
      jalan: 'Jl. Tidar',
      kecamatan: 'Kec. Patrang',
      kabupaten: 'Kab. Jember',
      statusVerifikasi: 'Tervalidasi Admin PUPR',
      statusBahaya: 'DARURAT / AMBLES PARAH',
      targetWaktu: 'Hari Ini 17:00 WIB',
      titikKm: 'Titik KM 14+200 Sisi Kiri',
      targetLat: -8.1773,
      targetLng: 113.6938,
      progresPersen: 75,
      tahapAktif: 'Penghamparan Hotmix',
      tahapKe: 3,
      totalTahap: 4,
      metodePenanganan: 'Deep Patching & Hotmix Overlay',
      volumeKerusakan: '2.7 M³ (6m x 3m x 0.15m)',
      catatanTeknis:
          'Pondasi agregat A telah dipadatkan roller 8 ton. Cuaca cerah mendukung penghamparan hotmix.',
      materials: [
        MaterialRealisasi(
          nama: 'Aspal Hotmix Laston AC-WC',
          rencanaSpk: 'Rencana SPK: 3.2 Ton',
          realisasi: 2.8,
          satuan: 'Ton',
          iconType: 'truck',
        ),
        MaterialRealisasi(
          nama: 'Emulsi Tack Coat CRS-1',
          rencanaSpk: 'Rencana SPK: 40 Liter',
          realisasi: 35.0,
          satuan: 'Liter',
          iconType: 'barrel',
        ),
        MaterialRealisasi(
          nama: 'Lapis Pondasi Agregat Kelas A',
          rencanaSpk: 'Rencana SPK: 3.0 M³',
          realisasi: 3.0,
          satuan: 'M³',
          iconType: 'aggregate',
        ),
      ],
      spk: const SpkKantor(
        paguAnggaran: 'Rp 8.450.000',
        targetSelesai: '18 Nov 2026',
        sisaHariKerja: 'Sisa 2 Hari Kerja',
      ),
      fotoAwalUrl: 'assets/images/foto_awal_warga.jpg',
      updateTerakhir: '16 Nov 2026, 14:41 WIB',
      isDraft: false,
      statusTugas: 'dikerjakan',
    ),
    // Template Mentahan Tab Disposisi (untuk disambungkan ke API GET tugas baru)
    PuprTaskModel(
      id: 'TGS-2026-0415',
      judul: 'Disposisi Baru: Jl. Hayam Wuruk',
      jalan: 'Jl. Hayam Wuruk',
      kecamatan: 'Kec. Kaliwates',
      kabupaten: 'Kab. Jember',
      statusVerifikasi: 'Disposisi Baru Admin PUPR',
      statusBahaya: 'SEDANG / BERLUBANG',
      targetWaktu: 'Besok 15:00 WIB',
      titikKm: 'Titik KM 03+450 Sisi Kanan',
      targetLat: -8.1725,
      targetLng: 113.6884,
      progresPersen: 0,
      tahapAktif: '',
      tahapKe: 0,
      totalTahap: 4,
      metodePenanganan: '',
      volumeKerusakan: '',
      catatanTeknis: '',
      materials: [
        MaterialRealisasi(
          nama: 'Aspal Hotmix Laston AC-WC',
          rencanaSpk: 'Rencana SPK: 1.8 Ton',
          realisasi: 0.0,
          satuan: 'Ton',
          iconType: 'truck',
        ),
        MaterialRealisasi(
          nama: 'Emulsi Tack Coat CRS-1',
          rencanaSpk: 'Rencana SPK: 20 Liter',
          realisasi: 0.0,
          satuan: 'Liter',
          iconType: 'barrel',
        ),
        MaterialRealisasi(
          nama: 'Lapis Pondasi Agregat Kelas A',
          rencanaSpk: 'Rencana SPK: 1.5 M³',
          realisasi: 0.0,
          satuan: 'M³',
          iconType: 'aggregate',
        ),
      ],
      spk: const SpkKantor(
        paguAnggaran: '',
        targetSelesai: '',
        sisaHariKerja: 'Menunggu Input Mandor',
      ),
      fotoAwalUrl: 'assets/images/foto_awal_warga.jpg',
      updateTerakhir: 'Baru didisposisikan',
      isDraft: false,
      statusTugas: 'disposisi',
    ),
    // Template Mentahan Tab Selesai - Contoh 1: ACC Kecamatan (DIVERIFIKASI)
    PuprTaskModel(
      id: 'LP-2026-0791',
      judul: 'Perbaikan Aspal Jembatan Ciluar',
      jalan: 'Jl. Raya Mayor Oking No. 88',
      kecamatan: 'Kec. Kaliwates',
      kabupaten: 'Kab. Jember',
      statusVerifikasi: 'ACC Kecamatan (Selesai)',
      statusBahaya: 'SELESAI DITANGANI',
      targetWaktu: 'Selesai Pekan Ini',
      titikKm: 'Titik KM 08+100 Area Jembatan',
      targetLat: -8.1802,
      targetLng: 113.6790,
      progresPersen: 100,
      tahapAktif: 'Selesai & Publikasi Progres',
      tahapKe: 4,
      totalTahap: 4,
      metodePenanganan: 'Deep Patching & Hotmix Overlay',
      volumeKerusakan: '3.4 M³ (8m x 3m x 0.14m)',
      catatanTeknis:
          'Pekerjaan fisik selesai 100% dan berkas laporan telah diajukan untuk verifikasi Kecamatan.',
      materials: [
        MaterialRealisasi(
          nama: 'Aspal Hotmix Laston AC-WC',
          rencanaSpk: 'Rencana SPK: 3.5 Ton',
          realisasi: 3.5,
          satuan: 'Ton',
          iconType: 'truck',
        ),
        MaterialRealisasi(
          nama: 'Emulsi Tack Coat CRS-1',
          rencanaSpk: 'Rencana SPK: 45 Liter',
          realisasi: 45.0,
          satuan: 'Liter',
          iconType: 'barrel',
        ),
        MaterialRealisasi(
          nama: 'Lapis Pondasi Agregat Kelas A',
          rencanaSpk: 'Rencana SPK: 3.0 M³',
          realisasi: 3.0,
          satuan: 'M³',
          iconType: 'aggregate',
        ),
      ],
      spk: const SpkKantor(
        paguAnggaran: 'Rp 9.150.000',
        targetSelesai: '15 Nov 2026',
        sisaHariKerja: 'Selesai Tepat Waktu',
      ),
      fotoAwalUrl: 'assets/images/foto_awal_warga.jpg',
      fotoProgresPath: 'foto_selesai_0791.jpg',
      updateTerakhir: '15 Nov 2026, 16:20 WIB',
      isDraft: false,
      statusTugas: 'selesai',
      noBast: 'BAST-2026-0791',
      statusBast: 'DIVERIFIKASI',
      catatanBast:
          'Telah dilakukan uji petik visual dan pengecekan lokasi bersama perwakilan warga. Pekerjaan perbaikan memenuhi standar teknis jalan Kecamatan, permukaan rata, dan disetujui.',
      tglVerifikasiBast: '16 Nov 2026, 09:30 WIB',
    ),
    // Template Mentahan Tab Dikerjakan (100% Ditolak Kecamatan -> Masih Dikerjakan untuk Revisi)
    PuprTaskModel(
      id: 'LP-2026-0788',
      judul: 'Perbaikan Drainase & Bahu Jl. PB Sudirman',
      jalan: 'Jl. PB Sudirman',
      kecamatan: 'Kec. Patrang',
      kabupaten: 'Kab. Jember',
      statusVerifikasi: 'Ditolak Kecamatan (Perlu Revisi)',
      statusBahaya: 'PERLU REVISI LAPANGAN',
      targetWaktu: 'Revisi Maks 2 Hari',
      titikKm: 'Titik KM 05+300 Sisi Barat',
      targetLat: -8.1695,
      targetLng: 113.7021,
      progresPersen: 100,
      tahapAktif: 'Selesai & Publikasi Progres',
      tahapKe: 4,
      totalTahap: 4,
      metodePenanganan: 'Rekonstruksi Base & Surface',
      volumeKerusakan: '2.1 M³ (5m x 2.8m x 0.15m)',
      catatanTeknis:
          'Hamparan aspal dan perapian bahu jalan telah dikerjakan tim lapangan.',
      materials: [
        MaterialRealisasi(
          nama: 'Aspal Hotmix Laston AC-WC',
          rencanaSpk: 'Rencana SPK: 2.5 Ton',
          realisasi: 2.4,
          satuan: 'Ton',
          iconType: 'truck',
        ),
        MaterialRealisasi(
          nama: 'Emulsi Tack Coat CRS-1',
          rencanaSpk: 'Rencana SPK: 30 Liter',
          realisasi: 28.0,
          satuan: 'Liter',
          iconType: 'barrel',
        ),
        MaterialRealisasi(
          nama: 'Lapis Pondasi Agregat Kelas A',
          rencanaSpk: 'Rencana SPK: 2.2 M³',
          realisasi: 2.1,
          satuan: 'M³',
          iconType: 'aggregate',
        ),
      ],
      spk: const SpkKantor(
        paguAnggaran: 'Rp 6.750.000',
        targetSelesai: '18 Nov 2026',
        sisaHariKerja: 'Revisi Kecamatan',
      ),
      fotoAwalUrl: 'assets/images/foto_awal_warga.jpg',
      fotoProgresPath: 'foto_selesai_0788.jpg',
      updateTerakhir: '17 Nov 2026, 11:10 WIB',
      isDraft: false,
      statusTugas: 'dikerjakan',
      noBast: 'BAST-2026-0788',
      statusBast: 'DITOLAK',
      catatanBast:
          'Permukaan aspal masih bergelombang di sisi barat dan sisa agregat masih menutupi inlet drainase. Mohon perbaikan minor sebelum diajukan ulang.',
      tglVerifikasiBast: '17 Nov 2026, 14:45 WIB',
    ),
  ]);

  // KPI Counter (dinamis mengikuti tasksNotifier agar langsung sinkron dengan API)
  static int get countDikerjakan =>
      tasksNotifier.value.where((t) => t.statusTugas == 'dikerjakan').length;
  static int get countDisposisi =>
      tasksNotifier.value.where((t) => t.statusTugas == 'disposisi').length;
  static int get countPekanIni =>
      tasksNotifier.value.where((t) => t.statusTugas == 'selesai').length;

  // Draf Lokal (Offline-first cache)
  static final Map<String, Map<String, dynamic>> _offlineDrafts = {};

  static PuprTaskModel? getPrimaryTask() {
    if (tasksNotifier.value.isEmpty) return null;
    return tasksNotifier.value.first;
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

  /// Update progres lapangan & sinkronisasi ke server (atau simulasi REST API)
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
  }) async {
    // Simulasi network latency HTTP POST
    await Future.delayed(const Duration(milliseconds: 600));

    final currentTasks = List<PuprTaskModel>.from(tasksNotifier.value);
    final index = currentTasks.indexWhere((t) => t.id == taskId);

    if (index != -1) {
      final existing = currentTasks[index];
      final updatedSpk = SpkKantor(
        paguAnggaran: (estimasiAnggaran != null && estimasiAnggaran.isNotEmpty)
            ? estimasiAnggaran
            : existing.spk.paguAnggaran,
        targetSelesai: (targetSelesai != null && targetSelesai.isNotEmpty)
            ? targetSelesai
            : existing.spk.targetSelesai,
        sisaHariKerja: persentase >= 100
            ? 'Menunggu Verifikasi Kecamatan'
            : 'Aktif Dikerjakan Mandor',
      );

      final updated = existing.copyWith(
        progresPersen: persentase,
        tahapAktif: tahap,
        tahapKe: tahapKe,
        catatanTeknis: catatan,
        metodePenanganan: metodePenanganan,
        volumeKerusakan: volumeKerusakan,
        materials: materials,
        spk: updatedSpk,
        fotoProgresPath: fotoProgresPath ?? existing.fotoProgresPath,
        updateTerakhir: 'Baru saja',
        isDraft: false,
        // Belum masuk 'selesai' sebelum di-ACC Kecamatan (DIVERIFIKASI)
        statusTugas: 'dikerjakan',
        statusVerifikasi: persentase >= 100
            ? '100% • Menunggu ACC Kecamatan'
            : 'Tervalidasi Admin PUPR',
        statusBast: persentase >= 100 ? 'MENUNGGU_VERIFIKASI' : null,
        clearBastFeedback: true,
      );
      currentTasks[index] = updated;
      tasksNotifier.value = currentTasks;
      _offlineDrafts.remove(taskId); // Hapus draf karena sudah tersimpan publik
      return true;
    }
    return false;
  }

  /// Menyimpan Draf ke local storage (Offline-first)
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
    await Future.delayed(const Duration(milliseconds: 300));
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
}
