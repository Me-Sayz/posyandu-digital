import 'package:flutter/material.dart';

import '../theme.dart';
import 'status_badge.dart';
import 'test_id.dart';

/// Kartu besar yang bisa diketuk di Beranda, misalnya "Perlu rujukan: 1 balita".
class KartuRingkasan extends StatelessWidget {
  const KartuRingkasan({
    super.key,
    required this.id,
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.nada,
    required this.onTap,
    this.progres,
    this.tebal = true,
  });

  final String id;
  final IconData ikon;
  final String label;
  final String nilai;
  final Nada nada;
  final VoidCallback onTap;

  /// 0..1, menampilkan bar kemajuan (untuk "Ditimbang bulan ini").
  final double? progres;

  /// Kartu berwarna penuh (merah/oranye) atau putih biasa (abu-abu).
  final bool tebal;

  @override
  Widget build(BuildContext context) {
    final warnaTeks = tebal ? Color.lerp(nada.warna, Colors.black, 0.35)! : Warna.teks;
    final latar = tebal ? nada.latar : Colors.white;
    final garis = tebal ? nada.warna : Warna.garis;
    return TestId(
      id,
      child: Material(
        color: latar,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Ukuran.radiusBesar),
          side: BorderSide(color: garis, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: nada.warna, borderRadius: BorderRadius.circular(16)),
                  child: Icon(ikon, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: warnaTeks)),
                      Text(nilai, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: warnaTeks)),
                      if (progres != null) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progres,
                            minHeight: 10,
                            backgroundColor: Warna.abuLembut,
                            color: Warna.primer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 30, color: warnaTeks),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
