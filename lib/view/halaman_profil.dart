import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/klinik_viewmodel.dart';
import 'halaman_login.dart';
import 'widgets/komponen_ui.dart';

// ============================================================================
// TAB 6: PROFIL KLINIK
// ============================================================================
class HalamanProfil extends StatelessWidget {
  const HalamanProfil({super.key});

  // Jendela kecil untuk mengubah nama, klinik, email, dan info pembayaran
  void _bukaUbahProfil(BuildContext context, KlinikViewModel vm) {
    final kotakNama = TextEditingController(text: vm.klinik.namaDokter);
    final kotakKlinik = TextEditingController(text: vm.klinik.namaKlinik);
    final kotakEmail = TextEditingController(text: vm.klinik.email);
    final kotakBayar = TextEditingController(text: vm.klinik.infoBayar);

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
                const SizedBox(height: 10),
                TextField(
                  controller: kotakBayar,
                  decoration: gayaKotakInput('Info pembayaran (contoh: Transfer BCA 123...)'),
                ),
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
                final error = vm.ubahProfil(
                  kotakNama.text,
                  kotakKlinik.text,
                  kotakEmail.text,
                  kotakBayar.text,
                );
                if (error != null) {
                  tampilkanPesan(context, error);
                  return;
                }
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
    return Consumer<KlinikViewModel>(
      builder: (context, vm, child) {
        final klinik = vm.klinik;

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
                            Text(klinik.namaDokter, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                            Text(klinik.namaKlinik, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                            Text(
                              klinik.email,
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
                      saatDitekan: () => _bukaUbahProfil(context, vm),
                      child: const Icon(Icons.edit_rounded, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text('Pengaturan Klinik', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _menuProfil(
                context,
                Icons.credit_card_rounded,
                warnaPinkMuda,
                'Info Pembayaran Invoice',
                klinik.infoBayar,
                () => _bukaUbahProfil(context, vm),
              ),
              _menuProfil(
                context,
                Icons.chat_bubble_outline_rounded,
                const Color(0xFFF5DDB0),
                'Template Pesan WhatsApp',
                'Atur sapaan saat kirim tagihan',
                () => tampilkanPesan(context, 'Pengaturan ini segera hadir ya!'),
              ),
              _menuProfil(
                context,
                Icons.access_time_rounded,
                warnaKremTua,
                'Jam Praktik',
                '09:00 - 17:00',
                () => tampilkanPesan(context, 'Pengaturan ini segera hadir ya!'),
              ),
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
      },
    );
  }
}

Widget _menuProfil(
  BuildContext context,
  IconData ikon,
  Color warnaIkon,
  String judul,
  String subjudul,
  VoidCallback saatDitekan,
) {
  return kartuLucu(
    saatDitekan: saatDitekan,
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
              Text(
                subjudul,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
