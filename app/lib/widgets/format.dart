import 'package:intl/intl.dart';

// Format tanggal Bahasa Indonesia (data locale 'id' disiapkan di main.dart).

/// "Kamis, 11 Desember 2026"
String tanggalPanjang(DateTime t) => DateFormat('EEEE, d MMMM y', 'id').format(t);

/// "11 Des 2026"
String tanggalPendek(DateTime t) => DateFormat('d MMM y', 'id').format(t).replaceAll('.', '');

/// "11 Desember 2026"
String tanggalSedang(DateTime t) => DateFormat('d MMMM y', 'id').format(t);

/// "Desember 2026"
String bulanTahun(DateTime t) => DateFormat('MMMM y', 'id').format(t);

/// "11 Des 2026, 09.30"
String tanggalJam(DateTime t) => '${tanggalPendek(t)}, ${DateFormat('HH.mm').format(t)}';
