// MODEL: tagihan beserta isinya.
// Satu baris layanan di dalam tagihan.
// Nama & harga disalin, supaya kalau harga layanan berubah, tagihan yang sudah dibuat tidak ikut berubah.
class ItemTagihan {
  final String nama;
  final int harga;

  const ItemTagihan(this.nama, this.harga);
}

// Pilihan status ditulis di satu tempat supaya tidak salah ketik.
class StatusTagihan {
  static const belumDikirim = 'Belum dikirim';
  static const terkirim = 'Terkirim';
  static const lunas = 'Lunas';
  static const terlambat = 'Terlambat';
}

class Tagihan {
  final String nomor;
  final DateTime tanggal;
  final int pelangganId;
  final String namaPemilik;
  final String namaHewan;
  final List<ItemTagihan> items;
  String status;

  Tagihan({
    required this.nomor,
    required this.tanggal,
    required this.pelangganId,
    required this.namaPemilik,
    required this.namaHewan,
    required this.items,
    required this.status,
  });

  // Logika bisnis ada di Model: total = jumlah semua harga item.
  int get total => items.fold(0, (jumlah, item) => jumlah + item.harga);
}
