import 'package:flutter/foundation.dart';

import '../models/klinik.dart';
import '../repositories/klinik_repository.dart';

// VIEWMODEL: otak untuk login, daftar, dan profil klinik.
// (Login disimulasikan di memori, belum memakai server.)
class KlinikViewModel extends ChangeNotifier {
  final KlinikRepository _repo;
  KlinikViewModel(this._repo);

  Klinik get klinik => _repo.ambil();

  // Mengembalikan pesan error, atau null kalau berhasil
  String? masuk(String email, String sandi) {
    if (email.trim().isEmpty || sandi.isEmpty) {
      return 'Email dan kata sandi wajib diisi ya';
    }
    if (!_repo.cocok(email.trim(), sandi)) {
      return 'Email atau kata sandi salah';
    }
    return null;
  }

  String? daftar(String nama, String namaKlinik, String email, String sandi, String sandiUlang) {
    if (nama.trim().isEmpty || namaKlinik.trim().isEmpty || email.trim().isEmpty) {
      return 'Nama, nama klinik, dan email wajib diisi ya';
    }
    if (!email.contains('@')) return 'Format email belum benar';
    if (sandi.length < 8) return 'Kata sandi minimal 8 karakter';
    if (sandi != sandiUlang) return 'Kata sandi dan ulangannya tidak sama';

    _repo.daftar(
      Klinik(
        namaDokter: 'drh. ${nama.trim()}',
        namaKlinik: namaKlinik.trim(),
        email: email.trim(),
        infoBayar: klinik.infoBayar,
      ),
      sandi,
    );
    notifyListeners();
    return null;
  }

  String? ubahProfil(String nama, String namaKlinik, String email, String infoBayar) {
    if (nama.trim().isEmpty || namaKlinik.trim().isEmpty) {
      return 'Nama dan nama klinik wajib diisi ya';
    }
    if (!email.contains('@')) return 'Format email belum benar';

    _repo.simpan(Klinik(
      namaDokter: nama.trim(),
      namaKlinik: namaKlinik.trim(),
      email: email.trim(),
      infoBayar: infoBayar.trim().isEmpty ? klinik.infoBayar : infoBayar.trim(),
    ));
    notifyListeners();
    return null;
  }
}
