import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../logic/berat.dart';
import '../../logic/status_timbang.dart';
import '../../theme.dart';

/// Warna titik grafik sesuai permintaan: N hijau, T merah, B abu-abu.
Color warnaTitik(StatusTimbang s) => switch (s) {
      StatusTimbang.naik => Warna.hijau,
      StatusTimbang.tidakNaik => Warna.merah,
      StatusTimbang.baru => const Color(0xFF64748B),
    };

/// Grafik garis berat badan (kg) dengan titik berwarna per status.
class GrafikBerat extends StatelessWidget {
  const GrafikBerat({super.key, required this.riwayat});
  final List<HasilTimbang> riwayat;

  @override
  Widget build(BuildContext context) {
    final titik = [
      for (var i = 0; i < riwayat.length; i++) FlSpot(i.toDouble(), riwayat[i].beratGram / 1000),
    ];
    final berat = riwayat.map((r) => r.beratGram / 1000);
    final minY = (berat.reduce((a, b) => a < b ? a : b) - 0.3).clamp(0, 100).toDouble();
    final maxY = berat.reduce((a, b) => a > b ? a : b) + 0.3;
    // Ruang label sumbu ikut membesar saat ukuran huruf sistem diperbesar.
    final skala = MediaQuery.textScalerOf(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Grafik berat badan (kg)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      SizedBox(
        height: 180 + skala.scale(30) - 30,
        child: LineChart(LineChartData(
          minX: -0.3,
          maxX: titik.length - 0.7,
          minY: minY,
          maxY: maxY,
          lineTouchData: const LineTouchData(enabled: false),
          gridData: const FlGridData(drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: skala.scale(44),
                getTitlesWidget: (v, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(gramKeKg((v * 1000).round()), style: const TextStyle(fontSize: 14, color: Warna.teks2)),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: skala.scale(30),
                getTitlesWidget: (v, meta) {
                  final i = v.round();
                  if (i < 0 || i >= riwayat.length || v != i.toDouble()) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(DateFormat('MMM', 'id').format(riwayat[i].tanggal).replaceAll('.', ''),
                        style: const TextStyle(fontSize: 14, color: Warna.teks2)),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: titik,
              color: Warna.primer,
              barWidth: 3,
              dotData: FlDotData(
                getDotPainter: (spot, _, _, i) => FlDotCirclePainter(
                  radius: 8,
                  color: warnaTitik(riwayat[i].status),
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
              ),
            ),
          ],
        )),
      ),
      const SizedBox(height: 8),
      const Wrap(spacing: 14, runSpacing: 4, children: [
        _Legenda(Warna.hijau, 'Naik'),
        _Legenda(Warna.merah, 'Tidak Naik'),
        _Legenda(Color(0xFF64748B), 'Pertama'),
      ]),
    ]);
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.warna, this.label);
  final Color warna;
  final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: warna, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Flexible(child: Text(label, style: const TextStyle(fontSize: 16, color: Warna.teks2))),
      ]);
}
