import '../models/klinik.dart';

// REPOSITORY: menyimpan profil klinik & akun.
class KlinikRepository {
  Klinik _klinik = const Klinik(
    namaDokter: 'drh. Annisa',
    namaKlinik: 'Assya Vet Care',
    email: 'annisa@klinik.com',
    infoBayar: 'Transfer BCA 1234567890',
  );
  String _sandi = '12345678'; // akun contoh untuk mencoba login

  Klinik ambil() => _klinik;

  void simpan(Klinik baru) {
    _klinik = baru;
  }

  bool cocok(String email, String sandi) {
    return email.toLowerCase() == _klinik.email.toLowerCase() && sandi == _sandi;
  }

  // Dipakai saat pendaftaran akun baru
  void daftar(Klinik baru, String sandi) {
    _klinik = baru;
    _sandi = sandi;
  }
}
