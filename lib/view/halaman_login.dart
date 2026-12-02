import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/klinik_viewmodel.dart';
import 'halaman_menu_utama.dart';
import 'widgets/komponen_ui.dart';

// ============================================================================
// HALAMAN LOGIN
// View hanya mengumpulkan isian lalu bertanya ke ViewModel: "boleh masuk?"
// ============================================================================
class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  // Akun contoh supaya mudah dicoba. Hapus isinya kalau tidak mau terisi otomatis.
  final kotakEmail = TextEditingController(text: 'annisa@klinik.com');
  final kotakSandi = TextEditingController(text: '12345678');

  @override
  void dispose() {
    kotakEmail.dispose();
    kotakSandi.dispose();
    super.dispose();
  }

  void masukKeBeranda() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HalamanMenuUtama()),
    );
  }

  void masuk() {
    final error = context.read<KlinikViewModel>().masuk(kotakEmail.text, kotakSandi.text);
    if (error != null) {
      tampilkanPesan(context, error);
      return;
    }
    masukKeBeranda();
  }

  @override
  Widget build(BuildContext context) {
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
                TextField(
                  controller: kotakEmail,
                  keyboardType: TextInputType.emailAddress,
                  decoration: gayaKotakInput('Email', ikon: Icons.mail_outline_rounded),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: kotakSandi,
                  obscureText: true,
                  decoration: gayaKotakInput('Kata sandi', ikon: Icons.lock_outline_rounded),
                ),
                const SizedBox(height: 24),
                tombolUtama('Masuk', masuk),
                const SizedBox(height: 12),
                // Simulasi: belum benar-benar terhubung ke Google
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

// ============================================================================
// HALAMAN DAFTAR
// ============================================================================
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

  void daftar() {
    final error = context.read<KlinikViewModel>().daftar(
          kotakNama.text,
          kotakKlinik.text,
          kotakEmail.text,
          kotakSandi.text,
          kotakSandiUlang.text,
        );
    if (error != null) {
      tampilkanPesan(context, error);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HalamanMenuUtama()),
      (route) => false,
    );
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
            tombolUtama('Daftar Sekarang', daftar),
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
