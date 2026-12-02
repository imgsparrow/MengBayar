import '../models/layanan.dart';

// REPOSITORY: menyimpan & mengubah data layanan (CRUD).
class LayananRepository {
  final List<Layanan> _data = [
    const Layanan(id: 1, nama: 'Pemeriksaan Umum', harga: 75000),
    const Layanan(id: 2, nama: 'Vaksin Rabies', harga: 150000),
    const Layanan(id: 3, nama: 'Vaksin F4', harga: 200000),
    const Layanan(id: 4, nama: 'Obat Cacing', harga: 40000),
  ];
  int _idTerakhir = 4;

  List<Layanan> ambilSemua() => List.unmodifiable(_data);

  void tambah({required String nama, required int harga, required String keterangan}) {
    _idTerakhir++;
    _data.add(Layanan(id: _idTerakhir, nama: nama, harga: harga, keterangan: keterangan));
  }

  void ubah(Layanan baru) {
    final posisi = _data.indexWhere((l) => l.id == baru.id);
    if (posisi != -1) _data[posisi] = baru;
  }

  void hapus(int id) {
    _data.removeWhere((l) => l.id == id);
  }
}
