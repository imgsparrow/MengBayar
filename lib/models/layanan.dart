// MODEL: satu layanan atau obat beserta tarifnya.
class Layanan {
  final int id;
  final String nama;
  final int harga;
  final String keterangan;

  const Layanan({
    required this.id,
    required this.nama,
    required this.harga,
    this.keterangan = '',
  });
}
