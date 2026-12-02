// MODEL: bentuk data seorang pelanggan (pemilik dan hewannya).
class Pelanggan {
  final int id;
  final String nama;
  final String wa;
  final String hewan;
  final String jenis;

  const Pelanggan({
    required this.id,
    required this.nama,
    required this.wa,
    required this.hewan,
    required this.jenis,
  });

  // Contoh hasil: "Mochi (Kucing)"
  String get labelHewan => '$hewan ($jenis)';
}
