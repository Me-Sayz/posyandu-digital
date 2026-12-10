import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:posyandu_digital/data/backup.dart';
import 'package:posyandu_digital/data/database_helper.dart';
import 'package:posyandu_digital/data/repository.dart';
import 'package:posyandu_digital/models/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Menyalin semua baris tabel yang dicadangkan (untuk membandingkan isi database).
Future<Map<String, List<Map<String, Object?>>>> isiDatabase(DatabaseHelper h) async {
  final db = await h.database;
  return {for (final t in tabelCadangan) t: await db.query(t, orderBy: 'id')};
}

void main() {
  sqfliteFfiInit();
  late Directory tmp;
  late DatabaseHelper helper;
  late BackupService backup;
  final waktu = DateTime(2026, 12, 11, 9, 30);

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('posyandu_test_');
    helper = DatabaseHelper(namaFile: p.join(tmp.path, 'uji.db'), factory: databaseFactoryFfiNoIsolate);
    backup = BackupService(
      helper,
      folderOtomatis: () async => Directory(p.join(tmp.path, 'otomatis')),
      folderSementara: () async => Directory(p.join(tmp.path, 'sementara')),
    );
    await helper.database; // membuat tabel + data contoh
  });

  tearDown(() async {
    await helper.tutup();
    await tmp.delete(recursive: true);
  });

  test('15. Cadangan: ekspor lalu impor menghasilkan data yang sama', () async {
    final sebelum = await isiDatabase(helper);
    expect(sebelum['balita'], hasLength(6));

    final file = await backup.buatCadanganManual(waktu);
    // Ubah data setelah dicadangkan: hapus satu orang tua (cascade ke anaknya).
    await Repository(helper).hapusOrangTua(sebelum['orang_tua']!.first['id'] as int);
    expect((await isiDatabase(helper))['balita']!.length, lessThan(6));

    final isi = BackupService.bacaCadangan(await file.readAsString());
    await backup.pulihkan(isi, waktu);

    expect(await isiDatabase(helper), equals(sebelum));
  });

  test('16. Cadangan: file tidak valid ditolak dan data lama tetap utuh', () async {
    final sebelum = await isiDatabase(helper);

    // a) bukan JSON, b) JSON aplikasi lain, c) versi format salah, d) kolom wajib hilang
    for (final teks in [
      'ini bukan json',
      jsonEncode({'aplikasi': 'aplikasi-lain', 'data': {}}),
      jsonEncode({'aplikasi': 'posyandu-digital', 'versi_format': 99}),
      jsonEncode({
        'aplikasi': 'posyandu-digital',
        'versi_format': 1,
        'jenis': 'manual',
        'dibuat_pada': waktu.toIso8601String(),
        'data': {'orang_tua': [{'id': 1}], 'balita': [], 'penimbangan': [], 'catatan_imunisasi': []},
      }),
    ]) {
      expect(() => BackupService.bacaCadangan(teks), throwsA(isA<CadanganTidakValid>()));
    }

    // e) lolos validasi tetapi gagal saat impor (jenis kelamin "X" ditolak database):
    //    transaksi di-rollback sehingga data lama tetap utuh.
    final rusak = IsiCadangan(jenis: JenisCadangan.manual, dibuatPada: waktu, data: {
      'orang_tua': [OrangTua(id: 1, namaIbu: 'Ibu Uji').toMap()],
      'balita': [
        {'id': 1, 'orang_tua_id': 1, 'nama': 'Anak Uji', 'jenis_kelamin': 'X', 'tanggal_lahir': '2026-01-01'},
      ],
      'penimbangan': [],
      'catatan_imunisasi': [],
    });
    await expectLater(backup.pulihkan(rusak, waktu), throwsA(anything));

    expect(await isiDatabase(helper), equals(sebelum));
  });

  test('17. Cadangan: nama file manual/otomatis dan field "jenis" sesuai', () async {
    final manual = await backup.buatCadanganManual(waktu);
    expect(p.basename(manual.path), startsWith('posyandu-cadangan-manual-'));
    expect(p.basename(manual.path), 'posyandu-cadangan-manual-2026-12-11-0930.json');
    final jsonManual = jsonDecode(await manual.readAsString()) as Map<String, Object?>;
    expect(jsonManual['jenis'], 'manual');
    expect(jsonManual['aplikasi'], 'posyandu-digital');
    expect(jsonManual['versi_format'], 1);
    expect(DateTime.parse(jsonManual['dibuat_pada'] as String), waktu);
    expect((jsonManual['data'] as Map).keys, containsAll(tabelCadangan));
    expect((jsonManual['data'] as Map).containsKey('jenis_imunisasi'), isFalse);

    final otomatis = await backup.buatCadanganOtomatis(waktu);
    expect(p.basename(otomatis.path), startsWith('posyandu-cadangan-otomatis-sebelum-pulihkan-'));
    final jsonOtomatis = jsonDecode(await otomatis.readAsString()) as Map<String, Object?>;
    expect(jsonOtomatis['jenis'], 'otomatis');
  });

  test('18. Cadangan: pulihkan selalu membuat cadangan otomatis dulu, dan hanya 3 terbaru disimpan', () async {
    final dataLama = await isiDatabase(helper);
    final kosong = IsiCadangan(jenis: JenisCadangan.manual, dibuatPada: waktu, data: {
      for (final t in tabelCadangan) t: <Map<String, Object?>>[],
    });

    // Pulihkan pertama: cadangan otomatis harus berisi data LAMA (6 balita).
    final otomatis = await backup.pulihkan(kosong, waktu);
    final isiOtomatis = BackupService.bacaCadangan(await otomatis.readAsString());
    expect(isiOtomatis.jenis, JenisCadangan.otomatis);
    expect(isiOtomatis.data['balita'], equals(dataLama['balita']));
    expect((await isiDatabase(helper))['balita'], isEmpty);

    // Pulihkan 4 kali lagi pada menit berbeda -> total 5 cadangan otomatis dibuat.
    for (var i = 1; i <= 4; i++) {
      await backup.pulihkan(kosong, waktu.add(Duration(minutes: i)));
    }
    final daftar = await backup.daftarCadanganOtomatis();
    expect(daftar, hasLength(3));
    expect(daftar.map((d) => d.namaFile), [
      'posyandu-cadangan-otomatis-sebelum-pulihkan-2026-12-11-0934.json',
      'posyandu-cadangan-otomatis-sebelum-pulihkan-2026-12-11-0933.json',
      'posyandu-cadangan-otomatis-sebelum-pulihkan-2026-12-11-0932.json',
    ]);
  });

  test('Pulihkan dibatalkan jika cadangan otomatis gagal dibuat (data tidak disentuh)', () async {
    final sebelum = await isiDatabase(helper);
    // Folder otomatis sengaja diarahkan ke sebuah FILE, sehingga tidak bisa dibuat.
    final bukanFolder = File(p.join(tmp.path, 'bukan-folder'))..writeAsStringSync('x');
    final backupGagal = BackupService(helper, folderOtomatis: () async => Directory(bukanFolder.path));
    final kosong = IsiCadangan(jenis: JenisCadangan.manual, dibuatPada: waktu, data: {
      for (final t in tabelCadangan) t: <Map<String, Object?>>[],
    });
    await expectLater(backupGagal.pulihkan(kosong, waktu), throwsA(isA<CadanganOtomatisGagal>()));
    expect(await isiDatabase(helper), equals(sebelum));
  });
}
