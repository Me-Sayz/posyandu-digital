import 'package:sqflite/sqflite.dart';

import '../logic/usia.dart';
import '../models/models.dart';
import 'data_posyandu.dart';
import 'database_helper.dart';
import 'seed.dart';

/// Dilempar jika balita sudah punya penimbangan di bulan yang sama.
class SudahDitimbangException implements Exception {
  const SudahDitimbangException();
  @override
  String toString() => 'Balita ini sudah ditimbang pada bulan tersebut.';
}

/// Satu-satunya pintu untuk membaca dan menulis database.
class Repository {
  Repository(this.helper);
  final DatabaseHelper helper;

  Future<Database> get _db => helper.database;

  // ---------- Baca ----------

  Future<DataPosyandu> muatSemua(DateTime hariIni) async {
    final db = await _db;
    final ortu = await db.query('orang_tua', orderBy: 'nama_ibu COLLATE NOCASE');
    final balita = await db.query('balita', orderBy: 'nama COLLATE NOCASE');
    final timbang = await db.query('penimbangan', orderBy: 'tanggal_timbang');
    final jenis = await db.query('jenis_imunisasi', orderBy: 'urutan');
    final catatan = await db.query('catatan_imunisasi');
    return DataPosyandu(
      orangTua: ortu.map(OrangTua.fromMap).toList(),
      balita: balita.map(Balita.fromMap).toList(),
      penimbangan: timbang.map(Penimbangan.fromMap).toList(),
      jenisImunisasi: jenis.map(JenisImunisasi.fromMap).toList(),
      catatanImunisasi: catatan.map(CatatanImunisasi.fromMap).toList(),
      hariIni: hanyaTanggal(hariIni),
    );
  }

  // ---------- Orang tua ----------

  /// Tambah (id null) atau ubah. Mengembalikan id.
  Future<int> simpanOrangTua(OrangTua o) async {
    final db = await _db;
    if (o.id == null) return db.insert('orang_tua', o.toMap());
    await db.update('orang_tua', o.toMap(), where: 'id = ?', whereArgs: [o.id]);
    return o.id!;
  }

  /// Menghapus orang tua BESERTA semua anak, timbangan, dan catatan imunisasinya (cascade).
  Future<void> hapusOrangTua(int id) async {
    final db = await _db;
    await db.delete('orang_tua', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Balita ----------

  Future<int> simpanBalita(Balita b) async {
    final db = await _db;
    if (b.id == null) return db.insert('balita', b.toMap());
    await db.update('balita', b.toMap(), where: 'id = ?', whereArgs: [b.id]);
    return b.id!;
  }

  /// Menghapus balita BESERTA timbangan dan catatan imunisasinya (cascade).
  Future<void> hapusBalita(int id) async {
    final db = await _db;
    await db.delete('balita', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Penimbangan ----------

  Future<int> simpanPenimbangan({
    required int balitaId,
    required DateTime tanggal,
    required int beratGram,
  }) async {
    final db = await _db;
    try {
      return await db.insert(
        'penimbangan',
        {
          'balita_id': balitaId,
          'tanggal_timbang': tanggalKeTeks(tanggal),
          'berat_gram': beratGram,
          'bulan_kunci': kunciBulan(tanggal),
        },
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw const SudahDitimbangException();
      rethrow;
    }
  }

  Future<void> hapusPenimbangan(int id) async {
    final db = await _db;
    await db.delete('penimbangan', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Imunisasi ----------

  Future<void> catatImunisasi({
    required int balitaId,
    required int jenisImunisasiId,
    required DateTime tanggal,
  }) async {
    final db = await _db;
    await db.insert(
      'catatan_imunisasi',
      {
        'balita_id': balitaId,
        'jenis_imunisasi_id': jenisImunisasiId,
        'tanggal_diberikan': tanggalKeTeks(tanggal),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> hapusCatatanImunisasi(int id) async {
    final db = await _db;
    await db.delete('catatan_imunisasi', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Data contoh ----------

  /// Menghapus semua data lalu mengisi ulang data contoh (untuk demo).
  Future<void> muatUlangDataContoh(DateTime hariIni) async {
    final db = await _db;
    await db.transaction((txn) async {
      await hapusSemuaData(txn);
      await isiDataContohKe(txn, hariIni);
    });
  }

  /// Menghapus semua data kecuali master jenis imunisasi.
  static Future<void> hapusSemuaData(DatabaseExecutor db) async {
    await db.delete('catatan_imunisasi');
    await db.delete('penimbangan');
    await db.delete('balita');
    await db.delete('orang_tua');
    await db.delete('sqlite_sequence',
        where: "name IN ('orang_tua','balita','penimbangan','catatan_imunisasi')");
  }
}
