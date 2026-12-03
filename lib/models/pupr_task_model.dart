class MaterialRealisasi {
  final String nama;
  final String rencanaSpk;
  double realisasi;
  final String satuan;
  final String iconType; // 'truck', 'barrel', 'aggregate'

  MaterialRealisasi({
    required this.nama,
    required this.rencanaSpk,
    required this.realisasi,
    required this.satuan,
    required this.iconType,
  });

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'rencana_spk': rencanaSpk,
    'realisasi': realisasi,
    'satuan': satuan,
    'icon_type': iconType,
  };

  factory MaterialRealisasi.fromJson(Map<String, dynamic> json) =>
      MaterialRealisasi(
        nama: json['nama'] ?? '',
        rencanaSpk: json['rencana_spk'] ?? '',
        realisasi: (json['realisasi'] as num?)?.toDouble() ?? 0.0,
        satuan: json['satuan'] ?? '',
        iconType: json['icon_type'] ?? 'truck',
      );
}

class SpkKantor {
  final String paguAnggaran;
  final String targetSelesai;
  final String sisaHariKerja;

  const SpkKantor({
    required this.paguAnggaran,
    required this.targetSelesai,
    required this.sisaHariKerja,
  });

  Map<String, dynamic> toJson() => {
    'pagu_anggaran': paguAnggaran,
    'target_selesai': targetSelesai,
    'sisa_hari_kerja': sisaHariKerja,
  };
}

enum TahapStatus { selesai, aktif, terkunci }

class TahapPekerjaanItem {
  final int tahap;
  final String judul;
  final int persen;
  final TahapStatus status;

  const TahapPekerjaanItem({
    required this.tahap,
    required this.judul,
    required this.persen,
    required this.status,
  });
}

class PuprTaskModel {
  final String id;
  final String judul;
  final String jalan;
  final String kecamatan;
  final String kabupaten;
  final String statusVerifikasi;
  final String statusBahaya;
  final String targetWaktu;
  final String titikKm;
  final double targetLat;
  final double targetLng;
  int progresPersen;
  String tahapAktif;
  int tahapKe;
  int totalTahap;
  String metodePenanganan;
  String volumeKerusakan;
  String catatanTeknis;
  List<MaterialRealisasi> materials;
  final SpkKantor spk;
  final String fotoAwalUrl;
  String? fotoProgresPath;
  String updateTerakhir;
  bool isDraft;
  String statusTugas; // 'dikerjakan', 'disposisi', 'selesai'
  String? noBast;
  String? statusBast; // 'MENUNGGU_VERIFIKASI', 'DIVERIFIKASI', 'DITOLAK'
  String? catatanBast;
  String? tglVerifikasiBast;

  PuprTaskModel({
    required this.id,
    required this.judul,
    required this.jalan,
    required this.kecamatan,
    required this.kabupaten,
    this.statusVerifikasi = 'Tervalidasi Admin PUPR',
    this.statusBahaya = 'DARURAT / AMBLES PARAH',
    this.targetWaktu = 'Hari Ini 17:00 WIB',
    this.titikKm = 'Titik KM 14+200 Sisi Kiri',
    this.targetLat = -8.1773,
    this.targetLng = 113.6938,
    this.progresPersen = 75,
    this.tahapAktif = 'Penghamparan Hotmix',
    this.tahapKe = 3,
    this.totalTahap = 4,
    this.metodePenanganan = 'Deep Patching & Hotmix Overlay',
    this.volumeKerusakan = '2.7 M³ (6m x 3m x 0.15m)',
    this.catatanTeknis =
        'Pondasi agregat A telah dipadatkan roller 8 ton. Cuaca cerah mendukung penghamparan hotmix.',
    required this.materials,
    required this.spk,
    this.fotoAwalUrl = 'assets/images/foto_awal_warga.jpg',
    this.fotoProgresPath,
    this.updateTerakhir = '16 Nov 2026, 14:41 WIB',
    this.isDraft = false,
    this.statusTugas = 'dikerjakan',
    this.noBast,
    this.statusBast,
    this.catatanBast,
    this.tglVerifikasiBast,
  });

  PuprTaskModel copyWith({
    String? statusVerifikasi,
    int? progresPersen,
    String? tahapAktif,
    int? tahapKe,
    String? metodePenanganan,
    String? volumeKerusakan,
    String? catatanTeknis,
    List<MaterialRealisasi>? materials,
    SpkKantor? spk,
    String? fotoProgresPath,
    String? updateTerakhir,
    bool? isDraft,
    String? statusTugas,
    String? noBast,
    String? statusBast,
    String? catatanBast,
    String? tglVerifikasiBast,
    bool clearBastFeedback = false,
  }) {
    return PuprTaskModel(
      id: id,
      judul: judul,
      jalan: jalan,
      kecamatan: kecamatan,
      kabupaten: kabupaten,
      statusVerifikasi: statusVerifikasi ?? this.statusVerifikasi,
      statusBahaya: statusBahaya,
      targetWaktu: targetWaktu,
      titikKm: titikKm,
      targetLat: targetLat,
      targetLng: targetLng,
      progresPersen: progresPersen ?? this.progresPersen,
      tahapAktif: tahapAktif ?? this.tahapAktif,
      tahapKe: tahapKe ?? this.tahapKe,
      totalTahap: totalTahap,
      metodePenanganan: metodePenanganan ?? this.metodePenanganan,
      volumeKerusakan: volumeKerusakan ?? this.volumeKerusakan,
      catatanTeknis: catatanTeknis ?? this.catatanTeknis,
      materials: materials ?? this.materials,
      spk: spk ?? this.spk,
      fotoAwalUrl: fotoAwalUrl,
      fotoProgresPath: fotoProgresPath ?? this.fotoProgresPath,
      updateTerakhir: updateTerakhir ?? this.updateTerakhir,
      isDraft: isDraft ?? this.isDraft,
      statusTugas: statusTugas ?? this.statusTugas,
      noBast: noBast ?? this.noBast,
      statusBast: clearBastFeedback ? statusBast : (statusBast ?? this.statusBast),
      catatanBast: clearBastFeedback ? catatanBast : (catatanBast ?? this.catatanBast),
      tglVerifikasiBast: clearBastFeedback
          ? tglVerifikasiBast
          : (tglVerifikasiBast ?? this.tglVerifikasiBast),
    );
  }

  factory PuprTaskModel.fromJson(Map<String, dynamic> json) {
    final progres = (json['progres_persen'] as num?)?.toInt() ?? 0;
    final rawStatusBastValue = json['status_bast']?.toString().trim();
    final String? rawStatusBast =
        (rawStatusBastValue == null ||
            rawStatusBastValue.isEmpty ||
            rawStatusBastValue.toLowerCase() == 'menunggu')
        ? null
        : rawStatusBastValue.toUpperCase();
    final rawStatusTugas = json['status_tugas']?.toString();

    final String resolvedStatusTugas;
    if (rawStatusTugas != null && rawStatusTugas.isNotEmpty) {
      resolvedStatusTugas = rawStatusTugas;
    } else if (rawStatusBast == 'DIVERIFIKASI') {
      resolvedStatusTugas = 'selesai';
    } else if (progres == 0 && rawStatusBast != 'DITOLAK') {
      resolvedStatusTugas = 'disposisi';
    } else {
      resolvedStatusTugas = 'dikerjakan';
    }

    final isDisposisi = resolvedStatusTugas == 'disposisi';

    final rawMaterials = json['materials'];
    final List<MaterialRealisasi> parsedMaterials = (rawMaterials is List &&
            rawMaterials.isNotEmpty)
        ? rawMaterials
            .whereType<Map>()
            .map(
              (m) => MaterialRealisasi.fromJson(
                Map<String, dynamic>.from(m),
              ),
            )
            .toList()
        : [
            MaterialRealisasi(
              nama: 'Aspal Hotmix Laston AC-WC',
              rencanaSpk: 'Rencana SPK: 3.2 Ton',
              realisasi: isDisposisi
                  ? 0.0
                  : ((json['material_asphalt'] as num?)?.toDouble() ?? 0.0),
              satuan: 'Ton',
              iconType: 'truck',
            ),
            MaterialRealisasi(
              nama: 'Emulsi Tack Coat CRS-1',
              rencanaSpk: 'Rencana SPK: 40 Liter',
              realisasi: isDisposisi
                  ? 0.0
                  : ((json['material_emulsi'] as num?)?.toDouble() ?? 0.0),
              satuan: 'Liter',
              iconType: 'barrel',
            ),
            MaterialRealisasi(
              nama: 'Lapis Pondasi Agregat Kelas A',
              rencanaSpk: 'Rencana SPK: 3.0 M³',
              realisasi: isDisposisi
                  ? 0.0
                  : ((json['material_agregat'] as num?)?.toDouble() ?? 0.0),
              satuan: 'M³',
              iconType: 'aggregate',
            ),
          ];

    final spkMap = json['spk'] is Map
        ? Map<String, dynamic>.from(json['spk'] as Map)
        : <String, dynamic>{};

    return PuprTaskModel(
      id: json['id']?.toString() ?? '',
      judul: json['judul']?.toString() ?? 'Tugas Penanganan Jalan',
      jalan: json['jalan']?.toString() ?? '-',
      kecamatan: json['kecamatan']?.toString() ?? '-',
      kabupaten: json['kabupaten']?.toString() ?? 'Kab. Jember',
      statusVerifikasi:
          json['status_verifikasi']?.toString() ??
          (rawStatusBast == 'DITOLAK'
              ? 'Ditolak Kecamatan (Perlu Revisi)'
              : rawStatusBast == 'DIVERIFIKASI'
              ? 'ACC Kecamatan (Selesai)'
              : rawStatusBast == 'MENUNGGU_VERIFIKASI'
              ? '100% • Menunggu ACC Kecamatan'
              : isDisposisi
              ? 'Disposisi Baru Admin PUPR'
              : 'Tervalidasi Admin PUPR'),
      statusBahaya: json['status_bahaya']?.toString() ?? 'SEDANG',
      targetWaktu: json['target_waktu']?.toString() ?? '-',
      titikKm: json['titik_km']?.toString() ?? '-',
      targetLat: (json['target_lat'] as num?)?.toDouble() ?? -8.1773,
      targetLng: (json['target_lng'] as num?)?.toDouble() ?? 113.6938,
      progresPersen: progres,
      tahapAktif:
          json['tahap_aktif']?.toString() ??
          (isDisposisi ? '' : 'Survei & Rekayasa Lapangan'),
      tahapKe: (json['tahap_ke'] as num?)?.toInt() ?? (isDisposisi ? 0 : 1),
      totalTahap: (json['total_tahap'] as num?)?.toInt() ?? 4,
      metodePenanganan:
          json['metode_penanganan']?.toString() ??
          (isDisposisi ? '' : 'Deep Patching & Hotmix Overlay'),
      volumeKerusakan:
          json['volume_kerusakan']?.toString() ?? (isDisposisi ? '' : ''),
      catatanTeknis: json['catatan_teknis']?.toString() ?? '',
      materials: parsedMaterials,
      spk: SpkKantor(
        paguAnggaran:
            spkMap['pagu_anggaran']?.toString() ??
            json['estimasi_anggaran']?.toString() ??
            (isDisposisi ? '' : 'Rp 0'),
        targetSelesai:
            spkMap['target_selesai']?.toString() ??
            json['target_selesai']?.toString() ??
            '',
        sisaHariKerja:
            spkMap['sisa_hari_kerja']?.toString() ??
            (isDisposisi ? 'Menunggu Input Mandor' : 'Aktif'),
      ),
      fotoAwalUrl: json['foto_awal_url']?.toString() ?? '',
      fotoProgresPath: json['foto_progres_url']?.toString(),
      updateTerakhir: json['update_terakhir']?.toString() ?? 'Baru saja',
      isDraft: false,
      statusTugas: resolvedStatusTugas,
      noBast: json['no_bast']?.toString(),
      statusBast: rawStatusBast,
      catatanBast: json['catatan_bast']?.toString(),
      tglVerifikasiBast: json['tgl_verifikasi_bast']?.toString(),
    );
  }
}
