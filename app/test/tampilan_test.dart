import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:posyandu_digital/data/data_posyandu.dart';
import 'package:posyandu_digital/data/database_helper.dart';
import 'package:posyandu_digital/data/repository.dart';
import 'package:posyandu_digital/providers.dart';
import 'package:posyandu_digital/screens/balita/daftar_balita_screen.dart';
import 'package:posyandu_digital/screens/balita/detail_balita_screen.dart';
import 'package:posyandu_digital/screens/dashboard/beranda_screen.dart';
import 'package:posyandu_digital/screens/balita/profil_orang_tua_screen.dart';
import 'package:posyandu_digital/screens/imunisasi/pengingat_imunisasi_screen.dart';
import 'package:posyandu_digital/screens/kelola_data/kelola_data_screen.dart';
import 'package:posyandu_digital/screens/penimbangan/form_penimbangan_screen.dart';
import 'package:posyandu_digital/screens/penimbangan/perlu_rujukan_screen.dart';
import 'package:posyandu_digital/screens/penimbangan/timbang_bulan_ini_screen.dart';
import 'package:posyandu_digital/theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final hariIni = DateTime(2026, 12, 11, 9, 30);
  late DataPosyandu data;

  setUpAll(() async {
    await initializeDateFormatting('id');
    sqfliteFfiInit();
    final tmp = await Directory.systemTemp.createTemp('posyandu_tampilan_');
    final helper = DatabaseHelper(
      namaFile: p.join(tmp.path, 'uji.db'),
      factory: databaseFactoryFfiNoIsolate,
      isiDataContoh: false,
    );
    final repo = Repository(helper);
    await repo.muatUlangDataContoh(hariIni);
    data = await repo.muatSemua(hariIni);
    await helper.tutup();
  });

  test('Data contoh: imunisasi sudah waktunya dan daftar nama anak per orang tua', () {
    expect(data.imunisasiJatuhTempo.map((i) => i.balita.nama), ['Alya Ramadhani', 'Kenzo Wijaya']);
    final kenzo = data.imunisasiJatuhTempo.last;
    expect(kenzo.vaksinJatuhTempo.map((v) => v.jenis.nama), ['DPT-HB-Hib 3', 'Polio 4', 'IPV']);
    // Satu vaksin tidak pernah muncul di dua daftar sekaligus.
    for (final i in data.semua) {
      expect(i.vaksinJatuhTempo.toSet().intersection(i.vaksinTerlambat.toSet()), isEmpty);
    }
    final siti = data.orangTua.firstWhere((o) => o.namaIbu == 'Siti Aminah');
    expect(data.namaAnak(siti.id!), ['Nadia Zahra', 'Rizky Pratama']);
  });

  test('Data contoh: 1 perlu rujukan, 1 imunisasi terlambat, 3 dari 6 ditimbang bulan ini', () {
    expect(data.semua, hasLength(6));
    expect(data.perluRujukan.map((i) => i.balita.nama), ['Rizky Pratama']);
    expect(data.imunisasiTerlambat.map((i) => i.balita.nama), ['Bima Saputra']);
    expect(data.jumlahDitimbangBulanIni, 3);
    final rizky = data.semua.firstWhere((i) => i.balita.nama == 'Rizky Pratama');
    expect(rizky.riwayat.map((r) => r.status.kode).join(), 'BNTT');
    final aisyah = data.semua.firstWhere((i) => i.balita.nama == 'Aisyah Putri');
    expect(aisyah.riwayat.map((r) => r.status.kode).join(), 'BNN');
    final alya = data.semua.firstWhere((i) => i.balita.nama == 'Alya Ramadhani');
    expect(alya.usiaBulan, 0);
    expect(alya.vaksin.first.status.label, 'Jatuh tempo');
    expect(data.orangTua.any((o) => data.jumlahAnak(o.id!) == 2), isTrue);
  });

  Future<void> pasang(WidgetTester tester, Widget layar, double skalaHuruf) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        jamProvider.overrideWithValue(() => hariIni),
        dataPosyanduProvider.overrideWith((ref) async => data),
        cadanganOtomatisProvider.overrideWith((ref) async => []),
      ],
      child: MaterialApp(
        theme: buatTema(),
        home: MediaQuery(
          data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(skalaHuruf)),
          child: layar,
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  int rizkyId() => data.semua.firstWhere((i) => i.balita.nama == 'Rizky Pratama').balita.id!;
  final layar = <String, Widget Function()>{
    'Beranda': () => const BerandaScreen(),
    'Daftar Balita': () => const DaftarBalitaScreen(),
    'Timbang Bulan Ini': () => const TimbangBulanIniScreen(),
    'Perlu Rujukan': () => const PerluRujukanScreen(),
    'Pengingat Imunisasi': () => const PengingatImunisasiScreen(),
    'Detail Balita (Penimbangan)': () => DetailBalitaScreen(balitaId: rizkyId(), tabAwal: 1),
    'Detail Balita (Imunisasi)': () => DetailBalitaScreen(balitaId: rizkyId(), tabAwal: 2),
    'Form Penimbangan': () => FormPenimbanganScreen(balitaId: rizkyId()),
    'Kelola Data': () => const KelolaDataScreen(),
    'Profil Orang Tua': () => ProfilOrangTuaScreen(
        orangTuaId: data.orangTua.firstWhere((o) => o.namaIbu == 'Siti Aminah').id!),
  };

  for (final skala in [1.0, 2.0]) {
    group('Tampilan tetap rapi dengan ukuran huruf ${skala}x', () {
      for (final MapEntry(key: nama, value: buat) in layar.entries) {
        testWidgets('$nama tanpa teks terpotong (overflow)', (tester) async {
          await pasang(tester, buat(), skala);
          // Jika ada overflow, Flutter melempar error dan test gagal.
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('Beranda menampilkan ringkasan dalam kata', (tester) async {
    await pasang(tester, const BerandaScreen(), 1.0);
    expect(find.text('Perlu rujukan'), findsOneWidget);
    expect(find.text('Imunisasi terlambat'), findsOneWidget);
    expect(find.text('3 dari 6'), findsOneWidget);
    expect(find.text('Mulai penimbangan'), findsOneWidget);
  });

  testWidgets('Pengingat Imunisasi menampilkan bagian Terlambat dan Sudah waktunya', (tester) async {
    await pasang(tester, const PengingatImunisasiScreen(), 1.0);
    expect(find.text('Terlambat · 1 balita'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sudah waktunya · 2 balita'), 300);
    expect(find.text('Sudah waktunya · 2 balita'), findsOneWidget);
  });

  testWidgets('Profil Orang Tua menampilkan semua anaknya', (tester) async {
    final siti = data.orangTua.firstWhere((o) => o.namaIbu == 'Siti Aminah');
    await pasang(tester, ProfilOrangTuaScreen(orangTuaId: siti.id!), 1.0);
    expect(find.text('Ibu Siti Aminah'), findsOneWidget);
    expect(find.text('2 anak terdaftar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Rizky Pratama'), 300);
    expect(find.text('Nadia Zahra'), findsOneWidget);
    expect(find.text('Rizky Pratama'), findsOneWidget);
  });
}
