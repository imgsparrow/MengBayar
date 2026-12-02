import 'package:flutter/foundation.dart';

import '../models/layanan.dart';
import '../models/pelanggan.dart';
import '../models/tagihan.dart';
import '../repositories/tagihan_repository.dart';

// VIEWMODEL: otak untuk halaman tagihan.
class TagihanViewModel extends ChangeNotifier {
  final TagihanRepository _repo;
  TagihanViewModel(this._repo);

  // Filter yang sedang dipilih di halaman Tagihan
  String filter = 'Semua';

  List<Tagihan> get semua => _repo.ambilSemua();

  List<Tagihan> get tampil {
    if (filter == 'Semua') return semua;
    return semua.where((t) => t.status == filter).toList();
  }

  List<Tagihan> terbaru(int jumlah) => semua.take(jumlah).toList();

  int jumlah(String status) => semua.where((t) => t.status == status).length;

  Tagihan? cari(String nomor) => _repo.cari(nomor);

  void gantiFilter(String filterBaru) {
    filter = filterBaru;
    notifyListeners();
  }

  // Validasi sebelum membuat tagihan. Mengembalikan pesan error, atau null kalau aman.
  String? cekBuat(Pelanggan? pelanggan, List<Layanan> layanan) {
    if (pelanggan == null) return 'Tambah pelanggan dulu ya';
    if (layanan.isEmpty) return 'Pilih minimal 1 layanan ya';
    return null;
  }

  Tagihan buat(Pelanggan pelanggan, List<Layanan> layanan) {
    final items = layanan.map((l) => ItemTagihan(l.nama, l.harga)).toList();
    final baru = _repo.tambah(
      pelangganId: pelanggan.id,
      namaPemilik: pelanggan.nama,
      namaHewan: pelanggan.labelHewan,
      items: items,
    );
    notifyListeners();
    return baru;
  }

  // Mengembalikan pesan untuk ditampilkan ke pengguna
  String tandaiTerkirim(String nomor) {
    final tagihan = cari(nomor);
    if (tagihan == null) return 'Tagihan tidak ditemukan';
    if (tagihan.status == StatusTagihan.lunas) return 'Tagihan ini sudah lunas';

    // Catatan: ini simulasi. Belum benar-benar membuka WhatsApp.
    _repo.ubahStatus(nomor, StatusTagihan.terkirim);
    notifyListeners();
    return 'Tagihan berhasil dikirim via WhatsApp!';
  }

  String tandaiLunas(String nomor) {
    final tagihan = cari(nomor);
    if (tagihan == null) return 'Tagihan tidak ditemukan';
    if (tagihan.status == StatusTagihan.lunas) return 'Tagihan ini sudah lunas';

    _repo.ubahStatus(nomor, StatusTagihan.lunas);
    notifyListeners();
    return 'Tagihan ditandai lunas. Mantap!';
  }
}
