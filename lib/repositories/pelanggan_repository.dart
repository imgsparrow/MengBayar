import '../models/pelanggan.dart';

// REPOSITORY: satu-satunya tempat yang menyimpan & mengubah data pelanggan.
// Datanya disimpan di memori (hilang saat aplikasi ditutup).
class PelangganRepository {
  final List<Pelanggan> _data = [
    const Pelanggan(id: 1, nama: 'Pak Nur Wahid', wa: '081234567890', hewan: 'Mochi', jenis: 'Kucing'),
    const Pelanggan(id: 2, nama: 'Bu Sari Darma', wa: '081298765432', hewan: 'Bruno', jenis: 'Anjing'),
    const Pelanggan(id: 3, nama: 'Pak Budi', wa: '085611112222', hewan: 'Kiki', jenis: 'Kelinci'),
  ];
  int _idTerakhir = 3;

  // READ
  List<Pelanggan> ambilSemua() => List.unmodifiable(_data);

  Pelanggan? cari(int id) => _data.where((p) => p.id == id).firstOrNull;

  // CREATE
  void tambah({
    required String nama,
    required String wa,
    required String hewan,
    required String jenis,
  }) {
    _idTerakhir++;
    _data.add(Pelanggan(id: _idTerakhir, nama: nama, wa: wa, hewan: hewan, jenis: jenis));
  }

  // UPDATE
  void ubah(Pelanggan baru) {
    final posisi = _data.indexWhere((p) => p.id == baru.id);
    if (posisi != -1) _data[posisi] = baru;
  }

  // DELETE
  void hapus(int id) {
    _data.removeWhere((p) => p.id == id);
  }
}
