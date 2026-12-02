import '../models/tagihan.dart';

// REPOSITORY: menyimpan & mengubah tagihan.
class TagihanRepository {
  // Urutan: yang terbaru di paling atas
  final List<Tagihan> _data = [
    Tagihan(
      nomor: 'INV-003',
      tanggal: DateTime(2026, 11, 20),
      pelangganId: 1,
      namaPemilik: 'Pak Nur Wahid',
      namaHewan: 'Mochi (Kucing)',
      status: StatusTagihan.terkirim,
      items: const [ItemTagihan('Pemeriksaan Umum', 75000), ItemTagihan('Obat Cacing', 40000)],
    ),
    Tagihan(
      nomor: 'INV-002',
      tanggal: DateTime(2026, 11, 10),
      pelangganId: 2,
      namaPemilik: 'Bu Sari Darma',
      namaHewan: 'Bruno (Anjing)',
      status: StatusTagihan.terlambat,
      items: const [ItemTagihan('Vaksin Rabies', 150000)],
    ),
    Tagihan(
      nomor: 'INV-001',
      tanggal: DateTime(2026, 11, 1),
      pelangganId: 3,
      namaPemilik: 'Pak Budi',
      namaHewan: 'Kiki (Kelinci)',
      status: StatusTagihan.lunas,
      items: const [ItemTagihan('Pemeriksaan Umum', 75000), ItemTagihan('Vaksin F4', 200000)],
    ),
  ];

  // READ
  List<Tagihan> ambilSemua() => List.unmodifiable(_data);

  Tagihan? cari(String nomor) => _data.where((t) => t.nomor == nomor).firstOrNull;

  // CREATE: nomor invoice dibuat otomatis (INV-004, INV-005, ...)
  Tagihan tambah({
    required int pelangganId,
    required String namaPemilik,
    required String namaHewan,
    required List<ItemTagihan> items,
  }) {
    final baru = Tagihan(
      nomor: _nomorBerikutnya(),
      tanggal: DateTime.now(),
      pelangganId: pelangganId,
      namaPemilik: namaPemilik,
      namaHewan: namaHewan,
      items: items,
      status: StatusTagihan.belumDikirim,
    );
    _data.insert(0, baru);
    return baru;
  }

  // UPDATE
  void ubahStatus(String nomor, String statusBaru) {
    final tagihan = cari(nomor);
    if (tagihan != null) tagihan.status = statusBaru;
  }

  String _nomorBerikutnya() {
    int terbesar = 0;
    for (final t in _data) {
      final angka = int.tryParse(t.nomor.replaceAll('INV-', '')) ?? 0;
      if (angka > terbesar) terbesar = angka;
    }
    return 'INV-${(terbesar + 1).toString().padLeft(3, '0')}';
  }
}
