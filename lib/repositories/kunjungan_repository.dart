import '../models/kunjungan.dart';
import '../models/pelanggan.dart';
import '../utils/format.dart';

// REPOSITORY: menyimpan & mengubah jadwal kunjungan (CRUD).
class KunjunganRepository {
  final List<Kunjungan> _data = [
    Kunjungan(
      id: 1,
      pelangganId: 1,
      namaPemilik: 'Pak Nur Wahid',
      wa: '081234567890',
      hewan: 'Mochi (Kucing)',
      tanggal: hariIni(),
      jam: '09:00',
      keluhan: 'Vaksin tahunan',
      nomorInvoice: 'INV-003',
    ),
    Kunjungan(
      id: 2,
      pelangganId: 2,
      namaPemilik: 'Bu Sari Darma',
      wa: '081298765432',
      hewan: 'Bruno (Anjing)',
      tanggal: hariIni(),
      jam: '10:30',
      keluhan: 'Cek kulit',
      nomorInvoice: '',
    ),
    Kunjungan(
      id: 3,
      pelangganId: 3,
      namaPemilik: 'Pak Budi',
      wa: '085611112222',
      hewan: 'Kiki (Kelinci)',
      tanggal: hariIni(),
      jam: '14:00',
      keluhan: '',
      nomorInvoice: '',
    ),
  ];
  int _idTerakhir = 3;

  // READ: diurutkan berdasarkan tanggal lalu jam
  List<Kunjungan> ambilSemua() {
    final salinan = List<Kunjungan>.from(_data);
    salinan.sort((a, b) {
      final urutTanggal = a.tanggal.compareTo(b.tanggal);
      return urutTanggal != 0 ? urutTanggal : a.jam.compareTo(b.jam);
    });
    return salinan;
  }

  // CREATE
  void tambah({
    required Pelanggan pelanggan,
    required DateTime tanggal,
    required String jam,
    required String keluhan,
  }) {
    _idTerakhir++;
    _data.add(_susun(_idTerakhir, pelanggan, tanggal, jam, keluhan, ''));
  }

  // UPDATE (nomor invoice yang sudah ada tetap dipertahankan)
  void ubah({
    required int id,
    required Pelanggan pelanggan,
    required DateTime tanggal,
    required String jam,
    required String keluhan,
  }) {
    final posisi = _data.indexWhere((k) => k.id == id);
    if (posisi == -1) return;
    _data[posisi] = _susun(id, pelanggan, tanggal, jam, keluhan, _data[posisi].nomorInvoice);
  }

  // Menandai kunjungan sudah punya tagihan
  void setInvoice(int id, String nomor) {
    final posisi = _data.indexWhere((k) => k.id == id);
    if (posisi != -1) _data[posisi] = _data[posisi].copyWith(nomorInvoice: nomor);
  }

  // DELETE
  void hapus(int id) {
    _data.removeWhere((k) => k.id == id);
  }

  Kunjungan _susun(
    int id,
    Pelanggan p,
    DateTime tanggal,
    String jam,
    String keluhan,
    String nomorInvoice,
  ) {
    return Kunjungan(
      id: id,
      pelangganId: p.id,
      namaPemilik: p.nama,
      wa: p.wa,
      hewan: p.labelHewan,
      tanggal: tanggal,
      jam: jam,
      keluhan: keluhan,
      nomorInvoice: nomorInvoice,
    );
  }
}
