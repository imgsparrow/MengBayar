import 'package:flutter/foundation.dart';

import '../models/kunjungan.dart';
import '../models/pelanggan.dart';
import '../repositories/kunjungan_repository.dart';
import '../utils/format.dart';

// VIEWMODEL: otak untuk halaman kunjungan.
class KunjunganViewModel extends ChangeNotifier {
  final KunjunganRepository _repo;
  KunjunganViewModel(this._repo);

  List<Kunjungan> get daftar => _repo.ambilSemua();

  List<Kunjungan> get jadwalHariIni {
    return daftar.where((k) => tanggalSama(k.tanggal, hariIni())).toList();
  }

  List<Kunjungan> get jadwalLain {
    return daftar.where((k) => !tanggalSama(k.tanggal, hariIni())).toList();
  }

  int get belumDitagihHariIni {
    return jadwalHariIni.where((k) => !k.sudahDitagih).length;
  }

  String? tambah(Pelanggan? pelanggan, DateTime tanggal, String jam, String keluhan) {
    if (pelanggan == null) return 'Tambah pelanggan dulu ya';
    if (jam.trim().isEmpty) return 'Jam kunjungan wajib diisi ya';

    _repo.tambah(pelanggan: pelanggan, tanggal: tanggal, jam: jam.trim(), keluhan: keluhan.trim());
    notifyListeners();
    return null;
  }

  String? ubah(int id, Pelanggan? pelanggan, DateTime tanggal, String jam, String keluhan) {
    if (pelanggan == null) return 'Pilih pelanggan dulu ya';
    if (jam.trim().isEmpty) return 'Jam kunjungan wajib diisi ya';

    _repo.ubah(id: id, pelanggan: pelanggan, tanggal: tanggal, jam: jam.trim(), keluhan: keluhan.trim());
    notifyListeners();
    return null;
  }

  void hapus(int id) {
    _repo.hapus(id);
    notifyListeners();
  }

  // Dipanggil setelah tagihan dibuat dari sebuah kunjungan
  void setInvoice(int id, String nomor) {
    _repo.setInvoice(id, nomor);
    notifyListeners();
  }
}
