import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/pupr_task_model.dart';
import '../services/pupr_service.dart';
import '../widgets/custom_dropdown.dart';

class PuprFormProgresPage extends StatefulWidget {
  final PuprTaskModel task;

  const PuprFormProgresPage({super.key, required this.task});

  @override
  State<PuprFormProgresPage> createState() => _PuprFormProgresPageState();
}

class _PuprFormProgresPageState extends State<PuprFormProgresPage> {
  final _formKey = GlobalKey<FormState>();

  // State Tahapan Progres
  late int _selectedTahapKe;
  late int _selectedPersen;
  late String _selectedTahapNama;

  // Controllers
  late TextEditingController _catatanController;
  late TextEditingController _volumeController;
  String? _selectedMetode;

  // Controllers Material Terpakai & Anggaran/Target Mandor
  late TextEditingController _aspalController;
  late TextEditingController _emulsiController;
  late TextEditingController _agregatController;
  late TextEditingController _anggaranController;
  late TextEditingController _targetSelesaiController;

  // Foto Progres
  final ImagePicker _picker = ImagePicker();
  String? _fotoProgresPath;
  Uint8List? _fotoProgresBytes;
  bool _isLoading = false;
  bool _hasSavedDraft = false;

  bool get _isReadOnly =>
      widget.task.statusTugas == 'selesai' ||
      widget.task.statusBast == 'DIVERIFIKASI' ||
      widget.task.statusBast == 'MENUNGGU_VERIFIKASI';

  bool get _isRevision => widget.task.statusBast == 'DITOLAK';

  final List<String> _metodeList = [
    'Deep Patching & Hotmix Overlay',
    'Full Depth Reclamation',
    'Patching Manual',
    'Levelling & Cold Mix',
    'Rekonstruksi Base & Surface',
    'Grouting & Seal Coat',
  ];

  @override
  void initState() {
    super.initState();
    _catatanController = TextEditingController();
    _volumeController = TextEditingController();
    _aspalController = TextEditingController();
    _emulsiController = TextEditingController();
    _agregatController = TextEditingController();
    _anggaranController = TextEditingController();
    _targetSelesaiController = TextEditingController();

    _applyTaskDefaults();

    if (!_isReadOnly) {
      _loadSavedDraft();
    }
  }

  String _formatMaterialQty(double val, {required bool asInt}) {
    if (val == 0) return '';
    return asInt ? val.toInt().toString() : val.toString();
  }

  void _applyTaskDefaults() {
    final isDisposisi = widget.task.statusTugas == 'disposisi';

    _selectedTahapKe = isDisposisi ? 0 : widget.task.tahapKe;
    _selectedPersen = isDisposisi ? 0 : widget.task.progresPersen;
    _selectedTahapNama = isDisposisi ? '' : widget.task.tahapAktif;

    _catatanController.text = isDisposisi ? '' : widget.task.catatanTeknis;
    _volumeController.text = isDisposisi ? '' : widget.task.volumeKerusakan;
    _selectedMetode = (!isDisposisi && widget.task.metodePenanganan.isNotEmpty)
        ? widget.task.metodePenanganan
        : null;
    if (_selectedMetode != null && !_metodeList.contains(_selectedMetode)) {
      _metodeList.add(_selectedMetode!);
    }

    String initialMaterial(int index, String fallback) {
      if (isDisposisi) return '';
      if (widget.task.materials.length > index) {
        return _formatMaterialQty(
          widget.task.materials[index].realisasi,
          asInt: index == 1,
        );
      }
      return fallback;
    }

    _aspalController.text = initialMaterial(0, '2.8');
    _emulsiController.text = initialMaterial(1, '35');
    _agregatController.text = initialMaterial(2, '3.0');
    _anggaranController.text = isDisposisi ? '' : widget.task.spk.paguAnggaran;
    _targetSelesaiController.text = isDisposisi
        ? ''
        : widget.task.spk.targetSelesai;

    _fotoProgresPath = isDisposisi ? null : widget.task.fotoProgresPath;
    _fotoProgresBytes = null;
  }

  Future<void> _loadSavedDraft() async {
    final draft = await PuprService.getDraft(widget.task.id);
    if (!mounted || draft == null) return;

    String? restoredFotoPath;
    Uint8List? restoredBytes;
    final rawPath = draft['fotoProgresPath']?.toString();
    if (rawPath != null && rawPath.isNotEmpty) {
      if (rawPath.startsWith('http') || kIsWeb) {
        restoredFotoPath = rawPath;
      } else {
        try {
          final file = File(rawPath);
          if (await file.exists()) {
            restoredBytes = await file.readAsBytes();
            restoredFotoPath = rawPath;
          }
        } catch (e) {
          debugPrint('Gagal membaca foto draf PUPR: $e');
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _selectedTahapKe = (draft['tahapKe'] as int?) ?? _selectedTahapKe;
      _selectedPersen = (draft['persentase'] as int?) ?? _selectedPersen;
      _selectedTahapNama = draft['tahap']?.toString() ?? _selectedTahapNama;

      _catatanController.text = draft['catatan']?.toString() ?? '';
      _volumeController.text = draft['volumeKerusakan']?.toString() ?? '';

      final metode = draft['metodePenanganan']?.toString() ?? '';
      if (metode.isNotEmpty) {
        if (!_metodeList.contains(metode)) {
          _metodeList.add(metode);
        }
        _selectedMetode = metode;
      } else {
        _selectedMetode = null;
      }

      final materials = draft['materials'];
      if (materials is List && materials.isNotEmpty) {
        void applyMaterial(int idx, TextEditingController ctrl, bool asInt) {
          if (idx < materials.length && materials[idx] is Map) {
            final realisasi =
                (materials[idx]['realisasi'] as num?)?.toDouble() ?? 0.0;
            ctrl.text = _formatMaterialQty(realisasi, asInt: asInt);
          }
        }

        applyMaterial(0, _aspalController, false);
        applyMaterial(1, _emulsiController, true);
        applyMaterial(2, _agregatController, false);
      }

      _anggaranController.text = draft['estimasiAnggaran']?.toString() ?? '';
      _targetSelesaiController.text = draft['targetSelesai']?.toString() ?? '';

      if (restoredFotoPath != null) {
        _fotoProgresPath = restoredFotoPath;
        _fotoProgresBytes = restoredBytes;
      }
      _hasSavedDraft = true;
    });
  }

  @override
  void dispose() {
    _catatanController.dispose();
    _volumeController.dispose();
    _aspalController.dispose();
    _emulsiController.dispose();
    _agregatController.dispose();
    _anggaranController.dispose();
    _targetSelesaiController.dispose();
    super.dispose();
  }

  void _onSelectTahap(int tahap, int persen, String nama) {
    if (tahap == 4) {
      // Validasi Dialog Konfirmasi BAST untuk 100%
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: const [
              Icon(
                Icons.assignment_turned_in_rounded,
                color: Color(0xFFEA580C),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Konfirmasi Tahap 100% ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'Memilih Tahap 4 (100%) menandakan bahwa seluruh pengerjaan fisik di lapangan telah tuntas sempurna dan siap diajukan untuk penerbitan Laporan oleh Pengawas Dinas PUPR.\n\nApakah Anda yakin fisik pengerjaan telah selesai 100%?',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Color(0xFF334155),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _selectedTahapKe = 4;
                  _selectedPersen = 100;
                  _selectedTahapNama = 'Selesai & Publikasi Progres';
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Selesai 100%'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _selectedTahapKe = tahap;
      _selectedPersen = persen;
      _selectedTahapNama = nama;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _fotoProgresPath = kIsWeb ? picked.name : picked.path;
        _fotoProgresBytes = bytes;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Foto progres dipilih (${picked.name}).'),
          backgroundColor: const Color(0xFF059669),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _ambilFotoKamera() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: Color(0xFF059669),
                ),
                title: const Text(
                  'Ambil dari Kamera Lapangan',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: Color(0xFF2563EB),
                ),
                title: const Text(
                  'Pilih dari Galeri / File',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pilihTargetTanggal() async {
    final now = DateTime.now();
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) {
      setState(() {
        _targetSelesaiController.text = DateFormat(
          'dd MMM yyyy',
        ).format(picked);
      });
    }
  }

  List<MaterialRealisasi> _buildUpdatedMaterials() {
    String spkAt(int index, String fallback) =>
        widget.task.materials.length > index
        ? widget.task.materials[index].rencanaSpk
        : fallback;

    return [
      MaterialRealisasi(
        nama: 'Aspal Hotmix Laston AC-WC',
        rencanaSpk: spkAt(0, 'Rencana SPK: 3.2 Ton'),
        realisasi: double.tryParse(_aspalController.text) ?? 0.0,
        satuan: 'Ton',
        iconType: 'truck',
      ),
      MaterialRealisasi(
        nama: 'Emulsi Tack Coat CRS-1',
        rencanaSpk: spkAt(1, 'Rencana SPK: 40 Liter'),
        realisasi: double.tryParse(_emulsiController.text) ?? 0.0,
        satuan: 'Liter',
        iconType: 'barrel',
      ),
      MaterialRealisasi(
        nama: 'Lapis Pondasi Agregat Kelas A',
        rencanaSpk: spkAt(2, 'Rencana SPK: 3.0 M³'),
        realisasi: double.tryParse(_agregatController.text) ?? 0.0,
        satuan: 'M³',
        iconType: 'aggregate',
      ),
    ];
  }

  Future<void> _submitProgres() async {
    if (_selectedTahapKe == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal Tahap 1 (25%) terlebih dahulu.'),
          backgroundColor: Color(0xFFEA580C),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updatedMaterials = _buildUpdatedMaterials();

    final success = await PuprService.submitProgres(
      taskId: widget.task.id,
      persentase: _selectedPersen,
      tahap: _selectedTahapNama,
      tahapKe: _selectedTahapKe,
      catatan: _catatanController.text.trim(),
      metodePenanganan: _selectedMetode ?? '',
      volumeKerusakan: _volumeController.text.trim(),
      materials: updatedMaterials,
      estimasiAnggaran: _anggaranController.text.trim(),
      targetSelesai: _targetSelesaiController.text.trim(),
      fotoProgresPath: _fotoProgresPath,
      fotoProgresBytes: _fotoProgresBytes,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Progres fisik lapangan berhasil dipublikasikan ke REST API!',
                ),
              ),
            ],
          ),
          backgroundColor: Color(0xFF059669),
          duration: Duration(seconds: 3),
        ),
      );
      Navigator.pop(context, true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengirim progres ke server. Periksa koneksi & coba lagi.',
          ),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _simpanDraf() async {
    final updatedMaterials = _buildUpdatedMaterials();

    final saved = await PuprService.saveDraft(
      taskId: widget.task.id,
      persentase: _selectedPersen,
      tahap: _selectedTahapNama,
      tahapKe: _selectedTahapKe,
      catatan: _catatanController.text.trim(),
      metodePenanganan: _selectedMetode ?? '',
      volumeKerusakan: _volumeController.text.trim(),
      materials: updatedMaterials,
      estimasiAnggaran: _anggaranController.text.trim(),
      targetSelesai: _targetSelesaiController.text.trim(),
      fotoProgresPath: _fotoProgresPath,
    );

    if (!mounted) return;
    setState(() => _hasSavedDraft = saved);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Draf berhasil disimpan ke database lokal (SQLite).'
              : 'Gagal menyimpan draf lokal.',
        ),
        backgroundColor: saved
            ? const Color(0xFF0A1D37)
            : const Color(0xFFDC2626),
      ),
    );
  }

  Future<void> _hapusDraf() async {
    await PuprService.deleteDraft(widget.task.id);
    if (!mounted) return;
    setState(() {
      _applyTaskDefaults();
      _hasSavedDraft = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Draf lokal dihapus & form dikembalikan ke data server.'),
        backgroundColor: Color(0xFF475569),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0F172A),
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Log Progres Lapangan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF64748B),
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final compact = screenWidth < 360;
          final horizontalPadding = screenWidth < 340
              ? 12.0
              : compact
              ? 14.0
              : 16.0;
          final maxContentWidth = screenWidth > 560 ? 560.0 : screenWidth;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              12,
              horizontalPadding,
              20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header Ringkasan Tugas
                      _buildTaskHeaderCard(compact: compact),
                      const SizedBox(height: 10),

                      // 2. Form Update Log Progres Lapangan (Stepper & Catatan)
                      _buildStepperSection(compact: compact),
                      const SizedBox(height: 10),

                      // 3. Spesifikasi Teknis (Metode, Dimensi, Material & SPK)
                      _buildSpesifikasiTeknisSection(compact: compact),
                      const SizedBox(height: 10),

                      // 4. Komparasi Visual Pengerjaan (Kamera & Foto Warga)
                      _buildVisualComparisonSection(compact: compact),
                      const SizedBox(height: 10),

                      // 5. Banner Offline-First (hanya saat form bisa diedit)
                      if (!_isReadOnly) ...[
                        _buildOfflineBanner(),
                        const SizedBox(height: 10),
                      ],

                      // 6. Pesan Verifikasi Kecamatan (ACC / Tolak / Menunggu) sebelum tombol submit
                      if (widget.task.statusTugas == 'selesai' ||
                          widget.task.statusBast != null) ...[
                        _buildKecamatanDecisionSection(compact: compact),
                        const SizedBox(height: 12),
                      ],

                      // 7. Tombol Aksi
                      _buildActionButtons(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // === 1. HEADER RINGKASAN TUGAS ===
  Widget _buildTaskHeaderCard({bool compact = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge Status Pekerjaan
          Builder(
            builder: (_) {
              final isDisposisi = widget.task.statusTugas == 'disposisi';
              final isBastAcc =
                  widget.task.statusTugas == 'selesai' ||
                  widget.task.statusBast == 'DIVERIFIKASI';
              final isBastRejected = widget.task.statusBast == 'DITOLAK';
              final isBastPending =
                  !isBastAcc &&
                  !isBastRejected &&
                  widget.task.statusBast == 'MENUNGGU_VERIFIKASI';
              final bgColor = isBastRejected
                  ? const Color(0xFFFEE2E2)
                  : isBastAcc
                  ? const Color(0xFFDCFCE7)
                  : isBastPending
                  ? const Color(0xFFE0F2FE)
                  : isDisposisi
                  ? const Color(0xFFDBEAFE)
                  : const Color(0xFFFEF3C7);
              final fgColor = isBastRejected
                  ? const Color(0xFFDC2626)
                  : isBastAcc
                  ? const Color(0xFF15803D)
                  : isBastPending
                  ? const Color(0xFF0369A1)
                  : isDisposisi
                  ? const Color(0xFF1D4ED8)
                  : const Color(0xFFD97706);
              final label = isBastRejected
                  ? 'DITOLAK KECAMATAN — PERLU REVISI'
                  : isBastAcc
                  ? 'ACC KECAMATAN — SELESAI SAH'
                  : isBastPending
                  ? '100% — MENUNGGU ACC KECAMATAN'
                  : isDisposisi
                  ? 'DISPOSISI BARU PUPR'
                  : 'SEDANG DIKERJAKAN PUPR';
              final icon = isBastRejected
                  ? Icons.warning_amber_rounded
                  : isBastPending
                  ? Icons.hourglass_top_rounded
                  : isDisposisi
                  ? Icons.assignment_turned_in_rounded
                  : isBastAcc
                  ? Icons.check_circle_rounded
                  : Icons.engineering_rounded;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 14, color: fgColor),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: fgColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            widget.task.judul,
            style: TextStyle(
              fontSize: compact ? 15.5 : 17,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0F172A),
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${widget.task.kecamatan}, ${widget.task.kabupaten}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 14,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Update Terakhir: ${widget.task.updateTerakhir}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // === 2. STATUS TAHAPAN PEKERJAAN (SEQUENTIAL STEPPER) ===
  Widget _buildStepperSection({bool compact = false}) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          const Row(
            children: [
              Icon(
                Icons.assignment_turned_in_outlined,
                size: 18,
                color: Color(0xFF2563EB),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Form Update Log Progres Lapangan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Subtitle Status Tahapan
          const Text(
            'STATUS TAHAPAN PEKERJAAN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),

          // 4 Sequential Steppers
          _buildStepItem(
            tahap: 1,
            persen: 25,
            judul: 'Tahap 1: Pengecekan Lokasi (25%)',
            status: _selectedTahapKe > 1
                ? TahapStatus.selesai
                : (_selectedTahapKe == 1
                      ? TahapStatus.aktif
                      : TahapStatus.terkunci),
          ),
          const SizedBox(height: 8),
          _buildStepItem(
            tahap: 2,
            persen: 50,
            judul: 'Tahap 2: Persiapan Material & Alat (50%)',
            status: _selectedTahapKe > 2
                ? TahapStatus.selesai
                : (_selectedTahapKe == 2
                      ? TahapStatus.aktif
                      : TahapStatus.terkunci),
          ),
          const SizedBox(height: 8),
          _buildStepItem(
            tahap: 3,
            persen: 75,
            judul: 'Tahap 3: Pengerjaan Fisik / Eksekusi (75%)',
            status: _selectedTahapKe > 3
                ? TahapStatus.selesai
                : (_selectedTahapKe == 3
                      ? TahapStatus.aktif
                      : TahapStatus.terkunci),
          ),
          const SizedBox(height: 8),
          _buildStepItem(
            tahap: 4,
            persen: 100,
            judul: 'Tahap 4: Selesai & Publikasi Progres (100%)',
            status: _selectedTahapKe == 4
                ? TahapStatus.aktif
                : TahapStatus.terkunci,
          ),

          const SizedBox(height: 16),

          // Catatan Teknis Lapangan
          const Text(
            'CATATAN TEKNIS LAPANGAN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _catatanController,
            readOnly: _isReadOnly,
            maxLines: 3,
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText:
                  'Ketik detail pengerjaan, kendala cuaca, atau informasi material yang digunakan di sini...',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
              ),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF0A1D37),
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required int tahap,
    required int persen,
    required String judul,
    required TahapStatus status,
  }) {
    Color bgColor;
    Color borderColor;
    Widget icon;
    Widget badge;

    switch (status) {
      case TahapStatus.selesai:
        bgColor = const Color(0xFFF0FDF4);
        borderColor = const Color(0xFFBBF7D0);
        icon = const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF16A34A),
          size: 18,
        );
        badge = Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'Selesai',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF16A34A),
            ),
          ),
        );
        break;

      case TahapStatus.aktif:
        bgColor = Colors.white;
        borderColor = const Color(0xFF0A1D37);
        icon = const Icon(
          Icons.radio_button_checked_rounded,
          color: Color(0xFF0A1D37),
          size: 18,
        );
        badge = Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'Aktif',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFFD97706),
            ),
          ),
        );
        break;

      case TahapStatus.terkunci:
        bgColor = const Color(0xFFF8FAFC);
        borderColor = const Color(0xFFE2E8F0);
        icon = const Icon(
          Icons.radio_button_off_rounded,
          color: Color(0xFF94A3B8),
          size: 18,
        );
        badge = Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'Terkunci',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF94A3B8),
            ),
          ),
        );
        break;
    }

    return InkWell(
      onTap: _isReadOnly ? null : () => _onSelectTahap(tahap, persen, judul),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: borderColor,
            width: status == TahapStatus.aktif ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                judul,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: status == TahapStatus.aktif
                      ? FontWeight.bold
                      : FontWeight.w600,
                  color: status == TahapStatus.terkunci
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF0F172A),
                ),
              ),
            ),
            badge,
          ],
        ),
      ),
    );
  }

  // === 3. SPESIFIKASI TEKNIS ===
  Widget _buildSpesifikasiTeknisSection({bool compact = false}) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Spesifikasi Teknis
          const Row(
            children: [
              Icon(Icons.settings_outlined, size: 18, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Spesifikasi Teknis',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Metode Penanganan Dropdown
          const Text(
            'Metode Penanganan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          StyledDropdownFormField<String>(
            value: _selectedMetode,
            hintText: 'Pilih Metode Penanganan',
            fontSize: 12,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            validator: (val) => (val == null || val.isEmpty)
                ? 'Pilih metode penanganan terlebih dahulu'
                : null,
            options: _metodeList
                .map((m) => StyledDropdownOption(value: m, label: m))
                .toList(),
            onChanged: _isReadOnly
                ? null
                : (val) {
                    setState(() => _selectedMetode = val);
                  },
          ),

          const SizedBox(height: 12),

          // Volume Kerusakan & Dimensi
          const Text(
            'Volume Kerusakan & Dimensi',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _volumeController,
            readOnly: _isReadOnly,
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: 'Contoh: 1.5 M³ (4m x 2.5m x 0.15m)',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),

          const SizedBox(height: 16),

          // Realisasi Material Terpakai Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'REALISASI MATERIAL TERPAKAI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Input Mandor Lapangan',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Item 1: Aspal
          _buildMaterialInputItem(
            icon: Icons.local_shipping_outlined,
            title: 'Aspal Hotmix Laston AC-WC',
            subtitle: widget.task.materials.isNotEmpty
                ? widget.task.materials[0].rencanaSpk
                : 'Rencana SPK: 3.2 Ton',
            controller: _aspalController,
            unit: 'Ton',
            compact: compact,
          ),
          const SizedBox(height: 8),

          // Item 2: Emulsi Tack Coat
          _buildMaterialInputItem(
            icon: Icons.water_drop_outlined,
            title: 'Emulsi Tack Coat CRS-1',
            subtitle: widget.task.materials.length > 1
                ? widget.task.materials[1].rencanaSpk
                : 'Rencana SPK: 40 Liter',
            controller: _emulsiController,
            unit: 'Liter',
            compact: compact,
          ),
          const SizedBox(height: 8),

          // Item 3: Agregat A
          _buildMaterialInputItem(
            icon: Icons.terrain_outlined,
            title: 'Lapis Pondasi Agregat Kelas A',
            subtitle: widget.task.materials.length > 2
                ? widget.task.materials[2].rencanaSpk
                : 'Rencana SPK: 3.0 M³',
            controller: _agregatController,
            unit: 'M³',
            compact: compact,
          ),

          const SizedBox(height: 16),

          // Estimasi Anggaran & Target Selesai (Diisi Mandor Lapangan)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'ESTIMASI ANGGARAN & TARGET',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Input Mandor Lapangan',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estimasi Anggaran (Rp)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _anggaranController,
                      readOnly: _isReadOnly,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Rp 8.450.000',
                        hintStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.normal,
                          color: Color(0xFF94A3B8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Target Selesai',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _targetSelesaiController,
                      readOnly: true,
                      onTap: _isReadOnly ? null : _pilihTargetTanggal,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Pilih Tanggal',
                        hintStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.normal,
                          color: Color(0xFF94A3B8),
                        ),
                        suffixIcon: const Icon(
                          Icons.calendar_today_rounded,
                          size: 15,
                          color: Color(0xFF64748B),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialInputItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required TextEditingController controller,
    required String unit,
    bool compact = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF64748B)),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: compact ? 56 : 65,
            height: 38,
            child: TextFormField(
              controller: controller,
              readOnly: _isReadOnly,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
              ),
            ),
          ),
          SizedBox(width: compact ? 6 : 8),
          SizedBox(
            width: compact ? 28 : 32,
            child: Text(
              unit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // === 4. KOMPARASI VISUAL PENGERJAAN ===
  Widget _buildVisualComparisonSection({bool compact = false}) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Komparasi Visual Pengerjaan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Kolom Kiri: Kamera Langsung Lapangan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kamera Langsung Lapangan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _isReadOnly ? null : _ambilFotoKamera,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 125,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF10B981),
                            width: 1.5,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: _fotoProgresBytes != null
                            ? Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(
                                      _fotoProgresBytes!,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  if (!_isReadOnly)
                                    Positioned(
                                      bottom: 6,
                                      right: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF065F46),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: const Text(
                                          'Ganti Foto',
                                          style: TextStyle(
                                            fontSize: 8,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              )
                            : _fotoProgresPath != null
                            ? Stack(
                                children: [
                                  Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          color: Color(0xFF10B981),
                                          size: 32,
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Foto Tersimpan',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF065F46),
                                          ),
                                        ),
                                        if (!_isReadOnly)
                                          const Text(
                                            'Klik untuk ganti',
                                            style: TextStyle(
                                              fontSize: 9,
                                              color: Color(0xFF047857),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.camera_alt_outlined,
                                      color: Color(0xFF10B981),
                                      size: 28,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Ambil Foto Progres',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF065F46),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Kompresi Otomatis (Maks 1.2MB)',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 8,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF065F46),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'Wajib Kamera',
                                        style: TextStyle(
                                          fontSize: 8,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: compact ? 10 : 12),

              // Kolom Kanan: Foto Awal Lapangan (Warga)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Foto Awal Lapangan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Builder(
                      builder: (_) {
                        final fotoUrl = widget.task.fotoAwalUrl.trim();
                        final hasFoto =
                            fotoUrl.isNotEmpty &&
                            !fotoUrl.startsWith('assets/');

                        return Container(
                          height: 125,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (hasFoto)
                                  Image.network(
                                    fotoUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          size: 36,
                                          color: Colors.grey.shade500,
                                        ),
                                      );
                                    },
                                  )
                                else
                                  Center(
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 36,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                Positioned(
                                  bottom: 6,
                                  left: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0A1D37),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Awal (Warga)',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // === 5. BANNER OFFLINE-FIRST ===
  Widget _buildOfflineBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _hasSavedDraft
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _hasSavedDraft
              ? const Color(0xFF93C5FD)
              : const Color(0xFFCBD5E1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            _hasSavedDraft ? Icons.cloud_off_rounded : Icons.save_outlined,
            size: 18,
            color: _hasSavedDraft
                ? const Color(0xFF1D4ED8)
                : const Color(0xFF0A1D37),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _hasSavedDraft
                  ? 'Draf lokal (SQLite) aktif dan otomatis dimuat. Anda bisa melanjutkan pengisian atau menghapus draf.'
                  : 'Penyimpanan Draf Lokal (SQLite): Klik "Simpan Draf" untuk menyimpan sementara isian form di perangkat meski aplikasi ditutup.',
              style: TextStyle(
                fontSize: 11,
                color: _hasSavedDraft
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFF334155),
                height: 1.35,
              ),
            ),
          ),
          if (_hasSavedDraft)
            TextButton(
              onPressed: _hapusDraf,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
              child: const Text(
                'Hapus',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  // === 6. PESAN VERIFIKASI KECAMATAN (ACC / TOLAK) ===
  Widget _buildKecamatanDecisionSection({bool compact = false}) {
    final statusBast = widget.task.statusBast ?? 'MENUNGGU_VERIFIKASI';
    final isAcc = statusBast == 'DIVERIFIKASI';
    final isRejected = statusBast == 'DITOLAK';

    final Color bgColor = isRejected
        ? const Color(0xFFFEF2F2)
        : isAcc
        ? const Color(0xFFECFDF5)
        : const Color(0xFFF0F9FF);
    final Color borderColor = isRejected
        ? const Color(0xFFFECACA)
        : isAcc
        ? const Color(0xFFA7F3D0)
        : const Color(0xFFBAE6FD);
    final Color accentColor = isRejected
        ? const Color(0xFFDC2626)
        : isAcc
        ? const Color(0xFF059669)
        : const Color(0xFF0284C7);
    final Color textColor = isRejected
        ? const Color(0xFF7F1D1D)
        : isAcc
        ? const Color(0xFF064E3B)
        : const Color(0xFF0C4A6E);

    final String title = isRejected
        ? 'Pesan Kecamatan: Ditolak (Wajib Revisi)'
        : isAcc
        ? 'Pesan Kecamatan: Disetujui (ACC)'
        : 'Status Verifikasi Kecamatan: Menunggu Pemeriksaan';

    final String defaultMessage = isRejected
        ? 'Laporan ditolak oleh Kecamatan. Silakan lakukan perbaikan lapangan lalu kirim ulang progres.'
        : isAcc
        ? 'Pekerjaan perbaikan jalan telah diperiksa dan disahkan (ACC) oleh pihak Kecamatan.'
        : 'Laporan 100% telah dikirim dan sedang menunggu hasil pemeriksaan & verifikasi dari Kecamatan.';

    final String message =
        (widget.task.catatanBast != null &&
            widget.task.catatanBast!.trim().isNotEmpty)
        ? widget.task.catatanBast!
        : defaultMessage;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isRejected
                    ? Icons.cancel_rounded
                    : isAcc
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
                size: 20,
                color: accentColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          if (widget.task.tglVerifikasiBast != null &&
              widget.task.tglVerifikasiBast!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Diverifikasi pada: ${widget.task.tglVerifikasiBast}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              message,
              style: TextStyle(fontSize: 12, height: 1.4, color: textColor),
            ),
          ),
        ],
      ),
    );
  }

  // === 7. TOMBOL EKSEKUSI ===
  Widget _buildActionButtons() {
    if (_isReadOnly) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            size: 18,
            color: Color(0xFF1D4ED8),
          ),
          label: const Text(
            'Kembali ke Dashboard PUPR',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1D4ED8),
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF2563EB)),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Tombol Utama
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submitProgres,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _isRevision
                          ? 'Simpan & Kirim Ulang Revisi Progres'
                          : 'Simpan & Publikasikan Progres Lapangan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ),

        const SizedBox(height: 8),

        // Tombol Sekunder: Outlined Simpan Draf
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            onPressed: _simpanDraf,
            icon: const Icon(
              Icons.description_outlined,
              size: 18,
              color: Color(0xFF1D4ED8),
            ),
            label: const Text(
              'Simpan Draf',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D4ED8),
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF2563EB)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
