import 'package:flutter/foundation.dart';

import '../models/layanan.dart';
import '../repositories/layanan_repository.dart';

// VIEWMODEL: otak untuk halaman layanan.
class LayananViewModel extends ChangeNotifier {
  final LayananRepository _repo;
  LayananViewModel(this._repo);

  List<Layanan> get daftar => _repo.ambilSemua();

  // Menjumlahkan harga layanan yang dipilih (dipakai di halaman Buat Tagihan)
  int hitungTotal(List<Layanan> dipilih) {
    return dipilih.fold(0, (jumlah, l) => jumlah + l.harga);
  }

  String? tambah(String nama, String hargaTeks, String keterangan) {
    final harga = _ambilAngka(hargaTeks);
    final error = _cek(nama, harga);
    if (error != null) return error;

    _repo.tambah(nama: nama.trim(), harga: harga, keterangan: keterangan.trim());
    notifyListeners();
    return null;
  }

  String? ubah(int id, String nama, String hargaTeks, String keterangan) {
    final harga = _ambilAngka(hargaTeks);
    final error = _cek(nama, harga);
    if (error != null) return error;

    _repo.ubah(Layanan(id: id, nama: nama.trim(), harga: harga, keterangan: keterangan.trim()));
    notifyListeners();
    return null;
  }

  void hapus(int id) {
    _repo.hapus(id);
    notifyListeners();
  }

  // Ambil angkanya saja. "Rp 150.000" menjadi 150000
  int _ambilAngka(String teks) {
    return int.tryParse(teks.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  String? _cek(String nama, int harga) {
    if (nama.trim().isEmpty || harga <= 0) {
      return 'Nama layanan dan tarifnya wajib diisi ya';
    }
    return null;
  }
}
