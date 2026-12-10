import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_posyandu.dart';
import '../../logic/usia.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/pilih_tanggal.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/umum.dart';

/// Dialog "Catat imunisasi": pilih tanggal diberikan (default hari ini,
/// tidak sebelum lahir, tidak di masa depan), lalu simpan.
Future<void> tampilkanDialogCatatImunisasi(
  BuildContext context,
  WidgetRef ref, {
  required InfoBalita info,
  required VaksinBalita vaksin,
}) async {
  final hariIni = hanyaTanggal(ref.read(jamProvider)());
  var tanggal = hariIni;
  final simpan = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        icon: const Icon(Icons.vaccines, size: 40, color: Warna.primer),
        title: const Text('Catat imunisasi'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(style: const TextStyle(fontSize: 20), children: [
              TextSpan(text: vaksin.jenis.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
              const TextSpan(text: ' untuk '),
              TextSpan(text: info.balita.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
            ])),
            const SizedBox(height: 6),
            Text('Jadwal ${vaksin.jenis.usiaJadwalBulan} bulan · usia sekarang ${info.usiaBulan} bulan',
                style: const TextStyle(fontSize: 17, color: Warna.teks2)),
            const SizedBox(height: 8),
            StatusBadge.vaksin(vaksin),
            const SizedBox(height: 16),
            PilihTanggal(
              id: 'pilih-tanggal-imunisasi',
              label: 'Tanggal diberikan',
              nilai: tanggal,
              awal: info.balita.tanggalLahir,
              akhir: hariIni,
              onChanged: (t) => setState(() => tanggal = t),
              helperText: 'Tidak boleh sebelum lahir atau di masa depan.',
            ),
          ]),
        ),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TestId('dialog-batal',
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal'))),
          TestId(
            'tombol-simpan-imunisasi',
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.check),
              label: const Text('Catat'),
            ),
          ),
        ],
      ),
    ),
  );
  if (simpan != true) return;
  await ref.read(repositoryProvider).catatImunisasi(
        balitaId: info.balita.id!,
        jenisImunisasiId: vaksin.jenis.id,
        tanggal: tanggal,
      );
  ref.invalidate(dataPosyanduProvider);
  if (context.mounted) {
    tampilkanPesan(context, 'Tersimpan. ${vaksin.jenis.nama} untuk ${info.balita.nama} sudah dicatat.');
  }
}
