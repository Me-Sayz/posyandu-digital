import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/backup.dart';
import 'data/data_posyandu.dart';
import 'data/database_helper.dart';
import 'data/repository.dart';

// State management dengan Riverpod, dibuat sesederhana mungkin:
// - satu provider untuk database, repository, dan layanan cadangan;
// - satu provider [dataPosyanduProvider] yang memuat SEMUA data.
// Setelah menyimpan apa pun, layar memanggil `ref.invalidate(dataPosyanduProvider)`
// sehingga semua layar otomatis memuat ulang dan menghitung ulang status.

final databaseProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper());

final repositoryProvider = Provider<Repository>((ref) => Repository(ref.watch(databaseProvider)));

final backupProvider = Provider<BackupService>((ref) => BackupService(ref.watch(databaseProvider)));

/// Sumber "hari ini". Fungsi aturan bisnis menerima tanggal ini sebagai parameter.
final jamProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final dataPosyanduProvider = FutureProvider<DataPosyandu>((ref) {
  final hariIni = ref.watch(jamProvider)();
  return ref.watch(repositoryProvider).muatSemua(hariIni);
});
