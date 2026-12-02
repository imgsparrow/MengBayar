import 'package:flutter/material.dart';

import 'halaman_beranda.dart';
import 'halaman_kunjungan.dart';
import 'halaman_layanan.dart';
import 'halaman_pelanggan.dart';
import 'halaman_profil.dart';
import 'halaman_tagihan.dart';
import 'widgets/komponen_ui.dart';

// ============================================================================
// 8. MENU UTAMA + 6 TOMBOL BAWAH (SUDAH DIRAPIKAN)
//
//    Kenapa sekarang rapi?
//    - Setiap tombol dapat lebar SAMA (pakai Expanded)
//    - Lingkaran kuning ukurannya TETAP (52 x 30), tidak tergantung ikon
//    - Tulisan otomatis mengecil kalau kepanjangan (FittedBox), jadi tidak turun baris
//    - Ikon dan tulisan dipusatkan, tinggi semua tombol sama
// ============================================================================
class HalamanMenuUtama extends StatefulWidget {
  const HalamanMenuUtama({super.key});

  @override
  State<HalamanMenuUtama> createState() => _HalamanMenuUtamaState();
}

class _HalamanMenuUtamaState extends State<HalamanMenuUtama> {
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
      const HalamanKunjungan(),
      const HalamanPelanggan(),
      const HalamanLayanan(),
      const HalamanTagihan(),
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
