// MODEL: profil dokter & klinik (pemilik akun).
class Klinik {
  final String namaDokter;
  final String namaKlinik;
  final String email;
  final String infoBayar; // contoh: "Transfer BCA 1234567890"

  const Klinik({
    required this.namaDokter,
    required this.namaKlinik,
    required this.email,
    required this.infoBayar,
  });
}
