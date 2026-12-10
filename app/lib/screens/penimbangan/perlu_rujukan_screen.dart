import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../logic/berat.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/format.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/umum.dart';

/// Daftar balita dengan dua kali Tidak Naik berturut-turut, beserta dua timbangan terakhir.
class PerluRujukanScreen extends ConsumerWidget {
  const PerluRujukanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Perlu Rujukan')),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final daftar = d.perluRujukan;
          return ListView(padding: const EdgeInsets.all(16), children: [
            const KotakInfo(
              ikon: Icons.info,
              child: Text.rich(TextSpan(children: [
                TextSpan(text: 'Balita di bawah ini '),
                TextSpan(text: 'dua kali berturut-turut Tidak Naik', style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: '. Sarankan orang tua membawa ke puskesmas.'),
              ])),
            ),
            const SizedBox(height: 14),
            if (daftar.isEmpty) const TeksKosong('Tidak ada balita yang perlu dirujuk.', ikon: Icons.thumb_up),
            for (final info in daftar) ...[
              TestId(
                'rujukan-${info.balita.nama.toLowerCase().split(' ').first}',
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Ukuran.radius),
                    side: const BorderSide(color: Warna.merah, width: 2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/detail/${info.balita.id}?tab=1'),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          AvatarBalita(info.balita),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(info.balita.nama, style: Theme.of(context).textTheme.titleMedium),
                              Text(
                                '${info.usiaBulan} bulan · Ibu ${info.orangTua.namaIbu}'
                                '${info.orangTua.noHp.isEmpty ? '' : ' · ${info.orangTua.noHp}'}',
                                style: const TextStyle(fontSize: 17, color: Warna.teks2),
                              ),
                            ]),
                          ),
                          const Icon(Icons.chevron_right, size: 30, color: Warna.teks2),
                        ]),
                        const SizedBox(height: 10),
                        Row(children: [
                          for (final r in info.riwayat.reversed.take(2).toList().reversed) ...[
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Warna.latar, borderRadius: BorderRadius.circular(8)),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(tanggalPendek(r.tanggal), style: const TextStyle(fontSize: 16, color: Warna.teks2)),
                                  Text('${gramKeKg(r.beratGram)} kg',
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  StatusBadge.timbang(r.status),
                                ]),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ]),
                        const SizedBox(height: 10),
                        StatusBadge.rujukan(),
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
