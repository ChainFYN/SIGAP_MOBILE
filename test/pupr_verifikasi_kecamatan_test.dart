import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_app/models/pupr_task_model.dart';
import 'package:sigap_app/screens/pupr_form_progres_page.dart';

PuprTaskModel _buildTask({
  int progresPersen = 0,
  String statusTugas = 'disposisi',
  String? statusBast,
  String? catatanBast,
}) {
  return PuprTaskModel(
    id: '101',
    judul: 'Penanganan: Jl. Contoh',
    jalan: 'Jl. Contoh',
    kecamatan: 'Sumbersari',
    kabupaten: 'Kab. Jember',
    progresPersen: progresPersen,
    statusTugas: statusTugas,
    statusBast: statusBast,
    catatanBast: catatanBast,
    materials: const [],
    spk: const SpkKantor(
      paguAnggaran: '',
      targetSelesai: '',
      sisaHariKerja: 'Menunggu Input Mandor',
    ),
  );
}

void main() {
  test('PuprTaskModel.fromJson menormalisasi status_bast default Menunggu menjadi null', () {
    final taskMenunggu = PuprTaskModel.fromJson({
      'id': '1',
      'progres_persen': 0,
      'status_bast': 'Menunggu',
    });
    expect(taskMenunggu.statusBast, isNull);

    final taskKosong = PuprTaskModel.fromJson({
      'id': '2',
      'progres_persen': 50,
      'status_bast': '  ',
    });
    expect(taskKosong.statusBast, isNull);

    final taskDikirim = PuprTaskModel.fromJson({
      'id': '3',
      'progres_persen': 100,
      'status_bast': 'MENUNGGU_VERIFIKASI',
    });
    expect(taskDikirim.statusBast, 'MENUNGGU_VERIFIKASI');
  });

  testWidgets('Status Verifikasi Kecamatan tidak muncul saat belum 100% / belum dikirim', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PuprFormProgresPage(
          task: _buildTask(
            progresPersen: 0,
            statusTugas: 'disposisi',
            statusBast: 'Menunggu',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status Verifikasi Kecamatan: Menunggu Pemeriksaan'), findsNothing);
    expect(find.text('Simpan & Publikasikan Progres Lapangan'), findsOneWidget);
    expect(find.text('Input Mandor Lapangan'), findsNothing);
    expect(find.textContaining('Rencana SPK'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: PuprFormProgresPage(
          task: _buildTask(
            progresPersen: 100,
            statusTugas: 'dikerjakan',
            statusBast: 'SIAP_DIAJUKAN',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status Verifikasi Kecamatan: Menunggu Pemeriksaan'), findsNothing);
    expect(find.text('Simpan & Publikasikan Progres Lapangan'), findsOneWidget);
    expect(find.text('Input Mandor Lapangan'), findsNothing);
    expect(find.textContaining('Rencana SPK'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: PuprFormProgresPage(
          task: _buildTask(
            progresPersen: 75,
            statusTugas: 'dikerjakan',
            statusBast: 'MENUNGGU_VERIFIKASI',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status Verifikasi Kecamatan: Menunggu Pemeriksaan'), findsNothing);
  });

  testWidgets('Status Verifikasi Kecamatan muncul saat 100% dan sudah dikirim atau sudah diverifikasi/ditolak', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PuprFormProgresPage(
          task: _buildTask(
            progresPersen: 100,
            statusTugas: 'dikerjakan',
            statusBast: 'MENUNGGU_VERIFIKASI',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status Verifikasi Kecamatan: Menunggu Pemeriksaan'), findsOneWidget);
    expect(find.text('Kembali ke Dashboard PUPR'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: PuprFormProgresPage(
          task: _buildTask(
            progresPersen: 100,
            statusTugas: 'selesai',
            statusBast: 'DIVERIFIKASI',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pesan Kecamatan: Disetujui (ACC)'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: PuprFormProgresPage(
          task: _buildTask(
            progresPersen: 100,
            statusTugas: 'dikerjakan',
            statusBast: 'DITOLAK',
            catatanBast: 'Perlu perataan ulang hotmix.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pesan Kecamatan: Ditolak (Wajib Revisi)'), findsOneWidget);
    expect(find.text('Perlu perataan ulang hotmix.'), findsOneWidget);
  });

  testWidgets('Bagian material tidak menampilkan teks Rencana SPK atau badge Input Mandor Lapangan', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PuprFormProgresPage(
          task: PuprTaskModel(
            id: '102',
            judul: 'Penanganan: Jl. Material',
            jalan: 'Jl. Material',
            kecamatan: 'Kaliwates',
            kabupaten: 'Kab. Jember',
            progresPersen: 50,
            statusTugas: 'dikerjakan',
            materials: [
              MaterialRealisasi(
                nama: 'Aspal Hotmix Laston AC-WC',
                rencanaSpk: 'Rencana SPK: 3.2 Ton',
                realisasi: 1.5,
                satuan: 'Ton',
                iconType: 'truck',
              ),
            ],
            spk: const SpkKantor(
              paguAnggaran: '',
              targetSelesai: '',
              sisaHariKerja: 'Aktif',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('REALISASI MATERIAL TERPAKAI'), findsOneWidget);
    expect(find.text('ESTIMASI ANGGARAN & TARGET'), findsOneWidget);
    expect(find.text('Aspal Hotmix Laston AC-WC'), findsOneWidget);
    expect(find.text('Input Mandor Lapangan'), findsNothing);
    expect(find.textContaining('Rencana SPK'), findsNothing);
  });
}
