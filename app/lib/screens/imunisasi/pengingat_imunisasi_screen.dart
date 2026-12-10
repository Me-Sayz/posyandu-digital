import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/test_id.dart';
import '../../widgets/umum.dart';

/// Menu "Imunisasi": vaksin yang terlambat, dikelompokkan per balita.
class PengingatImunisasiScreen extends ConsumerWidget {
  const PengingatImunisasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Imunisasi Terlambat'),
        actions: [
          TestId(
            'tombol-jadwal',
            child: IconButton(
              tooltip: 'Jadwal imunisasi',
              icon: const Icon(Icons.calendar_month),
              onPressed: () => context.push('/jadwal'),
            ),
          ),
        ],
      ),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final daftar = d.imunisasiTerlambat;
          return ListView(padding: const EdgeInsets.all(16), children: [
            const KotakInfo(
              ikon: Icons.info,
              child: Text.rich(TextSpan(children: [
                TextSpan(text: 'Daftar vaksin yang '),
                TextSpan(text: 'sudah lewat 1 bulan', style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: ' dari jadwal dan belum dicatat. Ketuk nama balita untuk mencatat.'),
              ])),
            ),
            const SizedBox(height: 14),
            if (daftar.isEmpty)
              const TestId(
                'pengingat-kosong',
                child: TeksKosong('Tidak ada imunisasi yang terlambat.', ikon: Icons.verified),
              ),
            for (final info in daftar) ...[
              TestId(
                'pengingat-${info.balita.nama.toLowerCase().split(' ').first}',
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Ukuran.radiusBesar),
                    side: const BorderSide(color: Warna.merah, width: 2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/detail/${info.balita.id}?tab=2'),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          AvatarBalita(info.balita),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(info.balita.nama, style: Theme.of(context).textTheme.titleMedium),
                              Text('${info.usiaBulan} bulan · Ibu ${info.orangTua.namaIbu}',
                                  style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                            ]),
                          ),
                          const Icon(Icons.chevron_right, size: 30, color: Warna.teks2),
                        ]),
                        const SizedBox(height: 6),
                        for (final v in info.vaksinTerlambat)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(children: [
                              const Icon(Icons.warning_rounded, color: Warna.merah, size: 24),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text.rich(TextSpan(style: const TextStyle(fontSize: 18), children: [
                                  TextSpan(text: v.jenis.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  TextSpan(text: ', terlambat ${v.bulanLewat} bulan'),
                                ])),
                              ),
                            ]),
                          ),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ]);
        },
      ),
    );
  }
}
