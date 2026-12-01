import '../services/notification_service.dart';
import '../models/notification_model.dart';
import 'package:flutter/material.dart';
import '../models/pupr_task_model.dart';
import '../services/auth_service.dart';
import '../services/pupr_service.dart';
import '../services/location_nav_service.dart';
import 'pupr_form_progres_page.dart';
import '../features/auth/login/login_page.dart';
import '../widgets/custom_dropdown.dart';

class PuprDashboardPage extends StatefulWidget {
  const PuprDashboardPage({super.key});

  @override
  State<PuprDashboardPage> createState() => _PuprDashboardPageState();
}

class _PuprDashboardPageState extends State<PuprDashboardPage> {
  final _puprService = PuprService();
  final _authService = AuthService();
  final _notifService = NotificationService();
  bool _isLoading = false;

  String _namaTim = PuprService.namaTim;
  String _wilayah = PuprService.wilayah;
  String _namaMandor = 'Mandor Lapangan';
  String _emailMandor = '-';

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
    _loadSavedProfile();
    _loadTasks(); // <-- Panggil data dari Laravel saat pertama dibuka
  }

  void _applyProfile(Map<String, dynamic>? profile) {
    if (profile == null || !mounted) return;
    final tim = profile['tim'] is Map
        ? Map<String, dynamic>.from(profile['tim'] as Map)
        : null;
    final email = (profile['email'] ?? profile['user']?['email'] ?? '')
        .toString()
        .trim();
    setState(() {
      _namaMandor = profile['nama_lengkap']?.toString() ?? _namaMandor;
      if (email.isNotEmpty) {
        _emailMandor = email;
      }
      _namaTim = tim?['nama_tim']?.toString() ?? 'Belum Terdaftar Tim';
      _wilayah = tim?['wilayah']?.toString() ?? PuprService.wilayah;
    });
  }

  Future<void> _loadSavedProfile() async {
    final profile = await AuthService.getUserProfile();
    _applyProfile(profile);
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final freshProfile = await _authService.refreshSessionProfile();
    _applyProfile(freshProfile);
    await LocationNavService.determinePosition();
    await _puprService.fetchTasks();
    await _notifService.fetchNotifications();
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
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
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

  Future<void> _showProfileModal() async {
    await _loadSavedProfile();
    if (!mounted) return;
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
              const SizedBox(height: 18),
              const CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xFF2563EB),
                child: Icon(
                  Icons.engineering_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _namaTim,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_namaMandor ($_emailMandor)',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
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
                child: Text(
                  _wilayah,
                  style: const TextStyle(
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
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    PuprService.tasksNotifier.value = [];
                    await AuthService().logout();
                    if (!mounted) return;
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

  void _showPuprNotificationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: Column(
                children: [
                  // Handle Bar
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // Header Modal
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF0A1D37,
                                ).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                color: Color(0xFF0A1D37),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Notifikasi Tugas',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () => _notifService.markAllAsRead(),
                          icon: const Icon(
                            Icons.done_all_rounded,
                            size: 16,
                            color: Color(0xFF2563EB),
                          ),
                          label: const Text(
                            'Tandai Dibaca',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF2563EB),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F5F9),
                  ),

                  // List Notifikasi
                  Expanded(
                    child: ValueListenableBuilder<List<AppNotification>>(
                      valueListenable:
                          NotificationService.notificationsNotifier,
                      builder: (context, notifs, _) {
                        if (notifs.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.notifications_off_outlined,
                                    size: 48,
                                    color: Color(0xFFCBD5E1),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Belum Ada Notifikasi',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Disposisi penugasan dan update status BAST akan masuk ke sini.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          itemCount: notifs.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = notifs[index];
                            final isReject = item.tipe == 'bast_ditolak';
                            final isAcc = item.tipe == 'bast_disetujui';

                            final (
                              Color accentColor,
                              Color bgIcon,
                              IconData iconData,
                            ) = isReject
                                ? (
                                    const Color(0xFFDC2626),
                                    const Color(0xFFFEF2F2),
                                    Icons.error_outline_rounded,
                                  )
                                : isAcc
                                ? (
                                    const Color(0xFF10B981),
                                    const Color(0xFFECFDF5),
                                    Icons.check_circle_outline_rounded,
                                  )
                                : (
                                    const Color(0xFF2563EB),
                                    const Color(0xFFEFF6FF),
                                    Icons.assignment_outlined,
                                  );

                            final selisih = DateTime.now().difference(
                              item.createdAt,
                            );
                            final waktuText = selisih.inMinutes < 1
                                ? 'Baru saja'
                                : selisih.inHours < 1
                                ? '${selisih.inMinutes} mnt lalu'
                                : selisih.inDays < 1
                                ? '${selisih.inHours} jam lalu'
                                : '${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}';

                            return InkWell(
                              onTap: () async {
                                if (!item.isRead) {
                                  await _notifService.markAsRead(item.id);
                                }
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  setState(() {
                                    if (isReject) {
                                      _selectedTabIndex =
                                          0; // Tab dikerjakan / revisi
                                    } else if (isAcc) {
                                      _selectedTabIndex = 2; // Tab selesai
                                    } else {
                                      _selectedTabIndex =
                                          1; // Tab disposisi baru
                                    }
                                  });
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: item.isRead
                                      ? Colors.white
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: item.isRead
                                        ? const Color(0xFFE2E8F0)
                                        : accentColor.withValues(alpha: 0.35),
                                    width: item.isRead ? 1 : 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.02,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: bgIcon,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        iconData,
                                        size: 20,
                                        color: accentColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.judul,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: item.isRead
                                                        ? FontWeight.w600
                                                        : FontWeight.bold,
                                                    color: const Color(
                                                      0xFF0F172A,
                                                    ),
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                waktuText,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: item.isRead
                                                      ? FontWeight.normal
                                                      : FontWeight.w600,
                                                  color: item.isRead
                                                      ? const Color(0xFF94A3B8)
                                                      : accentColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.pesan,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF475569),
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!item.isRead) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 7,
                                        height: 7,
                                        margin: const EdgeInsets.only(top: 4),
                                        decoration: BoxDecoration(
                                          color: accentColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final compact = screenWidth < 360;
            final horizontalPadding = screenWidth < 340
                ? 12.0
                : compact
                ? 14.0
                : 16.0;
            final maxContentWidth = screenWidth > 560 ? 560.0 : screenWidth;

            return Column(
              children: [
                // Nav Bar Atas PUPR (terpisah dari info Tim Lapangan 1)
                _buildTopHeader(
                  horizontalPadding: horizontalPadding,
                  compact: compact,
                ),

                // Konten Scrollable
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadTasks,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8.0,
                        horizontalPadding,
                        20.0,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: maxContentWidth,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Kartu Banner Tim Lapangan 1 (terpisah dari Nav Bar)
                              _buildTimBannerCard(compact: compact),
                              const SizedBox(height: 12),

                              // Baris Header & Filter di Pojok Kanan Atas Isi Halaman
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Ringkasan Informasi',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildFilterDropdown(),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Statistik KPI (3 Kartu Ringkas) - Reaktif terhadap tasksNotifier
                              ValueListenableBuilder<List<PuprTaskModel>>(
                                valueListenable: PuprService.tasksNotifier,
                                builder: (context, _, _) =>
                                    _buildKpiSection(compact: compact),
                              ),
                              const SizedBox(height: 12),

                              // Segmented Tabs: [ Dikerjakan ] [ Disposisi ] [ Selesai ]
                              _buildSegmentedTabs(compact: compact),
                              const SizedBox(height: 12),

                              // Task List Reaktif
                              if (_isLoading)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 32),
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
                                    return _buildTabContent(
                                      tasks,
                                      compact: compact,
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // === TOP NAV BAR PUPR ===
  Widget _buildTopHeader({
    required double horizontalPadding,
    required bool compact,
  }) {
    final logoSize = compact ? 32.0 : 36.0;
    final actionSize = compact ? 36.0 : 40.0;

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
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            12,
            horizontalPadding,
            8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Logo SIGAP PUPR
              Expanded(
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/logo_sigap.png',
                        width: logoSize,
                        height: logoSize,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: logoSize,
                            height: logoSize,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.hardware,
                              color: const Color(0xFF0A1D37),
                              size: compact ? 18 : 22,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SIGAP',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 16 : 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const Text(
                            'PUPR',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFBFDBFE),
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Action Icons: Bell & Avatar
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: NotificationService.unreadCountNotifier,
                    builder: (context, unreadCount, _) {
                      return GestureDetector(
                        onTap: () => _showPuprNotificationSheet(context),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: actionSize,
                              height: actionSize,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: compact ? 18 : 20,
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFF0F172A),
                                      width: 1.5,
                                    ),
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 18,
                                    minHeight: 18,
                                  ),
                                  child: Center(
                                    child: Text(
                                      unreadCount > 99 ? '99+' : '$unreadCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        height: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _showProfileModal,
                    child: Container(
                      width: actionSize,
                      height: actionSize,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        Icons.account_circle_outlined,
                        color: Colors.white,
                        size: compact ? 20 : 22,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // === BANNER TIM LAPANGAN 1 (TERPISAH DARI NAV BAR) ===
  Widget _buildTimBannerCard({required bool compact}) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF101B93), Color(0xFF1E3A8A)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF101B93).withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -24,
            child: SizedBox(width: 110, height: 110),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 12 : 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _namaTim,
                        style: TextStyle(
                          fontSize: compact ? 19 : 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white,
                            size: 15,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '$_namaMandor • $_wilayah',
                              style: TextStyle(
                                color: const Color(0xFFDBEAFE),
                                fontSize: compact ? 12 : 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: compact ? 10 : 12),
                Container(
                  padding: EdgeInsets.all(compact ? 10 : 12),
                  child: Icon(
                    Icons.engineering_rounded,
                    color: Colors.white,
                    size: compact ? 24 : 28,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // === FILTER PERIODE (DROPDOWN) ===
  Widget _buildFilterDropdown() {
    final isFiltered = _selectedFilterPeriode != 'Semua';
    return DropdownStyleHelpers.shadowContainer(
      borderRadius: 12,
      isSelected: isFiltered,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        height: 36,
        padding: const EdgeInsets.only(left: 12, right: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isFiltered
                ? const Color(0x662563EB)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedFilterPeriode,
            borderRadius: BorderRadius.circular(14),
            dropdownColor: Colors.white,
            elevation: 6,
            icon: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: DropdownStyleHelpers.chevronIcon(
                isSelected: isFiltered,
                iconSize: 16,
                padding: 2,
              ),
            ),
            selectedItemBuilder: (context) {
              return _filterPeriodeOptions.map((String value) {
                return Center(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                );
              }).toList();
            },
            items: _filterPeriodeOptions.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: DropdownStyleHelpers.menuItemContent(
                  text: value,
                  isSelected: value == _selectedFilterPeriode,
                  fontSize: 12.5,
                ),
              );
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
      ),
    );
  }

  // === STATISTIK KPI (3 KARTU RINGKAS) ===
  Widget _buildKpiSection({bool compact = false}) {
    final gap = compact ? 8.0 : 10.0;
    return Row(
      children: [
        Expanded(
          child: _buildKpiCard(
            title: 'DIKERJAKAN',
            value: '${PuprService.countDikerjakan}',
            subtitle: 'Tugas Aktif',
            compact: compact,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _buildKpiCard(
            title: 'DISPOSISI',
            value: '${PuprService.countDisposisi}',
            subtitle: 'Tugas Baru',
            compact: compact,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _buildKpiCard(
            title: 'SELESAI',
            value: '${PuprService.countPekanIni}',
            subtitle: 'Tugas Tuntas',
            compact: compact,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    bool compact = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: compact ? 10 : 12,
        horizontal: compact ? 8 : 12,
      ),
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
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 9.5 : 10,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF64748B),
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 22 : 26,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              subtitle,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 10.5 : 11,
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // === SEGMENTED TABS ===
  Widget _buildSegmentedTabs({bool compact = false}) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildSegmentItem(0, 'Dikerjakan', compact: compact),
          _buildSegmentItem(1, 'Disposisi', compact: compact),
          _buildSegmentItem(2, 'Selesai', compact: compact),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(int index, String label, {bool compact = false}) {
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
          padding: EdgeInsets.symmetric(
            vertical: compact ? 9 : 10,
            horizontal: 4,
          ),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 12 : 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected
                  ? const Color(0xFF1D4ED8)
                  : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  // === TAB CONTENT SWITCHER ===
  Widget _buildTabContent(List<PuprTaskModel> tasks, {bool compact = false}) {
    final String targetStatus = switch (_selectedTabIndex) {
      1 => 'disposisi',
      2 => 'selesai',
      _ => 'dikerjakan',
    };

    final filteredTasks = tasks
        .where((t) => t.statusTugas == targetStatus)
        .toList();

    if (filteredTasks.isEmpty) {
      final (
        IconData icon,
        String title,
        String subtitle,
      ) = switch (_selectedTabIndex) {
        1 => (
          Icons.inbox_outlined,
          'Belum Ada Disposisi Baru',
          'Semua disposisi penanganan PUPR telah dialokasikan.',
        ),
        2 => (
          Icons.task_alt_outlined,
          'Belum Ada Tugas Selesai',
          'Tugas yang telah selesai 100% akan muncul di sini.',
        ),
        _ => (
          Icons.construction_outlined,
          'Tidak Ada Tugas Dikerjakan',
          'Belum ada tugas lapangan aktif yang sedang ditangani.',
        ),
      };

      return Container(
        padding: EdgeInsets.all(compact ? 20 : 24),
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
              textAlign: TextAlign.center,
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
          _buildPriorityTaskCard(filteredTasks[i], compact: compact),
          if (i < filteredTasks.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  // === KARTU TUGAS (TEMPLATE SERAGAM: DIKERJAKAN, DISPOSISI, SELESAI) ===
  Widget _buildPriorityTaskCard(PuprTaskModel task, {bool compact = false}) {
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
        !isBastAcc &&
        !isBastRejected &&
        task.statusBast == 'MENUNGGU_VERIFIKASI';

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
            padding: EdgeInsets.all(compact ? 12 : 14),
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
                          Flexible(
                            child: Text(
                              task.statusVerifikasi,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: badgeIconTextColor,
                              ),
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
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 10),

                // Judul & Lokasi
                Text(
                  task.judul,
                  style: TextStyle(
                    fontSize: compact ? 16.5 : 18,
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
                      size: 15,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${task.kecamatan}, ${task.kabupaten}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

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
                          Flexible(
                            child: Text(
                              task.statusBahaya,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFDC2626),
                              ),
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
                          Flexible(
                            child: Text(
                              task.targetWaktu,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // === SUB-CARD: GEOFENCING & NAVIGASI PETA ===
                Container(
                  padding: EdgeInsets.all(compact ? 10 : 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titik KM & Badge Validasi Jarak
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.pin_drop_outlined,
                                size: 16,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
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
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.adjust_rounded,
                                  size: 12,
                                  color: isValidRadius
                                      ? const Color(0xFF059669)
                                      : const Color(0xFFDC2626),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Jarak: $distanceText (${isValidRadius ? "Radius Valid" : "Luar Radius"})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isValidRadius
                                          ? const Color(0xFF059669)
                                          : const Color(0xFFDC2626),
                                    ),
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
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Koordinat GPS (${task.targetLat}, ${task.targetLng}) via external...',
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

                const SizedBox(height: 10),

                // === SUB-CARD: PROGRES PENANGANAN ===
                Container(
                  padding: EdgeInsets.all(compact ? 12 : 14),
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
                          const Expanded(
                            child: Text(
                              'Progres Penanganan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${task.progresPersen}%',
                            style: TextStyle(
                              fontSize: compact ? 20 : 22,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF0A1D37),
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
                          Expanded(
                            child: Text(
                              'Tahap: ${task.tahapAktif}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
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

                const SizedBox(height: 12),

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
                          if (latest != null &&
                              latest.statusTugas == 'selesai') {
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
                      backgroundColor: (isBastAcc || isBastPending)
                          ? Colors.white
                          : const Color(0xFF2563EB),
                      foregroundColor: (isBastAcc || isBastPending)
                          ? const Color(0xFF1D4ED8)
                          : Colors.white,
                      side: (isBastAcc || isBastPending)
                          ? const BorderSide(color: Color(0xFF2563EB))
                          : BorderSide.none,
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
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        actionLabel,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
