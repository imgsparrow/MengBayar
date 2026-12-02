// MODEL: satu jadwal kunjungan pasien.
// Data pemilik & hewan disalin saat jadwal dibuat,
// sedangkan pelangganId menyimpan "siapa" pelanggannya.
class Kunjungan {
  final int id;
  final int pelangganId;
  final String namaPemilik;
  final String wa;
  final String hewan; // contoh: "Mochi (Kucing)"
  final DateTime tanggal;
  final String jam; // contoh: "09:00"
  final String keluhan;
  final String nomorInvoice; // kosong = belum ditagih

  const Kunjungan({
    required this.id,
    required this.pelangganId,
    required this.namaPemilik,
    required this.wa,
    required this.hewan,
    required this.tanggal,
    required this.jam,
    required this.keluhan,
    required this.nomorInvoice,
  });

  bool get sudahDitagih => nomorInvoice.isNotEmpty;

  Kunjungan copyWith({String? nomorInvoice}) {
    return Kunjungan(
      id: id,
      pelangganId: pelangganId,
      namaPemilik: namaPemilik,
      wa: wa,
      hewan: hewan,
      tanggal: tanggal,
      jam: jam,
      keluhan: keluhan,
      nomorInvoice: nomorInvoice ?? this.nomorInvoice,
    );
  }
}
