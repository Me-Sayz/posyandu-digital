import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/data_posyandu.dart';
import '../../logic/berat.dart';
import '../../logic/imunisasi_rules.dart';
import '../../providers.dart';
import '../../theme.dart';
import '../../widgets/format.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/test_id.dart';
import '../../widgets/tombol_besar.dart';
import '../../widgets/umum.dart';
import '../imunisasi/dialog_catat_imunisasi.dart';
import '../penimbangan/grafik_berat.dart';

/// Halaman pusat seorang balita: header identitas + 3 tab (Profil, Penimbangan, Imunisasi).
class DetailBalitaScreen extends ConsumerWidget {
  const DetailBalitaScreen({super.key, required this.balitaId, this.tabAwal = 0});
  final int balitaId;
  final int tabAwal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataPosyanduProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Balita')),
      body: TampilanAsync(
        nilai: data,
        builder: (d) {
          final info = d.info(balitaId);
          if (info == null) return const TeksKosong('Data balita tidak ditemukan (mungkin sudah dihapus).');
          return DefaultTabController(
            length: 3,
            initialIndex: tabAwal.clamp(0, 2),
            child: Column(children: [
              _Header(info: info),
              const ColoredBox(
                color: Colors.white,
                child: TabBar(tabs: [
                  Tab(height: 56, child: TestId('tab-profil', child: FittedBox(fit: BoxFit.scaleDown, child: Text('Profil', maxLines: 1)))),
                  Tab(height: 56, child: TestId('tab-penimbangan', child: FittedBox(fit: BoxFit.scaleDown, child: Text('Penimbangan', maxLines: 1)))),
                  Tab(height: 56, child: TestId('tab-imunisasi', child: FittedBox(fit: BoxFit.scaleDown, child: Text('Imunisasi', maxLines: 1)))),
                ]),
              ),
              Expanded(
                child: TabBarView(children: [
                  _TabProfil(info: info),
                  _TabPenimbangan(info: info),
                  _TabImunisasi(info: info),
                ]),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.info});
  final InfoBalita info;

  @override
  Widget build(BuildContext context) {
    final b = info.balita;
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AvatarBalita(b),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TestId('detail-nama', child: Text(b.nama, style: Theme.of(context).textTheme.titleLarge)),
              Text('${b.teksJenisKelamin} · ${info.usiaBulan} bulan · Ibu ${info.orangTua.namaIbu}',
                  style: const TextStyle(fontSize: 17, color: Warna.teks2)),
            ]),
          ),
        ]),
        if (info.perluRujukan || info.adaImunisasiTerlambat) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (info.perluRujukan) StatusBadge.rujukan(),
            if (info.adaImunisasiTerlambat) StatusBadge.imunisasiTerlambat(),
          ]),
        ],
      ]),
    );
  }
}

// ---------------- Tab Profil ----------------

class _TabProfil extends ConsumerWidget {
  const _TabProfil({required this.info});
  final InfoBalita info;

  Future<void> _hapus(BuildContext context, WidgetRef ref) async {
    final b = info.balita;
    final ok = await konfirmasi(
      context,
      judul: 'Hapus ${b.nama}?',
      isi: 'Data ${b.nama} akan dihapus BESERTA ${info.riwayat.length} hasil timbang dan '
          '${info.vaksin.where((v) => v.catatan != null).length} catatan imunisasinya. '
          'Data yang dihapus tidak bisa dikembalikan.',
      tombolYa: 'Ya, hapus',
      bahaya: true,
      ikon: Icons.delete_forever,
    );
    if (!ok) return;
    await ref.read(repositoryProvider).hapusBalita(b.id!);
    ref.invalidate(dataPosyanduProvider);
    if (!context.mounted) return;
    tampilkanPesan(context, 'Data ${b.nama} dihapus.');
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = info.balita;
    final o = info.orangTua;
    Widget baris(String label, String nilai) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 2, child: Text(label, style: const TextStyle(fontSize: 18, color: Warna.teks2))),
            Expanded(
              flex: 3,
              child: Text(nilai.isEmpty ? '-' : nilai,
                  textAlign: TextAlign.right, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
          ]),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(children: [
            baris('Tanggal lahir', tanggalSedang(b.tanggalLahir)),
            const Divider(height: 1),
            baris('Usia', '${info.usiaBulan} bulan'),
            const Divider(height: 1),
            baris('Jenis kelamin', b.teksJenisKelamin),
            const Divider(height: 1),
            baris('Ibu / Ayah', o.namaLengkap),
            const Divider(height: 1),
            baris('Alamat', o.alamat),
            const Divider(height: 1),
            baris('No. HP', o.noHp),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      TombolBesar(
        id: 'tombol-ubah-balita',
        label: 'Ubah data balita',
        ikon: Icons.edit,
        gaya: GayaTombol.garis,
        onPressed: () => context.push('/form-balita?id=${b.id}'),
      ),
      const SizedBox(height: 12),
      TombolBesar(
        id: 'tombol-hapus-balita',
        label: 'Hapus balita',
        ikon: Icons.delete,
        gaya: GayaTombol.bahaya,
        onPressed: () => _hapus(context, ref),
      ),
    ]);
  }
}

// ---------------- Tab Penimbangan ----------------

class _TabPenimbangan extends ConsumerWidget {
  const _TabPenimbangan({required this.info});
  final InfoBalita info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final terbaruDulu = info.riwayat.reversed.toList();
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (info.riwayat.isEmpty)
            const TeksKosong('Belum pernah ditimbang.', ikon: Icons.monitor_weight)
          else ...[
            Card(child: Padding(padding: const EdgeInsets.all(14), child: GrafikBerat(riwayat: info.riwayat))),
            const SizedBox(height: 16),
            Text('Riwayat timbang', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            for (final r in terbaruDulu)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Warna.garis))),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.end, children: [
                        Text(tanggalPendek(r.tanggal), style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                        Text('${gramKeKg(r.beratGram)} kg',
                            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                        if (r.selisihGram != null)
                          Text(teksSelisih(r.selisihGram!), style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                      ]),
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        StatusBadge.timbang(r.status),
                        if (r.perluRujukan) StatusBadge.rujukan(),
                      ]),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Hapus timbangan ini',
                    icon: const Icon(Icons.delete_outline, color: Warna.teks2),
                    onPressed: () async {
                      final ok = await konfirmasi(context,
                          judul: 'Hapus hasil timbang?',
                          isi: 'Hasil timbang ${tanggalPendek(r.tanggal)} (${gramKeKg(r.beratGram)} kg) akan dihapus. '
                              'Status timbangan berikutnya akan dihitung ulang.',
                          tombolYa: 'Ya, hapus',
                          bahaya: true);
                      if (!ok) return;
                      await ref.read(repositoryProvider).hapusPenimbangan(r.id!);
                      ref.invalidate(dataPosyanduProvider);
                      if (context.mounted) tampilkanPesan(context, 'Hasil timbang dihapus.');
                    },
                  ),
                ]),
              ),
          ],
        ]),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TombolBesar(
            id: 'tombol-timbang',
            label: 'Timbang',
            ikon: Icons.scale,
            onPressed: () => context.push('/form-timbang/${info.balita.id}'),
          ),
        ),
      ),
    ]);
  }
}

// ---------------- Tab Imunisasi ----------------

class _TabImunisasi extends ConsumerWidget {
  const _TabImunisasi({required this.info});
  final InfoBalita info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final v in info.vaksin) ...[
        TestId(
          'vaksin-${v.jenis.id}',
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(v.jenis.nama, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    Text('Jadwal: ${v.jenis.usiaJadwalBulan} bulan',
                        style: const TextStyle(fontSize: 17, color: Warna.teks2)),
                    const SizedBox(height: 6),
                    StatusBadge.vaksin(v),
                  ]),
                ),
                if (v.status != StatusImunisasi.sudah)
                  TestId(
                    'catat-${v.jenis.id}',
                    child: FilledButton.icon(
                      onPressed: () => tampilkanDialogCatatImunisasi(context, ref, info: info, vaksin: v),
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Catat'),
                    ),
                  ),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    ]);
  }
}
