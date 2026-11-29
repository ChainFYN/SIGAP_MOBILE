class AppNotification {
  final String id;
  final String tipe;
  final String judul;
  final String pesan;
  final int? idLaporan;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.tipe,
    required this.judul,
    required this.pesan,
    this.idLaporan,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? json['data'] as Map<String, dynamic>
        : {};

    DateTime dt;
    if (json['created_at'] != null) {
      dt = DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now();
    } else {
      dt = DateTime.now();
    }

    return AppNotification(
      id: json['id']?.toString() ?? '',
      tipe: data['tipe']?.toString() ?? 'info',
      judul: data['judul']?.toString() ?? 'Pemberitahuan',
      pesan: data['pesan']?.toString() ?? '',
      idLaporan: data['id_laporan'] is int
          ? data['id_laporan']
          : int.tryParse(data['id_laporan']?.toString() ?? ''),
      isRead: json['read_at'] != null,
      createdAt: dt,
    );
  }
}
