// Fungsi pembantu untuk memformat tampilan (tidak tahu apa-apa soal UI).

const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

// Mengubah angka 150000 menjadi "Rp 150.000"
String keRupiah(int angka) {
  String teks = angka.toString();
  String hasil = '';
  for (int i = 0; i < teks.length; i++) {
    if (i > 0 && (teks.length - i) % 3 == 0) hasil += '.';
    hasil += teks[i];
  }
  return 'Rp $hasil';
}

// Tanggal hari ini tanpa jam. Dipakai untuk membandingkan "hari ini".
DateTime hariIni() {
  final sekarang = DateTime.now();
  return DateTime(sekarang.year, sekarang.month, sekarang.day);
}

// DateTime(2026, 11, 5) menjadi "05 Nov 2026"
String formatTanggal(DateTime tanggal) {
  final hari = tanggal.day.toString().padLeft(2, '0');
  return '$hari ${_bulan[tanggal.month - 1]} ${tanggal.year}';
}

// Apakah dua tanggal jatuh di hari yang sama?
bool tanggalSama(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// Sapaan sesuai jam
String sapaanWaktu() {
  final jam = DateTime.now().hour;
  if (jam < 11) return 'Selamat pagi';
  if (jam < 15) return 'Selamat siang';
  if (jam < 18) return 'Selamat sore';
  return 'Selamat malam';
}
