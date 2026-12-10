import 'package:flutter/material.dart';

import '../data/data_posyandu.dart';
import '../logic/imunisasi_rules.dart';
import '../logic/status_timbang.dart';
import '../theme.dart';
import 'format.dart';

/// Nada warna status. Merah hanya untuk peringatan.
enum Nada {
  hijau(Warna.hijau, Warna.hijauLembut),
  oranye(Warna.oranye, Warna.oranyeLembut),
  merah(Warna.merah, Warna.merahLembut),
  abu(Warna.abu, Warna.abuLembut);

  const Nada(this.warna, this.latar);
  final Color warna;
  final Color latar;
}

/// Badge status: selalu KATA + IKON + WARNA (tidak hanya warna atau kode).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.ikon, required this.nada});

  final String label;
  final IconData ikon;
  final Nada nada;

  /// "Naik (N)", "Tidak Naik (T)", "Timbangan Pertama (B)".
  factory StatusBadge.timbang(StatusTimbang s) => switch (s) {
        StatusTimbang.naik => StatusBadge(label: s.labelLengkap, ikon: Icons.trending_up, nada: Nada.hijau),
        StatusTimbang.tidakNaik =>
          StatusBadge(label: s.labelLengkap, ikon: Icons.trending_flat, nada: Nada.oranye),
        StatusTimbang.baru => StatusBadge(label: s.labelLengkap, ikon: Icons.fiber_new, nada: Nada.abu),
      };

  factory StatusBadge.rujukan() =>
      const StatusBadge(label: 'Perlu Rujukan', ikon: Icons.local_hospital, nada: Nada.merah);

  factory StatusBadge.imunisasiTerlambat() =>
      const StatusBadge(label: 'Imunisasi Terlambat', ikon: Icons.vaccines, nada: Nada.merah);

  /// "Sudah · 2 Jun 2026", "Belum waktunya", "Jatuh tempo", "Terlambat 2 bln".
  factory StatusBadge.vaksin(VaksinBalita v) => switch (v.status) {
        StatusImunisasi.sudah => StatusBadge(
            label: 'Sudah · ${tanggalPendek(v.catatan!.tanggalDiberikan)}',
            ikon: Icons.check_circle,
            nada: Nada.hijau),
        StatusImunisasi.belumWaktunya =>
          const StatusBadge(label: 'Belum waktunya', ikon: Icons.schedule, nada: Nada.abu),
        StatusImunisasi.jatuhTempo =>
          const StatusBadge(label: 'Jatuh tempo', ikon: Icons.notifications_active, nada: Nada.oranye),
        StatusImunisasi.terlambat =>
          StatusBadge(label: 'Terlambat ${v.bulanLewat} bln', ikon: Icons.warning_rounded, nada: Nada.merah),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: nada.latar, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 20, color: nada.warna),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: nada.warna),
            ),
          ),
        ],
      ),
    );
  }
}
