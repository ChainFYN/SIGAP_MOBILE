import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../../../models/report_model.dart';
import '../../../services/report_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'detail_tiket_page.dart';

class RiwayatPage extends StatefulWidget {
  final String initialFilter;
  final VoidCallback? onProfileTap;

  const RiwayatPage({
    super.key,
    this.initialFilter = 'Semua Status Laporan',
    this.onProfileTap,
  });

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final _reportService = ReportService();
  final _searchController = TextEditingController();
  late String _selectedFilter;
  String _searchQuery = '';
  bool _isLoading = true;

  static const List<String> _filterOptions = [
    'Semua Status Laporan',
    'Menunggu Validasi',
    'Diproses PUPR',
    'Selesai Diperbaiki',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();
    _selectedFilter = _normalizeFilter(widget.initialFilter);
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant RiwayatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _selectedFilter = _normalizeFilter(widget.initialFilter);
    }
  }

  String _normalizeFilter(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.contains('validasi') || lower.contains('menunggu')) {
      return 'Menunggu Validasi';
    }
    if (lower.contains('proses') || lower.contains('pupr')) {
      return 'Diproses PUPR';
    }
    if (lower.contains('selesai')) {
      return 'Selesai Diperbaiki';
    }
    if (lower.contains('tolak')) {
      return 'Ditolak';
    }
    return 'Semua Status Laporan';
  }

  bool _matchesFilter(ReportModel report, String filter) {
    if (filter == 'Semua Status Laporan') return true;
    final status = (report.status ?? '').toLowerCase();
    if (filter == 'Diproses PUPR') {
      return status.contains('proses') ||
          status.contains('tindak') ||
          status.contains('diterima') ||
          status.contains('pupr');
    }
    if (filter == 'Selesai Diperbaiki') {
      return status.contains('selesai') ||
          status.contains('bast') ||
          status.contains('tuntas');
    }
    if (filter == 'Menunggu Validasi') {
      return status.contains('validasi') ||
          status.contains('menunggu') ||
          status.contains('verifikasi');
    }
    if (filter == 'Ditolak') {
      return status.contains('tolak');
    }
    return true;
  }

  bool _matchesSearch(ReportModel report, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final kode = report.kodeTiket
        .replaceFirst(RegExp(r'^#+\s*'), '')
        .toLowerCase();
    return kode.contains(q) ||
        report.jalanPatokan.toLowerCase().contains(q) ||
        report.desa.toLowerCase().contains(q) ||
        report.kecamatan.toLowerCase().contains(q) ||
        report.kategori.toLowerCase().contains(q) ||
        report.tingkatBahaya.toLowerCase().contains(q) ||
        report.deskripsi.toLowerCase().contains(q) ||
        (report.status ?? '').toLowerCase().contains(q);
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await _reportService.fetchReports();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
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
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Image.asset(
                        'assets/images/logo_sigap_app.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 52),
                      child: Text(
                        'Riwayat Laporan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: widget.onProfileTap,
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
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search bar + Filter Dropdown menyatu dalam satu baris
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          textAlignVertical: TextAlignVertical.center,
                          textInputAction: TextInputAction.search,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 42,
                              minHeight: 48,
                            ),
                            hintText: 'Cari laporan LP-...',
                            hintStyle: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF94A3B8),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.only(right: 12),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 42,
                              minHeight: 48,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ValueListenableBuilder<List<ReportModel>>(
                      valueListenable: ReportService.reportsNotifier,
                      builder: (context, reports, _) {
                        return _buildStatusDropdown(reports);
                      },
                    ),
                  ],
                ),
                if (_selectedFilter != 'Semua Status Laporan') ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _filterDotColor(
                            _selectedFilter,
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _filterDotColor(
                              _selectedFilter,
                            ).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _filterDotColor(_selectedFilter),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedFilter,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _filterDotColor(_selectedFilter),
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => setState(
                                () => _selectedFilter = 'Semua Status Laporan',
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 15,
                                color: _filterDotColor(_selectedFilter),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF1E88E5)),
                  )
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: ValueListenableBuilder<List<ReportModel>>(
                      valueListenable: ReportService.reportsNotifier,
                      builder: (context, reports, child) {
                        final filteredReports = reports
                            .where(
                              (report) =>
                                  _matchesFilter(report, _selectedFilter) &&
                                  _matchesSearch(report, _searchQuery),
                            )
                            .toList();

                        if (filteredReports.isEmpty) {
                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  child: Text(
                                    _searchQuery.trim().isNotEmpty
                                        ? 'Tidak ada laporan yang cocok dengan "${_searchQuery.trim()}".'
                                        : 'Tidak ada laporan dengan filter $_selectedFilter.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        return ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          itemCount: filteredReports.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final report = filteredReports[index];
                            return _buildReportCard(report);
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Color _filterDotColor(String option) {
    switch (option) {
      case 'Menunggu Validasi':
        return const Color(0xFFD97706);
      case 'Diproses PUPR':
        return const Color(0xFF1D4ED8);
      case 'Selesai Diperbaiki':
        return const Color(0xFF059669);
      case 'Ditolak':
        return const Color(0xFFE11D48);
      default:
        return const Color(0xFF0F172A);
    }
  }

  Widget _buildStatusDropdown(List<ReportModel> reports) {
    final isFiltered = _selectedFilter != 'Semua Status Laporan';

    return PopupMenuButton<String>(
      initialValue: _selectedFilter,
      offset: const Offset(0, 54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.white,
      elevation: 6,
      onSelected: (value) {
        setState(() {
          _selectedFilter = value;
        });
      },
      itemBuilder: (context) {
        return _filterOptions.map((option) {
          final count = reports.where((r) => _matchesFilter(r, option)).length;
          final dotColor = _filterDotColor(option);
          final isSelected = _selectedFilter == option;

          return PopupMenuItem<String>(
            value: option,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$option ($count)',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF1523BC)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: Color(0xFF1523BC),
                  ),
              ],
            ),
          );
        }).toList();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1523BC), Color(0xFF101B93)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2E1523BC),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          if (isFiltered)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: _filterDotColor(_selectedFilter),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ignore: unused_element
  // Widget _buildDummyCard1() {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withValues(alpha: 0.05),
  //           blurRadius: 10,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Text(
  //               'LP-2026-0842 • 24 SEP 2026',
  //               style: TextStyle(color: Colors.grey[600], fontSize: 12),
  //             ),
  //             Container(
  //               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  //               decoration: BoxDecoration(
  //                 color: Colors.orange[100],
  //                 borderRadius: BorderRadius.circular(12),
  //               ),
  //               child: Row(
  //                 children: [
  //                   Container(
  //                     width: 6,
  //                     height: 6,
  //                     decoration: const BoxDecoration(
  //                       color: Colors.orange,
  //                       shape: BoxShape.circle,
  //                     ),
  //                   ),
  //                   const SizedBox(width: 4),
  //                   const Text(
  //                     'PUPR • Hotmix 75%',
  //                     style: TextStyle(
  //                       color: Colors.orange,
  //                       fontSize: 10,
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 8),
  //         const Text(
  //           'Pengerjaan Hotmix Jalan Sukamaju',
  //           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //         ),
  //         const SizedBox(height: 12),
  //         Row(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             ClipRRect(
  //               borderRadius: BorderRadius.circular(8),
  //               child: Container(
  //                 width: 80,
  //                 height: 80,
  //                 color: Colors.grey[300],
  //                 child: const Center(
  //                   child: Icon(Icons.image, color: Colors.grey),
  //                 ),
  //               ),
  //             ),
  //             const SizedBox(width: 12),
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       Icon(
  //                         Icons.location_on,
  //                         size: 14,
  //                         color: Colors.grey[600],
  //                       ),
  //                       const SizedBox(width: 4),
  //                       const Expanded(
  //                         child: Text(
  //                           'Jl. Sukamaju KM 4',
  //                           style: TextStyle(
  //                             fontWeight: FontWeight.bold,
  //                             fontSize: 13,
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   Padding(
  //                     padding: const EdgeInsets.only(left: 18.0),
  //                     child: Text(
  //                       'Depan SPBU Pertamina',
  //                       style: TextStyle(color: Colors.grey[600], fontSize: 12),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     'Jalan berlubang diameter 70cm, kedalaman 15cm berisiko bagi...',
  //                     style: TextStyle(color: Colors.grey[800], fontSize: 12),
  //                     maxLines: 2,
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 16),
  //         Container(
  //           padding: const EdgeInsets.all(12),
  //           decoration: BoxDecoration(
  //             color: Colors.grey[50],
  //             borderRadius: BorderRadius.circular(8),
  //           ),
  //           child: Column(
  //             children: [
  //               Row(
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: const [
  //                   Text('Progres Lapangan', style: TextStyle(fontSize: 12)),
  //                   Text(
  //                     '75% Selesai',
  //                     style: TextStyle(
  //                       fontSize: 12,
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               const SizedBox(height: 8),
  //               LinearProgressIndicator(
  //                 value: 0.75,
  //                 backgroundColor: Colors.grey[200],
  //                 color: Colors.orange,
  //                 minHeight: 6,
  //                 borderRadius: BorderRadius.circular(4),
  //               ),
  //             ],
  //           ),
  //         ),
  //         const SizedBox(height: 16),
  //         SizedBox(
  //           width: double.infinity,
  //           child: ElevatedButton(
  //             onPressed: () {},
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: const Color(0xFF0F172A),
  //               padding: const EdgeInsets.symmetric(vertical: 12),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //             ),
  //             child: const Text(
  //               'Lacak Progres Realtime →',
  //               style: TextStyle(color: Colors.white),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // ignore: unused_element
  // Widget _buildDummyCard2() {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withValues(alpha: 0.05),
  //           blurRadius: 10,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Text(
  //               'LP-2026-0899 • HARI INI, 07:15 WIB',
  //               style: TextStyle(color: Colors.grey[600], fontSize: 12),
  //             ),
  //             Container(
  //               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  //               decoration: BoxDecoration(
  //                 color: Colors.blue[100],
  //                 borderRadius: BorderRadius.circular(12),
  //               ),
  //               child: const Text(
  //                 '⌛ Menunggu ACC Camat',
  //                 style: TextStyle(
  //                   color: Colors.blue,
  //                   fontSize: 10,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 8),
  //         const Text(
  //           'Saluran Drainase Ambles',
  //           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //         ),
  //         const SizedBox(height: 12),
  //         Row(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             ClipRRect(
  //               borderRadius: BorderRadius.circular(8),
  //               child: Container(
  //                 width: 80,
  //                 height: 80,
  //                 color: Colors.grey[300],
  //                 child: const Center(
  //                   child: Icon(Icons.image, color: Colors.grey),
  //                 ),
  //               ),
  //             ),
  //             const SizedBox(width: 12),
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       Icon(
  //                         Icons.location_on,
  //                         size: 14,
  //                         color: Colors.grey[600],
  //                       ),
  //                       const SizedBox(width: 4),
  //                       const Expanded(
  //                         child: Text(
  //                           'Jl. Flamboyan Gang 3',
  //                           style: TextStyle(
  //                             fontWeight: FontWeight.bold,
  //                             fontSize: 13,
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   Padding(
  //                     padding: const EdgeInsets.only(left: 18.0),
  //                     child: Text(
  //                       'RT 04 / RW 02',
  //                       style: TextStyle(color: Colors.grey[600], fontSize: 12),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
  //                   Text(
  //                     'Saluran drainase ambles tersumbat memicu genangan air',
  //                     style: TextStyle(color: Colors.grey[800], fontSize: 12),
  //                     maxLines: 2,
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 16),
  //         SizedBox(
  //           width: double.infinity,
  //           child: ElevatedButton(
  //             onPressed: () {},
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: Colors.blue[50],
  //               elevation: 0,
  //               padding: const EdgeInsets.symmetric(vertical: 12),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //             ),
  //             child: Text(
  //               'Lihat Tiket Pengaduan →',
  //               style: TextStyle(
  //                 color: Colors.blue[800],
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildUrgensiBadge(String tingkatBahaya) {
    Color bgColor;
    Color textColor;
    Color borderColor;

    final lower = tingkatBahaya.toLowerCase();
    if (lower.contains('tinggi') || lower.contains('berat')) {
      bgColor = const Color(0xFFFFF1F2);
      textColor = const Color(0xFFBE123C);
      borderColor = const Color(0xFFFECDD3);
    } else if (lower.contains('sedang')) {
      bgColor = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
      borderColor = const Color(0xFFFDE68A);
    } else {
      bgColor = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
      borderColor = const Color(0xFFA7F3D0);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        tingkatBahaya.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildReportCard(ReportModel report) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${report.kodeTiket.replaceFirst(RegExp(r'^#+\s*'), '')} • ${dateFormat.format(report.createdAt)}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              Builder(
                builder: (context) {
                  final statusText = report.status ?? 'Dilaporkan';
                  final normalized = _normalizeFilter(statusText);
                  final statusColor = _filterDotColor(normalized);

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                report.kategori,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildUrgensiBadge(report.tingkatBahaya),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: (report.fotoUrl != null && report.fotoUrl!.isNotEmpty)
                      ? CachedNetworkImage(
                          imageUrl: report.fotoUrl!,
                          fit: BoxFit.cover,
                          // Optimasi ukuran render memori agar tidak berat di RAM
                          memCacheWidth: 200,
                          memCacheHeight: 200,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(Icons.image, color: Colors.grey),
                          ),
                        ),
                ),
              ),

              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            report.jalanPatokan,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 18.0),
                      child: Text(
                        '${report.desa}, ${report.kecamatan}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.deskripsi,
                      style: TextStyle(color: Colors.grey[800], fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailTiketPage(report: report),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Lihat Laporan Pengaduan →',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildDummyCard3() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LP-2026-0791 • 15 SEP 2026',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF8DF4D8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.check_circle_outline,
                      size: 12,
                      color: Color(0xFF064E3B),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Tuntas Diperbaiki',
                      style: TextStyle(
                        color: Color(0xFF064E3B),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Perbaikan Aspal\nJembatan Ciluar',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.image, color: Colors.grey),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF064E3B),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Selesai',
                        style: TextStyle(color: Colors.white, fontSize: 8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_outlined,
                          size: 14,
                          color: Color(0xFF14B8A6),
                        ),
                        const SizedBox(width: 4),
                        const Expanded(
                          child: Text(
                            'Jl. Raya Mayor Oking No. 88',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 18.0),
                      child: Text(
                        'Jembatan Kali Ciluar',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Perbaikan aspal selesai total & telah diverifikasi oleh warga...',
                      style: TextStyle(color: Colors.grey[800], fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: Color(0xFF0F766E),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'BAST Ditandatangani • Nilai Kepuasan Warga: 4.9/5.0',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F766E),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF022C22),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Lihat Berita Acara & Foto Selesai',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.check, size: 16, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
