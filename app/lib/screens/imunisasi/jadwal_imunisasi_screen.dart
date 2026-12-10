import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/imunisasi_rules.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/umum.dart';

/// Daftar master vaksin dan usia jadwalnya.
class JadwalImunisasiScreen extends ConsumerWidget {
  const JadwalImunisasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Imunisasi')),
      body: TampilanAsync(
        nilai: data,
        builder: (d) => ListView(padding: const EdgeInsets.all(16), children: [
          const Text(
            'Data contoh untuk tugas. Terlambat jika usia sudah lewat $batasTerlambatBulan bulan dari jadwal.',
            style: TextStyle(fontSize: 17, color: Warna.teks2),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(children: [
              for (final (i, j) in d.jenisImunisasi.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  minTileHeight: 56,
                  title: Text(j.nama, style: const TextStyle(fontSize: 19)),
                  trailing: Text('${j.usiaJadwalBulan} bulan',
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Warna.primerGelap)),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
