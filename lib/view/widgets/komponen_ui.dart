// KOMPONEN UI yang dipakai berulang di banyak halaman:
// warna, tombol, kartu, kotak isian, dialog, dan sebagainya.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../../models/pelanggan.dart';

// ============================================================================
// WARNA APLIKASI (tinggal panggil namanya saja)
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
// FUNGSI-FUNGSI KECIL PEMBANTU UNTUK TAMPILAN
// ============================================================================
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

// Tulisan di tengah layar kalau daftar masih kosong
Widget teksKosong(String teks) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Center(
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: const TextStyle(color: warnaAbu, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

// Menu titik tiga: membuka lembar pilihan dari bawah (Edit & Hapus).
// saatEdit boleh dikosongkan kalau datanya tidak bisa diedit.
Widget menuTitikTiga(
  BuildContext context, {
  required String judul,
  required String subjudul,
  VoidCallback? saatEdit,
  required VoidCallback saatHapus,
}) {
  final edit = saatEdit;

  return IconButton(
    icon: const Icon(Icons.more_vert_rounded, color: warnaTeks),
    onPressed: () {
      showModalBottomSheet(
        context: context,
        backgroundColor: warnaLatar,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: warnaGaris, width: 1.4),
        ),
        builder: (sheetContext) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: warnaAbu.withAlpha(120),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(judul, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    subjudul,
                    style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),
                  if (edit != null) ...[
                    tombolPutih(
                      'Edit Data',
                      () {
                        Navigator.pop(sheetContext);
                        edit();
                      },
                      ikon: const Icon(Icons.edit_rounded, size: 20),
                    ),
                    const SizedBox(height: 10),
                  ],
                  KotakTekan(
                    warna: warnaPinkMuda,
                    lengkung: 16,
                    pakaiBayangan: false,
                    isiDalam: const EdgeInsets.symmetric(vertical: 14),
                    saatDitekan: () {
                      Navigator.pop(sheetContext);
                      saatHapus();
                    },
                    child: const Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFF9C4630)),
                          SizedBox(width: 10),
                          Text(
                            'Hapus Data',
                            style: TextStyle(
                              color: Color(0xFF9C4630),
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

// Jendela "Yakin hapus data ini?". Data baru dihapus kalau pengguna menekan "Ya, Hapus".
Future<void> konfirmasiHapus(BuildContext context, String pesan, VoidCallback saatYa) async {
  final yakin = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: warnaKartu,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: warnaGaris, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: warnaPinkMuda,
                child: Icon(Icons.delete_outline_rounded, color: Color(0xFF9C4630)),
              ),
              const SizedBox(height: 10),
              const Text(
                'Yakin Hapus Data Ini?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: warnaAbu, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: tombolPutih('Batal', () => Navigator.pop(dialogContext, false))),
                  const SizedBox(width: 10),
                  Expanded(child: tombolUtama('Ya, Hapus', () => Navigator.pop(dialogContext, true))),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (yakin == true) saatYa();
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

// Kotak pilihan pelanggan (dipakai di Form Kunjungan & Buat Tagihan).
// Pilihan dikenali lewat id, jadi aman walau daftar pelanggan berubah.
Widget kotakPilihPelanggan(
  List<Pelanggan> daftar,
  int? idTerpilih,
  ValueChanged<Pelanggan> saatGanti,
) {
  if (daftar.isEmpty) {
    return kartuLucu(
      isi: const Text(
        'Belum ada pelanggan. Tambah dulu di menu Pelanggan ya.',
        style: TextStyle(color: warnaAbu, fontWeight: FontWeight.w600),
      ),
    );
  }

  final idAman = daftar.any((p) => p.id == idTerpilih) ? idTerpilih : null;

  return kartuLucu(
    isi: DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: idAman,
        isExpanded: true,
        dropdownColor: warnaKartu,
        borderRadius: BorderRadius.circular(16),
        items: daftar.map((p) {
          final huruf = p.hewan.isEmpty ? '?' : p.hewan[0];
          return DropdownMenuItem<int>(
            value: p.id,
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
                    '${p.nama} • ${p.labelHewan}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (nilai) {
          if (nilai == null) return;
          saatGanti(daftar.firstWhere((p) => p.id == nilai));
        },
      ),
    ),
  );
}
