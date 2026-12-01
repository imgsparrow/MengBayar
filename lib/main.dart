import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

void main() {
  runApp(const AplikasiMengBayar());
}

// ============================================================================
// 1. WARNA APLIKASI (tinggal panggil namanya saja)
// ============================================================================
const warnaLatar = Color(0xFFFAF7F2); // krem lembut (latar belakang)
const warnaKartu = Color(0xFFFDFBF7); // putih gading (kartu)
const warnaGaris = Color(0xFF3D3832); // cokelat tua (garis & bayangan)
const warnaTeks = Color(0xFF2D2A26); // hitam lembut (tulisan utama)
const warnaAbu = Color(0xFF7D746B); // abu kecokelatan (tulisan kecil)
const warnaOranye = Color(0xFFE07A5F); // oranye terracotta (tombol utama)
const warnaKuning = Color(0xFFF2CC8F); // kuning mustard (sorotan)
const warnaHijauMuda = Color(0xFFDCEEE9); // hijau pastel
const warnaPinkMuda = Color(0xFFF4DCD6); // pink pastel
const warnaKremTua = Color(0xFFF3ECE1); // krem agak tua

// Pasangan warna untuk lingkaran huruf di daftar tagihan (latar, huruf)
const pasanganAvatar = [
  [warnaPinkMuda, Color(0xFFA24A35)],
  [Color(0xFFFAE5B8), Color(0xFF8A5A12)],
  [Color(0xFFD5EADF), Color(0xFF3F6B57)],
];

// ============================================================================
// 2. DATA SEMENTARA (disimpan dalam bentuk daftar sederhana)
//    Catatan: data hilang kalau aplikasi ditutup. Itu normal untuk tahap awal.
// ============================================================================
String namaDokter = 'drh. Annisa';
String namaKlinik = 'Assya Vet Care';
String emailDokter = 'annisa@klinik.com';

List<Map<String, dynamic>> dataPelanggan = [
  {'nama': 'Pak Nur Wahid', 'wa': '081234567890', 'hewan': 'Mochi', 'jenis': 'Kucing'},
  {'nama': 'Bu Sari Darma', 'wa': '081298765432', 'hewan': 'Bruno', 'jenis': 'Anjing'},
  {'nama': 'Pak Budi', 'wa': '085611112222', 'hewan': 'Kiki', 'jenis': 'Kelinci'},
];

List<Map<String, dynamic>> dataLayanan = [
  {'nama': 'Pemeriksaan Umum', 'harga': 75000},
  {'nama': 'Vaksin Rabies', 'harga': 150000},
  {'nama': 'Vaksin F4', 'harga': 200000},
  {'nama': 'Obat Cacing', 'harga': 40000},
];

List<Map<String, dynamic>> dataKunjungan = [
  {'jam': '09:00', 'pemilik': 'Pak Nur Wahid', 'wa': '081234567890', 'hewan': 'Mochi (Kucing)', 'invoice': 'INV-003'},
  {'jam': '10:30', 'pemilik': 'Bu Sari Darma', 'wa': '081298765432', 'hewan': 'Bruno (Anjing)', 'invoice': ''},
  {'jam': '14:00', 'pemilik': 'Pak Budi', 'wa': '085611112222', 'hewan': 'Kiki (Kelinci)', 'invoice': ''},
];

List<Map<String, dynamic>> dataTagihan = [
  {
    'nomor': 'INV-003',
    'tanggal': '20 Nov 2026',
    'pemilik': 'Pak Nur Wahid',
    'hewan': 'Mochi (Kucing)',
    'status': 'Terkirim',
    'items': [
      {'nama': 'Pemeriksaan Umum', 'harga': 75000},
      {'nama': 'Obat Cacing', 'harga': 40000},
    ],
  },
  {
    'nomor': 'INV-002',
    'tanggal': '10 Nov 2026',
    'pemilik': 'Bu Sari Darma',
    'hewan': 'Bruno (Anjing)',
    'status': 'Terlambat',
    'items': [
      {'nama': 'Vaksin Rabies', 'harga': 150000},
    ],
  },
  {
    'nomor': 'INV-001',
    'tanggal': '01 Nov 2026',
    'pemilik': 'Pak Budi',
    'hewan': 'Kiki (Kelinci)',
    'status': 'Lunas',
    'items': [
      {'nama': 'Pemeriksaan Umum', 'harga': 75000},
      {'nama': 'Vaksin F4', 'harga': 200000},
    ],
  },
];

// ============================================================================
// 3. FUNGSI-FUNGSI KECIL PEMBANTU
// ============================================================================

// Mengubah angka 150000 menjadi "Rp 150.000"
String keRupiah(int angka) {
  String teks = angka.toString();
  String hasil = '';
  for (int i = 0; i < teks.length; i++) {
    if (i > 0 && (teks.length - i) % 3 == 0) hasil += '.';
    hasil += teks[i];
  }
  return 'Rp $hasil';
}

// Menjumlahkan semua harga di dalam daftar layanan
int hitungTotal(List items) {
  int total = 0;
  for (final item in items) {
    total += item['harga'] as int;
  }
  return total;
}

// Tanggal hari ini, contoh: "25 Nov 2026"
String tanggalHariIni() {
  const bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  final sekarang = DateTime.now();
  final hari = sekarang.day.toString().padLeft(2, '0');
  return '$hari ${bulan[sekarang.month - 1]} ${sekarang.year}';
}

// Sapaan sesuai jam
String sapaanWaktu() {
  final jam = DateTime.now().hour;
  if (jam < 11) return 'Selamat pagi';
  if (jam < 15) return 'Selamat siang';
  if (jam < 18) return 'Selamat sore';
  return 'Selamat malam';
}

// Mengambil angka dari nomor invoice. "INV-003" jadi 3
int angkaDariInvoice(String nomor) {
  return int.tryParse(nomor.replaceAll('INV-', '')) ?? 0;
}

// Mencari tagihan berdasarkan nomornya
Map<String, dynamic>? cariTagihan(String nomor) {
  for (final t in dataTagihan) {
    if (t['nomor'] == nomor) return t;
  }
  return null;
}

// Menampilkan pesan kecil di bawah layar
void tampilkanPesan(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
}

// Membuat sesuatu bisa diklik DAN pointer mouse berubah jadi tangan telunjuk
Widget bisaDiklik({required VoidCallback saatDitekan, required Widget child}) {
  return MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: saatDitekan,
      child: child,
    ),
  );
}

// Supaya halaman bisa digeser pakai mouse / trackpad (bukan cuma layar sentuh)
class PenggulirMouse extends MaterialScrollBehavior {
  const PenggulirMouse();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

// ============================================================================
// 4. APLIKASI UTAMA
// ============================================================================
class AplikasiMengBayar extends StatelessWidget {
  const AplikasiMengBayar({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MengBayar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: warnaLatar,
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(seedColor: warnaOranye),
        // Perpindahan halaman: geser halus ke samping di semua perangkat
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          },
        ),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: warnaTeks,
              displayColor: warnaTeks,
            ),
        textSelectionTheme: const TextSelectionThemeData(cursorColor: warnaOranye),
        appBarTheme: const AppBarTheme(
          backgroundColor: warnaLatar,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: warnaTeks),
          titleTextStyle: TextStyle(
            fontFamily: 'Nunito',
            color: warnaTeks,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: warnaGaris,
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(
            fontFamily: 'Nunito',
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        ),
      ),
      scrollBehavior: const PenggulirMouse(),
      home: const HalamanLogin(),
    );
  }
}

// ============================================================================
// 5. KOTAK "BISA DIPENCET"
//    Dipakai oleh semua kartu & tombol. Saat ditekan:
//    - kalau ada bayangan: kotaknya turun masuk ke bayangan (seperti tombol asli)
//    - kalau tanpa bayangan: kotaknya mengecil sedikit
// ============================================================================
class KotakTekan extends StatefulWidget {
  final Widget child;
  final Color warna;
  final double lengkung;
  final EdgeInsets isiDalam;
  final EdgeInsets jarakLuar;
  final bool pakaiBayangan;
  final VoidCallback? saatDitekan; // kalau kosong, kotak tidak bereaksi

  const KotakTekan({
    super.key,
    required this.child,
    this.warna = warnaKartu,
    this.lengkung = 20,
    this.isiDalam = const EdgeInsets.all(14),
    this.jarakLuar = EdgeInsets.zero,
    this.pakaiBayangan = true,
    this.saatDitekan,
  });

  @override
  State<KotakTekan> createState() => _KotakTekanState();
}

class _KotakTekanState extends State<KotakTekan> {
  bool ditekan = false;

  void lepas() {
    if (mounted) setState(() => ditekan = false);
  }

  @override
  Widget build(BuildContext context) {
    final bisaDitekan = widget.saatDitekan != null;

    // Posisi kotak saat ditekan
    Matrix4 posisi = Matrix4.identity();
    if (ditekan) {
      posisi = widget.pakaiBayangan
          ? Matrix4.translationValues(2, 3, 0)
          : Matrix4.diagonal3Values(0.95, 0.95, 1);
    }

    // Bayangan keras ala kartun (hilang saat ditekan)
    List<BoxShadow> bayangan = [];
    if (widget.pakaiBayangan) {
      bayangan = [
        BoxShadow(
          color: warnaGaris,
          offset: ditekan ? Offset.zero : const Offset(2, 3),
          blurRadius: 0,
        ),
      ];
    }

    return MouseRegion(
      cursor: bisaDitekan ? SystemMouseCursors.click : MouseCursor.defer,
      child: Padding(
      padding: widget.jarakLuar,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: bisaDitekan ? (_) => setState(() => ditekan = true) : null,
        onTapUp: bisaDitekan
            ? (_) => Future.delayed(const Duration(milliseconds: 110), lepas)
            : null,
        onTapCancel: bisaDitekan ? lepas : null,
        onTap: widget.saatDitekan,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          transform: posisi,
          transformAlignment: Alignment.center,
          padding: widget.isiDalam,
          decoration: BoxDecoration(
            color: widget.warna,
            borderRadius: BorderRadius.circular(widget.lengkung),
            border: Border.all(color: warnaGaris, width: 1.5),
            boxShadow: bayangan,
          ),
          child: widget.child,
        ),
      ),
      ),
    );
  }
}

// Efek "mengecil sedikit" saat ditekan. Dipakai untuk menu bawah.
class EfekMengecil extends StatefulWidget {
  final Widget child;
  final VoidCallback saatDitekan;
  const EfekMengecil({super.key, required this.child, required this.saatDitekan});

  @override
  State<EfekMengecil> createState() => _EfekMengecilState();
}

class _EfekMengecilState extends State<EfekMengecil> {
  bool ditekan = false;

  void lepas() {
    if (mounted) setState(() => ditekan = false);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => ditekan = true),
        onTapUp: (_) => Future.delayed(const Duration(milliseconds: 100), lepas),
        onTapCancel: lepas,
        onTap: widget.saatDitekan,
        child: AnimatedScale(
          scale: ditekan ? 0.86 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

// ============================================================================
// 6. KOMPONEN YANG DIPAKAI BERULANG
// ============================================================================

// Kartu dengan garis tebal & bayangan
Widget kartuLucu({
  required Widget isi,
  Color warna = warnaKartu,
  VoidCallback? saatDitekan,
}) {
  return KotakTekan(
    warna: warna,
    saatDitekan: saatDitekan,
    jarakLuar: const EdgeInsets.only(bottom: 12),
    child: isi,
  );
}

// Logo paw. Kalau bergoyang = true, telapaknya melambai pelan.
class LogoPaw extends StatefulWidget {
  final double ukuran;
  final bool bergoyang;
  final Color warna;
  const LogoPaw({
    super.key,
    this.ukuran = 54,
    this.bergoyang = true,
    this.warna = const Color(0xFFFFA000),
  });

  @override
  State<LogoPaw> createState() => _LogoPawState();
}

class _LogoPawState extends State<LogoPaw> with SingleTickerProviderStateMixin {
  late final AnimationController pengendali;
  late final Animation<double> sudut;

  @override
  void initState() {
    super.initState();
    pengendali = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    // Miring kiri 0.12 radian (+- 7 derajat) sampai miring kanan 0.12
    sudut = Tween<double>(begin: -0.12, end: 0.12).animate(
      CurvedAnimation(parent: pengendali, curve: Curves.easeInOut),
    );
    if (widget.bergoyang) {
      pengendali.repeat(reverse: true); // bolak-balik terus
    }
  }

  @override
  void dispose() {
    pengendali.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gambarPaw = Image.asset(
      'assets/images/Aset_paw.png',
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.pets_rounded, color: warnaTeks, size: widget.ukuran * 0.5),
    );

    Widget isi = gambarPaw;
    if (widget.bergoyang) {
      // Telapak berputar dengan titik putar di bagian bawah (seperti pergelangan)
      isi = AnimatedBuilder(
        animation: sudut,
        builder: (context, child) => Transform.rotate(
          angle: sudut.value,
          alignment: Alignment.bottomCenter,
          child: child,
        ),
        child: gambarPaw,
      );
    }

    // RepaintBoundary: gerakan paw digambar sendiri, tidak membebani seluruh halaman
    return RepaintBoundary(
      child: Container(
      width: widget.ukuran,
      height: widget.ukuran,
      padding: EdgeInsets.all(widget.ukuran * 0.16),
      decoration: BoxDecoration(
        color: widget.warna,
        shape: BoxShape.circle,
        border: Border.all(color: warnaGaris, width: 1.6),
        boxShadow: const [
          BoxShadow(color: warnaGaris, offset: Offset(2, 2.5), blurRadius: 0),
        ],
      ),
      child: isi,
      ),
    );
  }
}

// Label kecil berwarna untuk status tagihan
Widget labelStatus(String status) {
  Color warna = const Color(0xFF5A8F9E); // biru untuk Terkirim
  if (status == 'Terlambat') warna = const Color(0xFFD66853);
  if (status == 'Lunas') warna = const Color(0xFF5B9A7D);
  if (status == 'Belum ditagih' || status == 'Belum dikirim') {
    warna = const Color(0xFFD98236);
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: warna.withAlpha(46),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: warna, width: 1),
    ),
    child: Text(
      status,
      style: TextStyle(color: warna, fontSize: 11, fontWeight: FontWeight.w800),
    ),
  );
}

// Gaya kotak isian (TextField)
InputDecoration gayaKotakInput(String petunjuk, {IconData? ikon}) {
  return InputDecoration(
    hintText: petunjuk,
    hintStyle: const TextStyle(color: warnaAbu, fontSize: 13.5, fontWeight: FontWeight.w600),
    prefixIcon: ikon != null ? Icon(ikon, color: warnaTeks) : null,
    filled: true,
    fillColor: warnaKartu,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: warnaGaris, width: 1.4),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: warnaOranye, width: 1.8),
    ),
  );
}

// Tulisan judul kecil di atas kotak isian
Widget judulIsian(String teks) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(teks, style: const TextStyle(fontWeight: FontWeight.w800)),
  );
}

// Tombol oranye lebar
Widget tombolUtama(String teks, VoidCallback saatDitekan) {
  return SizedBox(
    width: double.infinity,
    child: KotakTekan(
      warna: warnaOranye,
      lengkung: 16,
      pakaiBayangan: false,
      isiDalam: const EdgeInsets.symmetric(vertical: 14),
      saatDitekan: saatDitekan,
      child: Center(
        child: Text(
          teks,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    ),
  );
}

// Tombol putih lebar (garis cokelat)
Widget tombolPutih(String teks, VoidCallback saatDitekan, {Widget? ikon}) {
  return SizedBox(
    width: double.infinity,
    child: KotakTekan(
      warna: warnaKartu,
      lengkung: 16,
      pakaiBayangan: false,
      isiDalam: const EdgeInsets.symmetric(vertical: 13),
      saatDitekan: saatDitekan,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[ikon, const SizedBox(width: 10)],
            Text(
              teks,
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    ),
  );
}

// Tombol kecil di dalam kartu (oranye atau putih)
Widget tombolKecil(String teks, VoidCallback saatDitekan, {bool oranye = true}) {
  return KotakTekan(
    warna: oranye ? warnaOranye : warnaKartu,
    lengkung: 20,
    pakaiBayangan: false,
    isiDalam: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    saatDitekan: saatDitekan,
    child: Text(
      teks,
      style: TextStyle(
        color: oranye ? Colors.white : warnaTeks,
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

// Tombol oranye yang melayang di pojok kanan bawah
Widget tombolMelayang(String teks, VoidCallback saatDitekan) {
  return KotakTekan(
    warna: warnaOranye,
    lengkung: 22,
    isiDalam: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
    saatDitekan: saatDitekan,
    child: Text(
      teks,
      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
    ),
  );
}

// Menu titik tiga (isinya cuma "Hapus")
Widget menuTitikTiga(VoidCallback saatHapus) {
  return PopupMenuButton<String>(
    icon: const Icon(Icons.more_vert_rounded, color: warnaTeks),
    color: warnaKartu,
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: warnaGaris, width: 1.2),
    ),
    onSelected: (_) => saatHapus(),
    itemBuilder: (context) => const [
      PopupMenuItem<String>(
        value: 'hapus',
        child: Text('Hapus', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    ],
  );
}

// Huruf G Google dengan 4 warna
Widget logoGoogle() {
  return ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (area) => const SweepGradient(
      colors: [
        Color(0xFF4285F4), // biru
        Color(0xFF4285F4),
        Color(0xFF34A853), // hijau
        Color(0xFF34A853),
        Color(0xFFFBBC05), // kuning
        Color(0xFFFBBC05),
        Color(0xFFEA4335), // merah
        Color(0xFFEA4335),
        Color(0xFF4285F4),
      ],
      stops: [0.0, 0.12, 0.14, 0.38, 0.40, 0.60, 0.62, 0.93, 0.95],
    ).createShader(area),
    child: const Text(
      'G',
      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white),
    ),
  );
}

// Kotak pilihan pelanggan (dipakai di Tambah Kunjungan & Buat Tagihan)
Widget kotakPilihPelanggan(
  Map<String, dynamic>? terpilih,
  ValueChanged<Map<String, dynamic>> saatGanti,
) {
  if (dataPelanggan.isEmpty) {
    return kartuLucu(
      isi: const Text(
        'Belum ada pelanggan. Tambah dulu di menu Pelanggan ya.',
        style: TextStyle(color: warnaAbu, fontWeight: FontWeight.w600),
      ),
    );
  }
  return kartuLucu(
    isi: DropdownButtonHideUnderline(
      child: DropdownButton<Map<String, dynamic>>(
        value: terpilih,
        isExpanded: true,
        dropdownColor: warnaKartu,
        borderRadius: BorderRadius.circular(16),
        items: dataPelanggan.map((p) {
          final huruf = (p['hewan'] as String).isEmpty ? '?' : (p['hewan'] as String)[0];
          return DropdownMenuItem<Map<String, dynamic>>(
            value: p,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: warnaPinkMuda,
                  child: Text(huruf, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${p['nama']} • ${p['hewan']} (${p['jenis']})',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (nilai) {
          if (nilai != null) saatGanti(nilai);
        },
      ),
    ),
  );
}

// ============================================================================
// 7. HALAMAN LOGIN & DAFTAR
// ============================================================================
class HalamanLogin extends StatelessWidget {
  const HalamanLogin({super.key});

  @override
  Widget build(BuildContext context) {
    void masukKeBeranda() {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MenuUtama()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const LogoPaw(ukuran: 96),
                const SizedBox(height: 18),
                const Text(
                  'MengBayar',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tagihan customermu hari ini!',
                  style: TextStyle(fontSize: 13.5, color: warnaAbu, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 30),
                TextField(decoration: gayaKotakInput('Email', ikon: Icons.mail_outline_rounded)),
                const SizedBox(height: 14),
                TextField(
                  obscureText: true,
                  decoration: gayaKotakInput('Kata sandi', ikon: Icons.lock_outline_rounded),
                ),
                const SizedBox(height: 24),
                tombolUtama('Masuk', masukKeBeranda),
                const SizedBox(height: 12),
                tombolPutih('Masuk dengan Google', masukKeBeranda, ikon: logoGoogle()),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Belum punya akun? ',
                      style: TextStyle(color: warnaAbu, fontWeight: FontWeight.w700),
                    ),
                    bisaDiklik(
                      saatDitekan: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HalamanDaftar()),
                      ),
                      child: const Text(
                        'Daftar yuk!',
                        style: TextStyle(color: warnaOranye, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});

  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  final kotakNama = TextEditingController();
  final kotakKlinik = TextEditingController();
  final kotakEmail = TextEditingController();
  final kotakSandi = TextEditingController();
  final kotakSandiUlang = TextEditingController();

  @override
  void dispose() {
    kotakNama.dispose();
    kotakKlinik.dispose();
    kotakEmail.dispose();
    kotakSandi.dispose();
    kotakSandiUlang.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Buat Akun 🐾', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const Text(
              'Mulai rapikan tagihan anabul dalam 1 menit',
              style: TextStyle(color: warnaAbu, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            judulIsian('Nama Lengkap'),
            TextField(controller: kotakNama, decoration: gayaKotakInput('Contoh: Annisa')),
            const SizedBox(height: 14),
            judulIsian('Nama Klinik'),
            TextField(controller: kotakKlinik, decoration: gayaKotakInput('Contoh: Assya Vet Care')),
            const SizedBox(height: 14),
            judulIsian('Email'),
            TextField(
              controller: kotakEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: gayaKotakInput('annisa@klinik.com'),
            ),
            const SizedBox(height: 14),
            judulIsian('Kata Sandi'),
            TextField(
              controller: kotakSandi,
              obscureText: true,
              decoration: gayaKotakInput('Minimal 8 karakter'),
            ),
            const SizedBox(height: 14),
            judulIsian('Ulangi Kata Sandi'),
            TextField(
              controller: kotakSandiUlang,
              obscureText: true,
              decoration: gayaKotakInput('Ketik ulang kata sandi'),
            ),
            const SizedBox(height: 26),
            tombolUtama('Daftar Sekarang', () {
              if (kotakNama.text.isNotEmpty) namaDokter = 'drh. ${kotakNama.text}';
              if (kotakKlinik.text.isNotEmpty) namaKlinik = kotakKlinik.text;
              if (kotakEmail.text.isNotEmpty) emailDokter = kotakEmail.text;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const MenuUtama()),
                (route) => false,
              );
            }),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Sudah punya akun? ',
                  style: TextStyle(color: warnaAbu, fontWeight: FontWeight.w700),
                ),
                bisaDiklik(
                  saatDitekan: () => Navigator.pop(context),
                  child: const Text(
                    'Masuk',
                    style: TextStyle(color: warnaOranye, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 8. MENU UTAMA + 6 TOMBOL BAWAH (SUDAH DIRAPIKAN)
//
//    Kenapa sekarang rapi?
//    - Setiap tombol dapat lebar SAMA (pakai Expanded)
//    - Lingkaran kuning ukurannya TETAP (52 x 30), tidak tergantung ikon
//    - Tulisan otomatis mengecil kalau kepanjangan (FittedBox), jadi tidak turun baris
//    - Ikon dan tulisan dipusatkan, tinggi semua tombol sama
// ============================================================================
class MenuUtama extends StatefulWidget {
  const MenuUtama({super.key});

  @override
  State<MenuUtama> createState() => _MenuUtamaState();
}

class _MenuUtamaState extends State<MenuUtama> {
  int tabAktif = 0;

  // Daftar 6 menu bawah
  final daftarMenuBawah = const [
    {'ikon': Icons.home_rounded, 'label': 'Beranda'},
    {'ikon': Icons.calendar_today_rounded, 'label': 'Kunjungan'},
    {'ikon': Icons.group_rounded, 'label': 'Pelanggan'},
    {'ikon': Icons.medical_services_rounded, 'label': 'Layanan'},
    {'ikon': Icons.receipt_long_rounded, 'label': 'Tagihan'},
    {'ikon': Icons.person_rounded, 'label': 'Profil'},
  ];

  void gantiTab(int nomorTab) {
    setState(() => tabAktif = nomorTab);
  }

  // Satu tombol menu bawah
  Widget tombolMenu(int index) {
    final sedangAktif = tabAktif == index;
    final ikon = daftarMenuBawah[index]['ikon'] as IconData;
    final label = daftarMenuBawah[index]['label'] as String;

    return Expanded(
      child: EfekMengecil(
        saatDitekan: () => gantiTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lingkaran kuning (ukuran tetap)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 52,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sedangAktif ? warnaKuning : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: AnimatedScale(
                scale: sedangAktif ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 220),
                child: Icon(ikon, size: 21, color: sedangAktif ? warnaTeks : warnaAbu),
              ),
            ),
            const SizedBox(height: 3),
            // Tulisan (otomatis mengecil kalau tidak muat)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: sedangAktif ? FontWeight.w800 : FontWeight.w700,
                    color: sedangAktif ? warnaTeks : warnaAbu,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Daftar 6 halaman utama
    final daftarHalaman = [
      HalamanBeranda(pindahKeTab: gantiTab),
      HalamanKunjungan(perbaruiLayar: () => setState(() {})),
      HalamanPelanggan(perbaruiLayar: () => setState(() {})),
      HalamanLayanan(perbaruiLayar: () => setState(() {})),
      HalamanTagihan(perbaruiLayar: () => setState(() {})),
      const HalamanProfil(),
    ];

    return Scaffold(
      // Pindah tab dengan efek pudar halus (fade)
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: KeyedSubtree(
          key: ValueKey(tabAktif),
          child: daftarHalaman[tabAktif],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: warnaKartu,
          border: Border(top: BorderSide(color: warnaGaris, width: 1.4)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(daftarMenuBawah.length, tombolMenu),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 9. TAB 1: BERANDA
// ============================================================================
class HalamanBeranda extends StatefulWidget {
  final Function(int) pindahKeTab;
  const HalamanBeranda({super.key, required this.pindahKeTab});

  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends State<HalamanBeranda> {
  Future<void> bukaBuatTagihan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HalamanBuatTagihan()),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final belumDitagih = dataKunjungan.where((k) => k['invoice'] == '').length;
    final belumKirim = dataTagihan.where((t) => t['status'] == 'Belum dikirim').length;
    final terkirim = dataTagihan.where((t) => t['status'] == 'Terkirim').length;
    final terlambat = dataTagihan.where((t) => t['status'] == 'Terlambat').length;

    final judulPengingat = belumDitagih > 0
        ? 'Ada $belumDitagih anabul belum ditagih nih!'
        : 'Semua anabul sudah ditagih. Mantap! 🎉';
    final anakPengingat = belumDitagih > 0
        ? 'Ketuk untuk buat tagihannya sekarang'
        : 'Tidak ada tagihan yang tertunda';

    return Scaffold(
      appBar: AppBar(title: const Text('MengBayar 🐾')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          // Sapaan + logo paw
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${sapaanWaktu()}, 👋',
                      style: const TextStyle(color: warnaAbu, fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '$namaDokter!',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const LogoPaw(ukuran: 56),
            ],
          ),
          const SizedBox(height: 18),

          // Kartu pengingat kuning
          kartuLucu(
            warna: warnaKuning,
            saatDitekan: () => widget.pindahKeTab(1),
            isi: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: warnaKartu,
                  child: Icon(Icons.notifications_active_rounded, color: warnaOranye),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        judulPengingat,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                      Text(anakPengingat, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),

          // 3 kotak ringkasan
          Row(
            children: [
              Expanded(
                child: _kotakAngka('Belum dikirim', belumKirim, warnaKremTua,
                    Icons.radio_button_unchecked_rounded, warnaTeks),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kotakAngka('Terkirim', terkirim, warnaHijauMuda,
                    Icons.send_rounded, const Color(0xFF5B9A7D)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kotakAngka('Terlambat', terlambat, warnaPinkMuda,
                    Icons.change_history_rounded, const Color(0xFFD66853)),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Judul "Tagihan terbaru"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tagihan terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              bisaDiklik(
                saatDitekan: () => widget.pindahKeTab(4),
                child: const Text(
                  'Lihat semua',
                  style: TextStyle(color: warnaOranye, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2 tagihan terbaru
          ...dataTagihan.take(2).map(
                (t) => kartuTagihan(context, t, saatKembali: () => setState(() {})),
              ),
        ],
      ),
      floatingActionButton: tombolMelayang('🧾 Buat Tagihan', bukaBuatTagihan),
    );
  }

  Widget _kotakAngka(String judul, int jumlah, Color warnaKotak, IconData ikon, Color warnaIkon) {
    return kartuLucu(
      warna: warnaKotak,
      isi: Column(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(ikon, size: 18, color: warnaIkon),
          ),
          const SizedBox(height: 6),
          Text('$jumlah', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

// Kartu satu tagihan (dipakai di Beranda & Tagihan)
Widget kartuTagihan(BuildContext context, Map<String, dynamic> tagihan, {VoidCallback? saatKembali}) {
  final totalHarga = hitungTotal(tagihan['items'] as List);
  final namaHewan = tagihan['hewan'] as String;
  final huruf = namaHewan.isEmpty ? '?' : namaHewan[0];
  final warnaPilihan = pasanganAvatar[angkaDariInvoice(tagihan['nomor'] as String) % 3];

  return kartuLucu(
    saatDitekan: () async {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HalamanDetailInvoice(tagihan: tagihan)),
      );
      if (saatKembali != null) saatKembali();
    },
    isi: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: warnaPilihan[0],
            shape: BoxShape.circle,
            border: Border.all(color: warnaGaris, width: 1.4),
          ),
          child: Text(
            huruf,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: warnaPilihan[1]),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${tagihan['pemilik']} • ${namaHewan.split(' ')[0]}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              Text(
                '${tagihan['nomor']} • ${tagihan['tanggal']}',
                style: const TextStyle(color: warnaAbu, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(keRupiah(totalHarga), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
            const SizedBox(height: 4),
            labelStatus(tagihan['status'] as String),
          ],
        ),
      ],
    ),
  );
}

// ============================================================================
// 10. TAB 2: KUNJUNGAN & TAMBAH KUNJUNGAN
// ============================================================================
class HalamanKunjungan extends StatelessWidget {
  final VoidCallback perbaruiLayar;
  const HalamanKunjungan({super.key, required this.perbaruiLayar});

  @override
  Widget build(BuildContext context) {
    final jumlahBelum = dataKunjungan.where((k) => k['invoice'] == '').length;
    final jumlahSudah = dataKunjungan.length - jumlahBelum;

    return Scaffold(
      appBar: AppBar(title: const Text('Kunjungan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          Text(
            'Jadwal hari ini • ${tanggalHariIni()}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          Text(
            '$jumlahBelum belum ditagih • $jumlahSudah sudah ditagih',
            style: const TextStyle(color: warnaAbu, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          ...dataKunjungan.map((k) {
            final nomorInvoice = k['invoice'] as String;
            final sudahDitagih = nomorInvoice.isNotEmpty;
            final tagihan = sudahDitagih ? cariTagihan(nomorInvoice) : null;
            final statusTampil = tagihan != null ? tagihan['status'] as String : 'Belum ditagih';

            return kartuLucu(
              isi: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: warnaKuning,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: warnaGaris, width: 1.3),
                        ),
                        child: Text(k['jam'], style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(k['hewan'], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            Text(
                              '${k['pemilik']} • ${k['wa']}',
                              style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      menuTitikTiga(() {
                        dataKunjungan.remove(k);
                        perbaruiLayar();
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      labelStatus(statusTampil),
                      sudahDitagih
                          ? tombolKecil('Lihat $nomorInvoice', () async {
                              if (tagihan == null) return;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HalamanDetailInvoice(tagihan: tagihan),
                                ),
                              );
                              perbaruiLayar();
                            }, oranye: false)
                          : tombolKecil('🧾 Buat Tagihan', () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HalamanBuatTagihan(kunjungan: k),
                                ),
                              );
                              perbaruiLayar();
                            }),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
      floatingActionButton: tombolMelayang('+ Kunjungan', () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HalamanTambahKunjungan()),
        );
        perbaruiLayar();
      }),
    );
  }
}

class HalamanTambahKunjungan extends StatefulWidget {
  const HalamanTambahKunjungan({super.key});

  @override
  State<HalamanTambahKunjungan> createState() => _HalamanTambahKunjunganState();
}

class _HalamanTambahKunjunganState extends State<HalamanTambahKunjungan> {
  Map<String, dynamic>? pelangganTerpilih = dataPelanggan.isEmpty ? null : dataPelanggan.first;
  final kotakTanggal = TextEditingController(text: tanggalHariIni());
  final kotakJam = TextEditingController(text: '10:30');
  final kotakKeluhan = TextEditingController();

  @override
  void dispose() {
    kotakTanggal.dispose();
    kotakJam.dispose();
    kotakKeluhan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Kunjungan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulIsian('Pemilik & Anabul'),
            kotakPilihPelanggan(pelangganTerpilih, (nilai) => setState(() => pelangganTerpilih = nilai)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      judulIsian('Tanggal'),
                      TextField(controller: kotakTanggal, decoration: gayaKotakInput('25 Nov 2026')),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      judulIsian('Jam'),
                      TextField(controller: kotakJam, decoration: gayaKotakInput('10:30')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            judulIsian('Keluhan / Rencana Tindakan'),
            TextField(
              controller: kotakKeluhan,
              maxLines: 3,
              decoration: gayaKotakInput('Contoh: Vaksin tahunan & cek kulit...'),
            ),
            const SizedBox(height: 28),
            tombolUtama('✓  Simpan Jadwal Kunjungan', () {
              final pelanggan = pelangganTerpilih;
              if (pelanggan == null) {
                tampilkanPesan(context, 'Tambah pelanggan dulu ya');
                return;
              }
              dataKunjungan.add({
                'jam': kotakJam.text,
                'pemilik': pelanggan['nama'],
                'wa': pelanggan['wa'],
                'hewan': '${pelanggan['hewan']} (${pelanggan['jenis']})',
                'keluhan': kotakKeluhan.text,
                'invoice': '',
              });
              // Urutkan berdasarkan jam
              dataKunjungan.sort((a, b) => (a['jam'] as String).compareTo(b['jam'] as String));
              Navigator.pop(context);
            }),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 11. TAB 3: PELANGGAN & TAMBAH PELANGGAN
// ============================================================================
class HalamanPelanggan extends StatelessWidget {
  final VoidCallback perbaruiLayar;
  const HalamanPelanggan({super.key, required this.perbaruiLayar});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pelanggan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: dataPelanggan.map((p) {
          return kartuLucu(
            isi: Row(
              children: [
                const LogoPaw(ukuran: 46, bergoyang: false, warna: Color(0xFFFFB84D)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p['nama'], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(
                        '${p['hewan']} (${p['jenis']}) • ${p['wa']}',
                        style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                menuTitikTiga(() {
                  dataPelanggan.remove(p);
                  perbaruiLayar();
                }),
              ],
            ),
          );
        }).toList(),
      ),
      floatingActionButton: tombolMelayang('+ Pelanggan', () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HalamanTambahPelanggan()),
        );
        perbaruiLayar();
      }),
    );
  }
}

class HalamanTambahPelanggan extends StatefulWidget {
  const HalamanTambahPelanggan({super.key});

  @override
  State<HalamanTambahPelanggan> createState() => _HalamanTambahPelangganState();
}

class _HalamanTambahPelangganState extends State<HalamanTambahPelanggan> {
  final kotakNama = TextEditingController();
  final kotakWa = TextEditingController();
  final kotakHewan = TextEditingController();
  final kotakJenisManual = TextEditingController();

  String jenisTerpilih = 'Kucing';
  final pilihanJenis = ['Kucing', 'Anjing', 'Kelinci', 'Lainnya (Tulis manual)'];

  @override
  void dispose() {
    kotakNama.dispose();
    kotakWa.dispose();
    kotakHewan.dispose();
    kotakJenisManual.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pilihLainnya = jenisTerpilih == 'Lainnya (Tulis manual)';

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pelanggan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulIsian('Nama Pemilik'),
            TextField(controller: kotakNama, decoration: gayaKotakInput('Contoh: Mr. Y / Bu Sari')),
            const SizedBox(height: 14),
            judulIsian('Nomor WhatsApp'),
            TextField(
              controller: kotakWa,
              keyboardType: TextInputType.phone,
              decoration: gayaKotakInput('081234567890'),
            ),
            const SizedBox(height: 14),
            judulIsian('Nama Anabul'),
            TextField(controller: kotakHewan, decoration: gayaKotakInput('Contoh: Mochi')),
            const SizedBox(height: 14),
            judulIsian('Jenis Hewan'),
            kartuLucu(
              isi: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: jenisTerpilih,
                  isExpanded: true,
                  dropdownColor: warnaKartu,
                  borderRadius: BorderRadius.circular(16),
                  items: pilihanJenis.map((j) {
                    return DropdownMenuItem<String>(
                      value: j,
                      child: Text(j, style: const TextStyle(fontWeight: FontWeight.w700)),
                    );
                  }).toList(),
                  onChanged: (nilai) => setState(() => jenisTerpilih = nilai!),
                ),
              ),
            ),

            // Kolom tambahan muncul kalau memilih "Lainnya"
            if (pilihLainnya) ...[
              judulIsian('Tulis Jenis Hewan'),
              TextField(
                controller: kotakJenisManual,
                decoration: gayaKotakInput('Contoh: Hamster / Sugar Glider / Kura-kura'),
              ),
              const SizedBox(height: 14),
            ],

            const SizedBox(height: 16),
            tombolUtama('✓  Simpan Data Pelanggan', () {
              final jenisFinal = pilihLainnya ? kotakJenisManual.text : jenisTerpilih;
              if (kotakNama.text.isEmpty || kotakHewan.text.isEmpty) {
                tampilkanPesan(context, 'Nama pemilik dan nama anabul wajib diisi ya');
                return;
              }
              dataPelanggan.add({
                'nama': kotakNama.text,
                'wa': kotakWa.text,
                'hewan': kotakHewan.text,
                'jenis': jenisFinal.isEmpty ? 'Hewan' : jenisFinal,
              });
              Navigator.pop(context);
            }),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 12. TAB 4: LAYANAN & TAMBAH LAYANAN
// ============================================================================
class HalamanLayanan extends StatelessWidget {
  final VoidCallback perbaruiLayar;
  const HalamanLayanan({super.key, required this.perbaruiLayar});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Layanan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: dataLayanan.map((l) {
          return kartuLucu(
            isi: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: warnaHijauMuda,
                  child: Icon(Icons.medical_services_rounded, color: warnaTeks, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l['nama'], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                ),
                Text(keRupiah(l['harga']), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                menuTitikTiga(() {
                  dataLayanan.remove(l);
                  perbaruiLayar();
                }),
              ],
            ),
          );
        }).toList(),
      ),
      floatingActionButton: tombolMelayang('+ Layanan', () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HalamanTambahLayanan()),
        );
        perbaruiLayar();
      }),
    );
  }
}

class HalamanTambahLayanan extends StatefulWidget {
  const HalamanTambahLayanan({super.key});

  @override
  State<HalamanTambahLayanan> createState() => _HalamanTambahLayananState();
}

class _HalamanTambahLayananState extends State<HalamanTambahLayanan> {
  final kotakNama = TextEditingController();
  final kotakHarga = TextEditingController();
  final kotakKeterangan = TextEditingController();

  @override
  void dispose() {
    kotakNama.dispose();
    kotakHarga.dispose();
    kotakKeterangan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Layanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulIsian('Nama Layanan / Obat'),
            TextField(
              controller: kotakNama,
              decoration: gayaKotakInput('Contoh: Vaksin F4 / Grooming Jamur'),
            ),
            const SizedBox(height: 14),
            judulIsian('Tarif Layanan'),
            TextField(
              controller: kotakHarga,
              keyboardType: TextInputType.number,
              decoration: gayaKotakInput('Rp 150.000'),
            ),
            const SizedBox(height: 14),
            judulIsian('Keterangan (Opsional)'),
            TextField(
              controller: kotakKeterangan,
              maxLines: 3,
              decoration: gayaKotakInput('Catatan singkat yang tampil di struk...'),
            ),
            const SizedBox(height: 28),
            tombolUtama('✓  Simpan Layanan', () {
              // Ambil angkanya saja. "150.000" jadi 150000
              final harga = int.tryParse(kotakHarga.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
              if (kotakNama.text.isEmpty || harga <= 0) {
                tampilkanPesan(context, 'Nama layanan dan tarifnya wajib diisi ya');
                return;
              }
              dataLayanan.add({
                'nama': kotakNama.text,
                'harga': harga,
                'keterangan': kotakKeterangan.text,
              });
              Navigator.pop(context);
            }),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 13. TAB 5: TAGIHAN, BUAT TAGIHAN & DETAIL INVOICE
// ============================================================================
class HalamanTagihan extends StatefulWidget {
  final VoidCallback perbaruiLayar;
  const HalamanTagihan({super.key, required this.perbaruiLayar});

  @override
  State<HalamanTagihan> createState() => _HalamanTagihanState();
}

class _HalamanTagihanState extends State<HalamanTagihan> {
  String filterStatus = 'Semua';
  final daftarFilter = ['Semua', 'Belum dikirim', 'Terkirim', 'Lunas', 'Terlambat'];

  @override
  Widget build(BuildContext context) {
    final tagihanTampil = filterStatus == 'Semua'
        ? dataTagihan
        : dataTagihan.where((t) => t['status'] == filterStatus).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan')),
      body: Column(
        children: [
          // Baris tombol filter (bisa digeser ke samping)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(
              children: daftarFilter.map((f) {
                final aktif = filterStatus == f;
                return KotakTekan(
                  warna: aktif ? warnaKuning : warnaKartu,
                  lengkung: 22,
                  pakaiBayangan: false,
                  jarakLuar: const EdgeInsets.only(right: 8),
                  isiDalam: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  saatDitekan: () => setState(() => filterStatus = f),
                  child: Text(
                    aktif ? '✓ $f' : f,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: tagihanTampil
                  .map((t) => kartuTagihan(context, t, saatKembali: () => setState(() {})))
                  .toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: tombolMelayang('🧾 Buat Tagihan', () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HalamanBuatTagihan()),
        );
        if (mounted) setState(() {});
      }),
    );
  }
}

class HalamanBuatTagihan extends StatefulWidget {
  // Kalau dibuka dari halaman Kunjungan, data kunjungannya dikirim ke sini
  final Map<String, dynamic>? kunjungan;
  const HalamanBuatTagihan({super.key, this.kunjungan});

  @override
  State<HalamanBuatTagihan> createState() => _HalamanBuatTagihanState();
}

class _HalamanBuatTagihanState extends State<HalamanBuatTagihan> {
  Map<String, dynamic>? pelangganTerpilih;
  List<Map<String, dynamic>> layananDipilih = [];

  @override
  void initState() {
    super.initState();
    if (dataPelanggan.isNotEmpty) {
      pelangganTerpilih = dataPelanggan.first;
      // Kalau dari Kunjungan, langsung pilih pelanggan yang sesuai
      final k = widget.kunjungan;
      if (k != null) {
        for (final p in dataPelanggan) {
          final namaHewan = '${p['hewan']} (${p['jenis']})';
          if (p['nama'] == k['pemilik'] && namaHewan == k['hewan']) {
            pelangganTerpilih = p;
          }
        }
      }
    }
    if (dataLayanan.isNotEmpty) layananDipilih = [dataLayanan.first];
  }

  void ubahCentang(Map<String, dynamic> layanan) {
    setState(() {
      if (layananDipilih.contains(layanan)) {
        layananDipilih.remove(layanan);
      } else {
        layananDipilih.add(layanan);
      }
    });
  }

  // Membuat nomor invoice berikutnya. Contoh: INV-004
  String buatNomorBaru() {
    int terbesar = 0;
    for (final t in dataTagihan) {
      final angka = angkaDariInvoice(t['nomor'] as String);
      if (angka > terbesar) terbesar = angka;
    }
    return 'INV-${(terbesar + 1).toString().padLeft(3, '0')}';
  }

  void simpanTagihan() {
    final pelanggan = pelangganTerpilih;
    if (pelanggan == null) {
      tampilkanPesan(context, 'Tambah pelanggan dulu ya');
      return;
    }
    if (layananDipilih.isEmpty) {
      tampilkanPesan(context, 'Pilih minimal 1 layanan ya');
      return;
    }

    final nomorBaru = buatNomorBaru();
    dataTagihan.insert(0, {
      'nomor': nomorBaru,
      'tanggal': tanggalHariIni(),
      'pemilik': pelanggan['nama'],
      'hewan': '${pelanggan['hewan']} (${pelanggan['jenis']})',
      'status': 'Belum dikirim',
      'items': layananDipilih.map((l) => {'nama': l['nama'], 'harga': l['harga']}).toList(),
    });

    // Tandai kunjungan ini sudah punya tagihan
    final k = widget.kunjungan;
    if (k != null) k['invoice'] = nomorBaru;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final total = hitungTotal(layananDipilih);

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Tagihan')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('1. Pilih pelanggan', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                kotakPilihPelanggan(pelangganTerpilih, (nilai) => setState(() => pelangganTerpilih = nilai)),
                const SizedBox(height: 6),
                const Text('2. Pilih layanan', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...dataLayanan.map((l) {
                  final dicentang = layananDipilih.contains(l);
                  return kartuLucu(
                    saatDitekan: () => ubahCentang(l),
                    isi: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l['nama'], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                              Text(
                                keRupiah(l['harga']),
                                style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        Checkbox(
                          value: dicentang,
                          activeColor: warnaOranye,
                          side: const BorderSide(color: warnaGaris, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          onChanged: (_) => ubahCentang(l),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          // Bagian bawah: total + tombol simpan
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: warnaKartu,
              border: Border(top: BorderSide(color: warnaGaris, width: 1.4)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Tagihan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text(
                        keRupiah(total),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: warnaOranye),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  tombolUtama('✓  Simpan & Buat Tagihan', simpanTagihan),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HalamanDetailInvoice extends StatefulWidget {
  final Map<String, dynamic> tagihan;
  const HalamanDetailInvoice({super.key, required this.tagihan});

  @override
  State<HalamanDetailInvoice> createState() => _HalamanDetailInvoiceState();
}

class _HalamanDetailInvoiceState extends State<HalamanDetailInvoice> {
  @override
  Widget build(BuildContext context) {
    final t = widget.tagihan;
    final items = t['items'] as List;
    final total = hitungTotal(items);

    return Scaffold(
      appBar: AppBar(title: Text(t['nomor'])),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          kartuLucu(
            isi: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('INVOICE 🧾', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                        Text(
                          'Klinik Hewan $namaDokter',
                          style: const TextStyle(color: warnaAbu, fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    labelStatus(t['status']),
                  ],
                ),
                const Divider(height: 26),
                _barisInfo('Nomor', t['nomor'], tebal: true),
                _barisInfo('Tanggal kunjungan', t['tanggal']),
                _barisInfo('Pemilik', t['pemilik'], tebal: true),
                _barisInfo('Anabul', t['hewan']),
                const Divider(height: 26),
                ...items.map((item) => _barisInfo(item['nama'], keRupiah(item['harga']))),
                const Divider(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    Text(
                      keRupiah(total),
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: warnaOranye),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Kartu cara pembayaran
          kartuLucu(
            warna: warnaHijauMuda,
            isi: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: warnaKartu,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: warnaGaris, width: 1.4),
                  ),
                  child: const Icon(Icons.qr_code_2_rounded, size: 46, color: warnaTeks),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cara pembayaran', style: TextStyle(fontWeight: FontWeight.w800)),
                      const Text('Transfer BCA 1234567890', style: TextStyle(fontSize: 13)),
                      Text('a.n. $namaDokter atau scan QRIS', style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          tombolUtama('Kirim ke WhatsApp', () {
            // Catatan: ini baru contoh. Belum benar-benar membuka WhatsApp.
            if (t['status'] == 'Lunas') {
              tampilkanPesan(context, 'Tagihan ini sudah lunas');
              return;
            }
            setState(() => t['status'] = 'Terkirim');
            tampilkanPesan(context, 'Tagihan berhasil dikirim via WhatsApp!');
          }),
          const SizedBox(height: 10),
          tombolPutih('✓  Tandai Lunas', () {
            setState(() => t['status'] = 'Lunas');
            tampilkanPesan(context, 'Tagihan ditandai lunas. Mantap!');
          }),
        ],
      ),
    );
  }

  // Satu baris "tulisan kiri ..... tulisan kanan"
  Widget _barisInfo(String kiri, String kanan, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(kiri, style: const TextStyle(fontSize: 14)),
          Text(
            kanan,
            style: TextStyle(fontSize: 14, fontWeight: tebal ? FontWeight.w800 : FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 14. TAB 6: PROFIL KLINIK
// ============================================================================
class HalamanProfil extends StatefulWidget {
  const HalamanProfil({super.key});

  @override
  State<HalamanProfil> createState() => _HalamanProfilState();
}

class _HalamanProfilState extends State<HalamanProfil> {
  // Jendela kecil untuk mengubah nama, klinik, dan email
  void bukaUbahProfil() {
    final kotakNama = TextEditingController(text: namaDokter);
    final kotakKlinik = TextEditingController(text: namaKlinik);
    final kotakEmail = TextEditingController(text: emailDokter);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: warnaKartu,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: warnaGaris, width: 1.5),
          ),
          title: const Text('Ubah Profil', style: TextStyle(fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: kotakNama, decoration: gayaKotakInput('Nama')),
                const SizedBox(height: 10),
                TextField(controller: kotakKlinik, decoration: gayaKotakInput('Nama klinik')),
                const SizedBox(height: 10),
                TextField(controller: kotakEmail, decoration: gayaKotakInput('Email')),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal', style: TextStyle(color: warnaAbu, fontWeight: FontWeight.w800)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  if (kotakNama.text.isNotEmpty) namaDokter = kotakNama.text;
                  if (kotakKlinik.text.isNotEmpty) namaKlinik = kotakKlinik.text;
                  if (kotakEmail.text.isNotEmpty) emailDokter = kotakEmail.text;
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Simpan', style: TextStyle(color: warnaOranye, fontWeight: FontWeight.w800)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Klinik')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Kartu profil
          kartuLucu(
            warna: warnaHijauMuda,
            isi: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LogoPaw(ukuran: 62),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(namaDokter, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(namaKlinik, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                        Text(
                          emailDokter,
                          style: const TextStyle(color: warnaAbu, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                KotakTekan(
                  warna: warnaKartu,
                  lengkung: 12,
                  pakaiBayangan: false,
                  isiDalam: const EdgeInsets.all(8),
                  saatDitekan: bukaUbahProfil,
                  child: const Icon(Icons.edit_rounded, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text('Pengaturan Klinik', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          _menuProfil(Icons.credit_card_rounded, warnaPinkMuda, 'Info Pembayaran Invoice',
              'BCA 1234567890 • QRIS Aktif'),
          _menuProfil(Icons.chat_bubble_outline_rounded, const Color(0xFFF5DDB0), 'Template Pesan WhatsApp',
              'Atur sapaan saat kirim tagihan'),
          _menuProfil(Icons.access_time_rounded, warnaKremTua, 'Jam Praktik', '09:00 - 17:00'),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: KotakTekan(
              warna: warnaPinkMuda,
              lengkung: 16,
              pakaiBayangan: false,
              isiDalam: const EdgeInsets.symmetric(vertical: 14),
              saatDitekan: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HalamanLogin()),
                  (route) => false,
                );
              },
              child: const Center(
                child: Text(
                  'Keluar dari Akun',
                  style: TextStyle(color: Color(0xFF9C4630), fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuProfil(IconData ikon, Color warnaIkon, String judul, String subjudul) {
    return kartuLucu(
      saatDitekan: () => tampilkanPesan(context, 'Pengaturan ini segera hadir ya!'),
      isi: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warnaIkon,
              shape: BoxShape.circle,
              border: Border.all(color: warnaGaris, width: 1.4),
            ),
            child: Icon(ikon, color: warnaTeks, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                Text(subjudul, style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}