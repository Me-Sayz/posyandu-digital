import 'package:flutter/material.dart';

import '../theme.dart';
import 'test_id.dart';

enum GayaTombol { utama, garis, bahaya }

/// Tombol selebar layar, tinggi 64dp. Satu tombol utama per layar.
class TombolBesar extends StatelessWidget {
  const TombolBesar({
    super.key,
    required this.id,
    required this.label,
    required this.ikon,
    required this.onPressed,
    this.gaya = GayaTombol.utama,
  });

  final String id;
  final String label;
  final IconData ikon;
  final VoidCallback? onPressed;
  final GayaTombol gaya;

  @override
  Widget build(BuildContext context) {
    final isi = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(ikon, size: 28),
        const SizedBox(width: 10),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    const ukuran = Size(double.infinity, Ukuran.tombol);
    final tombol = switch (gaya) {
      GayaTombol.utama => FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(minimumSize: ukuran),
          child: isi,
        ),
      GayaTombol.garis => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(minimumSize: ukuran, textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          child: isi,
        ),
      GayaTombol.bahaya => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: ukuran,
            foregroundColor: Warna.merah,
            side: const BorderSide(color: Warna.merah, width: 2),
            textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          child: isi,
        ),
    };
    return TestId(id, child: tombol);
  }
}
