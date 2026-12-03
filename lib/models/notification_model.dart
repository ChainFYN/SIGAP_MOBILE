import 'dart:convert';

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

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      tipe: tipe,
      judul: judul,
      pesan: pesan,
      idLaporan: idLaporan,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> data = {};
    final rawData = json['data'];
    if (rawData is Map) {
      data = Map<String, dynamic>.from(rawData);
    } else if (rawData is String && rawData.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(rawData);
        if (decoded is Map) {
          data = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    DateTime dt;
    if (json['created_at'] != null) {
      dt = DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now();
    } else {
      dt = DateTime.now();
    }

    final rawIdLaporan =
        data['id_laporan'] ??
        data['laporan_id'] ??
        data['report_id'] ??
        json['id_laporan'] ??
        json['laporan_id'];

    final isReadValue =
        json['read_at'] != null ||
        json['is_read'] == true ||
        json['is_read'] == 1;

    return AppNotification(
      id: json['id']?.toString() ?? '',
      tipe:
          (data['tipe'] ??
                  data['type'] ??
                  json['tipe'] ??
                  json['type'] ??
                  'info')
              .toString(),
      judul:
          (data['judul'] ??
                  data['title'] ??
                  json['judul'] ??
                  json['title'] ??
                  'Pemberitahuan')
              .toString(),
      pesan:
          (data['pesan'] ??
                  data['message'] ??
                  data['body'] ??
                  json['pesan'] ??
                  json['message'] ??
                  '')
              .toString(),
      idLaporan: rawIdLaporan is int
          ? rawIdLaporan
          : int.tryParse(rawIdLaporan?.toString() ?? ''),
      isRead: isReadValue,
      createdAt: dt,
    );
  }
}
