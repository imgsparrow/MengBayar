import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tagihan.dart';
import '../utils/format.dart';
import '../viewmodels/klinik_viewmodel.dart';
import '../viewmodels/kunjungan_viewmodel.dart';
import '../viewmodels/tagihan_viewmodel.dart';
import 'halaman_tagihan.dart';
import 'widgets/komponen_ui.dart';

// ============================================================================
// TAB 1: BERANDA
// Consumer3 = mendengarkan 3 ViewModel sekaligus. Kalau salah satunya berubah,
// tampilan di dalam builder digambar ulang otomatis.
// ============================================================================
class HalamanBeranda extends StatelessWidget {
  final Function(int) pindahKeTab;
  const HalamanBeranda({super.key, required this.pindahKeTab});

  @override
  Widget build(BuildContext context) {
    return Consumer3<KlinikViewModel, KunjunganViewModel, TagihanViewModel>(
      builder: (context, klinikVm, kunjunganVm, tagihanVm, child) {
        final belumDitagih = kunjunganVm.belumDitagihHariIni;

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
                          '${klinikVm.klinik.namaDokter}!',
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
                saatDitekan: () => pindahKeTab(1),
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
                    child: _kotakAngka('Belum dikirim', tagihanVm.jumlah(StatusTagihan.belumDikirim),
                        warnaKremTua, Icons.radio_button_unchecked_rounded, warnaTeks),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _kotakAngka('Terkirim', tagihanVm.jumlah(StatusTagihan.terkirim),
                        warnaHijauMuda, Icons.send_rounded, const Color(0xFF5B9A7D)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _kotakAngka('Terlambat', tagihanVm.jumlah(StatusTagihan.terlambat),
                        warnaPinkMuda, Icons.change_history_rounded, const Color(0xFFD66853)),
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
                    saatDitekan: () => pindahKeTab(4),
                    child: const Text(
                      'Lihat semua',
                      style: TextStyle(color: warnaOranye, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 2 tagihan terbaru
              ...tagihanVm.terbaru(2).map((t) => kartuTagihan(context, t)),
            ],
          ),
          floatingActionButton: tombolMelayang(
            '🧾 Buat Tagihan',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HalamanBuatTagihan()),
            ),
          ),
        );
      },
    );
  }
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
