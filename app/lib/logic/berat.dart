// Konversi berat: kader mengetik kg dengan koma ("8,3"), database menyimpan gram (8300).

/// Batas berat yang dianggap masuk akal untuk balita. Di atas ini aplikasi bertanya
/// "Maksudnya 8,3 kg?".
const int beratMaksimalWajarGram = 30000;

/// Mengubah teks kg ("8,3", "8.3", "8") menjadi gram (int). Null jika tidak valid.
int? kgKeGram(String teks) {
  final bersih = teks.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (bersih.isEmpty) return null;
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(bersih)) return null;
  final kg = double.tryParse(bersih);
  if (kg == null) return null;
  return (kg * 1000).round();
}

/// Mengubah gram menjadi teks kg dengan koma, minimal 1 angka desimal.
/// 8000 -> "8,0", 8300 -> "8,3", 7950 -> "7,95", 8125 -> "8,125".
String gramKeKg(int gram) {
  final kg = gram / 1000;
  var teks = kg.toStringAsFixed(3);
  while (teks.endsWith('0') && !teks.endsWith('.0')) {
    teks = teks.substring(0, teks.length - 1);
  }
  return teks.replaceAll('.', ',');
}

/// Saran berat jika kader kemungkinan lupa koma: 83 kg -> 8,3 kg.
int saranBeratGram(int gram) {
  var g = gram;
  while (g > beratMaksimalWajarGram) {
    g = (g / 10).round();
  }
  return g;
}

/// Teks selisih untuk riwayat: "+300 g", "−50 g", "0 g".
String teksSelisih(int selisihGram) {
  if (selisihGram > 0) return '+$selisihGram g';
  if (selisihGram < 0) return '−${-selisihGram} g';
  return '0 g';
}
