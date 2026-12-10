import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/backup.dart';
import '../../data/database_helper.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/format.dart';
import '../../widgets/test_id.dart';
import '../../widgets/tombol_besar.dart';
import '../../widgets/umum.dart';

/// Daftar cadangan otomatis (dimuat ulang setelah memulihkan data).
final cadanganOtomatisProvider = FutureProvider<List<InfoFileCadangan>>(
  (ref) => ref.watch(backupProvider).daftarCadanganOtomatis(),
);

/// Kelola Data: cadangkan, pulihkan, cadangan otomatis, muat ulang data contoh.
class KelolaDataScreen extends ConsumerStatefulWidget {
  const KelolaDataScreen({super.key});
  @override
  ConsumerState<KelolaDataScreen> createState() => _KelolaDataScreenState();
}

class _KelolaDataScreenState extends ConsumerState<KelolaDataScreen> {
  bool _sibuk = false;

  Future<void> _jalankan(Future<void> Function() aksi) async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    try {
      await aksi();
    } catch (e) {
      if (mounted) tampilkanPesan(context, '$e', gagal: true);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  // a. CADANGAN MANUAL
  Future<void> _cadangkan() async {
    final ok = await konfirmasi(
      context,
      judul: 'Cadangkan data',
      isi: 'File ini berisi data pribadi balita dan orang tua. Simpan di tempat aman dan '
          'bagikan hanya ke kader posyandu.',
      tombolYa: 'Lanjut',
      ikon: Icons.privacy_tip,
    );
    if (!ok) return;
    await _jalankan(() async {
      final file = await ref.read(backupProvider).buatCadanganManual(ref.read(jamProvider)());
      await _bagikan(file);
    });
  }

  Future<void> _bagikan(File file) async {
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/json')],
      subject: 'Cadangan Posyandu Digital',
      text: 'Cadangan data Posyandu Digital. Berisi data pribadi, simpan di tempat aman.',
    ));
  }

  // b. PULIHKAN dari file pilihan
  Future<void> _pulihkanDariFile() async {
    final dipilih = await FilePicker.pickFile(dialogTitle: 'Pilih file cadangan');
    if (dipilih?.path == null || !mounted) return;
    await _pulihkanDari(File(dipilih!.path!));
  }

  // b + c. Alur pulihkan yang sama untuk file pilihan maupun cadangan otomatis.
  Future<void> _pulihkanDari(File file) async {
    final IsiCadangan isi;
    try {
      isi = BackupService.bacaCadangan(await file.readAsString());
    } on CadanganTidakValid catch (e) {
      if (mounted) tampilkanPesan(context, 'File ditolak: ${e.pesan}', gagal: true);
      return;
    } on FileSystemException {
      if (mounted) tampilkanPesan(context, 'File tidak bisa dibaca.', gagal: true);
      return;
    }
    final sekarang = await ref.read(dataPosyanduProvider.future);
    if (!mounted) return;
    final jumlahTimbangSekarang = sekarang.penimbangan.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.settings_backup_restore, size: 40, color: Warna.merah),
        title: const Text('Pulihkan data?'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('File dibuat: ${tanggalJam(isi.dibuatPada)}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Table(
              columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1)},
              children: [
                _barisTabel('', 'File', 'HP ini', tebal: true),
                _barisTabel('Balita', '${isi.jumlah('balita')}', '${sekarang.balita.length}'),
                _barisTabel('Orang tua', '${isi.jumlah('orang_tua')}', '${sekarang.orangTua.length}'),
                _barisTabel('Penimbangan', '${isi.jumlah('penimbangan')}', '$jumlahTimbangSekarang'),
                _barisTabel('Imunisasi', '${isi.jumlah('catatan_imunisasi')}', '${sekarang.catatanImunisasi.length}'),
              ],
            ),
            const SizedBox(height: 12),
            const KotakInfo(
              ikon: Icons.warning_rounded,
              warna: Warna.merah,
              latar: Warna.merahLembut,
              child: Text('Semua data di HP ini akan DIGANTI dengan isi file. '
                  'Data sekarang akan dicadangkan otomatis dulu.'),
            ),
          ]),
        ),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TestId('dialog-batal',
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal'))),
          TestId(
            'dialog-ya',
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Warna.merah),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ganti data'),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _jalankan(() async {
      await ref.read(backupProvider).pulihkan(isi, ref.read(jamProvider)());
      ref.invalidate(dataPosyanduProvider);
      ref.invalidate(cadanganOtomatisProvider);
      if (mounted) tampilkanPesan(context, 'Data berhasil dipulihkan. Data lama disimpan sebagai cadangan otomatis.');
    });
  }

  TableRow _barisTabel(String a, String b, String c, {bool tebal = false}) {
    final gaya = TextStyle(fontSize: 18, fontWeight: tebal ? FontWeight.w700 : FontWeight.w400);
    return TableRow(children: [
      Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(a, style: gaya)),
      Text(b, style: gaya, textAlign: TextAlign.right),
      Text(c, style: gaya, textAlign: TextAlign.right),
    ]);
  }

  // d. MUAT ULANG DATA CONTOH
  Future<void> _muatUlangContoh() async {
    final ok = await konfirmasi(
      context,
      judul: 'Muat ulang data contoh?',
      isi: 'Semua data di HP ini akan DIHAPUS dan diganti data contoh untuk demo. '
          'Cadangkan dulu jika ada data asli.',
      tombolYa: 'Ya, muat ulang',
      bahaya: true,
      ikon: Icons.restart_alt,
    );
    if (!ok) return;
    await _jalankan(() async {
      await ref.read(repositoryProvider).muatUlangDataContoh(ref.read(jamProvider)());
      ref.invalidate(dataPosyanduProvider);
      if (mounted) tampilkanPesan(context, 'Data contoh sudah dimuat ulang.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final otomatis = ref.watch(cadanganOtomatisProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Data')),
      body: AbsorbPointer(
        absorbing: _sibuk,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const KotakInfo(
            ikon: Icons.smartphone,
            child: Text.rich(TextSpan(children: [
              TextSpan(text: 'Data hanya tersimpan di '),
              TextSpan(text: 'HP ini', style: TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: '. Jika aplikasi dihapus, data ikut hilang. Cadangkan secara rutin.'),
            ])),
          ),
          if (_sibuk) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          const SizedBox(height: 14),
          TombolBesar(id: 'tombol-cadangkan', label: 'Cadangkan data', ikon: Icons.backup, onPressed: _cadangkan),
          const SizedBox(height: 12),
          TombolBesar(
            id: 'tombol-pulihkan',
            label: 'Pulihkan data',
            ikon: Icons.settings_backup_restore,
            gaya: GayaTombol.garis,
            onPressed: _pulihkanDariFile,
          ),
          const SizedBox(height: 20),
          Text('Cadangan otomatis', style: Theme.of(context).textTheme.titleMedium),
          const Text('Dibuat sendiri sebelum memulihkan data. Disimpan $maksCadanganOtomatis terbaru.',
              style: TextStyle(fontSize: 17, color: Warna.teks2)),
          const SizedBox(height: 8),
          TampilanAsync(
            nilai: otomatis,
            builder: (daftar) => daftar.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Belum ada cadangan otomatis.', style: TextStyle(fontSize: 18, color: Warna.teks2)),
                    ),
                  )
                : Card(
                    child: Column(children: [
                      for (final (i, c) in daftar.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        TestId(
                          'cadangan-otomatis-$i',
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(tanggalJam(c.dibuatPada),
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                                  Text('${c.jumlahBalita} balita', style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                                ]),
                              ),
                              OutlinedButton(onPressed: () => _pulihkanDari(c.file), child: const Text('Pulihkan')),
                              const SizedBox(width: 6),
                              IconButton.outlined(
                                tooltip: 'Bagikan',
                                style: IconButton.styleFrom(
                                  side: const BorderSide(color: Warna.primer, width: 2),
                                  foregroundColor: Warna.primerGelap,
                                ),
                                onPressed: () => _jalankan(() => _bagikan(c.file)),
                                icon: const Icon(Icons.share),
                              ),
                            ]),
                          ),
                        ),
                      ],
                    ]),
                  ),
          ),
          // Versi kosong tidak menawarkan data contoh, supaya data asli tidak tertimpa.
          if (DatabaseHelper.adaDataContoh) ...[
            const SizedBox(height: 20),
            TombolBesar(
              id: 'tombol-muat-contoh',
              label: 'Muat ulang data contoh',
              ikon: Icons.restart_alt,
              gaya: GayaTombol.garis,
              onPressed: _muatUlangContoh,
            ),
          ],
        ]),
      ),
    );
  }
}
