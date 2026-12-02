import 'package:flutter/foundation.dart';

import '../models/pelanggan.dart';
import '../repositories/pelanggan_repository.dart';

// VIEWMODEL: otak untuk halaman pelanggan.
// - memegang data (lewat repository)
// - memvalidasi isian
// - memanggil notifyListeners() supaya tampilan (View) ikut berubah
//
// Method tambah/ubah mengembalikan pesan error (String), atau null kalau berhasil.
class PelangganViewModel extends ChangeNotifier {
  final PelangganRepository _repo;
  PelangganViewModel(this._repo);

  List<Pelanggan> get daftar => _repo.ambilSemua();

  Pelanggan? cari(int id) => _repo.cari(id);

  String? tambah(String nama, String wa, String hewan, String jenis) {
    final error = _cek(nama, wa, hewan);
    if (error != null) return error;

    _repo.tambah(
      nama: nama.trim(),
      wa: wa.trim(),
      hewan: hewan.trim(),
      jenis: jenis.trim().isEmpty ? 'Hewan' : jenis.trim(),
    );
    notifyListeners();
    return null;
  }

  String? ubah(int id, String nama, String wa, String hewan, String jenis) {
    final error = _cek(nama, wa, hewan);
    if (error != null) return error;

    _repo.ubah(Pelanggan(
      id: id,
      nama: nama.trim(),
      wa: wa.trim(),
      hewan: hewan.trim(),
      jenis: jenis.trim().isEmpty ? 'Hewan' : jenis.trim(),
    ));
    notifyListeners();
    return null;
  }

  void hapus(int id) {
    _repo.hapus(id);
    notifyListeners();
  }

  String? _cek(String nama, String wa, String hewan) {
    if (nama.trim().isEmpty || hewan.trim().isEmpty) {
      return 'Nama pemilik dan nama anabul wajib diisi ya';
    }
    if (wa.trim().isNotEmpty && !RegExp(r'^\+?[0-9]{8,15}$').hasMatch(wa.trim())) {
      return 'Nomor WhatsApp tidak valid (hanya angka, 8-15 digit)';
    }
    return null;
  }
}
