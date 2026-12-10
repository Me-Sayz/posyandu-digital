import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/tombol_besar.dart';
import '../../widgets/umum.dart';

/// Profil orang tua: identitas, daftar anak (bisa diketuk ke Detail Balita),
/// tombol tambah anak, dan tombol ubah data. Mengubah/menghapus lewat Form Orang Tua.
class ProfilOrangTuaScreen extends ConsumerWidget {
  const ProfilOrangTuaScreen({super.key, required this.orangTuaId});
  final int orangTuaId;

  Future<void> _ubah(BuildContext context, WidgetRef ref) async {
    await context.push('/form-orang-tua?id=$orangTuaId');
    // Jika orang tua dihapus dari form, profil ini sudah tidak berarti: kembali ke daftar.
    final d = await ref.read(dataPosyanduProvider.future);
    if (d.orangTuaById(orangTuaId) == null && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Orang Tua')),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final o = d.orangTuaById(orangTuaId);
          if (o == null) return const TeksKosong('Data orang tua tidak ditemukan (mungkin sudah dihapus).');
          final anak = d.semua.where((i) => i.balita.orangTuaId == orangTuaId).toList();
          Widget baris(String label, String nilai) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 2, child: Text(label, style: const TextStyle(fontSize: 18, color: Warna.teks2))),
                  Expanded(
                    flex: 3,
                    child: Text(nilai.isEmpty ? '-' : nilai,
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                ]),
              );
          return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
            Row(children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Warna.primerLembut),
                child: const Icon(Icons.family_restroom, color: Warna.primerGelap, size: 34),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  TestId('profil-ortu-nama', child: Text('Ibu ${o.namaIbu}', style: Theme.of(context).textTheme.titleLarge)),
                  Text('${anak.length} anak terdaftar', style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(children: [
                  baris('Nama ibu', o.namaIbu),
                  const Divider(height: 1),
                  baris('Nama ayah', o.namaAyah),
                  const Divider(height: 1),
                  baris('Alamat', o.alamat),
                  const Divider(height: 1),
                  baris('No. HP', o.noHp),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            Text('Anak', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (anak.isEmpty)
              const TeksKosong('Belum ada anak yang didaftarkan.', ikon: Icons.child_care),
            for (final i in anak) ...[
              TestId(
                'anak-${i.balita.nama.toLowerCase().split(' ').first}',
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push('/detail/${i.balita.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        AvatarBalita(i.balita),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(i.balita.nama, style: Theme.of(context).textTheme.titleMedium),
                            Text('${i.balita.teksJenisKelamin} · ${i.usiaBulan} bulan',
                                style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                            if (i.perluRujukan || i.adaImunisasiTerlambat) ...[
                              const SizedBox(height: 6),
                              Wrap(spacing: 6, runSpacing: 6, children: [
                                if (i.perluRujukan) StatusBadge.rujukan(),
                                if (i.adaImunisasiTerlambat) StatusBadge.imunisasiTerlambat(),
                              ]),
                            ],
                          ]),
                        ),
                        const Icon(Icons.chevron_right, size: 30, color: Warna.teks2),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            TombolBesar(
              id: 'tombol-tambah-anak',
              label: 'Tambah anak',
              ikon: Icons.add,
              gaya: GayaTombol.garis,
              onPressed: () => context.push('/form-balita?ortu=$orangTuaId'),
            ),
            const SizedBox(height: 12),
            TombolBesar(
              id: 'tombol-ubah-orang-tua',
              label: 'Ubah data orang tua',
              ikon: Icons.edit,
              onPressed: () => _ubah(context, ref),
            ),
          ]);
        },
      ),
    );
  }
}
