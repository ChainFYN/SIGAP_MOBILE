import 'package:flutter/material.dart';
import '../models/pupr_task_model.dart';
import '../services/pupr_service.dart';
import '../services/location_nav_service.dart';
import 'pupr_form_progres_page.dart';
import '../features/auth/login/login_page.dart';

class PuprDashboardPage extends StatefulWidget {
  const PuprDashboardPage({super.key});

  @override
  State<PuprDashboardPage> createState() => _PuprDashboardPageState();
}

class _PuprDashboardPageState extends State<PuprDashboardPage> {
  final _puprService = PuprService();
  bool _isLoading = false;

  int _selectedTabIndex = 0; // 0: Dikerjakan, 1: Disposisi, 2: Selesai
  String _selectedFilterPeriode = 'Semua';
  final List<String> _filterPeriodeOptions = [
    'Semua',
    'Hari Ini',
    'Pekan Ini',
    'Bulan Ini',
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks(); // <-- Panggil data dari Laravel saat pertama dibuka
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    await _puprService.fetchTasks();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _openGoogleMaps(PuprTaskModel task) {
    final distanceMeters = PuprService.getDistanceToTask(task);
    final distanceText = LocationNavService.formatDistance(distanceMeters);
    final isValid = LocationNavService.isWithinValidRadius(
      targetLat: task.targetLat,
      targetLng: task.targetLng,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.navigation_rounded,
                      color: Color(0xFFEA580C),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Navigasi Google Maps Lapangan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          '${task.targetLat}, ${task.targetLng} (${task.titikKm})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isValid
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isValid
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFFECACA),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isValid
                          ? Icons.check_circle_rounded
                          : Icons.warning_amber_rounded,
                      color: isValid
                          ? const Color(0xFF059669)
                          : const Color(0xFFDC2626),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isValid
                            ? 'GPS Mandor: $distanceText dari lokasi penanganan. Geofence presisi valid (Radius <= 500m).'
                            : 'GPS Mandor: $distanceText dari lokasi. Di luar batas radius toleransi pelaporan.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isValid
                              ? const Color(0xFF065F46)
                              : const Color(0xFF991B1B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Membuka Turn-by-Turn Navigasi (${LocationNavService.getNavigationUri(task.targetLat, task.targetLng)})',
                        ),
                        backgroundColor: const Color(0xFF0A1D37),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A1D37),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Luncurkan Google Maps'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfileModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 34,
                backgroundColor: const Color(0xFF0A1D37),
                child: const Icon(
                  Icons.engineering_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                PuprService.namaTim,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'pupr@sigap.id • Mandor Lapangan',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Text(
                  PuprService.wilayah,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF1D4ED8),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Keluar dari Akun PUPR',
                    style: TextStyle(color: Colors.red),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Header & Banner PUPR
            _buildTopHeader(),

            // Konten Scrollable
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadTasks,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 16.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Baris Header & Filter di Pojok Kanan Atas Isi Halaman
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Ringkasan Informasi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          _buildFilterDropdown(),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Statistik KPI (3 Kartu Ringkas) - Reaktif terhadap tasksNotifier
                      ValueListenableBuilder<List<PuprTaskModel>>(
                        valueListenable: PuprService.tasksNotifier,
                        builder: (context, _, _) => _buildKpiSection(),
                      ),
                      const SizedBox(height: 16),

                      // Segmented Tabs: [ Dikerjakan ] [ Disposisi ] [ Selesai ]
                      _buildSegmentedTabs(),
                      const SizedBox(height: 16),

                      // Task List Reaktif
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        )
                      else
                        ValueListenableBuilder<List<PuprTaskModel>>(
                          valueListenable: PuprService.tasksNotifier,
                          builder: (context, tasks, _) {
                            return _buildTabContent(tasks);
                          },
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === TOP HEADER & BANNER PUPR ===
  Widget _buildTopHeader() {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0C146A), Color(0xFF101B93), Color(0xFF1523BC)],
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 16,
        bottom: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Bar Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Logo SIGAP PUPR
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/logo_sigap.png',
                      width: 38,
                      height: 38,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.hardware,
                            color: Color(0xFF0A1D37),
                            size: 22,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'SIGAP',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'PUPR',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Action Icons: Bell & Avatar
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A).withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF334155)),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF59E0B),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _showProfileModal,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A).withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: const Icon(
                        Icons.account_circle_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Banner Tim Lapangan
          Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -20,
                bottom: -20,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    PuprService.namaTim,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: const [
                      Icon(
                        Icons.location_on_outlined,
                        color: Colors.white,
                        size: 15,
                      ),
                      SizedBox(width: 4),
                      Text(
                        PuprService.wilayah,
                        style: TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // === FILTER PERIODE (DROPDOWN) ===
  Widget _buildFilterDropdown() {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedFilterPeriode,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: Color(0xFF64748B),
          ),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
          items: _filterPeriodeOptions.map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedFilterPeriode = newValue;
              });
            }
          },
        ),
      ),
    );
  }

  // === STATISTIK KPI (3 KARTU RINGKAS) ===
  Widget _buildKpiSection() {
    return Row(
      children: [
        Expanded(
          child: _buildKpiCard(
            title: 'DIKERJAKAN',
            value: '${PuprService.countDikerjakan}',
            subtitle: 'Tugas Aktif',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildKpiCard(
            title: 'DISPOSISI',
            value: '${PuprService.countDisposisi}',
            subtitle: 'Tugas Baru',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildKpiCard(
            title: 'PEKAN INI',
            value: '${PuprService.countPekanIni}',
            subtitle: 'Selesai',
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // === SEGMENTED TABS ===
  Widget _buildSegmentedTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildSegmentItem(0, 'Dikerjakan'),
          _buildSegmentItem(1, 'Disposisi'),
          _buildSegmentItem(2, 'Selesai'),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(int index, String label) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  // === TAB CONTENT SWITCHER ===
  Widget _buildTabContent(List<PuprTaskModel> tasks) {
    final String targetStatus = switch (_selectedTabIndex) {
      1 => 'disposisi',
      2 => 'selesai',
      _ => 'dikerjakan',
    };

    final filteredTasks =
        tasks.where((t) => t.statusTugas == targetStatus).toList();

    if (filteredTasks.isEmpty) {
      final (IconData icon, String title, String subtitle) = switch (
          _selectedTabIndex) {
        1 => (
          Icons.inbox_outlined,
          'Belum Ada Disposisi Baru',
          'Semua disposisi penanganan PUPR telah dialokasikan.',
        ),
        2 => (
          Icons.task_alt_outlined,
          'Belum Ada Tugas Selesai',
          'Tugas yang telah rampung 100% dan diajukan BAST akan muncul di sini.',
        ),
        _ => (
          Icons.construction_outlined,
          'Tidak Ada Tugas Dikerjakan',
          'Belum ada tugas lapangan aktif yang sedang ditangani.',
        ),
      };

      return Container(
        padding: const EdgeInsets.all(32),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: const Color(0xFF94A3B8)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < filteredTasks.length; i++) ...[
          _buildPriorityTaskCard(filteredTasks[i]),
          if (i < filteredTasks.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }

  // === KARTU TUGAS (TEMPLATE SERAGAM: DIKERJAKAN, DISPOSISI, SELESAI) ===
  Widget _buildPriorityTaskCard(PuprTaskModel task) {
    final distanceMeters = PuprService.getDistanceToTask(task);
    final distanceText = LocationNavService.formatDistance(distanceMeters);
    final isValidRadius = LocationNavService.isWithinValidRadius(
      targetLat: task.targetLat,
      targetLng: task.targetLng,
    );
    final isDisposisi = task.statusTugas == 'disposisi';
    final isSelesai = task.statusTugas == 'selesai';
    final isBastAcc = isSelesai || task.statusBast == 'DIVERIFIKASI';
    final isBastRejected = task.statusBast == 'DITOLAK';
    final isBastPending =
        !isBastAcc && !isBastRejected && task.statusBast == 'MENUNGGU_VERIFIKASI';

    final Color topAccentColor = isBastRejected
        ? const Color(0xFFDC2626)
        : isBastAcc
        ? const Color(0xFF10B981)
        : isBastPending
        ? const Color(0xFF0EA5E9)
        : isDisposisi
        ? const Color(0xFF2563EB)
        : const Color(0xFFF97316);

    final Color progressBarColor = isBastRejected
        ? const Color(0xFFDC2626)
        : isBastAcc
        ? const Color(0xFF059669)
        : isBastPending
        ? const Color(0xFF0EA5E9)
        : isDisposisi
        ? const Color(0xFF3B82F6)
        : const Color(0xFFF59E0B);

    final Color badgeBgColor = isBastRejected
        ? const Color(0xFFFEF2F2)
        : isBastAcc
        ? const Color(0xFFECFDF5)
        : isBastPending
        ? const Color(0xFFF0F9FF)
        : const Color(0xFFEFF6FF);
    final Color badgeBorderColor = isBastRejected
        ? const Color(0xFFFECACA)
        : isBastAcc
        ? const Color(0xFFA7F3D0)
        : isBastPending
        ? const Color(0xFFBAE6FD)
        : const Color(0xFFDBEAFE);
    final Color badgeIconTextColor = isBastRejected
        ? const Color(0xFFDC2626)
        : isBastAcc
        ? const Color(0xFF059669)
        : isBastPending
        ? const Color(0xFF0284C7)
        : const Color(0xFF1D4ED8);

    final String actionLabel = isBastRejected
        ? 'Revisi Progres Lapangan'
        : (isBastAcc || isBastPending)
        ? 'Lihat Detail Progres'
        : isDisposisi
        ? 'Mulai Kerjakan & Update Progres'
        : 'Update Progres Lapangan';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Accent Bar on Top
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: topAccentColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge Status Verifikasi / BAST
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBgColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: badgeBorderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isBastRejected
                                ? Icons.warning_amber_rounded
                                : isBastPending
                                ? Icons.hourglass_top_rounded
                                : isDisposisi
                                ? Icons.assignment_turned_in_rounded
                                : Icons.check_circle_rounded,
                            color: badgeIconTextColor,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            task.statusVerifikasi,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: badgeIconTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (task.noBast != null && task.noBast!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${task.noBast}${task.statusBast != null ? ' • ${task.statusBast}' : ''}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Judul & Lokasi
                Text(
                  task.judul,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${task.kecamatan}, ${task.kabupaten}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Badges: Tingkat Bahaya & Target Waktu
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // Badge Bahaya
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 14,
                            color: Color(0xFFDC2626),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            task.statusBahaya,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Badge Target Waktu
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: Color(0xFFB45309),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            task.targetWaktu,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // === SUB-CARD: GEOFENCING & NAVIGASI PETA ===
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titik KM & Badge Validasi Jarak
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.pin_drop_outlined,
                                  size: 16,
                                  color: Color(0xFFF59E0B),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    task.titikKm,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isValidRadius
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isValidRadius
                                    ? const Color(0xFFA7F3D0)
                                    : const Color(0xFFFECACA),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.adjust_rounded,
                                  size: 12,
                                  color: isValidRadius
                                      ? const Color(0xFF059669)
                                      : const Color(0xFFDC2626),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Jarak: $distanceText (${isValidRadius ? "Radius Valid" : "Luar Radius"})',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isValidRadius
                                        ? const Color(0xFF059669)
                                        : const Color(0xFFDC2626),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Box Tombol Navigasi Google Maps (Turn-by-Turn)
                      InkWell(
                        onTap: () => _openGoogleMaps(task),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.navigation_rounded,
                                  color: Color(0xFFD97706),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Buka Navigasi Google Maps (Turn-by-Turn)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Koordinat GPS (${task.targetLat}, ${task.targetLng}) via external...',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.open_in_new,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // === SUB-CARD: PROGRES PENANGANAN ===
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progres Penanganan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            '${task.progresPersen}%',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0A1D37),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: task.progresPersen / 100.0,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            progressBarColor,
                          ),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tahap: ${task.tahapAktif}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          Text(
                            'Tahap ${task.tahapKe} dari ${task.totalTahap}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0A1D37),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                if (isBastPending ||
                    ((isBastAcc || isBastRejected) &&
                        task.catatanBast != null &&
                        task.catatanBast!.isNotEmpty)) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isBastRejected
                          ? const Color(0xFFFEF2F2)
                          : isBastAcc
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFF0F9FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isBastRejected
                            ? const Color(0xFFFECACA)
                            : isBastAcc
                            ? const Color(0xFFA7F3D0)
                            : const Color(0xFFBAE6FD),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isBastRejected
                              ? Icons.error_outline_rounded
                              : isBastAcc
                              ? Icons.verified_rounded
                              : Icons.hourglass_top_rounded,
                          size: 16,
                          color: isBastRejected
                              ? const Color(0xFFDC2626)
                              : isBastAcc
                              ? const Color(0xFF059669)
                              : const Color(0xFF0284C7),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isBastRejected
                                    ? 'Pesan Penolakan Kecamatan (Wajib Revisi):'
                                    : isBastAcc
                                    ? 'Pesan Verifikasi Kecamatan (ACC):'
                                    : 'Status Verifikasi Kecamatan:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isBastRejected
                                      ? const Color(0xFF991B1B)
                                      : isBastAcc
                                      ? const Color(0xFF065F46)
                                      : const Color(0xFF0C4A6E),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                (task.catatanBast != null &&
                                        task.catatanBast!.isNotEmpty)
                                    ? task.catatanBast!
                                    : 'Progres 100% telah dikirim & sedang menunggu ACC Kecamatan.',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isBastRejected
                                      ? const Color(0xFFB91C1C)
                                      : isBastAcc
                                      ? const Color(0xFF047857)
                                      : const Color(0xFF0369A1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // === TOMBOL AKSI ===
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final wasDisposisi = isDisposisi;
                      final updated = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PuprFormProgresPage(task: task),
                        ),
                      );
                      if (updated == true && mounted) {
                        final latest = PuprService.tasksNotifier.value
                            .where((t) => t.id == task.id)
                            .firstOrNull;
                        setState(() {
                          if (latest != null && latest.statusTugas == 'selesai') {
                            _selectedTabIndex = 2;
                          } else if (wasDisposisi ||
                              (latest != null &&
                                  latest.statusTugas == 'dikerjakan')) {
                            _selectedTabIndex = 0;
                          }
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBastRejected
                          ? const Color(0xFFDC2626)
                          : (isBastAcc || isBastPending)
                          ? const Color(0xFF334155)
                          : const Color(0xFF0A1D37),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      isBastRejected
                          ? Icons.build_circle_outlined
                          : (isBastAcc || isBastPending)
                          ? Icons.visibility_outlined
                          : Icons.playlist_add_check_rounded,
                      size: 20,
                    ),
                    label: Text(
                      actionLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
