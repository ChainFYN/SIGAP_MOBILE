import 'package:flutter/material.dart';
import '../../../models/report_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/report_service.dart';
import '../../../models/notification_model.dart';
import '../../../services/notification_service.dart';
import '../laporan/form_laporan_page.dart';
import '../riwayat/detail_tiket_page.dart';
import '../riwayat/riwayat_page.dart';
import '../../auth/login/login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String _riwayatFilter = 'Semua Status Laporan';
  final _reportService = ReportService();
  final _notifService = NotificationService();

  String _userName = 'Pengguna';
  String _userEmail = 'warga@sigap.id';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    // Ambil laporan terbaru dari Laravel saat Beranda dibuka
    _reportService.fetchReports();
    _notifService.fetchNotifications();
  }

  void _applyProfile(Map<String, dynamic>? profile) {
    if (profile == null || !mounted) return;
    final nestedUser = profile['user'] is Map
        ? Map<String, dynamic>.from(profile['user'] as Map)
        : null;
    final email = (profile['email'] ?? nestedUser?['email'] ?? '')
        .toString()
        .trim();
    final name =
        (profile['nama_lengkap'] ??
                profile['name'] ??
                profile['nama'] ??
                nestedUser?['nama_lengkap'] ??
                nestedUser?['name'] ??
                nestedUser?['nama'] ??
                '')
            .toString()
            .trim();
    setState(() {
      if (email.isNotEmpty) {
        _userEmail = email;
      }
      if (name.isNotEmpty) {
        _userName = name;
      }
    });
  }

  Future<void> _loadUserProfile() async {
    final cached = await AuthService.getUserProfile();
    _applyProfile(cached);
    final fresh = await AuthService().refreshSessionProfile();
    _applyProfile(fresh);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _getBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _getBody() {
    switch (_selectedIndex) {
      case 0:
        return Column(
          children: [
            _buildHomeHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final mobileWidth = constraints.maxWidth;
                  final maxContentWidth = mobileWidth > 520
                      ? 520.0
                      : mobileWidth;
                  final horizontalPadding = mobileWidth < 340 ? 12.0 : 16.0;

                  return Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentWidth),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          16,
                          horizontalPadding,
                          28,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildGreetingSection(),
                            const SizedBox(height: 20),
                            _buildStatusHeader(),
<<<<<<< HEAD
                            SizedBox(
                              height: (mobileWidth * 0.02).clamp(6.0, 10.0),
                            ),
                            ValueListenableBuilder<List<ReportModel>>(
                              valueListenable: ReportService.reportsNotifier,
                              builder: (context, reports, _) =>
                                  _buildStatusGrid(),
=======
                            const SizedBox(height: 14),
                            ValueListenableBuilder<List<ReportModel>>(
                              valueListenable: ReportService.reportsNotifier,
                              builder: (context, _, child) {
                                return _buildStatusGrid(statusColumns);
                              },
>>>>>>> 893b51d (feat:notifikasi)
                            ),
                            const SizedBox(height: 18),
                            _buildWorkflowTimeline(),
                            ValueListenableBuilder<List<ReportModel>>(
                              valueListenable: ReportService.reportsNotifier,
                              builder: (context, reports, child) {
                                if (reports.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Column(
                                  children: [
                                    const SizedBox(height: 18),
                                    _buildRecentReports(),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      case 2:
        return RiwayatPage(
          initialFilter: _riwayatFilter,
          onProfileTap: _showAccountPopup,
        );
      case 3:
        return const Center(child: Text('Halaman Profil'));
      default:
        return const SizedBox.shrink();
    }
  }

  // === Bagian Navigasi Bawah ===
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildNavItem(
                        0,
                        Icons.home_outlined,
                        Icons.home_rounded,
                        'Beranda',
                      ),
                    ),
                    const SizedBox(width: 78),
                    Expanded(
                      child: _buildNavItem(
                        2,
                        Icons.history_outlined,
                        Icons.history_rounded,
                        'Riwayat',
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -18,
                child: GestureDetector(
                  onTap: () => _onNavTap(1),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                          ),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x402563EB),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Unggah',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onNavTap(int index) async {
    if (index == 1) {
      final result = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (context) => const FormLaporanPage()),
      );
      if (mounted) {
        setState(() {
          if (result == 'riwayat') {
            _riwayatFilter = 'Semua Status Laporan';
            _selectedIndex = 2;
          } else {
            _selectedIndex = 0;
          }
        });
      }
      return;
    }
    setState(() {
      if (index == 2) {
        _riwayatFilter = 'Semua Status Laporan';
      }
      _selectedIndex = index;
    });
  }

  Widget _buildNavItem(
    int index,
    IconData outlineIcon,
    IconData filledIcon,
    String label,
  ) {
    final isActive = _selectedIndex == index;
    final activeColor = const Color(0xFF2563EB);
    final inactiveColor = const Color(0xFF94A3B8);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onNavTap(index),
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? filledIcon : outlineIcon,
              size: 24,
              color: isActive ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF101B93), Color(0xFF1523BC)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/images/logo_sigap_app.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'SIGAP',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Warga',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFBFDBFE),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
<<<<<<< HEAD
              // Ikon Notifikasi + Profil (seperti PUPR)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      Positioned(
                        top: 9,
                        right: 9,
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
                    onTap: _showAccountPopup,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: const Icon(
                        Icons.account_circle_outlined,
                        color: Colors.white,
                        size: 24,
=======
              // SESUDAH:
              Row(
                children: [
                  // Tombol Lonceng Notifikasi
                  ValueListenableBuilder<int>(
                    valueListenable: NotificationService.unreadCountNotifier,
                    builder: (context, unreadCount, _) {
                      return GestureDetector(
                        onTap: () => _showNotificationSheet(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Badge(
                            isLabelVisible: unreadCount > 0,
                            label: Text(
                              '$unreadCount',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            backgroundColor: const Color(0xFFEF4444),
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  // Tombol Profil User
                  GestureDetector(
                    onTap: _showAccountPopup,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 20,
>>>>>>> 893b51d (feat:notifikasi)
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

<<<<<<< HEAD
  Future<void> _showAccountPopup() async {
    final cached = await AuthService.getUserProfile();
    _applyProfile(cached);
    if (!mounted) return;
=======
  void _showNotificationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Header Modal
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.notifications_active,
                              color: Color(0xFF2563EB),
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Notifikasi',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            _notifService.markAllAsRead();
                          },
                          child: const Text(
                            'Tandai Semua Dibaca',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF2563EB),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  // Daftar Notifikasi
                  Expanded(
                    child: ValueListenableBuilder<List<AppNotification>>(
                      valueListenable:
                          NotificationService.notificationsNotifier,
                      builder: (context, notifs, _) {
                        if (notifs.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.notifications_off_outlined,
                                    size: 48,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Belum Ada Notifikasi',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Pemberitahuan status laporan Anda akan muncul di sini.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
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
                          separatorBuilder: (_, child) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = notifs[index];
                            final isDitolak = item.tipe == 'laporan_ditolak';
                            final isSelesai = item.tipe == 'laporan_selesai';

                            final iconColor = isDitolak
                                ? const Color(0xFFDC2626)
                                : isSelesai
                                ? const Color(0xFF10B981)
                                : const Color(0xFF2563EB);

                            return InkWell(
                              onTap: () async {
                                if (!item.isRead) {
                                  await _notifService.markAsRead(item.id);
                                }
                                if (item.idLaporan != null && context.mounted) {
                                  Navigator.pop(context); // Tutup sheet
                                  // Cari laporan dan buka detailnya
                                  final report = await _reportService
                                      .fetchReportDetail(
                                        item.idLaporan.toString(),
                                      );
                                  if (report != null && context.mounted) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DetailTiketPage(report: report),
                                      ),
                                    );
                                  }
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: item.isRead
                                      ? Colors.white
                                      : const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: item.isRead
                                        ? const Color(0xFFE2E8F0)
                                        : const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: iconColor.withValues(
                                        alpha: 0.12,
                                      ),
                                      child: Icon(
                                        isDitolak
                                            ? Icons.cancel_outlined
                                            : isSelesai
                                            ? Icons.check_circle_outline
                                            : Icons.info_outline,
                                        size: 18,
                                        color: iconColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.judul,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: item.isRead
                                                  ? FontWeight.w600
                                                  : FontWeight.bold,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.pesan,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!item.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        margin: const EdgeInsets.only(
                                          top: 4,
                                          left: 4,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF2563EB),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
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

  void _showAccountPopup() {
>>>>>>> 893b51d (feat:notifikasi)
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Color(0xFF2563EB),
                  child: Icon(
                    Icons.account_circle_outlined,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _userName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _userEmail,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 20),
                const Divider(height: 1),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.pop(sheetContext);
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
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[700],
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
        );
      },
    );
  }

  Widget _buildGreetingSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        final padding = compact ? 14.0 : 18.0;
        final titleSize = compact ? 26.0 : 30.0;
        final textSize = compact ? 11.5 : 12.0;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A8A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    Text(
                      'Selamat Datang, $_userName',
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Bersama Dinas PUBina Marga & PUPR Jember, pantau dan laporkan jalan rusak demi keselamatan bersama.',
                      style: TextStyle(
                        fontSize: textSize,
                        color: Colors.blue[100],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: compact ? 10 : 12),
              Container(
                width: compact ? 46 : 56,
                height: compact ? 46 : 56,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(
                  'assets/images/logo_sigap_app.png',
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'STATUS ADUAN SAYA',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
              letterSpacing: 0.2,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusGrid() {
    final reports = ReportService.reports;
    final totalDiajukan = ReportService.totalSubmitted;
    final totalMenunggu = ReportService.totalWaiting;
<<<<<<< HEAD
    final totalSelesai = reports.where((r) {
      final status = (r.status ?? '').toLowerCase();
      return status.contains('selesai') ||
          status.contains('bast') ||
          status.contains('tuntas');
    }).length;
    final totalMenungguValidasi = reports.where((r) {
      final status = (r.status ?? '').toLowerCase();
      return status.contains('validasi') ||
          status.contains('menunggu') ||
          status.contains('verifikasi');
    }).length;
=======
    final totalDiproses = ReportService.totalProcessed;
    final totalSelesai = ReportService.totalFinished;
>>>>>>> 893b51d (feat:notifikasi)

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 340;
        final gap = isNarrow
            ? 6.0
            : (constraints.maxWidth * 0.02).clamp(6.0, 10.0);

<<<<<<< HEAD
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildStatusCard(
                  'Total Laporan',
                  '$totalDiajukan',
                  Icons.folder_rounded,
                  const Color(0xFFE2E8F0),
                  const Color(0xFF1E293B),
                  'Semua Status Laporan',
                  compact: isNarrow,
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                child: _buildStatusCard(
                  'Diproses oleh PUPR',
                  '$totalMenunggu',
                  Icons.hourglass_top_rounded,
                  const Color(0xFFDBEAFE),
                  const Color(0xFF1D4ED8),
                  'Diproses PUPR',
                  compact: isNarrow,
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                child: _buildStatusCard(
                  'Selesai Ditangani',
                  '$totalSelesai',
                  Icons.check_circle_rounded,
                  const Color(0xFFD1FAE5),
                  const Color(0xFF059669),
                  'Selesai Diperbaiki',
                  compact: isNarrow,
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                child: _buildStatusCard(
                  'Menunggu Verifikasi',
                  '$totalMenungguValidasi',
                  Icons.verified_rounded,
                  const Color(0xFFFEF3C7),
                  const Color(0xFFD97706),
                  'Menunggu Validasi',
                  compact: isNarrow,
                ),
              ),
            ],
          ),
=======
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: aspectRatio,
          children: [
            _buildStatusCard(
              'Total Laporan',
              '$totalDiajukan',
              Icons.folder_rounded,
              const Color(0xFFE2E8F0),
              const Color(0xFF1E293B),
              'Semua Status Laporan',
            ),
            _buildStatusCard(
              'Diproses oleh PUPR',
              '$totalDiproses',
              Icons.hourglass_top_rounded,
              const Color(0xFFDBEAFE),
              const Color(0xFF1D4ED8),
              'Diproses PUPR',
            ),
            _buildStatusCard(
              'Selesai Ditangani',
              '$totalSelesai',
              Icons.check_circle_rounded,
              const Color(0xFFD1FAE5),
              const Color(0xFF059669),
              'Selesai Diperbaiki',
            ),
            _buildStatusCard(
              'Menunggu Verifikasi',
              '$totalMenunggu',
              Icons.verified_rounded,
              const Color(0xFFFEF3C7),
              const Color(0xFFD97706),
              'Menunggu Validasi',
            ),
          ],
>>>>>>> 893b51d (feat:notifikasi)
        );
      },
    );
  }

  Widget _buildStatusCard(
    String title,
    String count,
    IconData icon,
    Color bg,
    Color iconColor,
    String filter, {
    bool compact = false,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _riwayatFilter = filter;
          _selectedIndex = 2;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: compact ? 12 : 16,
          horizontal: compact ? 5 : 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(compact ? 7 : 9),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: compact ? 18 : 22, color: iconColor),
            ),
            SizedBox(height: compact ? 8 : 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                count,
                maxLines: 1,
                style: TextStyle(
                  fontSize: compact ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                  height: 1.1,
                ),
              ),
            ),
            SizedBox(height: compact ? 4 : 5),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 9.5 : 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkflowTimeline() {
    final steps = [
      {
        'label': 'LANGKAH 1',
        'title': 'Buat Laporan',
        'desc':
            'Sertakan foto kondisi jalan, alamat jalan, desa, dan koordinat GPS.',
        'icon': Icons.camera_alt_rounded,
        'color': const Color(0xFF0F172A),
        'labelColor': const Color(0xFF64748B),
      },
      {
        'label': 'LANGKAH 2',
        'title': 'Validasi Kecamatan',
        'desc': 'Kecamatan memvalidasi kebenaran dan tingkat urgensi aduan.',
        'icon': Icons.assignment_turned_in_rounded,
        'color': const Color(0xFFF59E0B),
        'labelColor': const Color(0xFFD97706),
      },
      {
        'label': 'LANGKAH 3',
        'title': 'Penanganan Dinas PUPR',
        'desc': 'Dinas PUPR memproses dengan menurunkan tim ke lokasi laporan.',
        'icon': Icons.engineering_rounded,
        'color': const Color(0xFF2563EB),
        'labelColor': const Color(0xFF2563EB),
      },
      {
        'label': 'LANGKAH 4',
        'title': 'Selesai',
        'desc':
            'Perbaikan telah selesai dan bukti bisa dilihat di detail laporan.',
        'icon': Icons.check_circle_rounded,
        'color': const Color(0xFF059669),
        'labelColor': const Color(0xFF059669),
      },
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: const BoxDecoration(color: Color(0xFFF2F4F7)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'ALUR KERJA PENANGANAN SIGAP',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
                color: Color(0xFF6F86A6),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(steps.length, (index) {
            final step = steps[index];
            final isLast = index == steps.length - 1;

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: step['color'] as Color,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            step['icon'] as IconData,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 60,
                          color: const Color(0xFFD8E0EA),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step['label'] as String,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.4,
                              color: step['labelColor'] as Color,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            step['title'] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            step['desc'] as String,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF475569),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRecentReports() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pelacakan Terakhir',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                ReportService.reports.isNotEmpty
                    ? ReportService.reports.first.kodeTiket.replaceFirst(
                        RegExp(r'^#+\s*'),
                        '',
                      )
                    : '-',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D4ED8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...ReportService.reports.map((report) {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailTiketPage(report: report),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          report.kategori,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          report.tingkatBahaya,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEA580C),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${report.jalanPatokan}, ${report.desa}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF334155),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  // const SizedBox(height: 8),
                  // Row(
                  //   children: [
                  //     const Icon(
                  //       Icons.timeline_rounded,
                  //       size: 16,
                  //       color: Color(0xFF64748B),
                  //     ),
                  //     const SizedBox(width: 6),
                  //     const Text(
                  //       'Progres Fisik Lapangan',
                  //       style: TextStyle(
                  //         fontSize: 11,
                  //         color: Color(0xFF64748B),
                  //       ),
                  //     ),
                  //     const Spacer(),
                  //     Text(
                  //       '${report.progresPersen}%',
                  //       style: const TextStyle(
                  //         fontSize: 11,
                  //         fontWeight: FontWeight.bold,
                  //         color: Color(0xFF64748B),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(height: 8),
                  // ClipRRect(
                  //   borderRadius: BorderRadius.circular(999),
                  //   child: LinearProgressIndicator(
                  //     value: report.progresPersen / 100,
                  //     minHeight: 7,
                  //     backgroundColor: const Color(0xFFE2E8F0),
                  //     valueColor: AlwaysStoppedAnimation<Color>(
                  //       report.progresPersen >= 100
                  //           ? const Color(0xFF10B981) // Hijau jika 100%
                  //           : const Color(
                  //               0xFF2563EB,
                  //             ), // Biru jika sedang proses
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) {
                      final isDitolak = (report.status ?? '')
                          .toLowerCase()
                          .contains('tolak');
                      if (isDitolak) {
                        return Row(
                          children: [
                            const Icon(
                              Icons.cancel_outlined,
                              size: 14,
                              color: Color(0xFFDC2626),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Laporan Ditolak',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.timeline_rounded,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Progres Fisik Lapangan',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${report.progresPersen}%',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: report.progresPersen / 100,
                              minHeight: 7,
                              backgroundColor: const Color(0xFFE2E8F0),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                report.progresPersen >= 100
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF2563EB),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
