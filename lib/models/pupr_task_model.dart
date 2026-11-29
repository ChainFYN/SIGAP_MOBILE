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
  });

  PuprTaskModel copyWith({
    int? progresPersen,
    String? tahapAktif,
    int? tahapKe,
    String? metodePenanganan,
    String? volumeKerusakan,
    String? catatanTeknis,
    List<MaterialRealisasi>? materials,
    String? fotoProgresPath,
    String? updateTerakhir,
    bool? isDraft,
  }) {
    return PuprTaskModel(
      id: id,
      judul: judul,
      jalan: jalan,
      kecamatan: kecamatan,
      kabupaten: kabupaten,
      statusVerifikasi: statusVerifikasi,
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
      spk: spk,
      fotoAwalUrl: fotoAwalUrl,
      fotoProgresPath: fotoProgresPath ?? this.fotoProgresPath,
      updateTerakhir: updateTerakhir ?? this.updateTerakhir,
      isDraft: isDraft ?? this.isDraft,
    );
  }

  factory PuprTaskModel.fromJson(Map<String, dynamic> json) {
    return PuprTaskModel(
      id: json['id']?.toString() ?? '',
      judul: json['judul']?.toString() ?? 'Tugas Penanganan Jalan',
      jalan: json['jalan']?.toString() ?? '-',
      kecamatan: json['kecamatan']?.toString() ?? '-',
      kabupaten: json['kabupaten']?.toString() ?? 'Kab. Jember',
      statusVerifikasi:
          json['status_verifikasi']?.toString() ?? 'Tervalidasi PUPR',
      statusBahaya: json['status_bahaya']?.toString() ?? 'SEDANG',
      targetWaktu: json['target_waktu']?.toString() ?? '-',
      titikKm: json['titik_km']?.toString() ?? '-',
      targetLat: (json['target_lat'] as num?)?.toDouble() ?? -8.1773,
      targetLng: (json['target_lng'] as num?)?.toDouble() ?? 113.6938,
      progresPersen: (json['progres_persen'] as num?)?.toInt() ?? 0,
      tahapAktif:
          json['tahap_aktif']?.toString() ?? 'Survei & Rekayasa Lapangan',
      tahapKe: (json['tahap_ke'] as num?)?.toInt() ?? 1,
      totalTahap: (json['total_tahap'] as num?)?.toInt() ?? 4,
      metodePenanganan:
          json['metode_penanganan']?.toString() ??
          'Deep Patching & Hotmix Overlay',
      volumeKerusakan:
          json['volume_kerusakan']?.toString() ?? 'Standar Penanganan',
      catatanTeknis: json['catatan_teknis']?.toString() ?? '',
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
        targetSelesai: 'Target Dinas',
        sisaHariKerja: 'Aktif',
      ),
      fotoAwalUrl: json['foto_awal_url']?.toString() ?? '',
      fotoProgresPath: json['foto_progres_url']?.toString(),
      updateTerakhir: json['update_terakhir']?.toString() ?? 'Baru saja',
      isDraft: false,
    );
  }
}
